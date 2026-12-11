---
title: "How Parachute fits together"
nav: "How it fits"
summary: "Five pieces: your vault, your AI, the Parachute app, the applets in it, and the services an applet may talk to. One picture, then a line each."
door: use
order: 1.5
checked: "parachute (the app) next read 2026-12-10 (docs/INSTALL-LINUX.md; Linux builds start with the next release); the app's GitHub releases read 2026-12-10 (0.9.0 published, no Linux file); parachute (the app) next 2026-12-04 (5f847a7): docs/WRITE-AN-APPLET.md (Settings/<Name>), docs/design/SERVICES.md, docs/design/TECHNE.md, src/services/native.ts (a browser has no key); this site's start, connect-your-ai, make-an-applet and allowing-applets pages, 2026-12-02"
---

<img class="fits" src="/assets/docs/how-it-fits.svg" width="360" height="560" alt="Your AI reads and writes your vault through one address. The Parachute app reads the vault and runs applets, each sealed. When an applet talks to another service (a Buzz room, a Techne circle, any https server), the app does it for the applet and signs as you.">

- **Your vault** holds what you and your AI write: notes, and the kinds of thing you keep (a *type*: a book, a
  meeting). It lives on Parachute Cloud or on a server of your own. Everything else reads it.
- **Your AI** reaches the vault through one address (an *MCP connector*). It reads and writes there, and it can make
  applets for you. Any AI app that takes a connector works; Claude is the one we test most.
- **The Parachute app** is where you see your vault: in a browser at my.parachute.computer, and on Android and Macs
  ([Download](/download/); Linux from the app's next release). It holds your key and your sign-ins, and it asks you before anything acts for you.
- **An applet** is a small screen in the app: a reading list, a board of tasks, a chat room. It is a record in your
  vault, its code in the record's text, so your AI can write one and nothing gets installed. It can touch only the folders
  its *card* names, and only after you press **Allow**. An applet's own choices live in a separate settings record beside
  it (such as `Settings/Capture`), so updates never overwrite them and both you and your AI can read them.
- **Services** are other servers an applet talks to: a Buzz room, a Techne circle, a mail server. The applet can't reach
  them itself. The app talks for it and signs as you, and the card says so before you allow it. Signing needs the app on
  your phone or computer, which holds your key; a browser tab has none.

## One thing, start to end

You ask your AI for a reading list. It writes a *book* type, your books and an applet into your vault. The app shows
the applet, marked **New**; you read its card (it asks to read and change notes in Books/) and press **Allow**. Now the reading
list is on your screen. When you add a book there, the app writes it to the vault, and your AI sees it next time you
ask.

## Where next

- Get a vault and connect your AI: the [five-minute guide](/docs/use/start/).
- Make a screen of your own: [your first applet](/docs/build/first-applet/).
- Let an applet talk to Buzz, Techne or another server: [connect an applet to other services](/docs/build/other-services/).
- Keep the server yourself: [run your own](/docs/run/self-host/).

<details>
<summary>The words, once</summary>

- **Record**: one thing in your vault (a note, a book, an applet). It has text, and may have fields.
- **Type**: a kind of record, with its fields (a *book* has an author and a status).
- **Field**: one named value on a record (`status: read`).
- **Tag**: a plain label on a record, with no fields.
- **Applet**: a small screen in the app, kept as a record.
- **Card**: what an applet asks for, in words, shown before it runs and whenever that changes.
- **Allow**: your yes to a card. Nothing an applet asks for works before it.
- **The kit**: the parts an applet is built from (lists, buttons, fields), so every applet looks like the app.
  [Components](/docs/build/components/) lists them.
- **Component record**: a part someone made and kept in the vault, for applets to import beside the kit's.
- **Bundle**: the record that says which applets are on your bar.
- **MCP connector**: the way an AI app reaches a server like your vault. Apps also call it a custom connector, an MCP
  server or a plugin.
- **The shell**: the Parachute app, as builders call it: what holds your key and runs applets.

</details>
