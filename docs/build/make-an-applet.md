---
title: "Make an applet and get it approved"
nav: "Applet recipe, in full"
summary: "An applet is one record: a manifest in its fields, TSX in its body. Write it, and the person allows it on its card."
door: build
order: 4
checked: "\"Change one\": parachute-core pull request #180 (packages/vault/core/src/build-recipes.ts, core/src/applet-record.ts, core/src/notes.ts mergeMetadata; in 0.9.0). The rest: parachute docs/WRITE-AN-APPLET.md, src/applet/manifest.ts, src/applet/modules/vault.ts, src/kit/conformance.ts; the example below passes the app's manifest check, its kit conformance check and its TSX transpile (`npm run docs:check-applet`); the reply's link: parachute-core #181 (packages/vault/core/src/app-links.ts, mcp-records.ts; in 0.9.0); \"Make it look like Parachute\": copied from parachute-core 9016a6b (build-recipes.ts appletLook; in 0.9.0) by `npm run docs:sync -- recipes`, with the T-798 Phase 0 lines (a requested style is allowed) written here ahead of core; \"Your own style\": T-798 DESIGN-PROPOSAL.md, 2026-12-15"
errors:
  applet_id_taken: "applet_id_taken"
  invalid_applet_access: "invalid_applet_access"
  applet_manifest: "applet_manifest"
---

An **applet** is a small screen in the Parachute app, and it is **one record** in a vault. (For a screen in chat or a standalone web app instead, see [A page, an applet or a website](/docs/build/page-or-applet/).) You make one with `create-record` and change it with `update-record`. There is no build step: the app reads the record, shows the person what it asks for, and runs it after they allow it.

## The record

| Part | What goes in it |
|---|---|
| `path` | `Applets/<Name>`. Keep applets in `Applets/`. |
| `extension` | `tsx` (or `jsx`, or `html`). |
| `tags` | `["applet"]`: that tag makes it an applet. |
| `fields.applet` | The manifest: its id, name and what it may do. |
| `fields.opens` | Optional: which kind of record opens in it when the person taps one. |
| `fields.app` | Optional: what it asks of the app: `recent`, `pins`, `open`, `links`, `save`, `attach`, `storage`, `pictures`, `vaults`, `sharing`, `copy`, `changes` ([the record](/docs/build/reference/applet/)). |
| `body` | The code: one TSX module whose default export is a React component. |

## A whole one

The reading tracker from [How it works](/docs/build/how-it-works/): books by shelf, a box to add one, and a tap that moves a book to *Read* and back. Make the `book` type first ([Make a type](/docs/build/make-a-type/)), then:

```json
create-record {
  "path": "Applets/Reading",
  "extension": "tsx",
  "tags": ["applet"],
  "fields": {
    "applet": {
      "contract": 2, "id": "reading", "name": "Reading", "glyph": "❧", "note": "your books, by shelf",
      "access": [{ "vault": "here", "allow": [{ "path": "Books/", "verbs": ["read", "create", "update"] }] }]
    },
    "opens": [{ "type": "book", "path": "Books/" }]
  },
  "body": "import { useEffect, useState } from \"react\";\nimport { Empty, Field, List, Loading, Page, ready, toast, vault } from \"parachute\";\n\ntype Book = { id: string; path: string; updatedAt: string; fields?: { author?: string; status?: string } };\nconst SHELVES = [[\"reading\", \"Reading\"], [\"want to read\", \"Want to read\"], [\"read\", \"Read\"]];\n\nexport default function Reading() {\n  const [books, setBooks] = useState<Book[] | null>(null);\n  const load = () => vault.queryRecords({ pathPrefix: \"Books/\", type: \"book\", includeFields: true }).then(setBooks);\n  useEffect(() => { ready().then(load); }, []);\n  const add = async (title: string) => {\n    await vault.createRecord({ path: `Books/${title}`, body: \"\", types: [\"book\"], fields: { status: \"want to read\" } });\n    await load();\n  };\n  const toggle = async (b: Book) => {\n    const status = b.fields?.status === \"read\" ? \"want to read\" : \"read\";\n    try { await vault.updateRecord(b.id, { if_updated_at: b.updatedAt, fields: { status } }); }\n    catch { toast(\"Couldn't move it. Try again.\", { error: true }); }\n    await load();\n  };\n  const title = (b: Book) => b.path.replace(\"Books/\", \"\");\n  return (\n    <Page title=\"Reading\" onRefresh={load}>\n      <Field label=\"Add a book\" placeholder=\"A title\" action=\"Add\" onAction={add} />\n      {books === null ? <Loading /> : books.length === 0 ? <Empty>No books yet. Add one above, or ask your AI.</Empty>\n        : SHELVES.map(([status, label]) => {\n            const shelf = books.filter((b) => (b.fields?.status ?? \"want to read\") === status);\n            return shelf.length ? <List key={status} label={label} rows={shelf.map((b) => ({\n              key: b.id, title: title(b), meta: b.fields?.author,\n              check: status === \"read\", onPress: () => toggle(b),\n            }))} /> : null;\n          })}\n    </Page>\n  );\n}\n"
}
```

