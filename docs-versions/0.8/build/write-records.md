# Write records

> Create, find and change records over MCP, without overwriting what someone else changed.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/write-records.md

This page shows how your AI, or a script of yours, creates, finds and changes records in your vault, without overwriting what someone else changed. What a record is: [how it fits together](https://parachute.computer/docs/v/0.8/use/how-it-fits.md).

A **record** has a `path` (like `Books/Piranesi`), `types`, `tags`, `fields` and a markdown `body`. `[[Wikilinks]]` in the body become links between records. Always give a path: a record without one has no name in the app. What goes where: [Shape a vault](https://parachute.computer/docs/v/0.8/build/shape-a-vault.md).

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

Lists leave the body out unless the call passes `include_body: true`. Field operators: `eq`, `ne`, `gt`, `gte`, `lt`, `lte`, `in`, `not_in`, `exists`.

## Change

```json
update-record { "id": "Books/Piranesi", "fields": { "status": "read" }, "if_updated_at": "<its updatedAt as you read it>" }
```

- `fields` merges; `null` removes a field. `types`, `tags` and `links` take `{ "add": [...], "remove": [...] }`.
- The body: `body` replaces it, `append` / `prepend` add to it, `body_edit` changes one passage (`old_text` must occur once).
- Every change but `append` and `prepend` needs `if_updated_at`: the record's `updatedAt` as it was read. If someone (you, another AI, an applet) changed the record since, the write is refused and your AI reads it again. `force: true` skips the check.

## Give the person its link

After your AI creates or changes a record, the reply carries `link`: its address in your own Parachute app. Your AI gives it to you as it is, and never builds one.

```json
{ "id": "01KA…", "path": "Books/Piranesi", "link": "https://my.parachute.computer/v/home/n/01KA…",
  "open_in": [{ "applet": "Reading", "link": "https://my.parachute.computer/v/home/a/01KB…?note=01KA…" }] }
```

- `link` opens the record in Vault, or in the applet your app opens that kind with. For an applet record it opens the applet.
- `open_in` is there when one of the vault's applets opens that kind of record: the same record, in that applet.
- To link a record it only read, your AI uses `vault-info`, which gives the address of any record: `coordinates.record_link`, `<app>/v/<vault>/n/<id>`.
- No `link` in the reply: this Parachute has no web app (a server with only the phone or desktop app), or it is older than this page. Your AI says the record's path instead; you find it in your Parachute app.

The addresses are stable: one written into a chat or a note keeps working.

## Delete

`delete-record { "id": "Books/Piranesi" }`. Deleting asks for a connection that can write.

## Every parameter

The tool list is short on purpose. `vault-info { "help": "query-records" }` returns any tool's full reference. All of them: [MCP tools](https://parachute.computer/docs/v/0.8/build/reference/mcp.md).

*On a 0.8 server:* the tools are `create-note`, `query-notes`, `update-note`, `delete-note`; a record's `body` is `content` and its `fields` are `metadata`; types go in `tags`.

---

For people: https://parachute.computer/docs/build/write-records/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute-core MCP on 0.9.0-pre.1 (tools/list descriptions of query-records, create-record, update-record, delete-record); the reply's link: parachute-core #181 (packages/vault/core/src/app-links.ts, mcp-records.ts; in 0.9.0)

