# Start on Parachute Cloud

> Five minutes: an account, a vault, and your AI connected. Free in the open beta.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/use/start.md

A **vault** is where Parachute keeps what you and your AI write. Any AI you connect reads and writes it, so what you
tell one, the others know ([the pieces](https://parachute.computer/docs/v/0.8/use/how-it-fits.md)). Three steps on **Parachute Cloud**, where we
run the server ([other ways to start](#other-ways-to-start)).

## 1. Make an account and a vault

1. Go to **[my.parachute.computer](https://my.parachute.computer)** and press **Sign in** (a new email makes an account). Type your email and press
   **Email me a sign-in link**.
2. Open the email (*Welcome to Parachute*) and press **Create my account & sign in**, or type its 6-digit code. The
   link works once, for 10 minutes. No password. Press **Allow** each time Parachute asks.
3. **Your first vault**: give it a short name in lowercase, like `field-notes` or `home`, and press **Make my vault**.
   Your notes open, in the browser.

## 2. Connect your AI

Give your AI this address, the same for every Parachute Cloud account:

```
https://my.parachute.computer/mcp
```

1. In your AI app's settings, find its connectors (some apps say MCP server, or plugin), add one, and paste the
   address.
2. Parachute's page opens. Sign in with the same email and pick your vault.
3. Choose **Read & write**, so it can save what you tell it, and press **Allow**.

Where the menu is in some apps: [notes for some apps](https://parachute.computer/docs/v/0.8/use/connect-your-ai.md#notes-for-some-apps).

## 3. Ask it

- "Remember this in Parachute: the seed library box goes by the garden gate. Ask Maya if the garden will host it."
- In a new chat: "What did I tell you about the garden this month?"
- In Claude: "Make me a live board of my open tasks that I can tick off."

What it writes is in your vault (see it at my.parachute.computer), for any AI you connect.

Next: [live pages](https://parachute.computer/docs/v/0.8/use/claude-artifacts.md), and [skills](https://parachute.computer/docs/v/0.8/use/skills.md) that teach your AI how you do
things. Stuck? [Your AI won't connect](https://parachute.computer/docs/v/0.8/fix/connect.md), and [every fix](https://parachute.computer/docs/fix/).

## What you get

- **Free in the open beta, no card:** up to 5 vaults, 500 MiB of notes and 8 GiB of files. Before any paid plan
  you'll hear about it well ahead.
- **Yours to take:** your account page downloads all of it (**Download everything**: plain markdown, with your
  files), and a server of your own reads that as it is.
- **The Parachute app**, in your browser at my.parachute.computer: it opens on your notes, and the applets your AI makes
  for you are in **Applets**. On Android and Apple Silicon Macs too, with no public release yet.

**More: the app, what Cloud runs, the fine print of connecting**

- The phone and Mac builds are shared by hand while they are tried. When you have one, **Sign in with Parachute Cloud** with the
  same email. It shows your records, the small screens your AI makes, and a home you arrange.
- Parachute Cloud runs the 0.9 engine: small files from a chat and skills in your vault work there.
  [Parachute Cloud](https://parachute.computer/docs/v/0.8/run/cloud.md) says more.
- In step 2, in Claude: in a chat press **+**, then **Plugins › Manage plugins › Add › Add custom connector**; name
  it `Parachute`, paste the address, press **Continue**, leave what Claude detects (**Sign in
  now**, **Register automatically**) and press **Add**. On Parachute's page leave **Full admin** unchosen; **Read &
  write** is chosen already.
- Each vault also has its own address, under **Connect your AI** on its card; it skips the choice of vault.
- On claude.ai's **Manual** setting Claude asks before each tool call, and **Always allow** on the card stops that for
  the tool; on **Auto** (claude.ai's default now) it goes ahead.

## Other ways to start

- **Your own computer:** one command on a Mac or a Linux box. [Run your own](https://parachute.computer/docs/v/0.8/run/self-host.md).
- **Your own Cloudflare:** your account, your data, your bill, no computer to keep on.
  [Your own Cloudflare](https://parachute.computer/docs/v/0.8/run/own-cloudflare.md).
- **Someone else's:** an organisation or a friend can give you a vault on theirs. Connect with the address they give you.
- **Coming from Notion?** [Bring your workspace in](https://parachute.computer/docs/v/0.8/use/from-notion.md) (on your own server for now).

---

For people: https://parachute.computer/docs/use/start/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: my.parachute.computer read 2026-11-29 (the app's Sign in card, then Email me a sign-in link); the new-account walk on Parachute Staging, 2026-11-27 (Your first vault, Make my vault, lands on notes); parachute-cloud door/0.9 74955ad (0.9 engine, add-attachment, skills); parachute-cloud next 005d073: workers/identity/src/ui.ts (Create your account, Name your vault, Create my vault, Connect your AI, consent: Read only / Read & write / Full admin), email-templates.ts, plans.ts (open beta: free, 5 vaults, 8 GB of files), console.ts (export); my.parachute.computer read 2026-11-25; claude.ai runs of 2026-11-25 (Plugins › Add › Add custom connector)