The code in `body`, laid out:

```tsx
import { useEffect, useState } from "react";
import { Empty, Field, List, Loading, Page, ready, toast, vault } from "parachute";

type Book = { id: string; path: string; updatedAt: string; fields?: { author?: string; status?: string } };
const SHELVES = [["reading", "Reading"], ["want to read", "Want to read"], ["read", "Read"]];

export default function Reading() {
  const [books, setBooks] = useState<Book[] | null>(null);
  const load = () => vault.queryRecords({ pathPrefix: "Books/", type: "book", includeFields: true }).then(setBooks);
  useEffect(() => { ready().then(load); }, []);
  const add = async (title: string) => {
    await vault.createRecord({ path: `Books/${title}`, body: "", types: ["book"], fields: { status: "want to read" } });
    await load();
  };
  const toggle = async (b: Book) => {
    const status = b.fields?.status === "read" ? "want to read" : "read";
    try { await vault.updateRecord(b.id, { if_updated_at: b.updatedAt, fields: { status } }); }
    catch { toast("Couldn't move it. Try again.", { error: true }); }
    await load();
  };
  const title = (b: Book) => b.path.replace("Books/", "");
  return (
    <Page title="Reading" onRefresh={load}>
      <Field label="Add a book" placeholder="A title" action="Add" onAction={add} />
      {books === null ? <Loading /> : books.length === 0 ? <Empty>No books yet. Add one above, or ask your AI.</Empty>
        : SHELVES.map(([status, label]) => {
            const shelf = books.filter((b) => (b.fields?.status ?? "want to read") === status);
            return shelf.length ? <List key={status} label={label} rows={shelf.map((b) => ({
              key: b.id, title: title(b), meta: b.fields?.author,
              check: status === "read", onPress: () => toggle(b),
            }))} /> : null;
          })}
    </Page>
  );
}
```

## The manifest, in short

- `contract` is always `2`. `id` is short kebab-case, unique in the vault. `name` is one short line (40 characters at most).
- `access` says what it may do, by folder, in its own vault: `vault` is always `"here"`; `verbs` are any of `read`, `create`, `update`. Never `delete`. Ask for the least that works.
- An unknown key, a hidden character or an over-long value refuses the **whole** applet. It is not repaired. Check your keys against the [applet reference](/docs/build/reference/applet/).

## The code

