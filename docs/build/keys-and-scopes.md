---
title: "Keys and what they reach"
summary: "Every connection reaches one vault at one level: read, write or admin. A script, or an AI without a connector, gets a key for one vault."
door: build
order: 7
checked: "parachute-core packages/vault/src/mcp-http.ts (tools filtered by scope), tools/list at each level on 0.9.0-pre.1, packages/cli/src/front.ts and keys.ts (parachute keys new); parachute docs/design/SCOPES.md; core/src/type-write.ts (what write may do with types, T-476; widened by pull request #230, on next and Parachute Cloud); parachute-cloud workers/identity/src/console.ts, console-portal.ts, ui.ts (appsSection: /console API keys — Make a key, End key), sessions.ts (SESSION_TTL_MS 90 days)"
---

A connection to a vault (an AI app, a script, the Parachute app) holds a **scope**: `vault:<name>:<level>`.

| Level | It can | MCP tools it sees |
|---|---|---|
| `read` | read records, types, files | `query-records`, `list-types`, `vault-info`, `docs`, `doctor`, `read-attachment`, `attachment-url` (download) |
| `write` | also create, change and delete records, add files; on the owner's own key, change any type without losing anything (new fields and values, a kind every value fits, rename, merge, migrate, delete an empty type: [Make a type](/docs/build/make-a-type/#change-it-later)); set the vault's description while it has none | + `create-record`, `update-record`, `delete-record`, `manage-types` (at the vault's own address) |
| `admin` | also what can lose or bind records (remove a field, a change some values don't fit, delete a type records carry, `required`, `strict` or `default` on a field that exists, `prune`), replace the vault's description, keys and sharing | + `manage-keys`; `manage-types` past those limits |

A tool a connection can't use isn't listed to it, and calling it by name fails. A scope can also be narrowed to some tags: the connection then sees only records with them.

## An AI app

You pick the level on the server's page when you connect it. Pick the least that works.

## A script, a job, or an AI without MCP

Make it a key for **one vault**, at the lowest level that works:

- **On Parachute Cloud:** on [your account page](https://my.parachute.computer/console), under **Connected apps & API keys**, open **Make a key**: a name, one vault, **Read** or **Read and write**. The key is shown once; copy it into your secret store. The account API makes the same keys (`POST /account/keys`). Cloud has no key tool in a conversation.
- **On a server of your own:** `parachute keys new nightly-digest --vault home --can read` (or `--can write`; 0.8: `parachute auth mint-token --scope vault:home:read`).
- **In a conversation, on a server of your own:** ask your AI to make one; it calls `manage-keys { "action": "mint", "scope": "vault:home:read", "name": "nightly-digest" }`. Short-lived by default: 15 minutes, `ttl_seconds` up to an hour, or up to 90 days (`7776000`) with `long_lived: true`. A key can't reach further than the connection that made it.

Use it as `Authorization: Bearer <key>`: [Scripts and the REST API](/docs/build/scripts/), and for an AI, [Connect an AI without MCP](/docs/use/connect-without-mcp/). End it on Parachute Cloud with **End key** beside it on your account page, or on a server of your own with `manage-keys { "action": "revoke", "name": "nightly-digest" }` or `parachute keys revoke nightly-digest`.

**Never share a sign-in link or account password with a script or an AI.** A sign-in opens your whole account, every vault, for 90 days: it can make keys, allow apps, share and delete vaults. A key reaches the one vault you picked, and ends with one press.

## Applets are narrower

An applet doesn't hold a key. The app holds the person's sign-in and lets each applet reach only the folders on its card, in its own vault ([What Allow means](/docs/use/allowing-applets/)). When an applet that writes is allowed and the app can only read that vault, the server asks you once more, for that vault.

*On a self-hosted 0.9.0 server:* write makes a type and grows one (a new field, more values in a list, a tag made a type); renaming, merging, deleting and other changes to a type need admin.
