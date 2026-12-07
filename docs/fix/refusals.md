---
title: "Every refusal, and its fix"
summary: "When Parachute refuses a call it says why in `error_type`. Each one an AI may meet, in plain words, with what to do."
door: fix
order: 9
errors:
  unknown_parameter: "a-call-thats-not-right"
  missing_required_field: "a-call-thats-not-right"
  invalid_query: "a-call-thats-not-right"
  invalid_request: "a-call-thats-not-right"
  mutually_exclusive: "a-call-thats-not-right"
  invalid_search_syntax: "a-call-thats-not-right"
  cursor_invalid: "a-call-thats-not-right"
  batch_too_large: "a-call-thats-not-right"
  path_conflict: "a-name-thats-taken"
  target_exists: "a-name-thats-taken"
  size_mismatch: "a-file-that-didnt-arrive-whole"
  digest_mismatch: "a-file-that-didnt-arrive-whole"
  semantic_unavailable: "search-by-meaning-is-off"
  plan_required: "parachute-cloud-limits"
  internal_error: "something-broke"
  content_edit_not_found: "an-edit-that-didnt-match"
  content_edit_ambiguous: "an-edit-that-didnt-match"
  content_edit_overlap: "an-edit-that-didnt-match"
  invalid_content_edit: "an-edit-that-didnt-match"
  invalid_lines: "a-call-thats-not-right"
  tag_in_use: "a-type-other-things-depend-on"
  partial_failure: "a-batch-that-stopped-partway"
  vault_required: "the-one-address-for-all-vaults"
  vault_not_covered: "the-one-address-for-all-vaults"
  vault_read_only: "the-one-address-for-all-vaults"
  vault_error: "the-one-address-for-all-vaults"
  vault_unavailable: "the-one-address-for-all-vaults"
checked: "parachute-core next: packages/vault/core/src/mcp-refusal.ts (one way to refuse: isError with structuredContent {error_type, message, hint}; the domain mapping), core/src/mcp-short.ts (unknown_parameter's hint), core/src/attachment/inline.ts (size and digest checks), core/src/store.ts (semantic_unavailable); agentdocs core docs-tool.ts (REFUSAL_DOCS: refusals carry `docs`); parachute-cloud next workers/vault/src/mcp.ts (0.8: JSON-RPC errors), caps.ts (plan_required, storage_cap_exceeded); core next 9016a6b line-edit.ts (content_edit_*, invalid_lines), vault/src/tag-change-guard.ts (tag_in_use), mcp.ts (partial_failure); parachute-cloud door/0.9 workers/identity/src/account-mcp.ts (vault_required, vault_not_covered, vault_read_only, vault_error, vault_unavailable)"
---

A refusal comes back as a tool result with `isError: true` and `structuredContent`:

```json
{ "error_type": "conflict", "message": "…", "hint": "…", "docs": "https://parachute.computer/docs/v/0.9/fix/conflict/" }
```

Nothing was changed by a refused call unless the message says so. Read `message` and `hint` first: they name the
record, the field and the fix. On Parachute Cloud, and on your own server from 0.9.0, `docs` is the page with the fix, for the vault's version; the
`docs` tool reads it.

**On a 0.8 server** a refusal is an MCP error instead, with `error_type` in its `data`, and an unknown
tool is a plain "Unknown tool" message. The meanings below are the same. Parachute Cloud refuses as above.

