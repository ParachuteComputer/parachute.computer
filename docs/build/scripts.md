---
title: "Scripts and the REST API"
summary: "Everything the MCP tools do is also plain HTTP: for a script, a cron job, or an AI without a custom MCP connector."
door: build
order: 8
checked: "parachute-core next (854ab8b1): packages/vault/docs/HTTP_API.md, core/src/rest/api-brief.ts (GET /vault/<v>/api markdown & ?format=json), core/src/rest/records.ts, core/src/rest/params.ts (X-Parachute-Warnings on unknown GET query params, 400 unknown_parameter on unknown write JSON body keys), core/src/rest-records.ts; parachute-cloud door/0.9 workers/identity/src/llms-txt.ts and console-portal.ts (/console single-vault keys; not on rc.285 214c915, live 2026-12-16, so coming soon)"
---

Every Parachute vault answers plain HTTP JSON under one base URL, authenticated with a single-vault API key:

- **Parachute Cloud:** `https://my.parachute.computer/vault/<vault>/api`
- **Your own server:** `https://<server>/vault/<vault>/api`

Send the key on every request as a header:

```
Authorization: Bearer <key>
```

(`X-API-Key: <key>` works too. Never put a key in the URL: addresses land in logs, and Parachute Cloud refuses `?key=`.) Make a key scoped to one vault at `read` or `write` with `parachute keys new` ([Keys and what they reach](/docs/build/keys-and-scopes/)); on Parachute Cloud, **Make a key** on [your account page](https://my.parachute.computer/console) is coming soon. **Never** use a person's sign-in link or account password: that opens their whole account.

Building a browser website where each visitor signs in to their own vault? Use OAuth PKCE instead of a personal key: [Build a website](/docs/build/a-website/). Setting up an AI assistant without a custom MCP connector? See [Connect an AI without MCP](/docs/use/connect-without-mcp/).

## Start with the vault's own guide

From the next release of Parachute and of Parachute Cloud, `GET /vault/<vault>/api` returns a guide to this vault's API in markdown (JSON with `Accept: application/json` or `?format=json`): the routes your key may call, the vault's types, the rules, and where each error's fix is.

```bash
BASE="https://my.parachute.computer/vault/home/api"
curl -s "$BASE" -H "Authorization: Bearer $PARACHUTE_KEY"
```

Until then it answers `404` (Parachute Cloud today included): start with `GET /api/vault?include_stats=true` and `GET /api/types?include_schema=true` below. Every other route on this page works today, on Parachute Cloud and on a 0.9 server.

## Inspect the vault and its types

```bash
# Vault description, map of types/tags/folders, capabilities, and counts
curl -s "$BASE/vault?include_stats=true" \
  -H "Authorization: Bearer $PARACHUTE_KEY"

# Schema-bearing types and their declared fields (?name=task or /types/task for one; ?include_hidden=true for built-ins)
curl -s "$BASE/types?include_schema=true" \
  -H "Authorization: Bearer $PARACHUTE_KEY"

# Plain tags (sparse labels, separate from types)
curl -s "$BASE/tags" \
  -H "Authorization: Bearer $PARACHUTE_KEY"
```

Define a new type or add fields with `PUT /api/types/:name` (`write` may make a type and grow it; on a self-hosted 0.9.0 server, renaming, merging or deleting one needs `admin`):

```bash
curl -s -X PUT "$BASE/types/task" \
  -H "Authorization: Bearer $PARACHUTE_KEY" \
  -H "content-type: application/json" \
  -d '{
    "description": "Actionable task",
    "fields": {
      "status": { "type": "string", "enum": ["open", "done"], "strict": true },
      "due": { "type": "string" }
    }
  }'
```

## Read and search records

`GET /api/records` returns a bare JSON array of records without their bodies (with `?cursor=`, `{"records": [...], "next_cursor": "..."}`). Pass `include_body=true` for bodies in a list, or read one record by ID or path.

```bash
# Filter by type, tag, path prefix, or field values
curl -gs "$BASE/records?type=task&meta[status][eq]=open&limit=20" \
  -H "Authorization: Bearer $PARACHUTE_KEY"

# Full-text search
curl -s "$BASE/records?search=dentist&limit=10" \
  -H "Authorization: Bearer $PARACHUTE_KEY"

# Read one record in full (ID or path; optional ?lines=1-50 or ?find=text)
curl -s "$BASE/records/<id>?include_links=true&include_attachments=true" \
  -H "Authorization: Bearer $PARACHUTE_KEY"
```

Common `GET /api/records` query parameters: `type`, `exclude_type`, `tag`, `exclude_tag`, `tag_match` (`all` | `any`), `search`, `path`, `path_prefix`, `meta[field][op]` (`eq`, `ne`, `gt`, `gte`, `lt`, `lte`, `exists`, `in`, `not_in`, and `meta[created_at][gte]=<ISO>` / `meta[updated_at][lt]=<ISO>`), `sort`, `limit`, `offset`, `cursor`, `include_body`, `include_fields`, `include_links`, `include_attachments`.

Also useful for reading:

- `GET /api/records/:id/versions`: earlier saved versions (`?limit=`, `?offset=`); restore with `POST /api/records/:id/restore` (`{"version_ix": 1, "if_updated_at": "<updatedAt>"}`).
- `GET /api/find-path?source=<id>&target=<id>&max_depth=4`: the shortest link path between two records.
- `GET /api/doctor`: a read-only check of types, tags and fields.

## Create a record

`POST /api/records` takes `path`, `types` (schema-bearing kinds), `tags` (plain labels only), `fields`, `body`, and optional `links` or `if_exists` (`error` | `ignore` | `update` | `replace`). For a batch, send `{"records": [...], "summary": true}`.

```bash
curl -s -X POST "$BASE/records" \
  -H "Authorization: Bearer $PARACHUTE_KEY" \
  -H "content-type: application/json" \
  -d '{
    "path": "Books/Piranesi",
    "types": ["book"],
    "tags": ["favorites"],
    "fields": { "author": "Susanna Clarke" },
    "body": "Notes on the House."
  }'
```

Returns `201` with the created record, including `id` and camelCase `updatedAt` (ISO-8601 UTC).

## Update a record (`if_updated_at`)

`PATCH /api/records/:id` accepts `body`, `append`, `prepend`, `body_edit` (an array of `{"old_text", "new_text"}`), `fields` (merged by default; add `"replace_fields": true` to replace), `types` (`["book"]` or `{"add": [...], "remove": [...]}`), `tags`, `links`, and `path`.

**Note the field casing:** responses return camelCase **`updatedAt`**, while `PATCH` requires snake_case **`if_updated_at`** set to that exact `updatedAt` timestamp (an `append` or `prepend` alone doesn't need it).

```bash
curl -s -X PATCH "$BASE/records/<id>" \
  -H "Authorization: Bearer $PARACHUTE_KEY" \
  -H "content-type: application/json" \
  -d '{
    "if_updated_at": "2026-12-15T18:00:00.000Z",
    "fields": { "status": "done" }
  }'
```

Omitting `if_updated_at` returns `428 precondition_required`. If the record changed since you read it, `PATCH` returns `409 conflict`: read it again, apply your change to what is there now, and retry. Don't reach for `"force": true`: it overwrites someone else's change.

## Delete a record

```bash
curl -s -X DELETE "$BASE/records/<id>" \
  -H "Authorization: Bearer $PARACHUTE_KEY"
```

Deletes by ID, path, or unique title and returns `{"deleted": true, "id": "..."}`.

## Attachments

List a record's attachments with `GET /api/records/:id/attachments` and download file bytes from `GET /api/storage/<path>` (using the attachment's `path`). Uploading and attaching a file takes two calls:

```bash
# 1. Upload file bytes (multipart/form-data field "file") -> 201 { path, size, mimeType, original_name? }
curl -s -X POST "$BASE/storage/upload" \
  -H "Authorization: Bearer $PARACHUTE_KEY" \
  -F "file=@photo.png"

# 2. Attach the returned path to a record
curl -s -X POST "$BASE/records/<id>/attachments" \
  -H "Authorization: Bearer $PARACHUTE_KEY" \
  -H "content-type: application/json" \
  -d '{ "path": "<returned path>", "mimeType": "image/png", "original_name": "photo.png" }'
```

## Rules, errors, and parameter checks

- **`types` vs `tags`:** `types` are schema-bearing kinds with declared `fields`; `tags` are plain labels. Putting a type name in `tags` (or a plain tag in `?type=`) returns `422 tag_kind`.
- **Strict fields:** fields marked `strict: true` reject invalid values atomically with `422 schema_validation` and a `violations` array.
- **Errors:** a refusal is JSON with `error_type`, `message` and, on most, a `hint` that says the fix. From the next release, refusals on the record, type and vault routes also carry `docs`, the address of the fix ([Every refusal, and its fix](/docs/fix/refusals/)).
- **Misspelt parameters (from the next release):** an unknown `GET` query parameter still answers, with a warning in the `X-Parachute-Warnings` header (`Did you mean ...?`). An unknown JSON body key on a write (`POST`/`PATCH /api/records`, `PUT /api/types/:name`, type rename/merge/migrate, `PATCH /api/vault`, restore, attachments) is refused with `400 unknown_parameter`, a suggestion and `docs`. Before that release an unknown parameter is ignored without a word, so check names against this page.

## Keep keys scoped

A key for a script or an AI should reach **one vault** at the lowest level that works (`read` or `write`, not `admin`), and expire when it can (`parachute keys new … --ephemeral` on a server of your own). Keep it in a secret store: not in the script, a prompt, a log or a note.

## On a 0.8 server

The routes are `/api/notes`, with the older words: `content` for the body, `metadata` for fields, and types as `tags`.

```bash
curl -s "https://my.parachute.computer/vault/home/api/notes?tag=book" -H "Authorization: Bearer $PARACHUTE_KEY"
curl -s -X POST "https://my.parachute.computer/vault/home/api/notes" \
  -H "Authorization: Bearer $PARACHUTE_KEY" -H "content-type: application/json" \
  -d '{"path": "Books/Piranesi", "tags": ["book"], "metadata": {"author": "Susanna Clarke"}, "content": ""}'
```

0.9 keeps `/api/notes` working, and marks it as going in 1.0.
