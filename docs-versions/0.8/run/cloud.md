# Parachute Cloud

> We run the server; your vaults are yours to export. Sign up with an email.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/run/cloud.md

**Cloud runs the 0.9 engine.** Its MCP tools have the record names (`create-record`, `query-records`, `update-record`, `manage-types`), REST is `/api/records`, and it has the `docs` tool and the built-in skills. The 0.8 note names and `/api/notes` still work there, and go in 1.0. The [build pages](https://parachute.computer/docs/build/) use 0.9's words; each says the 0.8 name where it differs, for a 0.8 server of your own.

Parachute Cloud is Parachute run for you. Sign up at [my.parachute.computer](https://my.parachute.computer) with your email (a link or a 6-digit code, no password), name your first vault, and connect your AI: [Start on Parachute Cloud](https://parachute.computer/docs/v/0.8/use/start.md). The same address is the Parachute app in your browser: your notes, and the applets your AI makes. Your account page lists your vaults, each with its connector address and **Copy**.

- **Open beta:** free, no card; up to 5 vaults, 500 MiB of notes and 8 GiB of files. Before any paid plan you'll hear about it well ahead.

- **Your vaults** live at `https://my.parachute.computer/vault/<name>/`. The connector address for an AI is that plus `mcp`. See [Connect your AI](https://parachute.computer/docs/v/0.8/use/connect-your-ai.md).
- **Sign in** in the Parachute app with **Sign in with Parachute Cloud**: your email, then the code it mails you. No key needed.
- **Keys** for scripts come from the account API, `POST /account/keys` (read or write); a page for them is coming ([Keys](https://parachute.computer/docs/v/0.8/build/keys-and-scopes.md)).
- **Export** any time, with your files: **Download everything** on the vault's card (a `.tar` of plain markdown), or `GET /vault/<name>/api/export` with a key. It is the same portable markdown a server of your own reads, so moving is a copy, not a migration. **Import a vault** on the account page takes one back in (up to 50 MiB).
- **Deleting your account:** in the app, **Settings › Your account › Delete my account** opens your account page; at its foot, type your email to confirm. The account closes at once, and for 24 hours the email we send can undo it; after that everything is erased. Download first. Deleting one vault is an account API call for now (`DELETE /account/vaults/<name>` with a `confirm`), and can't be undone.
- **Pricing:** [one page says it](https://parachute.computer/pricing/).

## How it runs

The same vault engine as a server of your own (`@openparachute/core`), inside Cloud's own code on Cloudflare: each vault is its own Durable Object holding its own SQLite database, files in R2, accounts in D1. Your vaults' addresses are on `my.parachute.computer`; the sign-in server is `cloud.parachute.computer`. A shared test suite holds Cloud's MCP tools and REST routes to a server of your own's of the same release.

---

For people: https://parachute.computer/docs/run/cloud/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute-cloud door/0.9 74955ad (what production runs, 2026-11-29: workers/vault/src/mcp.ts tool names, rest/records.ts, mcp-skills.ts); my.parachute.computer read 2026-11-29 (the app, Sign in); parachute-cloud next 005d073 workers/identity/src/ui.ts (sign-up, Name your vault, Download everything, Import a vault), plans.ts (open beta), account-api.ts and account-delete.ts (confirm, 24-hour restore); door/0.9 14d3605 ui.ts deleteSection and the app's AccountSettings.tsx (Delete my account on the account page; delete, undo and delete again walked on Parachute Staging 2026-11-30; my.parachute.computer's Settings showed app 63d4784 that day, the pin 14d3605 carries, so production has it), restore.ts (50 MiB); parachute-cloud CLAUDE.md (Cloudflare Workers, one Durable Object per vault, D1, R2), workers/identity/wrangler.toml (ISSUER, APP_ORIGIN, VAULT_PUBLIC_ORIGIN), workers/identity/src/console.ts cardFor

