# Applet reference: the record

> The applet record in full: the manifest, what it opens, its servers, its signals.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/reference/applet.md

*Copied as it is from the app's own guide, [docs/WRITE-AN-APPLET.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/WRITE-AN-APPLET.md) at f09dfb3; a bundle is still called an "app" there. It describes the app's next release; where today's app differs, [Make an applet](https://parachute.computer/docs/v/0.8/build/make-an-applet.md) says so, and a part's *level* is the app's version that has it (an applet that uses one gives its record `"needs": <level>`; today's app is level 1). The short version: [Make an applet](https://parachute.computer/docs/v/0.8/build/make-an-applet.md). Next: [the code](https://parachute.computer/docs/v/0.8/build/reference/code.md).*

For a chat AI with the Parachute MCP (Claude, ChatGPT or any other), and for people. An applet is **one record** in a
Parachute vault. You make one by creating that record, and change it by updating it. There is no build step on your side:
the Parachute app reads the record, shows the person what it asks for, and runs it after they allow it.

**What an AI is given.** From parachute-core #180 on, the hub an AI connects to hands it a short form of this guide:
the `pages-and-applets` skill, and the same text through the `docs` tool (`docs {topic: "build/make-an-applet"}`) when
the hub can't reach parachute.computer, or the site has no page of that name. Core's text has one whole example and says how to change an
applet someone already has; `e2e/airecipe.spec.ts` makes that example and changes it in the app (in the Services
workflow, on core's next). **Changing one:** read the record, then `update-record` with `body_edit` (or `body`) for the
code. A hub's `fields` merge one level deep, so a change to the manifest sends the whole `applet` object; from #180 a
write that leaves a record the app can't read answers with a warning (`applet_manifest`). The card shows again before
changed code runs, except on Parachute Cloud when the change was yours (an AI the person connected) and asks for
nothing new: then the new version runs with a quiet line naming you, and the person can stop it
([PERMISSIONS.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/design/PERMISSIONS.md) "Fewer Allows on Cloud").

## The record

| Part | What goes in it |
|---|---|
| `path` | Where it lives, e.g. `Applets/Recipe cards`. Keep applets in `Applets/`. |
| `extension` | `tsx` (TypeScript with JSX), `jsx`, or `html`. It says what the content is. |
| `tags` | `["applet"]`. That tag is what makes it an applet. |
| `fields.applet` | The manifest: what it is and what it may do (below). |
| `fields.opens` | Optional: which kind of note opens in it when the person taps one. |
| `fields.app` | Optional: what it asks of the app beyond its vault: any of `recent`, `pins`, `open`, `links`, `pictures`, `save`, `attach`, `storage`, `vaults`, `sharing`, `copy`, `changes` (below). Anything else is ignored, and the applet then asks nothing of the app. `recent`, `changes`, `vaults` and `sharing` reach across vaults: the card asks the person which vaults (the home and the applet's own vault ticked), and the applet reaches only those; so does `links`, for such an applet ([ACCESS.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/ACCESS.md) proposal 5). The pick is the person's, kept in their signed approval: the applet can open the shell's sheet during a tap (`vaults.ask()`), never set it. |
| `fields.pick` | Optional: `"one"` for an applet that reaches across vaults one vault at a time (a whole-vault applet held to one vault): the card asks which one, its own vault chosen. Absent: as many as the person ticks. |
| `fields.services` | Optional: the servers it talks to, through the app (below). |
| `fields.settings` | Optional: a section of Settings it draws, under a heading: `{ name, screen }` (below). |
| `body` | The code: one module. A big applet may also have files of its own beside it (below). |

### The manifest (`fields.applet`)

```yaml
contract: 2                  # always 2
id: recipe-cards             # short kebab-case: a-z, 0-9, -  (unique in the vault; "vault" is taken)
name: Recipe cards           # one short line, 40 characters at most
glyph: "❀"                   # optional: one character, shown beside the name
note: the recipes as cards   # optional: one short line, 120 characters at most
access:                      # what it may do, by folder, in the vault the note lives in
  - vault: here              # always "here": an applet reaches only its own vault
    allow:
      - path: Recipes/       # a folder, ending in /
        verbs: [read, create, update]   # any of read, create, update. Never delete.
search:                      # optional: what it offers to search
  - { what: recipes, vault: here, path: Recipes/ }
screens:                     # optional: its screens; the first is the one that opens
  - { id: home, name: Recipe cards }
reach: [voice]               # optional: the microphone, through the app's own recorder (voice.record below)
```

What the person's hub is asked for follows from `access` ([design/SCOPES.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/design/SCOPES.md)): an applet whose
verbs are all `read` needs the app to read its vault; any `create` or `update` needs it to change notes there. When the
person allows the applet and the app doesn't hold that yet, the hub asks them for that one vault, after the card. Ask
for the least that works: an applet that only reads never brings that second page. The hub can't narrow to a folder;
the folders here are the app's rule, enforced on every call.

Rules the app holds to. An unknown key, a hidden character or an over-long value refuses the whole applet: it is not
repaired. A rule can't reach `.parachute/`. No applet can change a code note (HTML, TSX, JSX) or a note tagged
`applet`, `component` or `parachute-pointer`, whatever its rules say. `reach` takes only `voice`: a room in it
(`{room: …}`) is refused, since rooms are named on a relay service. An applet in someone else's vault gets no
microphone.

### What it opens (`fields.opens`)

```yaml
- type: recipe     # a tag: notes with it (or a tag beneath it, recipe/…)…
  path: Recipes/   # …in this folder open in this applet when the person taps one. Notes it adds here get the tag.
  screen: home     # optional: one of its screens
```

The folder must be one it may read, and not `Applets/` or `.parachute/`. `applet`, `view`, `capture`, `component` and
anything starting with `parachute` can't be claimed.

### Its servers (`fields.services`)

An applet has no network of its own. It can still talk to a server (rooms on a Nostr relay, mail behind a gateway) by
naming it here: the app talks to it for the applet, and signs as the person where the server asks for it. The applet
never holds the person's key or a password. The card says each server, what the app will sign there, and that what the
applet reads could reach it; a new server, a changed address or a new kind asks again.

```yaml
services:
  - id: rooms                       # what the code calls it
    kind: nostr-relay
    url: wss://relay.example
    publish: [9, 7, 40003, 5, 20002]   # the kinds the app may sign for it there: messages, reactions, edits, deletions of your own, typing
    media: true                     # files on the relay's media server
    private: [{ kind: 30078, d: "read-state:", t: read-state }]   # notes sealed to your key, under that prefix
  - id: mail
    kind: http
    url: https://mail.example/mail/ # an https origin and a path prefix; requests stay under it
    auth: nip98                     # none | nip98 (each request signed as you) | token (one you give the app)
```

`publish` names any kind the applet needs (a note is 1, a comment 1111); the card says each, the five above and
articles (30023) in words, any other by its number. Only those five stay in its rooms; any other kind goes anywhere on
the relay, and the card says so. Of the addressable kinds (30000–39999) only articles may be declared. A few the app never signs, declared or not, because they would hand over the
person's identity, money or an authority they hold: the profile, contacts and relay lists, plain-text DMs, labels,
sign-ins, wallets, zaps, bids and paid jobs, room, relay and community admin, git maintainers' status, settings sets,
Buzz's commands, and the app's own approvals. A declaration that names one is refused.

A Parachute hub is never a server here (the app refuses it), and an applet in someone else's vault reaches none. The
rules, the deny list, and why, are in [design/SERVICES.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/design/SERVICES.md). Applets that do it: `applets/rooms.tsx`,
`applets/area.tsx` and `applets/mail.tsx` in this repository.

A relay service may also name (all optional, each a line on the card; [design/KEYRING.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/design/KEYRING.md)):

```yaml
    rooms: [{ id: <room id>, name: Garden }]   # only these rooms: posts, reads and reactions stay in them
    approvals: { from: [<Uni's key, hex>] }    # high risk: answer Uni's cards and secret requests, with your approval key
    notify: { mentions: true, from: [<hex>], gateway: https://push.example/ }  # pushed through that gateway while Parachute is closed
```

**Sharing a picture.** The app sends a file's bytes as the applet gives them, and never cleans on its own: most of
what a Parachute applet keeps is the person's own (a photo in their vault keeps where and when it was taken), and only
the applet knows where a file goes. When it goes to other people (a room, a public page), clean it first:

```ts
const clean = await services.cleanImage(bytes);         // the picture without its metadata; anything else as it is
const d = await services.upload("rooms", clean, type);  // { url, sha256, size, type, … } of the cleaned bytes
```

Rooms does this for every file it sends, with `fitToServer` so a picture the server says is too large goes smaller
rather than not at all (`forTheRoom` in `applets/room.tsx`). A file attached to the person's own
vault (`vault.attach`, `vault.upload`) keeps every byte.

`approvals` counts only for keys the person trusts on this device (Settings → Approvals). The applet hands a card's
signed message to the app (`services.card`), draws it, and on a tap answers (`services.answer`); the app checks the
card, asks for the device unlock for powerful ones, seals the answer and sends it. A secret is typed on the app's own
sheet (`services.secret`): the applet never sees it. An http service may name `approve: { field: op, ops: [...] }`:
those requests are signed with the approval key. It may name `join: { field: op, ops: [...] }` for asking to join a
private network: those requests are signed as the person only after a tap and this device's join level (the passcode
and the unlock, by default; docs/design/KEYRING.md "Joining a network"). What an answer or a join asks (a tap, the
unlock, the passcode) is the person's choice in Settings → Security, never the applet's; when it is the passcode, the
app asks it on its own sheet.

### As you on Techne (`fields.techne`)

`"techne": { "at": "https://techne.computer/", "can": ["read", "post"] }` lets the applet act on Techne as the
person, with their key, one permission at a time ([design/TECHNE.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/design/TECHNE.md)). `read` is on its card; each
write (`post`, `follow`) is asked the first time it is used, on the app's own sheet during a tap in the applet, and the
person's yes is signed for that one thing. Call `techne.me()` for who it acts as, and `techne.call(method, { params,
input })` for a method in TECHNE.md's table; any other method is refused. Techne's AppView can't be one of its
`services`. Level 8. A worked one: `applets/techne.tsx`.

A circle's posts need `circles`: `"circles": [{ "id": "did:plc:…", "name": "Garden" }]`, each circle's collective DID
and your name for it. The person ticks which ones it may use, on its card. A circle method (`listCirclePosts`,
`createCirclePost`, …) names its circle in `collective`. A circle not ticked is `not_granted`; one your card doesn't
name is `out_of_scope`. `deleteCirclePost` deletes only a post your applet made itself.

---

For people: https://parachute.computer/docs/build/reference/applet/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: copied by scripts/docs-sync.mjs from ParachuteComputer/parachute docs/WRITE-AN-APPLET.md at f09dfb3

