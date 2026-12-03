# Make an applet and get it approved

> An applet is one record: a manifest in its fields, TSX in its body. Write it, and the person allows it on its card.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/make-an-applet.md

An **applet** is a small screen in the Parachute app, and it is **one record** in a vault. (A screen in the chat instead is a live page: [A page or an applet](https://parachute.computer/docs/v/0.8/build/page-or-applet.md).) You make one with `create-record` and change it with `update-record`. There is no build step: the app reads the record, shows the person what it asks for, and runs it after they allow it.

## The record

| Part | What goes in it |
|---|---|
| `path` | `Applets/<Name>`. Keep applets in `Applets/`. |
| `extension` | `tsx` (or `jsx`, or `html`). |
| `tags` | `["applet"]`: that tag makes it an applet. |
| `fields.applet` | The manifest: its id, name and what it may do. |
| `fields.opens` | Optional: which kind of record opens in it when the person taps one. |
| `fields.app` | Optional: what it asks of the app: `recent`, `pins`, `open`, `links`, `save`, `attach`, `storage`. From the app's next release also `pictures`, `vaults`, `sharing`, `copy`, `changes` ([the record](https://parachute.computer/docs/v/0.8/build/reference/applet.md)). |
| `body` | The code: one TSX module whose default export is a React component. |

## A whole one

The reading tracker from [How it works](https://parachute.computer/docs/v/0.8/build/how-it-works.md). Make the `book` type first ([Make a type](https://parachute.computer/docs/v/0.8/build/make-a-type.md)), then:

```json
create-record {
  "path": "Applets/Reading",
  "extension": "tsx",
  "tags": ["applet"],
  "fields": {
    "applet": {
      "contract": 2, "id": "reading", "name": "Reading", "glyph": "❧", "note": "your books, by shelf",
      "access": [{ "vault": "here", "allow": [{ "path": "Books/", "verbs": ["read", "create"] }] }]
    },
    "opens": [{ "type": "book", "path": "Books/" }]
  },
  "body": "import { useEffect, useState } from \"react\";\nimport { Empty, Field, List, Loading, Page, ready, vault } from \"parachute\";\n\ntype Book = { id: string; path: string; fields?: { author?: string; status?: string } };\nconst SHELVES = [[\"reading\", \"Reading\"], [\"want to read\", \"Want to read\"], [\"read\", \"Read\"]];\n\nexport default function Reading() {\n  const [books, setBooks] = useState<Book[] | null>(null);\n  const load = () => vault.queryRecords({ pathPrefix: \"Books/\", tag: \"book\", includeFields: true }).then(setBooks);\n  useEffect(() => { ready().then(load); }, []);\n  const add = async (title: string) => {\n    await vault.createRecord({ path: `Books/${title}`, body: \"\" });\n    await load();\n  };\n  const title = (b: Book) => b.path.replace(\"Books/\", \"\");\n  return (\n    <Page title=\"Reading\" onRefresh={load}>\n      <Field label=\"Add a book\" placeholder=\"A title\" action=\"Add\" onAction={add} />\n      {books === null ? <Loading /> : books.length === 0 ? <Empty>No books yet. Add one above, or ask your AI.</Empty>\n        : SHELVES.map(([status, label]) => {\n            const shelf = books.filter((b) => (b.fields?.status ?? \"want to read\") === status);\n            return shelf.length ? <List key={status} label={label} rows={shelf.map((b) => ({ key: b.id, title: title(b), meta: b.fields?.author }))} /> : null;\n          })}\n    </Page>\n  );\n}\n"
}
```

The code in `body`, laid out:

```tsx
import { useEffect, useState } from "react";
import { Empty, Field, List, Loading, Page, ready, vault } from "parachute";

type Book = { id: string; path: string; fields?: { author?: string; status?: string } };
const SHELVES = [["reading", "Reading"], ["want to read", "Want to read"], ["read", "Read"]];

export default function Reading() {
  const [books, setBooks] = useState<Book[] | null>(null);
  const load = () => vault.queryRecords({ pathPrefix: "Books/", tag: "book", includeFields: true }).then(setBooks);
  useEffect(() => { ready().then(load); }, []);
  const add = async (title: string) => {
    await vault.createRecord({ path: `Books/${title}`, body: "" });
    await load();
  };
  const title = (b: Book) => b.path.replace("Books/", "");
  return (
    <Page title="Reading" onRefresh={load}>
      <Field label="Add a book" placeholder="A title" action="Add" onAction={add} />
      {books === null ? <Loading /> : books.length === 0 ? <Empty>No books yet. Add one above, or ask your AI.</Empty>
        : SHELVES.map(([status, label]) => {
            const shelf = books.filter((b) => (b.fields?.status ?? "want to read") === status);
            return shelf.length ? <List key={status} label={label} rows={shelf.map((b) => ({ key: b.id, title: title(b), meta: b.fields?.author }))} /> : null;
          })}
    </Page>
  );
}
```

## The manifest, in short

- `contract` is always `2`. `id` is short kebab-case, unique in the vault. `name` is one short line (40 characters at most).
- `access` says what it may do, by folder, in its own vault: `vault` is always `"here"`; `verbs` are any of `read`, `create`, `update`. Never `delete`. Ask for the least that works.
- An unknown key, a hidden character or an over-long value refuses the **whole** applet. It is not repaired. Check your keys against the [applet reference](https://parachute.computer/docs/v/0.8/build/reference/applet.md).

## The code

- Import only `react`, `react-dom` and `parachute` (the app's kit), and components (`component:<id>`, in [the record reference](https://parachute.computer/docs/v/0.8/build/reference/applet.md)). No npm packages, no network or storage of your own: a server it talks to goes through the app ([other services](https://parachute.computer/docs/v/0.8/build/other-services.md)).
- Build the screen from the kit's parts: `Page`, `List`, `Field`, `Empty`, `Loading`, `Problem`, `Button`, `Note`, and `when` for every date: `when.short(t)` to show one, `when.stamp(t)` (`2026-11-17 09-41`) to write one into a name or a line. Never format a date yourself. The parts follow the person's theme, so your applet looks like the rest of the app. Every part, with when to use it, its props and an example: [Components](https://parachute.computer/docs/v/0.8/build/components.md). What to build each common ask with is below, under "Make it look like Parachute"; whole applets to copy from: [Three applets to copy from](https://parachute.computer/docs/v/0.8/build/applet-examples.md).
- Read with `vault.queryRecords`, `vault.getRecord`; write with `vault.createRecord({ path, body })` and `vault.updateRecord(id, { if_updated_at, body })`.
- **State, such as a book marked read, belongs in a field**, so the vault, the note view and the person's AI read the same value. Today's app lets an applet write **only a record's body**: a write with fields, types or tags is refused (`bad_params`). So leave a state change to the person's AI (`update-record` with `fields`), and say so on the screen. An applet never deletes.
- **Opening a record on a tap** takes `"app": ["open"]` in the record's fields and `onPress: () => link.open(book)` on the row (`link` from `"parachute"`). The record opens in the applet that opens its kind (here, this one: it hears it through `onOpen`), else in the plain view. Without `open`, a row with no `onPress` is just text. Say only what your code does.
- No `<form>` submits (the frame doesn't allow them): use a button's `onClick`.

From the app's next release: `createRecord` and `updateRecord` take `fields`, `types` and `tags` too, so a tap can keep state in a field (`fields: { status: "read" }`; the only types an applet gives or takes away are the ones its card names for a folder it `opens`); a `<form>` works, its submit sent to your `onSubmit`. [The kit](https://parachute.computer/docs/v/0.8/build/reference/kit.md) has both, and how to fall back for older apps. Today's app is level 1 and doesn't read `needs`; every part or call the reference gives a higher level comes with the next release.

<!-- look: from parachute-core build-recipes.ts appletLook (npm run docs:sync -- recipes); don't edit between the marks -->
## Make it look like Parachute

The parts carry the look: the person's colours, type, spacing and motion, light and dark, phone and computer. An
applet built only from parts looks like the rest of their app with **no CSS at all**, and most applets need none.
Before you write an element or a style, find the part: [Components](https://parachute.computer/docs/v/0.8/build/components.md) lists every part with when to use it, what to
use instead, its props and an example. Whole applets to copy from: [Three applets to copy from](https://parachute.computer/docs/v/0.8/build/applet-examples.md).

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
| "make it pretty", dark, blue, rounded, bigger | The look is the person's, set once for the whole app. Build on the parts, add no colour, font, size, corner or shadow of your own, and say so in one sentence: "It follows your Parachute look; want me to change the look itself?" That is their theme (Settings › Look, or [Change the look](https://parachute.computer/docs/v/0.8/build/change-the-look.md)), and it restyles every applet at once. If they want this one applet alone to differ, set the theme's own variables on `body` (under this table), and restyle nothing by hand. |

`Tag`, `Figure`, `Meter` and `Row` are the app's level 12: an applet that uses one gives its record `"needs": 12`,
so an older app asks the person to update instead of breaking.

One applet's own colour, when the person asks for it: the theme's variables on `body`, in your one `<style>`, a
plain value first and then one each for light and dark. `--primary` is the main button and what wants the person;
`--accent` is links, the focus ring and a ticked box. Every part drawn on them follows, a `Drawer` and a `toast`
too.

```css
body { --primary: #2f5470; --accent: #2f5470; }
@supports (color: light-dark(CanvasText, Canvas)) {
  body { --primary: light-dark(#2f5470, #8fbad3); --accent: light-dark(#2f5470, #8fbad3); }
}
```

Dates: show one with `when.short(t)` or `when.day(t)`. Today as a field holds it is
`when.stamp(Date.now()).slice(0, 10)` ("2026-12-01"); dates of that shape compare as text. Never `getFullYear`,
`toISOString().slice`, `toLocaleDateString` or `Intl`.

When no part draws it (a chart, a map): a small component of your own in the same file, with one
`<style>` on the theme's variables and nothing else. Colours `var(--bg)`, `--surface`, `--text`, `--muted`,
`--line`, `--accent`, `--danger`, `--primary`; text sizes `var(--fs-title)`, `--fs-head`, `--fs-lead`,
`--fs-body`, `--fs-small`, `--fs-label`; space `var(--pad)`, `var(--gap)`; rules `var(--line-row)`,
`var(--line-card)`; corners `var(--radius)`, `var(--radius-card)`.

Check before you save. None of these is in the code:

- `<button>`, `<input>`, `<select>`, `<textarea>`, `<ul>`, `<ol>`, `<a>`, `<h1>`, `<main>`: each has a part.
- a hex, `rgb()` or named colour (except as the value of a theme variable on `body`, above); a `font-size` or
  `fontSize` that isn't `var(--fs-…)`; a `font-family`.
- `border-radius: 999px`; a transition time or curve of your own; an `<img>` without `width` and `height`.
- your own "Loading…" or error text: `Loading`, `Problem` and `toast` say those.
<!-- /look -->

## Get it approved

You can't approve it yourself, and you shouldn't try: tell the person what you made and what it asks for, and give them the reply's `link`, which opens the applet in their Parachute app. If the reply has no `link`, [their server has no web app](https://parachute.computer/docs/v/0.8/build/write-records.md#give-the-person-its-link): say the applet's name.

1. The applet shows in **Applets**, marked **New**, and on the bar by itself until the person pins it or says **Not now**.
2. The first time they open it, a card says what it asks: *Read and add notes in Books/*, *Open book notes in Books/ when you tap one*, *Tag the notes it adds in Books/ as book*. Nothing runs until they tap **Allow**.
3. If the code doesn't compile, the app says why and runs nothing. If it imports something the kit doesn't have, or throws while starting, the applet shows one line saying why.
4. Change the code or what it asks for, and the card shows again before the new version runs.

## Change one

- Find it with `query-records { tag: "applet", include_fields: true }` and read it with `query-records { id, include_body: true }`. Change the code that is there; don't start over.
- The code: `update-record { id, if_updated_at, body_edit: { old_text, new_text } }` for a small change, or `body` for the whole file.
- The manifest: `fields` merge one level deep, so send the **whole** `applet` object every time. A key you leave out is gone, and the applet with it.
- A reply with a warning `applet_manifest` means the app won't run the record as written; it says why. Fix it before telling the person it is ready.
- Tell the person what changed and that the card will ask again. Say so when a change widens `access`. Give them the reply's `link` again.

To put it on the bar or make it the home, write the [bundle](https://parachute.computer/docs/v/0.8/build/make-a-bundle.md).

## Changing one of Parachute's own

Vault, Journal, Capture and Home are Parachute's code, and can't be changed in place. Ask the person to tap **Make it mine** (the applet's ⋯ menu, or its row in Applets); that copies it into their home vault as their own applet, such as `Applets/Vault`. Then change the copy. Its record carries `copied_from: { publisher, applet, version, at }`: leave it as it is. The copy runs with no card until its first change, then its card asks once.

## More

The applet reference, copied from the app's own guide: [the record](https://parachute.computer/docs/v/0.8/build/reference/applet.md) (search, screens, servers, signals), [the code](https://parachute.computer/docs/v/0.8/build/reference/code.md) (signals, Settings sections, writing it on the kit), [the kit](https://parachute.computer/docs/v/0.8/build/reference/kit.md) (every call, components and imports), [the kit's parts](https://parachute.computer/docs/v/0.8/build/reference/kit-parts.md) (every part, saved state, links) and [worked examples](https://parachute.computer/docs/v/0.8/build/reference/applet-examples.md).

*On a 0.8 server:* write the same record with `create-note`: `content` for `body`, `metadata` for `fields`.

---

For people: https://parachute.computer/docs/build/make-an-applet/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: "Change one": parachute-core pull request #180 (packages/vault/core/src/build-recipes.ts, core/src/applet-record.ts, core/src/notes.ts mergeMetadata; in 0.9.0). The rest: parachute docs/WRITE-AN-APPLET.md, src/applet/manifest.ts, src/applet/modules/vault.ts, src/kit/conformance.ts; the example below passes the app's manifest check, its kit conformance check and its TSX transpile (`npm run docs:check-applet`); the reply's link: parachute-core #181 (packages/vault/core/src/app-links.ts, mcp-records.ts; in 0.9.0); "Make it look like Parachute": copied from parachute-core at 18f180d (build-recipes.ts appletLook; in 0.9.0) by `npm run docs:sync -- recipes`

