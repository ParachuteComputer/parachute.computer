---
title: "Write records"
summary: "Create, find and change records over MCP, without overwriting what someone else changed."
door: build
order: 3
checked: "parachute-core MCP on 0.9.0-pre.1 (tools/list descriptions of query-records, create-record, update-record, delete-record); the reply's link: parachute-core #181 (packages/vault/core/src/app-links.ts, mcp-records.ts; not in a release yet)"
---

*On a 0.8 server:* the tools are `create-note`, `query-notes`, `update-note`, `delete-note`; a record's `body` is `content` and its `fields` are `metadata`; types go in `tags`.

A **record** has a `path` (like `Books/Piranesi`), `types`, `tags`, `fields` and a markdown `body`. `[[Wikilinks]]` in the body become links between records. Always give a path: a record without one has no name in the app. What goes where: [Shape a vault](/docs/build/shape-a-vault/).

## Create

```json
create-record { "path": "Books/Piranesi", "types": ["book"], "fields": { "author": "Susanna Clarke" }, "body": "A gift from Sam." }
```

Several at once: `create-record { "records": [ … ] }`; it is all or nothing. If the path is taken, `if_exists` decides: `error` (the default), `ignore`, `update` or `replace`. In a batch, put `if_exists` inside each item: at the top it doesn't reach them.

## Find

| You want | Ask |
|---|---|
| One record | `query-records { "id": "Books/Piranesi" }` (an id, a path or a title) |
| Every record of a type | `query-records { "type": "book" }` (subtypes too) |
| By a field | `query-records { "type": "book", "fields": { "status": { "eq": "reading" } } }` |
| In a folder | `query-records { "path_prefix": "Books/" }` |
| By words (and by meaning, where the server has meaning search on) | `query-records { "search": "the book about the house with the statues" }` |
| Near a record | `query-records { "near": { "id": "Books/Piranesi", "depth": 2 } }` |

Lists leave the body out unless you pass `include_body: true`. Field operators: `eq`, `ne`, `gt`, `gte`, `lt`, `lte`, `in`, `not_in`, `exists`.

## Change

```json
update-record { "id": "Books/Piranesi", "fields": { "status": "done" }, "if_updated_at": "<its updatedAt as you read it>" }
```

- `fields` merges; `null` removes a field. `types`, `tags` and `links` take `{ "add": [...], "remove": [...] }`.
- The body: `body` replaces it, `append` / `prepend` add to it, `body_edit` changes passages in place: a list of `{ "old_text", "new_text" }` (`old_text` must occur once, or pass `"replace_all": true`) or of line ranges `{ "from", "to", "text" }`, all applied or none. The reply shows the changed lines, numbered, not the whole body.
- A long record reads like a file: `query-records { "id": "…", "lines": { "from": 120, "to": 160 } }` returns those lines numbered and the total, and `{ "id": "…", "find": "some text" }` returns the lines that hold it. An edit by line number needs `if_updated_at`; `force` doesn't cover it.
- Every change but `append` and `prepend` needs `if_updated_at`: the record's `updatedAt` as you read it. If someone (the person, another AI, an applet) changed the record since, the write is refused and you read it again. `force: true` skips the check.

## Give the person its link

After you create or change a record, the reply carries `link` (from the release after 0.9.0-pre.2): its address in the person's own Parachute app. Give it to them as it is; never build one.

```json
{ "id": "01KA…", "path": "Books/Piranesi", "link": "https://my.parachute.computer/v/home/n/01KA…",
  "open_in": [{ "applet": "Reading", "link": "https://my.parachute.computer/v/home/a/01KB…?note=01KA…" }] }
```

- `link` opens the record in Vault, or in the applet the person's app opens that kind with. For an applet record it opens the applet.
- `open_in` is there when one of the vault's applets opens that kind of record: the same record, in that applet.
- To link a record you only read, `vault-info` gives the address of any record: `coordinates.record_link`, `<app>/v/<vault>/n/<id>`.
- No `link` in the reply: this Parachute has no web app (a server with only the phone or desktop app), or it is older than this page. Say the record's path instead; they find it in their Parachute app.

The addresses are stable: one written into a chat or a note keeps working.

## Delete

`delete-record { "id": "Books/Piranesi" }`. Deleting asks for a connection that can write.

## Every parameter

The tool list is short on purpose. `vault-info { "help": "query-records" }` returns any tool's full reference. All of them: [MCP tools](/docs/build/reference/mcp/).