- Import only `react`, `react-dom` and `parachute` (the app's kit), and components (`component:<id>`, in [the record reference](/docs/build/reference/applet/)). No npm packages, no network or storage of your own: a server it talks to goes through the app ([other services](/docs/build/other-services/)).
- Build the screen from the kit's parts: `Page`, `List`, `Field`, `Empty`, `Loading`, `Problem`, `Button`, `Note` (a record's text: give it the record's `body`; it is not a caption, so a line of help is a plain `<p>`), and `when` for every date: `when.short(t)` to show one, `when.stamp(t)` (`2026-11-17 09-41`) to write one into a name or a line. Never format a date yourself. The parts follow the person's theme, so your applet looks like the rest of the app. Every part, with when to use it, its props and an example: [Components](/docs/build/components/). What to build each common ask with is below, under "Make it look like Parachute"; whole applets to copy from: [Three applets to copy from](/docs/build/applet-examples/).
- Read with `vault.queryRecords` and `vault.getRecord`. `queryRecords` takes `type: "book"` for the records of a type and its subtypes, as `query-records` does; `tag` is for a plain label. (An app from before 12-04 refuses `type` with a 400; there `tag: "book"` finds the same records, since it also matches a type.)
- Write with `vault.createRecord({ path, body, types?, tags?, fields? })` and `vault.updateRecord(id, { if_updated_at, body?, fields?, types?, tags? })`. `if_updated_at` is the record's `updatedAt` as you read it; a change since then is refused (409), so read again and retry.
- **State, such as a book marked read, belongs in a field**, so the vault, the note view and the person's AI read the same value: `updateRecord(book.id, { if_updated_at: book.updatedAt, fields: { status: "read" } })`, as the example does. Fields merge; `null` removes one.
- **Give what it adds its type**: `types: ["book"]` on `createRecord`. The types an applet gives or takes away are only those its `fields.opens` names for that folder, and that folder needs `"read"` in `access`; changing a record takes `"update"`. An applet never deletes.
- **Opening a record on a tap** takes `"app": ["open"]` in the record's fields and `onPress: () => link.open(book)` on the row (`link` from `"parachute"`). The record opens in the applet that opens its kind (here, this one: it hears it through `onOpen`), else in the plain view. Without `open`, a row with no `onPress` is just text. Say only what your code does.
- A `<form>` works: the kit sends its submit to your `onSubmit` (call `e.preventDefault()` as usual). A button's `onClick` works too.

A part or call the reference gives a *level* came in that version of the app: an applet that uses one gives its record `"needs": <level>`, so an older app asks the person to update instead of breaking. An older app refuses a write with fields, types or tags (`bad_params`): the person updates the app. [The kit](/docs/build/reference/kit/) has every call.

<!-- look: from parachute-core build-recipes.ts appletLook (npm run docs:sync -- recipes); don't edit between the marks -->
## Make it look like Parachute

The parts carry the look: the person's colours, type, spacing and motion, light and dark, phone and computer. An
applet built only from parts looks like the rest of their app with **no CSS at all**, and most applets need none.
Before you write an element or a style, find the part: [Components](/docs/build/components/) lists every part with when to use it, what to
use instead, its props and an example. Whole applets to copy from: [Three applets to copy from](/docs/build/applet-examples/).

| They ask for | Build it with |
|---|---|
| a status tag, a coloured label, a pill | `<Tag>Active</Tag>` in a row's `meta` or `aside`; `<Tag wants>Overdue</Tag>` for the one that wants them, or `under: "Overdue"` across the foot of a row that wants them as a whole. A tag is always a word: colour alone never carries meaning. |
| big numbers, a dashboard | `<div className="pa-grid">` of a few `<Figure label="Overdue" value={1} />`; then the `List`. |
| a progress bar | `<Meter value={3} of={5} label="Stretch: 3 of 5" />`, with the numbers in words beside it (`<Row quiet>`). A run of days is `<Days counts={…} />`. |
| two things on one line, a word at each end | `<Row>` (`quiet` for the small line under a title). Never a flex box of your own. |
| a board, kanban, columns | `<Page wide>`, a `pa-grid`, one `List` per column; a row's `onPress` opens a `Drawer` that moves it. |
| a grid of cards | A `pa-grid` of `Card`s for a few things; rows of many things are a `List`. |
| a detail panel, a popup | `Drawer`. |
| a form; a date, number or choice to pick | `Fields` (`kind`: `date`, `number`, `choice`, `yesno`, `text`), each changed where it stands. One line with its button: `Field`. Longer text: `Write`. |
| a table | `Table`. |
| a week, a calendar | A `List` per day, its label `when.day(date)` (it says "Today"), in a `pa-grid`. |
| tabs, filters | `Tabs`. |
| "make it pretty", dark, blue, rounded, bigger | The look is the person's, set once for the whole app in `Parachute/Theme` ([Change the look](/docs/build/change-the-look/)). Offer to change the whole look (or this setup's look) and write the record yourself when they say yes: every applet restyles at once. If they want a style of their own for this one applet alone, follow **Your own style** below. |

