# Connect your AI

> One address for whatever AI you use: paste it into any app that takes an MCP connector. Tested end to end in Claude; ChatGPT and local-model apps not as far yet.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/use/connect-your-ai.md

Whatever AI you use, connecting is the same: give it your vault's address.

```
https://my.parachute.computer/mcp
```

That is Parachute Cloud's, the same for every account. On your own server it is `https://<your server>/mcp`.

1. In your AI app, add a connector and paste the address. Apps call this a custom connector, an MCP server or a plugin.
2. Parachute's page opens. Sign in and pick your vault.
3. Choose **Read & write** (**Write** on your own server), so it can save what you tell it, and press **Allow**
   (**Approve** there).

**Notes for some apps, and how far each is tested**

- **Claude.** In a chat, press **+**, then **Plugins › Manage plugins › Add › Add custom connector**. Name it
  `Parachute`, paste the address, press **Continue**, then **Add**. *Tested end to end on claude.ai, 25 November 2026,
  against a server of ours on Parachute's next release.*
- **ChatGPT.** Add it in ChatGPT's settings; in our run ChatGPT called it a plugin (or an app), and its menus change.
  Then set its permission to **Allow read-only tools**. *Still testing (12 November 2026, a server of ours): sign-in,
  writes and lists pass; reading one note by its name fails on today's release. Not yet walked on Parachute Cloud.*
- **Local-model apps.** Use an app that speaks MCP and a model that can call tools. Add an MCP server over HTTP: one
  vault's own address, with a [key](https://parachute.computer/docs/v/0.8/build/keys-and-scopes.md). *Works in our runs (November 2026) this way only,
  through an agent app with the vault on the same machine; the sign-in steps above are untried from a local app.*
- **Claude Code, Codex, Cursor and others.** The same address: an MCP server over HTTP. In Claude Code,
  `claude mcp add --transport http parachute https://my.parachute.computer/mcp`, then `/mcp` to sign in. *Claude Code
  and the Codex CLI run against Parachute in our own tests, with a key on one vault's address; Cursor, Grok, Muse and
  the rest we haven't walked.*
- **Two AIs on one vault.** Each run above had one AI on a vault. We have no recorded run yet of one AI writing and
  another reading the same vault; the homepage's sketch shows it because every AI gets the same records.

**More: the screens, and the fine print**

![The Add menu on claude.ai's Your plugins page, with Add custom connector](https://parachute.computer/assets/shots/claude-add-menu.webp)

![Add custom connector: the name Parachute and the address https://my.parachute.computer/mcp](https://parachute.computer/assets/shots/claude-connector-step1.webp)

![Step two: Authentication, Sign in now (Detected); OAuth client, Register automatically (Detected)](https://parachute.computer/assets/shots/claude-connector-step2.webp)

![Claude wants to use Query-records from Parachute test: Decline, Always allow, Allow once](https://parachute.computer/assets/shots/claude-tool-approval.webp)

*Pictures from claude.ai, connected to a test server. In the second and third the connector's name and address are
changed to Parachute Cloud's; everything else is as claude.ai drew it. After **Continue**, Claude picks **Sign in
now** and **Register automatically** for you: leave them.*

- **Signing in.** On Parachute Cloud, with the link or the 6-digit code it emails you.
- **The approval page.** On Parachute Cloud it asks which vault, and for an app that asks to write (Claude does)
  **Read & write** is chosen already; leave **Full admin** unchosen. On your own server choose **Write** for each
  vault it should save to, make sure **admin** is unticked, and press **Approve**. Admin is for changing how a vault is
  set up; you can give it later, on purpose ([It needs admin](https://parachute.computer/docs/v/0.8/fix/needs-admin.md)). With read only your AI can
  look but can't remember anything.
- **An address for one vault only.** On Parachute Cloud each vault's own address,
  `https://my.parachute.computer/vault/<your vault>/mcp`, is under **Connect your AI** on its card; on your own server
  it is `https://<your server>/vault/<vault name>/mcp`, and the app shows both under **Connect**, with **Copy**. On
  Parachute Cloud it skips the choice of vault: the approval page just names the vault.
- **Being asked before each tool.** Some apps ask before every tool call, reads included. On claude.ai that is the
  **Manual** setting, and **Always allow** on the card is meant to stop it for the tool; on **Auto** (the default now)
  Claude goes ahead. ChatGPT has one permission for all of a plugin's tools (Always ask, Allow read-only tools, Allow
  low-risk tools, Allow all tools): from Parachute's next release each tool says whether it only reads, so at **Allow
  read-only tools** ChatGPT reads without asking and still asks before it writes (press **Refresh tools** if it
  doesn't). On today's release it asks before every read.
- **Today's release and the next.** Skills come to Parachute Cloud with the next release; our Claude test covered
  connecting, remembering, finding, live pages and skills. On today's release ChatGPT can't read one note by its name,
  and may say the vault didn't confirm a save that did go through.
- **What we haven't checked.** ChatGPT's free plan (our runs used a paid account), its menu path step by step, and
  whether it asks for Developer mode. Steps for each local-model app. Claude's free plan (Parachute Cloud's account
  page says it allows one custom connector).
- **Everything on your machine.** Run Parachute on the same computer as a local model
  ([Run your own](https://parachute.computer/docs/v/0.8/run/self-host.md)). The address is then `http://127.0.0.1:1939/vault/<vault name>/mcp`, with the
  key as `Authorization: Bearer <key>`.

## Then ask it

Your AI starts each conversation knowing your vault's name and its types. Try:

- "Remember this in Parachute: …" and, in a new chat, "What did I tell you about …?"
- "Make me a live board of my open tasks that I can tick off." ([Live pages](https://parachute.computer/docs/v/0.8/use/claude-artifacts.md), in Claude)
- "Make me a reading tracker I can use in Parachute."

## What it can do

- **What you allowed, in the vaults you gave it:** read, or read and write (which includes making a type and adding
  fields to any type). It never reaches a vault you left out.
- **It connects as itself, not as you.** On your own server the app lists it under Vault, your vault, **Sharing**, and
  **End** there takes it back.
- **To change its level,** remove the connector and add it again.
- **It can't make an applet run:** you allow each one in the app ([What Allow means](https://parachute.computer/docs/v/0.8/use/allowing-applets.md)).

Stuck? [Your AI won't connect](https://parachute.computer/docs/v/0.8/fix/connect.md) has the fixes we know.

---

For people: https://parachute.computer/docs/use/connect-your-ai/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: claude.ai runs of 2026-11-25 (T-476 claudereal RESULTS2: + › Plugins › Manage plugins, Add › Add custom connector, step 2 Sign in now / Register automatically, OAuth, the tool approval card, Always allow); ChatGPT sessions of 2026-11-12 (a paid account, OAuth sign-in, writes and reads on a server of ours; a read by id failed until parachute-core #100 (in 0.9's pre-releases, not in 0.8), after which reads run without asking at Allow read-only tools once the tools are refreshed; on 0.8 every read asked; not run on Parachute Cloud); a local model through an agent app on a throwaway vault, 2026-11-20 (a key on the vault's own address over loopback HTTP); parachute-core contracts/evals/mcp-tasks (Claude Code, Codex CLI); parachute-cloud workers/identity/src/ui.ts (consent, the vault picker on /mcp), console.ts; parachute-core packages/hub/src/oauth-ui.ts renderVaultLevels, contracts/suites/door/one-address.test.ts

