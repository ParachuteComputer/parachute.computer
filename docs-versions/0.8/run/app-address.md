# Where your Parachute app is

> Advanced. After your AI makes or changes something, it hands you a link into your own Parachute app. Parachute Cloud knows where that is; your own server may need `server.app_origin`.

**Parachute 0.8:** Written for 0.9, which Parachute Cloud runs. Where 0.8 differs (note tools and /api/notes instead of record tools and /api/records), the page says so. Latest: https://parachute.computer/docs/run/app-address.md

**Next release:** Links from an AI into the Parachute app come with the Parachute release after 0.9.0-pre.2 (parachute-core #181). Until then a write's reply carries no link. Parachute Cloud gets them when it moves to that release.

After a connected AI creates or changes a record or an applet, its reply carries a ready link, and the AI gives it to
you. The link opens the thing in your own Parachute app, in a browser:

| Opens | Address |
|---|---|
| A record | `<app>/v/<vault>/n/<id>` |
| An applet | `<app>/v/<vault>/a/<the applet's id>` |
| A record in a named applet | `<app>/v/<vault>/a/<the applet's id>?note=<id>` |

`<app>` is your **app address**: where your Parachute app is served. These addresses don't change.

## Where the address comes from

- **Parachute Cloud:** nothing to set. Your app is at `https://my.parachute.computer`.
- **Your own Cloudflare:** no web app is served there today, so there are no links (see below). If you put the
  Parachute web app somewhere of your own that can sign in to your Parachute, set `APP_ORIGIN` on the vault worker
  (`[vars]` in `vault.toml.tmpl`).
- **Your own server:** its own address, when it serves the Parachute app at its front page and knows its public
  address (`server.origin`). If the app is somewhere else, say where:

  ```
  parachute config set server.app_origin https://app.example.com
  ```

  It takes `https://…` (or `http://127.0.0.1:<port>` on the server itself), or `none` to hand out no links. The
  environment variable `PARACHUTE_APP_ORIGIN` does the same and wins over the file. `parachute config get
  server.app_origin` says what is in force.

## With no web app

A server that only your phone or desktop app talks to has no app address. Then a reply carries no link, and your AI
tells you the record's path instead ("it's at Tasks/Buy milk in your vault `home`"). You open it in your Parachute
app as always. You never get a link that won't open.

## What opens where

- **In a browser,** the link opens the web app. Signed out, you sign in first and, in the same tab, land on it.
- **An applet** shows its card the first time. Once you have allowed it, a link from outside the app arrives with it
  stopped, and one tap on **Open** runs it: an applet runs only after a tap inside the app.
- **Inside the Parachute app** (a link in a note or a room), it opens in place. In the installed app, that needs the
  link to be on your vault's own address; otherwise it opens in your browser.
- **On a phone or desktop with the app installed,** a link tapped in another app opens your browser, not the installed
  app.

---

For people: https://parachute.computer/docs/run/app-address/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute-cloud #459 (workers/vault APP_ORIGIN; deploy/personal sets none); parachute-core #181 (packages/vault/core/src/app-links.ts, packages/vault/src/app-address.ts, docs/PARACHUTE-YAML.md; contracts/suites/door/app-links.test.ts); parachute #245 (docs/NAVIGATION.md, e2e/ailinks.spec.ts), #250 and #254 (a signed-out browser comes back to the link)