`Tag`, `Figure`, `Meter` and `Row` are the app's level 12: an applet that uses one gives its record `"needs": 12`,
so an older app asks the person to update instead of breaking.

One applet's own colour, font or aesthetic, when the person asks for it: [Your own style](#your-own-style), below.

Dates: show one with `when.short(t)` or `when.day(t)`. Today as a field holds it is
`when.stamp(Date.now()).slice(0, 10)` ("2026-12-01"); dates of that shape compare as text. Never `getFullYear`,
`toISOString().slice`, `toLocaleDateString` or `Intl`.

When no part draws it (a chart, a map): a small component of your own in the same file, styled with the theme's
variables (or the person's requested style under **Your own style**, below). Colours `var(--bg)`, `--surface`, `--text`,
`--muted`, `--line`, `--accent`, `--danger`, `--primary`; text sizes `var(--fs-title)`, `--fs-head`, `--fs-lead`,
`--fs-body`, `--fs-small`, `--fs-label`; space `var(--pad)`, `var(--gap)`; rules `var(--line-row)`, `var(--line-card)`;
corners `var(--radius)`, `var(--radius-card)`.

Check before you save. None of these is in the code:

- `<button>`, `<input>`, `<select>`, `<textarea>`, `<ul>`, `<ol>`, `<a>`, `<h1>`, `<main>`: each has a part.
- a hex, `rgb()` or named colour, a `font-family`, or a `font-size` / `fontSize` that isn't `var(--fs-…)` — unless the
  person asked for a style of their own, in which case follow **Your own style**, below.
- `border-radius: 999px` (unless part of a requested style); a transition time or curve of your own (outside the
  theme's times or `still()`); an `<img>` without `width` and `height`; any external network URL in CSS, fonts or images.
- your own "Loading…" or error text: `Loading`, `Problem` and `toast` say those.
<!-- /look -->

## Your own style

Use Parachute's look by default — when no style is asked for, build from the kit's parts with no extra CSS.

When the person asks for their own colours, fonts or aesthetic ("in my app's style", "match my brand"): first offer to
change `Parachute/Theme` for the whole app (or the active setup's `theme` overlay; [Change the look](/docs/build/change-the-look/)).
For a style meant for one applet alone, set the theme's own variables on `body` (so kit parts like `Drawer`, `toast`,
buttons and lists follow your palette), then write CSS freely under four rules:

1. **Daylight:** wrap colours of your own — including theme variables set on `body` — inside
   `:root:not([data-daylight="true"])`, so Daylight keeps black on white on e-paper screens.
2. **Light and dark:** give each custom colour both a light and a dark value (a plain fallback first, then
   `light-dark()`). Set both text and its background yourself, or take both from the theme's variables — never one of each.
3. **Still:** put motion only on the theme's curves and times (`--t-state`, etc.), or gate animations behind `still()`.
4. **Nothing fetched:** never load external URLs, stylesheets or font CDNs (the frame blocks network requests anyway).
   Embed custom fonts or images as `data:` URLs.

```css
:root:not([data-daylight="true"]) body { --primary: #2f5470; --accent: #2f5470; }
@supports (color: light-dark(CanvasText, Canvas)) {
  :root:not([data-daylight="true"]) body {
    --primary: light-dark(#2f5470, #8fbad3);
    --accent: light-dark(#2f5470, #8fbad3);
  }
}
```

## Get it approved

You can't approve it yourself, and you shouldn't try: tell the person what you made and what it asks for, and give them the reply's `link`, which opens the applet in their Parachute app. If the reply has no `link`, [their server has no web app](/docs/build/write-records/#give-the-person-its-link): say the applet's name.

1. The applet shows in **Applets**, marked **New**, and on the bar by itself until the person pins it or says **Not now**.
2. The first time they open it, a card says what it asks: *Read, add and change notes in Books/*, *Open book notes in Books/ when you tap one*, *Tag the notes it adds in Books/ as book*. Nothing runs until they tap **Allow**.
3. If the code doesn't compile, the app says why and runs nothing. If it imports something the kit doesn't have, or throws while starting, the applet shows one line saying why.
4. Change the code or what it asks for, and the card shows again before the new version runs.

## Change one

- Find it with `query-records { tag: "applet", include_fields: true }` and read it with `query-records { id, include_body: true }`. Change the code that is there; don't start over.
- The code: `update-record { id, if_updated_at, body_edit: { old_text, new_text } }` for a small change, or `body` for the whole file.
- The manifest: `fields` merge one level deep, so send the **whole** `applet` object every time. A key you leave out is gone, and the applet with it.
- A reply with a warning `applet_manifest` means the app won't run the record as written; it says why ([Refused](#applet_manifest)). Fix it before telling the person it is ready.
- Tell the person what changed and that the card will ask again. Say so when a change widens `access`. Give them the reply's `link` again.

To put it on the bar or make it the home, write the [bundle](/docs/build/make-a-bundle/).

## Changing one of Parachute's own

Vault and Capture are Parachute's own applets, the two that come with the app, and their code can't be changed in place. Ask the person to tap **Make it mine** (the applet's ⋯ menu, or its row in Applets); that copies it into their home vault as their own applet, such as `Applets/Vault`. Then change the copy. Its record carries `copied_from: { publisher, applet, version, at }`: leave it as it is. The copy runs with no card until its first change, then its card asks once.

## Refused

A write of the applet record, or a call from its code, can be refused. Each answer says what to change.

### applet_id_taken

Another applet in the vault already has this `id`; the reply names it (`existing_id`, `existing_path`). To change that
applet, `update-record` it. A second applet needs an `id` of its own.

### invalid_applet_access

`access` isn't a shape the app can read: it is a list holding one `{ "vault": "here", "allow": [...] }`, and each of
`allow` is a `{ "path": "<Folder>/", "verbs": [...] }`, or `access` is left out. Nothing was written: send the whole
`applet` object again in that shape.

### applet_manifest

The write landed, but the app won't run it as written: a verb other than `read`, `create` or `update`, a `vault` other
than `"here"`, or a key the app doesn't know. The warning says which; fix it with `update-record`.

No warning covers `fields.opens`, so check it yourself: every folder in it needs `"read"` in `access` for that folder
(or a folder holding it). If one doesn't, the app drops the whole `opens` list without a word, and a `createRecord`
with `types` is then refused (`not_granted`).

### From the code

- `not_granted` (403): a write named a type or tag its `fields.opens` doesn't name for that folder (add the type to
  `opens` for that folder, or drop it from the write), or a write its `access` has no verb for: `create` to add,
  `update` to change.
- `out_of_scope` (403): a path outside the folders in `access`, or a record no applet changes (code, the app's own).
  A record it can't read at all is `not_found` (404).
- `conflict` (409): the record changed since the applet read it (read it again, then write with its new `updatedAt`),
  or a create named a path that is taken.
- `failed` (502): the vault refused the write. Most often `types` named a name the vault keeps as a plain tag: make it
  a type first (`manage-types { "name": "book", "kind": "type" }`, [Make a type](/docs/build/make-a-type/)).

## More

The applet reference, copied from the app's own guide: [the record](/docs/build/reference/applet/) (search, screens, servers, signals), [the code](/docs/build/reference/code/) (signals, Settings sections, writing it on the kit), [the kit](/docs/build/reference/kit/) (every call, components and imports), [the kit's parts](/docs/build/reference/kit-parts/) (every part, saved state, links) and [worked examples](/docs/build/reference/applet-examples/).

*On a self-hosted 0.9.0 server:* a taken `id` or an `access` the app can't read isn't refused at the write: check the `id` is free (`query-records { "tag": "applet", "include_fields": true }`) and `access` has the shape above.

*On a 0.8 server:* write the same record with `create-note`: `content` for `body`, `metadata` for `fields`.
