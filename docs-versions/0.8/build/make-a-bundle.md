# Make a bundle

> One record says what the app shows: which applets, which are pinned, which opens first.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/make-a-bundle.md

A **bundle** decides what your Parachute app shows: which [applets](https://parachute.computer/docs/v/0.8/use/how-it-fits.md) its list offers, which are pinned on its bar, and which one it opens on. It is one record in your home vault, and the app follows it.

If you have none, the app opens on Vault, with Applets and Settings on the bar, and writes nothing. Your first pin writes yours, `Parachute/Bundles/start`. Your AI, or an organisation you belong to, can write others. Settings → **Your bar** (it was **Your bundle**) shows a chooser only when you have two or more; **See what a new person sees** shows the default with your data and writes nothing. If you are still on an older bar (**Vault, Journal and Capture**, or **Applets first**; once called Parachute Simplified and Everything), you keep it until 2027-01-31.

*It was called an app record until 11-20; the newer names are `Parachute/Bundles/<id>`, `fields.bundle` and the tag `parachute-bundle`. Until 2026-12-20 apps from before 11-20 read only the older names, so while the vault holds no record under the newer ones, write a new bundle as below, under the older names (`Parachute/Apps/<id>`, `fields.app`, `parachute-app`).*

## Which vault is home

A bundle lives in your **home vault**: the vault of your own the app reads its settings from (Settings in the app shows it; by default the first you signed in to). If the vault your AI is connected to holds `Parachute/Settings` (`query-records { "id": "Parachute/Settings" }`), it is the home. If it doesn't, your AI asks you which vault is home, and writes the bundle with a connection to that vault. A vault's name in a bundle is the name your server gives it, the one in your AI's connection instructions.

## The record

Ask your AI in plain words ("make me a bar with Reading and Journal pinned, opening on Reading"). It writes a record like this:

```json
create-record {
  "path": "Parachute/Apps/reading-room",
  "tags": ["parachute-app"],
  "fields": { "app": {
    "contract": 1,
    "id": "reading-room",
    "name": "Reading room",
    "sources": [{ "vault": "home", "applet": "*" }],
    "bar": [{ "vault": "home", "applet": "Applets/Reading" }, { "vault": "home", "applet": "Applets/Journal" }],
    "start": { "vault": "home", "applet": "Applets/Reading" }
  } }
}
```

| Field | What it says |
|---|---|
| `contract` | Always `1`. |
| `id` | Short kebab-case (a-z, 0-9, -), up to 40 characters, and the last part of the path: `Parachute/Apps/<id>`. A record whose path doesn't end in its id is ignored. |
| `name` | What Settings shows (60 characters at most). Optional `glyph` (a character or two) and `note` (a short line). |
| `sources` | Which applets the list offers: one applet (`"applet": "Applets/Reading"`), every applet in a vault (`"applet": "*"`), or every vault on a named server (`"hub": "https://…", "vault": "*"`). No `hub` means the home vault's server. |
| `hide` | Applets to leave out of the list. |
| `bar` | The pins, in order (up to 12 show), then **Applets** (with `look: "launcher"`). Pin the home first to have it there. |
| `start` | The home: the applet the app opens on. |
| `opens` | Which applet opens a kind of record, for every device: `{ "type": "book", "vault": "home", "applet": "Applets/Reading" }`; `"applet": null` is the plain view. |
| `keep` | How many applets stay running while hidden: `"auto"` (6 on a phone, 12 on a computer) or 0 to 12. Only speed hangs on it. |
| `look` | `"launcher"` (opens on the list of applets) or `"notes"` (opens on Vault, your notes). |
| `security` | Make the app stricter: `{ "approvals": "passcode", "code": "unlock", "join": "passcode", "idle": 10 }`. A bundle can raise these, never lower them. |
| `live` | Follow someone else's bundle: `{ "hub": "https://…", "vault": "…", "path": "Parachute/Apps/…" }`, read from their vault each time. |

`vault` is a vault's name; add `"hub": "https://…"` when two servers hold vaults of the same name. `applet` is the applet record's path or id. A place that names an applet the device can't find is left off, not an error.

## What it can't do

Anyone who can write the vault can write a bundle, so the app reads it for the home, the pins and the list only, and none of them runs code. Words like `grants`, `approved` or `code` in it are not read. The home opens by itself only after you allowed that applet's code and chose it as home on that device; until then it opens on its card.

## Which bundle a device opens

The device's own choice (Settings → **Your bar**), else the settings record's `bundle` (below), else the starting layout: Vault, then Applets and Settings. Your choice of one is also what a new device opens.

## The settings record

`Parachute/Settings`, tagged `parachute-settings`, holds `fields.parachute`: `bundle` (which bundle a new device opens: a bundle's id, or `"start"`; left out, the starting layout; until 2026-12-20 write the same id under `app` too: older builds read only `app`, and the app reads `app` first), `start` (the home applet: `{ "vault": "…", "applet": "…" }`), `hubs` (your servers, each `{ "hub": "https://…", "name": "…" }`). Change only what you mean to: entries the app doesn't read are kept as they are.

*On a 0.8 server:* `create-note`, with `metadata.app` for `fields.app`.

---

For people: https://parachute.computer/docs/build/make-a-bundle/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute src/shell/apps.ts appOf (fields read, the id must match the path), docs/NAVIGATION.md (Apps, Where the choices live), docs/design/APP-RECORD.md (What an unsigned record can change, Security levels)