| `error_type` | What it means | Fix |
|---|---|---|
| `insufficient_scope`<br>`unknown_tool`<br>`skill_needs_admin`<br>`tag_scope_violation`<br>`tag_in_use_by_tokens` | the call needs more access than the connection has, or a key's reach is in the way | [It needs admin](/docs/fix/needs-admin/) |
| `tag_not_found`<br>`unknown_tag`<br>`tag_kind`<br>`schema_validation`<br>`retype_conflict`<br>`field_not_indexed` | a type, tag or field isn't what the call expected | [A type or field isn't there](/docs/fix/unknown-type/) |
| `inline_too_large`<br>`file_too_large`<br>`image_too_large`<br>`blocked_upload_extension`<br>`unsupported_attachment_type`<br>`storage_cap_exceeded`<br>`attachments_not_included` | a file too big, of a kind the vault won't keep or the AI can't read, or no room | [A file is too big](/docs/fix/file-too-large/) |
| `conflict`<br>`precondition_required`<br>`transition_conflict` | the record changed since it was read | [It changed somewhere else](/docs/fix/conflict/) |
| `not_found`<br>`ambiguous_path` | no record there, or one name with several files | [It isn't there](/docs/fix/not-found/) |
| `unknown_parameter`<br>`missing_required_field`<br>`invalid_query`<br>`invalid_request`<br>`mutually_exclusive`<br>`invalid_search_syntax`<br>`cursor_invalid`<br>`batch_too_large`<br>`invalid_lines` | the call isn't shaped right | [below](#a-call-thats-not-right) |
| `content_edit_not_found`<br>`content_edit_ambiguous`<br>`content_edit_overlap`<br>`invalid_content_edit` | an edit of a record's body didn't match it | [below](#an-edit-that-didnt-match) |
| `path_conflict`<br>`target_exists` | the name is taken | [below](#a-name-thats-taken) |
| `tag_in_use` | a type or tag change would change what a key, a private tag or publishing reaches | [below](#a-type-other-things-depend-on) |
| `partial_failure` | a batch stopped partway | [below](#a-batch-that-stopped-partway) |
| `vault_required`<br>`vault_not_covered`<br>`vault_read_only`<br>`vault_error`<br>`vault_unavailable` | at the one address for all vaults: which vault, and whether this connection reaches it | [below](#the-one-address-for-all-vaults) |
| `size_mismatch`<br>`digest_mismatch` | a file arrived different from what the call said | [below](#a-file-that-didnt-arrive-whole) |
| `semantic_unavailable` | search by meaning is off | [below](#search-by-meaning-is-off) |
| `plan_required` | a Cloud account without a plan | [below](#parachute-cloud-limits) |
| `internal_error` | a bug on the server | [below](#something-broke) |

Not listed: an `error_type` you meet that isn't here says what it means in its `message`; read that first.

## A call that's not right

A parameter is missing, unknown, or the wrong shape. `field` names it and `hint` shows a good value
(`unknown_parameter`: "Did you mean …?"). `vault-info { help: "<tool name>" }` gives the tool's full reference; so does
the [MCP reference](/docs/build/reference/mcp/). `batch_too_large`: do it in smaller batches. `cursor_invalid`: start
the list again without a cursor. `invalid_lines`: a read by lines takes `{ "from": 1, "to": 40 }`, numbered from 1, `to`
not before `from`.

## An edit that didn't match

A `body_edit` changes part of a record's body; nothing is changed when one part of it fails.

- `content_edit_not_found`: `old_text` isn't in the body as written, or a line number is past the end. Read the record
  again and copy the text exactly, spaces and line breaks included.
- `content_edit_ambiguous`: `old_text` is there more than once. Add the words around it so it matches once, or pass
  `replace_all: true` if every one should change.
- `content_edit_overlap`: two edits in one call touch the same text. Make them one edit, or send them one at a time.
- `invalid_content_edit`: the edit isn't shaped right: a list of `{ "old_text", "new_text" }` or of lines
  `{ "from", "to", "text" }`, up to 100 in one call.

## A name that's taken

`path_conflict`, `target_exists`: a record (or tag) already has that path or name. Pick another, or change the one
that's there.

## A type other things depend on

`tag_in_use`: renaming, merging, deleting or re-parenting this type or tag would change what a key can see, which
records are private, or which are published. The message names them. Tell the person what would change; only they, with
admin, repeat it with `force: true`.

## A batch that stopped partway

`partial_failure`: a call on several records (a delete of several, say) did some before one failed. `done` lists those
that went through, `failed` the one that didn't. Fix that one, then send the rest; don't send the done ones again.

## The one address for all vaults

At `https://<server>/mcp` one connection reaches several vaults, so each call names one with `vault`.

- `vault_required`: the call named no vault. The refusal lists the vaults this connection reaches and its level on
  each; pick one and call again with `vault`.
- `vault_not_covered`: that vault isn't one this connection reaches. Use a name from the list (`list-vaults`). The
  person adds a vault on their server's page when they connect.
- `vault_read_only`: this connection can only read that vault. Only the person can allow writing; if the refusal
  carries `allow_at`, give them that link and don't open it yourself. Nothing was written.
- `vault_error`: the vault itself refused, in words the message passes on. Read it as the vault's own refusal.
- `vault_unavailable`: the vault didn't answer. Try once more; on a write, read before you retry, since nothing is
  known to be written.

## A file that didn't arrive whole

`size_mismatch`, `digest_mismatch`: the bytes sent don't match the size or SHA-256 the call gave, usually a file cut
short while typing it. Nothing was stored. Send it again, or see [A file is too big](/docs/fix/file-too-large/).

## Search by meaning is off

`semantic_unavailable`: a search asked for meaning only (`semantic: true`), and the vault has no meaning index (a new
server starts without one). Search by words instead, and tell the person; whoever keeps the server can turn it on.
An ordinary search falls back to words by itself, with a warning.

## Parachute Cloud limits

`plan_required`: the account has no plan, so its vaults are read-only; reading and exporting still work. In the open
beta every account has one; write to hello@parachute.computer if you see this.

## Something broke

`internal_error`: not the AI's fault and not the person's. Try once more; if it repeats, tell the person what was being
done. On your own server the log has it; on Parachute Cloud, write to hello@parachute.computer.
