# A page or an applet

> Two ways to give someone a screen over their records: a live page in the chat (an artifact) or an applet in the Parachute app. How to choose, and the recipe for each.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/page-or-applet.md

*On a 0.8 server:* the tools are `create-note`, `update-note` and `query-notes` (`content` for `body`, `metadata` for `fields`). *On 0.8, 0.9.0-pre.1 and pre.2:* there is no `pages-and-applets` skill or `applet_manifest` warning (they come with 0.9.0), so give your AI this page, and don't read a reply without a warning as proof an applet will run.

There are two ways to give someone a screen over their records. Both read and write the same records, so choosing one never locks them in.

| | A live page | An applet |
|---|---|---|
| Lives | in the chat app, as an artifact | in the Parachute app: phone, computer, browser |
| Is | one HTML page the chat app keeps | one record in the vault, tagged `applet`, with its code in its body |
| Made with | the chat app's own artifact tool | `create-record`; changed with `update-record` |
| Reads and writes through | the connector's tools, on each viewer's own connection | the app's kit, only in the folders it asks for |
| Runs | when opened | after the person taps **Allow** on its card in the app; a change asks again |
| Recipe | [Live pages](https://parachute.computer/docs/v/0.8/use/claude-artifacts.md) | [Make an applet](https://parachute.computer/docs/v/0.8/build/make-an-applet.md) |

Parachute points your AI at this rule when it connects: as the `pages-and-applets` [skill](https://parachute.computer/docs/v/0.8/use/skills.md) where its app reads skills, otherwise as a line naming this page for the `docs` tool.

## Choose

1. **The person said where** ("an artifact", "a page here", "in my Parachute app", "an applet", "on my phone"): do that.
2. **The chat app can't build a page that calls a connector** (most apps other than Claude today, and any coding agent or local model): an applet. Don't write a page that can't reach the vault.
3. **Otherwise go by use.** Something to look at now, an idea to try, a view to keep beside the conversation: a live page. Something they will open most days, on their phone, without opening a chat, or beside their other applets: an applet.
4. **Still unsure: ask once**, in one sentence: "Should this live here in our chat, or in your Parachute app?"
   Recommend the app for anything they will come back to; a page here is for a look right now. Ask in their words: never "artifact" or "applet" unless they said it.

Then read the recipe before writing any code. Each has rules a guess gets wrong.

## Turning one into the other

Only the screen is rebuilt; the records stay where they are. An AI offers it once, in one sentence, and doesn't convert unasked.

- **A page into an applet:** when the person keeps coming back to the page, wants it on their phone or outside the chat app, or uses another AI as well.
- **An applet into a page:** when they want a quick, different cut of the same records in the chat, or to try a change before it goes into the applet.

## Either way

- Use the vault's own types and field names (`list-types`); don't invent fields a record doesn't have.
- Keep state in fields (`fields: { status: "done" }`), not in the body, so every screen and every AI reads the same value.
- Changing a screen someone already has: read it first, change only what they asked for, and say what changed.
- When the same screen is in both places, say so ("It is in your Parachute app and here; I changed both"), and change both or say which one you left.

## Changing an applet you already have

Ask in plain words ("in my Tasks applet, add a line to add a task"). Your AI needs a connection that can write. It finds the applet (`query-records { tag: "applet" }`), reads its code, changes it with `update-record`, and tells you what changed. The Parachute app shows the applet's card again before the new version runs: changed code, or a new ask, always needs your **Allow**. An AI can't allow it for you.

If a write leaves the record in a shape the app can't run, the reply carries a warning, `applet_manifest`, that says what is wrong: for example an extension that isn't `tsx` (or `jsx`, `html`), an empty body, a manifest (`fields.applet`) missing `contract`, `id` or `name`, a key in the manifest the app doesn't know, or an `access` it can't read. The commonest cause: `fields` merge one level deep, so a change to one key of `fields.applet` replaces all of it. Send the whole manifest.

---

For people: https://parachute.computer/docs/build/page-or-applet/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute-core pull request #180 (in 0.9.0): packages/vault/core/src/build-recipes.ts (the text an AI is given: the pages-and-applets skill and the docs tool's own copy), core/src/applet-record.ts (the warning), contracts/suites/door/skills.test.ts and applets.test.ts; runs of 2026-11-28 on a test vault: claude.ai (it loaded the skill, made an applet, changed it in a second chat, and built a live page) and Claude Code with Haiku and Sonnet (five asks; every applet passed the app's checker and ran in the Parachute app after Allow)

