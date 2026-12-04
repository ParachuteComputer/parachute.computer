---
title: "Connect your AI"
summary: "One address for whatever AI you use: paste it into any app that takes a connector. Where the menu is in Claude, ChatGPT and others is one tap away."
door: use
order: 2
checked: "claude.ai runs of 2026-11-25 (T-476 claudereal RESULTS2: + › Plugins › Manage plugins, Add › Add custom connector, step 2 Sign in now / Register automatically, OAuth, the tool approval card, Always allow); ChatGPT sessions of 2026-11-12 (a paid account, OAuth sign-in, writes and reads on a server of ours; a read by id failed until parachute-core #100 (in 0.9's pre-releases, not in 0.8), after which reads run without asking at Allow read-only tools once the tools are refreshed; on 0.8 every read asked) and a Go account on 2026-11-14 (Plugins › Add › Add custom MCP server, OAuth, Create as a plugin; it saved); real ChatGPT web on a Plus account against Parachute Cloud staging, 2026-12-04 (T-476 gptsim FINDINGS-chatgpt-web, five runs: left bar Plugins › Add › Add custom MCP server, Authentication OAuth, I understand and want to continue, Create as a plugin, Continue to Parachute, Allow, with the vault picker on /mcp and no Developer mode; five people's first days, saves and applets included; 3 to 6 Allow once taps a day at Allow low-risk tools, 10 at Allow read-only tools; ChatGPT used Parachute without @Parachute in 5 of 5 chats, fresh next-day chats included; a new message sent while the Allow ChatGPT to use Parachute? card showed dropped the card and the save); a local model through an agent app on a throwaway vault, 2026-11-20 (a key on the vault's own address over loopback HTTP); parachute-core contracts/evals/mcp-tasks (Claude Code, Codex CLI); parachute-cloud workers/identity/src/ui.ts (consent, the vault picker on /mcp), console.ts; parachute-core packages/hub/src/oauth-ui.ts renderVaultLevels, contracts/suites/door/one-address.test.ts. Not checked as of 2026-12-04: ChatGPT's Free and Go plans with these steps (the 12-04 runs used Plus); the steps in each local-model app; Claude's free plan (Parachute Cloud's account page says it allows one custom connector); Cursor, Grok, Muse; one AI writing while another reads the same vault"
---

Whatever AI you use, connecting is the same: give it your vault's address.

```
https://my.parachute.computer/mcp
```

That is Parachute Cloud's, the same for every account.

1. In your AI app's settings, find its connectors (some apps say MCP server, or plugin), add one, and paste the
   address.
2. Parachute's page opens. Sign in and pick your vault.
3. Choose **Read & write**, so it can save what you tell it, and press **Allow**.

<details id="notes-for-some-apps">
<summary>Where the menu is in some apps, and how well each works</summary>

- **Claude.** In a chat, press **+**, then **Plugins › Manage plugins › Add › Add custom connector**. Name it
  `Parachute`, paste the address, press **Continue**, then **Add**. Works.
- **ChatGPT.** On chatgpt.com, press **Plugins** in the left bar, then **Add › Add custom MCP server**. Name it
  `Parachute`, paste the address, leave Authentication on **OAuth**, tick **I understand and want to continue**, press
  **Create as a plugin**, then **Continue to Parachute**: Parachute's page opens. Works on Plus, saving included, with
  no Developer mode. Leave its permission on **Allow low-risk tools** (the default): it saves small notes without
  asking and asks before bigger changes and applets. You don't need to name Parachute in your message; it uses it on
  its own. On a server of your own still on Parachute 0.8 it can't read one note by its name.
- **Local-model apps.** Use an app that speaks MCP and a model that can call tools. Add an MCP server over HTTP: one
  vault's own address, with a [key](/docs/build/keys-and-scopes/). Works this way; signing in from a local app is
  untried.
- **Claude Code, Codex, Cursor and others.** The same address, as an MCP server over HTTP. In Claude Code,
  `claude mcp add --transport http parachute https://my.parachute.computer/mcp`, then `/mcp` to sign in. Claude Code
  and Codex work.
