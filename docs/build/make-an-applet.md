---
title: "Make an applet and get it approved"
summary: "An applet is one record: a manifest in its fields, TSX in its body. Write it, and the person allows it on its card."
door: build
order: 4
checked: "\"Change one\": parachute-core pull request #180 (packages/vault/core/src/build-recipes.ts, core/src/applet-record.ts, core/src/notes.ts mergeMetadata; not in a release yet). The rest: parachute docs/WRITE-AN-APPLET.md, src/applet/manifest.ts, src/applet/modules/vault.ts, src/kit/conformance.ts; the example below passes the app's manifest check, its kit conformance check and its TSX transpile (`npm run docs:check-applet`); the reply's link: parachute-core #181 (packages/vault/core/src/app-links.ts, mcp-records.ts; not in a release yet)"
---

*On a 0.8 server:* write the same record with `create-note`: `content` for `body`, `metadata` for `fields`.

An **applet** is a small screen in the Parachute app, and it is **one record** in a vault. (A screen in the chat instead is a live page: [A page or an applet](/docs/build/page-or-applet/).) You make one with `create-record` and change it with `update-record`. There is no build step: the app reads the record, shows the person what it asks for, and runs it after they allow it.

## The record

| Part | What goes in it |
|---|---|
| `path` | `Applets/<Name>`. Keep applets in `Applets/`. |
| `extension` | `tsx` (or `jsx`, or `html`). |
| `tags` | `["applet"]`: that tag makes it an applet. |
| `fields.applet` | The manifest: its id, name and what it may do. |
| `fields.opens` | Optional: which kind of record opens in it when the person taps one. |
| `fields.app` | Optional: what it asks of the app: `recent`, `pins`, `open`, `links`, `save`, `attach`, `storage`. |
| `body` | The code: one TSX module whose default export is a React component. |

## A whole one

The reading tracker from [How it works](/docs/build/how-it-works/). Make the `book` type first ([Make a type](/docs/build/make-a-type/)), then:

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
  "body": "import { useEffect, useState } from \"react\";\nimport { Empty, Field, List, Loading, Page, ready, vault } from \"parachute\";\n\ntype Book = { id: string; path: string; fields?: { author?: string; status?: string } };\nconst SHELVES = [[\"reading\", \"Reading\"], [\"want\", \"Want to read\"], [\"done\", \"Read\"]];\n\nexport default function Reading() {\n  const [books, setBooks] = useState<Book[] | null>(null);\n  const load = () => vault.queryRecords({ pathPrefix: \"Books/\", tag: \"book\", includeFields: true }).then(setBooks);\n  useEffect(() => { ready().then(load); }, []);\n  const add = async (title: string) => {\n    await vault.createRecord({ path: `Books/${title}`, body: \"\" });\n    await load();\n  };\n  const title = (b: Book) => b.path.replace(\"Books/\", \"\");\n  return (\n    <Page title=\"Reading\" onRefresh={load}>\n      <Field label=\"Add a book\" placeholder=\"A title\" action=\"Add\" onAction={add} />\n      {books === null ? <Loading /> : books.length === 0 ? <Empty>No books yet. Add one above, or ask your AI.</Empty>\n        : SHELVES.map(([status, label]) => {\n            const shelf = books.filter((b) => (b.fields?.status ?? \"want\") === status);\n            return shelf.length ? <List key={status} label={label} rows={shelf.map((b) => ({ key: b.id, title: title(b), meta: b.fields?.author }))} /> : null;\n          })}\n    </Page>\n  );\n}\n"
}
```

The code in `body`, laid out:

```tsx
import { useEffect, useState } from "react";
import { Empty, Field, List, Loading, Page, ready, vault } from "parachute";

type Book = { id: string; path: string; fields?: { author?: string; status?: string } };
const SHELVES = [["reading", "Reading"], ["want", "Want to read"], ["done", "Read"]];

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
            const shelf = books.filter((b) => (b.fields?.status ?? "want") === status);
            return shelf.length ? <List key={status} label={label} rows={shelf.map((b) => ({ key: b.id, title: title(b), meta: b.fields?.author }))} /> : null;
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

