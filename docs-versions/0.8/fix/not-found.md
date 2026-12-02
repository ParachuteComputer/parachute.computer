# It isn't there

> `not_found` or `ambiguous_path`: no record by that name the connection can see, or one name with several files. Search instead of guessing.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/fix/not-found.md

## not_found

No record, tag or file by that id or path, or none this connection can see (a key limited to some tags sees only
those). Paths are easy to guess wrong: search for it with `query-records` and a `search`, then use the id it returns.
If the person thinks it's there, ask which vault: a connection reaches only the vaults it was given.

## ambiguous_path

One path is held by several records with different extensions (`Notes/Plan` as `.md` and as `.csv`, say). The
refusal lists the `candidates`. Pass the `extension` you mean, or use the record's id.

---

For people: https://parachute.computer/docs/fix/not-found/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute-core next: packages/vault/core/src/mcp-refusal.ts (not_found, ambiguous_path: path, candidates), core/src/notes.ts (paths compared without case, one path several extensions), core/src/mcp.ts