- **More than one AI.** Each gets the same records. We haven't yet recorded a run of one AI writing while another
  reads.

In Claude, step by step:

![The Add menu on claude.ai's Your plugins page, with Add custom connector](/assets/shots/claude-add-menu.webp)

![Add custom connector: the name Parachute and the address https://my.parachute.computer/mcp](/assets/shots/claude-connector-step1.webp)

![Step two: Authentication, Sign in now (Detected); OAuth client, Register automatically (Detected)](/assets/shots/claude-connector-step2.webp)

![Claude wants to use Query-records from Parachute test: Decline, Always allow, Allow once](/assets/shots/claude-tool-approval.webp)

*After **Continue**, Claude picks **Sign in now** and **Register automatically** for you: leave them. (Pictures from a
test server, with the name and address changed to Parachute Cloud's.)*

</details>

<details>
<summary>The fine print</summary>

- **On your own server.** The address is `https://<your server>/mcp`; on its page choose **Write** and press
  **Approve**.
- **Signing in.** On Parachute Cloud, with the link or the 6-digit code it emails you.
- **The approval page.** On Parachute Cloud it asks which vault, and for an app that asks to write (Claude does)
  **Read & write** is chosen already; leave **Full admin** unchosen. On your own server choose **Write** for each
  vault it should save to, make sure **admin** is unticked, and press **Approve**. Admin is for changing how a vault is
  set up; you can give it later, on purpose ([It needs admin](/docs/fix/needs-admin/)). With read only your AI can
  look but can't remember anything.
- **An address for one vault only.** On Parachute Cloud each vault's own address,
  `https://my.parachute.computer/vault/<your vault>/mcp`, is under **Connect your AI** on its card; on your own server
  it is `https://<your server>/vault/<vault name>/mcp`, and the app shows both under **Connect**, with **Copy**. On
  Parachute Cloud it skips the choice of vault: the approval page just names the vault.
- **Being asked before each tool.** Some apps ask before every tool call, reads included. On claude.ai that is the
  **Manual** setting, and **Always allow** on the card stops it for that tool; on **Auto** (the default now) Claude
  goes ahead. ChatGPT asks with **Allow ChatGPT to use Parachute?**: **Allow once**, **Always allow** or **Deny**
  (**Approval options** adds **Allow Parachute for this conversation**). Its permission is per plugin, under
  **Settings › Plugins › Parachute › Permission**: **Allow low-risk tools** (the default) asked 3 to 6 times in a first
  day; **Allow read-only tools** asks before every save (10 times); **Always ask** asks before reads too. If a card is
  showing, answer it before you type: a new message drops it and the save doesn't happen. On a server still on 0.8 it
  asks before every read, and may say the vault didn't confirm a save that did go through.
- **Everything on your machine.** Run Parachute on the same computer as a local model
  ([Run your own](/docs/run/self-host/)). The address is then `http://127.0.0.1:1939/vault/<vault name>/mcp`, with the
  key as `Authorization: Bearer <key>`.

</details>

## Then ask it

Your AI starts each conversation knowing your vault's name and the kinds of thing you keep in it. Try:

- "Remember this in Parachute: …" and, in a new chat, "What did I tell you about …?"
- "Make me a live board of my open tasks that I can tick off." ([Live pages](/docs/use/claude-artifacts/), in Claude)
- "Make me a reading tracker I can use in Parachute."

## What it can do

- **What you allowed, in the vaults you gave it:** read, or read and write (which includes making a type and adding
  fields to any type). It never reaches a vault you left out.
- **It connects as itself, not as you.** On your own server the app lists it under Vault, your vault, **Sharing**, and
  **End** there takes it back.
- **To change what it may do** (read only, or read and write), remove the connector in your AI app's settings and
  add it again.
- **It can't make an applet run:** you allow each one in the app ([What Allow means](/docs/use/allowing-applets/)).

Stuck? [Your AI won't connect](/docs/fix/connect/) has the fixes we know.
