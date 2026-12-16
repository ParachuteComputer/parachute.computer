---
title: "Connect an AI without MCP"
summary: "An AI that can't add a connector but can make web requests uses your vault with a key for one vault."
door: use
order: 2.2
checked: "parachute-cloud rc.285 214c915 (live 2026-12-16: no Make a key on /console yet, so Cloud reads coming soon); door/0.9 workers/identity/src/console.ts, console-portal.ts, ui.ts (appsSection: /console API keys — Make a key, End key), sessions.ts (90-day session lifetime), llms-txt.ts (my.parachute.computer/llms.txt, upcoming Cloud release); parachute-core next (854ab8b1) core/src/rest/api-brief.ts (GET /vault/<v>/api, upcoming release) and packages/vault/docs/HTTP_API.md"
---

Some AI assistants can't add a connector of your own, but they can make web requests: Instinct, or any agent with a
shell. They use your vault over plain HTTP, with a **key** that reaches one vault.

**Never give an AI your Parachute sign-in link, the code we email you, or your password.** A sign-in opens your whole
account, every vault (on Parachute Cloud for 90 days): it can make keys, allow apps and delete vaults. A key reaches the one vault you
pick, and you end it with one press.

## 1. Make a key for one vault

- **On Parachute Cloud:** coming soon. **Make a key** on [your account page](https://my.parachute.computer/console)
  isn't there yet, so for now an AI without MCP can't reach a Cloud vault. An AI that takes a connector can:
  [Connect your AI](/docs/use/connect-your-ai/).
- **On a server of your own:** `parachute keys new instinct-work --vault work --can write` (or `--can read`).

Save the key in your assistant's secret store, not in a chat, a repository or a note.

## 2. Tell your AI where it is

Give your assistant three things: your vault's address,
`https://my.parachute.computer/vault/<your vault>/api` (on a server of your own, `<server>/vault/<your vault>/api`);
the name the key is saved under; and the guide, `https://parachute.computer/docs/build/scripts.md`.

<details id="what-to-tell-your-ai">
<summary>What to tell your AI (fill in your vault and the key's name)</summary>

> Use my Parachute vault over its HTTP API. Don't ask me for a Parachute sign-in link, code or password.
>
> - **Address:** `<your vault's address>`, for example `https://my.parachute.computer/vault/work/api`
> - **Key:** saved in your secret store as `<key name>`. Send it as `Authorization: Bearer <key>` on every request,
>   and never put it in an address, a log or a note.
> - **Guide:** read `https://parachute.computer/docs/build/scripts.md` first. Then try `GET` on the address above: from
>   Parachute's next release it describes this vault's API. If it answers `404`, start with `GET <address>/vault?include_stats=true`
>   and `GET <address>/types?include_schema=true`.
> - **Changing a record:** read it first, and send its `updatedAt` as `if_updated_at` with your `PATCH`, so you never
>   write over a newer change. On `409`, read it again and redo your change.

</details>

## 3. End it any time

- **On Parachute Cloud:** coming soon, with **Make a key**: **End key** beside the key on your account page.
- **On a server of your own:** `parachute keys revoke instinct-work`.

Every route, filter and refusal: [Scripts and the REST API](/docs/build/scripts/). What each level can do:
[Keys and what they reach](/docs/build/keys-and-scopes/).