- Import only `react`, `react-dom` and `parachute` (the app's kit), and components (`component:<id>`, in [the record reference](/docs/build/reference/applet/)). No npm packages, no network, no storage of your own.
- Build the screen from the kit's parts: `Page`, `List`, `Field`, `Empty`, `Loading`, `Problem`, `Button`, `Note`, and `when` for every date: `when.short(t)` to show one, `when.stamp(t)` (`2026-11-17 09-41`) to write one into a name or a line. Never format a date yourself. The parts follow the person's theme, so your applet looks like the rest of the app. Each part, drawn in every look with the code that draws it: [Components](/docs/build/components/).
- Read with `vault.queryRecords`, `vault.getRecord`; write with `vault.createRecord({ path, body, types?, tags?, fields? })` and `vault.updateRecord(id, { if_updated_at, body?, fields?, types?, tags? })`.
- **Keep state in fields**, not in the body: a box the person ticks is a field (`fields: { book_status: "read" }`), so the vault, the note view and the person's AI read the same value. An applet never deletes, and the only types it gives or takes away are the ones its card names for a folder it `opens`. An app from before this refuses a write with fields, types or tags (`bad_params`): see [the kit](/docs/build/reference/kit/) for older apps.
- **Opening a record on a tap** takes `"app": ["open"]` in the record's fields and `onPress: () => link.open(book)` on the row (`link` from `"parachute"`). The record opens in the applet that opens its kind (here, this one: it hears it through `onOpen`), else in the plain view. Without `open`, a row with no `onPress` is just text. Say only what your code does.
- No `<form>` submits (the frame doesn't allow them): use a button's `onClick`.

## Get it approved

You can't approve it yourself, and you shouldn't try: tell the person what you made and what it asks for, and give them the reply's `link`, which opens the applet in their Parachute app. If the reply has no `link`, [their server has no web app](/docs/build/write-records/#give-the-person-its-link): say the applet's name.

1. The applet shows in **Applets**, marked **New**, and on the bar by itself until the person pins it or says **Not now**.
2. The first time they open it, a card says what it asks: *Read and add notes in Books/*, *Open book notes in Books/ when you tap one*, *Tag the notes it adds in Books/ as book*. Nothing runs until they tap **Allow**.
3. If the code doesn't compile, the app says why and runs nothing. If it imports something the kit doesn't have, or throws while starting, the applet shows one line saying why.
4. Change the code or what it asks for, and the card shows again before the new version runs.

## Change one

- Find it with `query-records { tag: "applet", include_fields: true }` and read it with `query-records { id, include_body: true }`. Change the code that is there; don't start over.
- The code: `update-record { id, if_updated_at, body_edit: [{ old_text, new_text }, …] }` for small changes (several in one call; the reply shows the changed lines), or `body` for the whole file. To read only part of it: `query-records { id, find: "<a name>" }` or `{ id, lines: { from, to } }`.
- The manifest: `fields` merge one level deep, so send the **whole** `applet` object every time. A key you leave out is gone, and the applet with it.
- A reply with a warning `applet_manifest` means the app won't run the record as written; it says why. Fix it before telling the person it is ready.
- Tell the person what changed and that the card will ask again. Say so when a change widens `access`. Give them the reply's `link` again.

To put it on the bar or make it the home, write the [bundle](/docs/build/make-a-bundle/).

## Changing one of Parachute's own

Vault, Journal, Capture and Home are Parachute's code, and can't be changed in place. Ask the person to tap **Make it mine** (the applet's ⋯ menu, or its row in Applets); that copies it into their home vault as their own applet, such as `Applets/Vault`. Then change the copy. Its record carries `copied_from: { publisher, applet, version, at }`: leave it as it is. The copy runs with no card until its first change, then its card asks once.

## More

The applet reference, copied from the app's own guide: [the record](/docs/build/reference/applet/) (search, screens, servers, signals), [the kit](/docs/build/reference/kit/) (every call and part, saved state, links) and [worked examples](/docs/build/reference/applet-examples/).
