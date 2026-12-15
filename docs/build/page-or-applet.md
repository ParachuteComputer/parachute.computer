---
title: "A page, an applet or a website"
nav: "Page, applet or website"
summary: "Three ways to give someone a screen over their records: a live page in chat, an applet in the Parachute app, or a standalone website that signs in with OAuth. How to choose, and the recipe for each."
door: build
order: 3.8
checked: "parachute-core pull request #180 (in 0.9.0); updated for T-798 and T-800 Phase 0 (DESIGN-PROPOSAL.md and RESEARCH.md, 2026-12-15: custom applet styling, host live-page matrix, MCP Apps view for approved applets, and standalone OAuth PKCE websites via @openparachute/surface-client)"
---

There are three ways to get a screen over your records: a **live page** in your chat, an **applet** in your Parachute
app, or a **standalone website** hosted anywhere. All three read and write the same records, so the choice never locks
you in.

- **A live page** is for a look right now: a board beside the conversation, an idea to try. It works where the chat app
  lets generated pages call your connector live (such as Claude artifacts and Claude Duet Make; not personal ChatGPT
  accounts, where Canvas is gone from current models and ChatGPT Sites only reach connected apps inside a Business or
  Enterprise workspace). ([Live pages](/docs/use/claude-artifacts/))
- **An applet** is for what you'll come back to: you open it most days, on your phone or computer, without opening a
  chat, and any AI you connect can change it. Once you approve an applet in Parachute, your connector can also open it
  inside chat apps that support MCP Apps (such as Claude; ChatGPT follows the same standard, not yet tried with Parachute). ([Your first applet](/docs/build/first-applet/))
- **A standalone website** is for a bespoke web app on your own domain, with any frontend framework, npm packages, live
  external APIs, or public hosting: each visitor signs in to their own Parachute vault with OAuth PKCE and reads and
  writes records over REST. Any AI or site builder can write it. ([Build a website](/docs/build/a-website/))

**Wanting a different look isn't a reason to leave Parachute.** An applet can carry your own style: you can restyle the
whole app (or one setup) with `Parachute/Theme` ([Change the look](/docs/build/change-the-look/)), or give a single
applet its own colours, layout and embedded fonts ([Your own style](/docs/build/make-an-applet/#your-own-style)). Choose
a live page or a standalone website for *where* it lives or *what* it needs (network fetches, third-party npm packages,
a custom domain), not just for styling.

Say which you want: "a page here", "in my Parachute app" or "a standalone website". If you don't, your AI picks by how
you'll use it, or asks you once.

| | A live page | An applet | A standalone website |
|---|---|---|---|
| Lives | in a chat app whose pages call your connector (e.g. Claude artifacts, Duet Make) | in the Parachute app (phone, computer, browser) — and in MCP Apps hosts once approved | on any static host or your own domain |
| Is | one HTML page the chat app keeps | one record in the vault, tagged `applet`, with its code in its body | any web app (HTML, React, Vite, …) using `@openparachute/surface-client` |
| Made with | the chat app's own artifact or page tool | `create-record`; changed with `update-record` | any AI, editor or builder, deployed to a static host |
| Reads and writes through | your connector, on each viewer's own connection | the app's kit, only in the folders it asks for | OAuth PKCE + dynamic client registration to the visitor's hub, then vault REST |
| Freedom and limits | any HTML/CSS; no direct external `fetch`, no public live links, reads again on Refresh | own CSS, colours, inlined `data:` fonts, wide boards; no network fetches, no npm packages | any library, framework, external API or domain; whole-vault scope, needs a host, no app voice/services/other vaults |
| Runs | when opened (after one connector Allow) | after you tap **Allow** on its card in the app; a change asks again | after the visitor signs in and approves on their hub's consent screen |
| Recipe | [Live pages](/docs/use/claude-artifacts/) | [Make an applet](/docs/build/make-an-applet/) | [Build a website](/docs/build/a-website/) |

## Turning one into another

Only the screen is rebuilt; the records stay where they are. Ask "make this a Parachute applet" when you keep coming
back to a page, want it on your phone, or use another AI too. Ask for a page when you want a quick, different cut of
the same records in the chat, or to try a change before it goes into the applet. Step up to a standalone website when
you want it on your own domain, public, or built with npm packages and external web APIs.

## Changing an applet you already have

Ask in plain words ("in my Tasks applet, add a line to add a task"). Your AI needs a connection that can write. It
reads the applet's code, changes only what you asked, and tells you what changed. The app shows the applet's card again
before the new version runs: changed code, or a new ask, always needs your **Allow**. An AI can't allow it for you.

<details>
<summary>For your AI: the rule it follows</summary>

Parachute points your AI at this rule when it connects: as the `pages-and-applets` [skill](/docs/use/skills/) where its
app reads skills, otherwise as a line naming this page for the `docs` tool. Then it reads the recipe before writing any
code: each has rules a guess gets wrong.

**Choose.**

1. **The person said where** ("an artifact", "a page here", "in my Parachute app", "an applet", "on my phone", "a website", "on my own domain"): do that.
2. **The chat app can't build a page that calls a connector** (e.g. personal ChatGPT, Gemini, coding agents, or local models): build an applet — or a standalone website if they want a hosted web app. Never write a chat page that can't reach the vault.
3. **The look isn't a reason to pick a page or a website.** An applet can carry the person's own style — change `Parachute/Theme` (or a setup `theme`) for the whole app, or style the applet under [Your own style](/docs/build/make-an-applet/#your-own-style).
4. **Otherwise go by use.** Something to look at now, an idea to try, a view beside the conversation (in a host like Claude that supports live connector pages): a live page. Something they will open most days, on their phone, without opening a chat, or beside their other applets: an applet. Something public, on their own domain, or needing third-party npm packages or live external APIs: a standalone website ([Build a website](/docs/build/a-website/)).
5. **Still unsure: ask once**, in one sentence: "Should this live here in our chat, in your Parachute app, or on a website of its own?"
   Recommend the app for anything they will come back to; a page here is for a look right now; a website when they want their own domain or outside libraries. Ask in their words: never "artifact" or "applet" unless they said it.

**Either way.**

- Use the vault's own types and field names (`list-types`); don't invent fields a record doesn't have.
- Keep state in fields (`fields: { status: "done" }`), not in the body, so every screen and every AI reads the same value.
- Changing a screen someone already has: read it first, change only what they asked for, and say what changed.
- When the same screen is in both places, say so ("It is in your Parachute app and here; I changed both"), and change both or say which one you left.
- Turning one into another: offer it once, in one sentence, and don't convert unasked.
- Changing an applet: find it (`query-records { tag: "applet" }`), read it, change it with `update-record`.

If a write leaves the record in a shape the app can't run, the reply carries a warning, `applet_manifest`, that says what is wrong: for example an extension that isn't `tsx` (or `jsx`, `html`), an empty body, a manifest (`fields.applet`) missing `contract`, `id` or `name`, a key in the manifest the app doesn't know, or an `access` it can't read. The commonest cause: `fields` merge one level deep, so a change to one key of `fields.applet` replaces all of it. Send the whole manifest.

</details>

*On a 0.8 server:* the tools are `create-note`, `update-note` and `query-notes` (`content` for `body`, `metadata` for `fields`). *On 0.8, 0.9.0-pre.1 and pre.2:* there is no `pages-and-applets` skill or `applet_manifest` warning (they come with 0.9.0), so give your AI this page, and don't read a reply without a warning as proof an applet will run.
