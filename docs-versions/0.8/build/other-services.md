# Connect an applet to other services

> An applet can read a Buzz room, post to a Techne circle, or call any https server. It never reaches them itself: the Parachute app talks for it, signs as you, and asks you first.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/other-services.md

An applet has no network of its own. It names the servers it wants on its record; the app shows them on its card; once
you press **Allow**, the app makes each call for it and signs as you where the server asks. The applet never sees your
key, a token or a password.

Your key is the one the Parachute app keeps on your phone or Mac. It never leaves the device; Settings › **Your key**
shows its ID (an *npub*, a Nostr public key) so you can match it elsewhere.

Three kinds are built in:

| To reach | The record names it in | How the app signs in there |
|---|---|---|
| A **Buzz room** (Buzz is chat in rooms, on a Nostr relay; any relay works) | `fields.services`, kind `nostr-relay` | It answers the relay's sign-in with your key. |
| **Any https server** | `fields.services`, kind `http` | Not at all; or each request signed with your key; or a token you give the app. |
| A **Techne circle** (a group's shared posts on Techne) | `fields.techne` | Techne's own sign-in for programs, with your key. From the app's next release. |

**Where it works:** calls that sign (a relay, Techne, `nip98`) need the app on Android or a Mac, which hold your key
(no public release yet). In a browser tab, my.parachute.computer included, there is no key, so they are refused.

## What you see

1. **The card** has a line for each server: where it is, what the app will sign there as you, and that what the applet
   reads could reach it.
2. **Allow** lets it run. A new server, a changed address or a new kind asks again.
3. **A write on Techne** (posting, following) asks once more, the first time, on the app's own sheet. Once you've said yes,
   it doesn't ask again.
4. **A token** is typed on the app's own sheet (Settings, or **Give it a token** on the card). It is sealed on the
   device and sent only to that server, for that applet.
5. **Every signature is logged.** The applet's settings page shows its own.

## A Buzz room

A Buzz room is a group on a Nostr relay. Name the relay and the room in the applet record's `fields`:

```json
"services": [{
  "id": "buzz", "kind": "nostr-relay", "url": "wss://buzz.example.org",
  "publish": [9],
  "rooms": [{ "id": "garden", "name": "Garden" }]
}]
```

`publish` lists what the app may post as you there (9 is a message). With `rooms`, everything it reads and posts stays
in those rooms. Then, in the code:

```tsx
import { services } from "parachute";

const relay = services.relay("buzz");
// the latest 20 messages, then each new one; returns the function that stops it
const stop = relay.subscribe([{ kinds: [9], "#h": ["garden"], limit: 20 }], (events) => show(events));
// a message of your own: the app signs it as you
await relay.publish({ kind: 9, content: "Box is up by the gate.", tags: [["h", "garden"]] });
```

The **Rooms** applet that comes with the app is a whole one: read state, pictures, typing, replies.

## A Techne circle

*From the app's next release.* Name Techne, what the applet may do, and the circles it works in, in the record's `fields`:

```json
"techne": {
  "at": "https://techne.computer/",
  "can": ["read", "post"],
  "circles": [{ "id": "did:plc:<the circle's id>", "name": "Garden circle" }]
},
"needs": 8
```

`needs` (beside `applet`) makes an app too old for Techne say "Update Parachute" instead of failing at the first call.

```tsx
import { techne } from "parachute";

const CIRCLE = "did:plc:<the circle's id>";           // one of the circles named above
const me = await techne.me();                       // { did, handle }
const { records } = await techne.call("social.scenius.listCirclePosts", { params: { collective: CIRCLE } });
await techne.call("social.scenius.createCirclePost", {
  input: { collective: CIRCLE, post: { text: "Box is up by the gate.", createdAt: new Date().toISOString() } },
});
```

Once, on Techne, you add your key (its npub; Settings › Techne in the app links there) to your account and
turn on **Programs can sign in with this key**. On the card you tick which circles the applet may use. It can delete
only posts it made.

**What an applet may call on Techne**

Reading (on the card): `social.scenius.getProfile`, `listCirclePosts`, `getCircleThread`, `listCircleProfiles`, and
`pub.techne.draft.query.listRecords`, `getRecords`, `countRecords`. Posting (asked the first time):
`social.scenius.createCirclePost`, `deleteCirclePost` (its own posts only). Following: `social.scenius.offerConnection`.
Any other method is refused for every applet.

## Any https server

```json
"services": [{ "id": "weather", "kind": "http", "url": "https://api.example.com/v1/", "auth": "token" }]
```

```tsx
const r = await services.fetch("weather", "forecast?city=Boulder", { as: "json" });
// r is { status, headers, body }
```

Requests stay under the `url`. `auth` is `none` (the default), `nip98` (each request signed with your key, for servers
that take Nostr sign-in) or `token` (one you give the app; it goes as `Authorization: Bearer`). A Parachute
server can't be one of these: an applet reaches vaults only through its card's folders.

## Is a new integration as easy as a component?

- **A new server of a kind above: yes.** It is a few lines on the applet's record, like using a
  [component](https://parachute.computer/docs/v/0.8/build/components.md). Nothing in the app changes.
- **A new kind: no, on purpose.** A new protocol or a new way to sign in (as Techne's was) is a change to the app
  itself: its code that signs (in Rust, on the device), the card's words, tests, then a release. The app is what holds
  your key, so every way it signs lives in its own code, where it can be checked. An applet can't teach it a new one.
  To ask for one, open an issue on [the app's repository](https://github.com/ParachuteComputer/parachute/issues).

**More: limits, the deny list, mail and approvals**

An applet names at most six services. A relay may also carry files (`media`), notes sealed to your key (`private`),
answers to Uni's cards (`approvals`) and pushed mentions (`notify`). Some kinds are never signed for any applet,
declared or not: your profile, contacts, plain-text DMs, wallets, zaps, room and relay admin, Buzz's commands, and the
app's own approvals. Every key, with its exact rules: [the applet record](https://parachute.computer/docs/v/0.8/build/reference/applet.md#its-servers-fieldsservices),
and the calls: [the kit](https://parachute.computer/docs/v/0.8/build/reference/kit.md).



---

For people: https://parachute.computer/docs/build/other-services/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute (the app) next 2026-12-02: docs/design/SERVICES.md, docs/design/TECHNE.md (Settings › Techne shows the key and links to Techne; a write asks once), main src/key/KeySettings.tsx (Settings › Your key, its npub), docs/WRITE-AN-APPLET.md, src/applet/services.ts and techne.ts (the declarations below pass parseServices and parseTechne), src-tauri/src/services.rs (a token goes as Authorization: Bearer), applets/room.tsx and techne.tsx, src/services/native.ts (a browser has no key); Techne is on next only, the rest on main

