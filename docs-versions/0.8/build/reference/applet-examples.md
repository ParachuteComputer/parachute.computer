# Applet reference: worked examples

> Make it look like Parachute, then three whole applets: recipe cards, a home applet, and an area with its room.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/reference/applet-examples.md

*Copied as it is from the app's own guide, [docs/WRITE-AN-APPLET.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/WRITE-AN-APPLET.md) at f09dfb3; a bundle is still called an "app" there. It describes the app's next release; where today's app differs, [Make an applet](https://parachute.computer/docs/v/0.8/build/make-an-applet.md) says so, and a part's *level* is the app's version that has it (an applet that uses one gives its record `"needs": <level>`; today's app is level 1). Before: [the kit's parts](https://parachute.computer/docs/v/0.8/build/reference/kit-parts.md). Shorter ones to copy from, and what to build each ask with: [Three applets to copy from](https://parachute.computer/docs/v/0.8/build/applet-examples.md), [Make an applet](https://parachute.computer/docs/v/0.8/build/make-an-applet.md).*

## Make it look like Parachute

An applet looks like the rest of Parachute without any CSS of its own. Three steps, in this order:

1. **Draw it with the parts.** `Page` is the screen: its title in the hour's sky, its width and margins, a column
   that scrolls ([LOOK.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/LOOK.md)); a line to write in is pinned at its foot (`Write dock`). `List` holds rows, `Card` a block
   that stands apart, `Field`, `Search` and `Write` take words, `Button` acts (one `primary` on a screen), `Tabs`
   switch places, `Table` and `Fields` show records, `Empty`, `Loading` and `Problem` say what state it is in,
   `Drawer` holds a detail or a short form, and `toast` says what an action did. Each part follows the person's
   theme and their look (paper, almanac, book, daylight), light and dark, on a phone and a computer. Every part,
   with when to use it and the code that draws it: [Components](https://parachute.computer/docs/v/0.8/build/components.md); drawn live in the app at
   Applets › Parts for building applets.
2. **Plain HTML is drawn too.** `<h1>`, `<p>`, `<ul>`, `<table>`, `<blockquote>`, `<button>`, `<input>` and
   `<select>` come out in the theme. That is for an applet written as an HTML page, where the parts' classes give
   the same look as the parts (`<button class="pa-button pa-primary">`, `<div class="pa-card">`), and for text in
   TSX (a heading, a paragraph). In TSX, what a part draws (a button, an input, a list, a link) is the part.
3. **Your own CSS only for what is yours** (a board, a chart, a grid of days), written on the tokens, never on fixed
   values: colours `var(--text)`, `var(--muted)`, `var(--line)`, `var(--accent)`, `var(--surface)`; space
   `var(--pad)` and `var(--gap)`; rules `var(--line-row)` and `var(--line-head)`; corners `var(--radius-card)`,
   `var(--radius-field)`; type `var(--fs-display)` … `var(--fs-label)` in `var(--display)`, `var(--serif)` or `var(--sans)`. A fixed
   colour or size breaks in dark mode and on an e-paper screen. The tokens: [THEME.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/THEME.md#in-an-applet).
   What you write wins over the kit's own rules ([THEME.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/THEME.md#the-order-of-styles)).

Before you hand it over, check it the way a person sees it:

- One title (the `Page`'s, the applet's own name), and the content starts at the top of the screen: no empty hero, no
  big gaps.
- One main action, as `kind="primary"` (it is the coral on the screen); the rest plain or quiet.
- A place scrolls, as on any phone: the `Page` holds the column; what the person writes in as they read (a chat's
  reply, a line for today) is a `Write dock`, pinned at the foot. Motion of your own asks `still()`.
- Rows, not boxes: a `List` for things of a kind; a `Card` only for a block that stands apart.
- Every state has words: `Loading` while reading, `Empty` with what to do next, `Problem` with Try again, a `toast`
  after an action.
- It works at 390 px (a phone) and 1600 px (a computer): `Page` holds the width at a reading measure; `wide` lets a
  board grow there, and `pa-grid` makes its columns.
- No fixed colour, size or font anywhere: it reads in light, in dark and on the Daylight's black and white.

## Start from the template, check before it goes in

With this repo checked out, the shortest way in is to copy the starter and check it before it goes into a vault:

- `applets/starter.json` and `applets/starter.tsx`: a small applet that lists, searches, adds, opens and edits notes in
  `Notes/`, and draws the pictures attached to them (`<Note id={…} />`). Change its `path` (two applets can't share one), its id and name, and its folder, which is written in three
  places: `FOLDER` in the `.tsx`, the `access` rule's `path`, and the `opens` entry's `path`. Its name is `NAME` in the
  `.tsx`, the same as the `.json`'s `name`. `e2e/starter.spec.ts` runs
  it as shipped, against a real hub.
- `applets/parachute.d.ts`: types for `import { … } from "parachute"`, for an editor (a test holds it to the kit's parts
  and type-checks the starter against it).
- `npx vite-node scripts/check-applet.ts applets/<name> [--strict]`: reads the record as the app does (the manifest and
  each field it may leave out), compiles the code with the app's compiler, refuses what the frame won't load (an npm
  package, a relative file), and says which parts need a higher `needs` and what the kit would draw instead.
  `--strict` fails on a warning too.

## An applet of several files

A small applet is one record. A big one (a few hundred lines and up) can be a folder: its main record, and files of
its own beside it, each a record in the folder named after it. The main record imports them by path:

```
Applets/Reading                 the applet: tagged applet, its manifest in fields, its main module in body
Applets/Reading/books           extension tsx: what a book is, the one read the screens share
Applets/Reading/shelf           extension tsx: a part of its own
Applets/Reading/styles          extension css: its own CSS, on the theme's variables
```

```tsx
import { Shelf } from "./shelf";
import { useBooks } from "./books";
import "./styles.css";
```

- A file is `./name` (a TSX or JSX module) or `./name.css` (CSS); `name` is lower-case letters, digits and dashes, 40
  at most. Only its own folder, one level: no `../`, no `./a/b`. 24 files at most, and keep nothing else in the folder.
  A file carries no tags (a record there tagged `applet` or `component` is that, not a file).
- A file may import what the main record may (`react`, `parachute`) and the applet's other files; only the main record
  imports a component (`component:<id>`).
- The files are the applet's code. Its hash covers every file, so a change to any one is a change to the applet: the
  card asks again before the new version runs (always: the quiet line for a change your AI made is for applets of one
  record), lists the files ("Has 4 files of its own in its folder") and names the file that changed. A file written
  while the applet is open is seen at once, as a change to its record is. Vault's list of applets says the same.
- They are the app's own records, as the applet's is: no applet writes one, and they don't show among a vault's notes.
  That holds for every record with the extension `css`: a vault keeps CSS only as an applet's.
- Give the record `"needs": 13`: an older app can't load the files, and says "Update Parachute" instead.
- Write each file with `create-record` (`path: "Applets/Reading/shelf"`, `extension: "tsx"`, no tags), and change one
  with `update-record`, as for the main record. Check the whole folder first: `npx vite-node scripts/check-applet.ts
  <stem> --strict` reads the files from a folder named `<stem>` beside `<stem>.json`.

Parachute's own applets are one record each, and bring in nothing from a vault: a copy made with Make it mine is one
record too, until Parachute's own are folders.

## A project of many files

An applet is one record of code, but it needn't be written as one file. A React project of many files (its own
modules, a context, npm packages) becomes one record with:

```bash
# from this repo; the paths are your project's
npx vite-node scripts/bundle-applet.ts ../my-applet/src/main.tsx --record ../my-applet/applet.json [--out dir] [--minify]
```

`applet.json` is the record's `path`, `tags` and `fields`, as `applets/starter.json`. It writes `<stem>.bundled.json`
and `<stem>.bundled.jsx` (one ES module, JSX already compiled) and checks them as `check-applet.ts` does. What the frame
gives stays an import: `react`, `react-dom`, `react-dom/client`, `react/jsx-runtime`, `parachute` and `component:<id>`.
Everything else is folded in, built for production; any other path into those packages (`react-dom/server`) is refused,
as the frame would refuse it. Each import is said once at the top of the file, where the frame reads them. A stylesheet
or a picture is refused, with the reason: an applet draws with the kit and its theme's CSS variables. It may `await`
at its top level. `e2e/fixtures/bundled` is a small project done this way, and `e2e/bundled.spec.ts` runs it.

How big it may be:
- Opened from someone else's vault, the code may be 200 KB at most (`MAX_CODE_CHARS`). From your own, the app sets none.
- The device keeps an applet compiled when its compiled code is 250 KB or less (`KEEP_ONE_CHARS`, a quarter of the
  1 MB kept). A bigger one still runs, but it is compiled again on each open. `--minify` is the first thing to try.

## As a website

The same code, unchanged, can be a website people link their Parachute to (`packages/applet-kit`):

```bash
APPLET=applets/starter npx vite --config packages/applet-kit/site/vite.config.ts
```

The page asks for a Parachute's address and a vault, and the hub asks its person to approve the website for that
vault's read and write. Then the applet runs on it, in the app's look and fonts. What a folder applet uses crosses: the
kit's parts, `vault`, `useSaved` and `saved` (kept in this browser, per linked vault, forgotten on Unlink) and
`theme`. `app` only opens a web link. `vaults`, `services`, `storage`, `voice` and `signal` read as `undefined`, so
the applet still builds and can fall back; `component:` imports are the app's. A project of many files serves the
same way from its bundle: `APPLET=applets/applet.bundled`. On the website the scope is the whole vault the person approved, not the folders the card names, so a website
is for applets people trust with that vault. `e2e/website.spec.ts` links the starter to a real hub this way.

## A worked example

These are the exact arguments for the MCP tool `create-record` (the same body works for `POST /api/records`). A hub
before 0.9 has only `create-note` and `/api/notes`, with the older words: `content` for `body`, `metadata` for
`fields`. If the vault holds `applet` as a type (it has fields of its own), the hub asks for it in `types`
rather than `tags`: `"types": ["applet"]`. The note-named calls in the kit (`queryNotes`, `getNote`, `createNote`, `updateNote`) work too.

```json
{
  "path": "Applets/Recipe cards",
  "extension": "tsx",
  "tags": [
    "applet"
  ],
  "fields": {
    "applet": {
      "contract": 2,
      "id": "recipe-cards",
      "name": "Recipe cards",
      "glyph": "❀",
      "note": "the recipes, to read and add to",
      "access": [
        {
          "vault": "here",
          "allow": [
            {
              "path": "Recipes/",
              "verbs": [
                "read",
                "create"
              ]
            }
          ]
        }
      ]
    },
    "opens": [
      {
        "type": "recipe",
        "path": "Recipes/"
      }
    ]
  },
  "body": "import { useEffect, useRef, useState } from \"react\";\nimport { Button, Days, Empty, Field, List, Loading, Note, onOpen, Page, ready, vault, when } from \"parachute\";\n\ntype Recipe = { id: string; path: string; updatedAt: string | null; tags?: string[]; body?: string };\nconst nameOf = (r: Recipe) => r.path.replace(\"Recipes/\", \"\");\n\nexport default function RecipeCards() {\n  const [recipes, setRecipes] = useState<Recipe[] | null>(null);\n  const [open, setOpen] = useState<Recipe | null>(null);\n  const shown = useRef<HTMLElement>(null);\n  const load = () => vault.queryRecords({ pathPrefix: \"Recipes/\", tag: \"recipe\", includeBody: true }).then((rows: Recipe[]) => setRecipes(rows));\n  useEffect(() => {\n    ready().then(load);\n    return onOpen((o: { note: { id: string } }) => vault.getRecord(o.note.id).then(setOpen));\n  }, []);\n  // a recipe opened (or followed from a link) comes into view: below the list on a phone\n  useEffect(() => { if (open) shown.current?.scrollIntoView({ block: \"start\" }); }, [open]);\n  const add = async (name: string) => {\n    const made: Recipe = await vault.createRecord({ path: `Recipes/${name}`, body: `# ${name}\\n\\n## Ingredients\\n\\n## Steps\\n` });\n    await load();\n    setOpen(await vault.getRecord(made.id));\n  };\n  const follow = (target: string) => { const r = recipes?.find((x) => nameOf(x) === target || x.path === target); if (r) setOpen(r); };\n  return (\n    <Page title=\"Recipe cards\" wide onRefresh={load}>\n      <div className=\"pa-grid\">\n        <section>\n          <Days times={(recipes ?? []).map((r) => r.updatedAt)} label=\"changed, the last four weeks\" />\n          <Field label=\"New recipe\" placeholder=\"A name\" action=\"Add\" onAction={add} />\n          {recipes === null ? <Loading /> : recipes.length\n            ? <List label=\"Recipes\" rows={recipes.map((r) => ({ key: r.id, title: nameOf(r), aside: when.short(r.updatedAt), onPress: () => setOpen(r) }))} />\n            : <Empty>No recipes yet. Add one above, or ask your AI to.</Empty>}\n        </section>\n        {open && (\n          <section aria-label=\"Recipe\" ref={shown}>\n            <Button kind=\"quiet\" onClick={() => setOpen(null)}>Close</Button>\n            <Note body={open.body ?? \"\"} path={open.path} tags={open.tags} onLink={follow} />\n          </section>\n        )}\n      </div>\n    </Page>\n  );\n}\n"
}
```

The code in `body`, laid out:

```tsx
import { useEffect, useRef, useState } from "react";
import { Button, Days, Empty, Field, List, Loading, Note, onOpen, Page, ready, vault, when } from "parachute";

type Recipe = { id: string; path: string; updatedAt: string | null; tags?: string[]; body?: string };
const nameOf = (r: Recipe) => r.path.replace("Recipes/", "");

export default function RecipeCards() {
  const [recipes, setRecipes] = useState<Recipe[] | null>(null);
  const [open, setOpen] = useState<Recipe | null>(null);
  const shown = useRef<HTMLElement>(null);
  const load = () => vault.queryRecords({ pathPrefix: "Recipes/", tag: "recipe", includeBody: true }).then((rows: Recipe[]) => setRecipes(rows));
  useEffect(() => {
    ready().then(load);
    return onOpen((o: { note: { id: string } }) => vault.getRecord(o.note.id).then(setOpen));
  }, []);
  // a recipe opened (or followed from a link) comes into view: below the list on a phone
  useEffect(() => { if (open) shown.current?.scrollIntoView({ block: "start" }); }, [open]);
  const add = async (name: string) => {
    const made: Recipe = await vault.createRecord({ path: `Recipes/${name}`, body: `# ${name}\n\n## Ingredients\n\n## Steps\n` });
    await load();
    setOpen(await vault.getRecord(made.id));
  };
  const follow = (target: string) => { const r = recipes?.find((x) => nameOf(x) === target || x.path === target); if (r) setOpen(r); };
  return (
    <Page title="Recipe cards" wide onRefresh={load}>
      <div className="pa-grid">
        <section>
          <Days times={(recipes ?? []).map((r) => r.updatedAt)} label="changed, the last four weeks" />
          <Field label="New recipe" placeholder="A name" action="Add" onAction={add} />
          {recipes === null ? <Loading /> : recipes.length
            ? <List label="Recipes" rows={recipes.map((r) => ({ key: r.id, title: nameOf(r), aside: when.short(r.updatedAt), onPress: () => setOpen(r) }))} />
            : <Empty>No recipes yet. Add one above, or ask your AI to.</Empty>}
        </section>
        {open && (
          <section aria-label="Recipe" ref={shown}>
            <Button kind="quiet" onClick={() => setOpen(null)}>Close</Button>
            <Note body={open.body ?? ""} path={open.path} tags={open.tags} onLink={follow} />
          </section>
        )}
      </div>
    </Page>
  );
}
```

## A home applet

The applet the app opens on start, which the person or their agent chooses ([NAVIGATION.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/NAVIGATION.md)). Any
applet can be one; this one shows what changed lately across all the person's vaults, a day at a time, and their
pinned applets. It reads no folder of its own vault, so it has no `access`; it asks the app for the three things in
`fields.app`, and its card says so. Create it with `create-record`:

```json
{
  "path": "Applets/Home",
  "extension": "tsx",
  "tags": [
    "applet"
  ],
  "fields": {
    "applet": {
      "contract": 2,
      "id": "home",
      "name": "Home",
      "glyph": "⌂",
      "note": "what changed lately, and your pins"
    },
    "app": [
      "recent",
      "pins",
      "open"
    ]
  },
  "body": "import { useEffect, useState } from \"react\";\nimport { app, Days, Empty, List, Loading, Page, ready, when } from \"parachute\";\n\ntype Recent = { vaultName: string; title: string; updatedAt: string | null; href: string };\ntype Place = { name: string; glyph: string; href: string; home: boolean };\n\nexport default function Home() {\n  const [recent, setRecent] = useState<Recent[] | null>(null);\n  const [pins, setPins] = useState<Place[]>([]);\n  const load = () => Promise.all([app.recent({ limit: 40 }), app.pins()])\n    .then(([r, p]: [Recent[], Place[]]) => { setRecent(r); setPins(p.filter((x) => !x.home)); }, () => setRecent([]));\n  useEffect(() => { ready().then(load); }, []);\n  const days: { label: string; notes: Recent[] }[] = [];\n  for (const n of (recent ?? []).slice(0, 12)) {\n    const label = when.day(n.updatedAt) || \"Earlier\";\n    if (days.at(-1)?.label !== label) days.push({ label, notes: [] });\n    days.at(-1)!.notes.push(n);\n  }\n  const vaults = new Set((recent ?? []).map((n) => n.vaultName)).size;\n  return (\n    <Page kicker={when.date(new Date())} title=\"Lately\" wide onRefresh={load}>\n      {recent === null ? <Loading /> : <p>{`${recent.length} notes lately, in ${vaults} ${vaults === 1 ? \"vault\" : \"vaults\"}.`}</p>}\n        <Days times={(recent ?? []).map((n) => n.updatedAt)} days={14} label=\"the last two weeks\" />\n      <div className=\"pa-grid\">\n        <section aria-label=\"Lately\">\n          {days.map((d) => <List key={d.label} label={d.label} rows={d.notes.map((n) => ({ key: n.href, title: n.title, meta: n.vaultName, aside: when.time(n.updatedAt), onPress: () => app.open(n.href) }))} />)}\n          {recent !== null && !recent.length && <Empty>Nothing written yet.</Empty>}\n        </section>\n        {pins.length > 0 && <List label=\"Pinned\" rows={pins.map((p) => ({ key: p.href, title: p.name, glyph: p.glyph, onPress: () => app.open(p.href) }))} />}\n      </div>\n    </Page>\n  );\n}\n"
}
```

Then make it the first screen: set `start` in the open bundle's record (`Parachute/Bundles/<id>`,
[NAVIGATION.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/NAVIGATION.md#bundles)):

```json
"start": { "vault": "<the vault's name>", "applet": "Applets/Home" }
```

The next time the app starts, it opens on Home and shows its card; once the person taps Allow, it opens there by itself.
They can also choose it in Settings → **Your bar** → **Opens on** (it lists the applets on the bar), or long-press it in Applets
and tap **Open on start**, and pin it first on the bar.

Two home applets ship with the app, in `applets/`: `home` (the starting layout's starter: a line into `Inbox/`, the
newest notes, the pins) and `today` (for a person with rooms and a journal: what wants you in your rooms (an open ask, or
a line that names you since you last read or wrote there, by the read state Rooms keeps), the latest from one key,
today's journal and a line for it; it reads again each time it is shown; `--set relay=… --set uni=<hex key>`). `app.open` also takes an applet
at a room, `/v/<vault>/a/<applet>?room=<id>[&event=<id>]`: the applet hears it as its launch (`onLaunch`), as from a
notification's tap. The installer fills a quoted `"{{name}}"` in an applet's code from `--set` (`applets/record.ts`), so
such a value is part of the code the person approves.

The code in `body`, laid out:

```tsx
import { useEffect, useState } from "react";
import { app, Days, Empty, List, Loading, Page, ready, when } from "parachute";

type Recent = { vaultName: string; title: string; updatedAt: string | null; href: string };
type Place = { name: string; glyph: string; href: string; home: boolean };

export default function Home() {
  const [recent, setRecent] = useState<Recent[] | null>(null);
  const [pins, setPins] = useState<Place[]>([]);
  const load = () => Promise.all([app.recent({ limit: 40 }), app.pins()])
    .then(([r, p]: [Recent[], Place[]]) => { setRecent(r); setPins(p.filter((x) => !x.home)); }, () => setRecent([]));
  useEffect(() => { ready().then(load); }, []);
  const days: { label: string; notes: Recent[] }[] = [];
  for (const n of (recent ?? []).slice(0, 12)) {
    const label = when.day(n.updatedAt) || "Earlier";
    if (days.at(-1)?.label !== label) days.push({ label, notes: [] });
    days.at(-1)!.notes.push(n);
  }
  const vaults = new Set((recent ?? []).map((n) => n.vaultName)).size;
  return (
    <Page kicker={when.date(new Date())} title="Lately" wide onRefresh={load}>
      {recent === null ? <Loading /> : <p>{`${recent.length} notes lately, in ${vaults} ${vaults === 1 ? "vault" : "vaults"}.`}</p>}
        <Days times={(recent ?? []).map((n) => n.updatedAt)} days={14} label="the last two weeks" />
      <div className="pa-grid">
        <section aria-label="Lately">
          {days.map((d) => <List key={d.label} label={d.label} rows={d.notes.map((n) => ({ key: n.href, title: n.title, meta: n.vaultName, aside: when.time(n.updatedAt), onPress: () => app.open(n.href) }))} />)}
          {recent !== null && !recent.length && <Empty>Nothing written yet.</Empty>}
        </section>
        {pins.length > 0 && <List label="Pinned" rows={pins.map((p) => ({ key: p.href, title: p.name, glyph: p.glyph, onPress: () => app.open(p.href) }))} />}
      </div>
    </Page>
  );
}
```

## An applet for an area

A page for one area of your life (the garden, a client, a class) where you talk with Uni about it beside its notes:
the area's room on the relay, and its folder in the vault. Two columns on a wide screen, the room kept in view; one
column on a phone (the area's note, the room, then the other notes). `applets/area.tsx` and `applets/area.json` in this
repository are the worked example; `e2e/area.spec.ts` runs it against a real relay.

### What it declares

The record for the area Garden. `<…>` are the values for this person: the relay, Garden's room (its NIP-29 id) and
Uni's key (hex). The body is `applets/area.tsx`, unchanged for every area.

```json
{
  "path": "Applets/Garden",
  "extension": "tsx",
  "tags": ["applet"],
  "fields": {
    "applet": {
      "contract": 2, "id": "garden", "name": "Garden", "glyph": "❦",
      "note": "the Garden room, to talk with Uni there, beside the area's notes",
      "access": [{ "vault": "here", "allow": [{ "path": "Areas/Garden/", "verbs": ["read"] }] }],
      "reach": ["voice"]
    },
    "app": ["links", "save", "attach", "storage"],
    "services": [{
      "id": "rooms", "kind": "nostr-relay", "url": "<wss://relay.example>",
      "publish": [9, 7, 5, 40003, 20002], "media": true,
      "rooms": [{ "id": "<Garden's room>", "name": "Garden" }],
      "approvals": { "from": ["<Uni's key>"] },
      "notify": { "mentions": true, "from": ["<Uni's key>"] }
    }]
  }
}
```

- **One folder, to read.** The notes are `Areas/Garden/`; the area's own note, shown first, is the one in it named for
  the area (`Areas/Garden/Garden`). A rule is a folder, so a note at `Areas/Garden` beside the folder isn't in it.
- **One room.** `rooms` keeps every post, read and reaction to Garden's room: a filter without its `#h` is refused, and
  so is an event for another room. Media on the relay's server and private notes aren't limited to it, and the card
  says so.
- **Uni.** `approvals` lets Uni's cards in that room be answered here (high risk: the card says so); `notify` tells you
  of a mention, and of every message from Uni, while Parachute is closed. The room reads which key is Uni's from these.
- **What the room uses.** `links`, `save`, `attach`, `storage` (drafts) and `reach: [voice]` are what the Room
  component asks of the app. Leave one out and only that one thing stops working.

### The room is a component

```tsx
import Room from "component:room";
// …
<Room service="rooms" room={roomId} name="Garden" />
```

`Components/Room` (`applets/room.json`, tagged `component`, id `room`) must be in the same vault; it runs inside the
applet's own frame, with its services and nothing more, so the scope above holds for it. The Rooms applet imports the
same component, so a room looks and works the same in both. Its props: `service` (the relay service's id), `room`,
`name` (shown until the relay's own name comes), `at` (a message to open at, marked), and, for a list like Rooms,
`readAt`, `onRead` and `onBack`. `applets/area.tsx` reads the room and the folder from `ready()` (`services`, `access`):
the page keeps nothing of its own that could drift from its card.

### What the card says

The card's face says it short, by what it means to a person (one line per server, the approval key on its own line,
the small asks on one "Also" line: [design/PERMISSIONS.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/design/PERMISSIONS.md)). Under **Show details**, each line
in the app's own words, from the declaration:

> Read notes outside its own folder, in Areas/Garden/ ·
> With your everyday key: post as you only in «Garden» (3f2a1b…), named by the applet there: messages, reactions, edits
> of your messages and typing · It reads only those rooms there; files and private notes there aren't limited to them ·
> **High risk.** With your approval key: answer approval cards and secret requests there from Uni … ·
> Tell you about messages only in «Garden» (3f2a1b…), named by the applet there that name you, and every message from
> Uni, even when Parachute is closed · Includes «Room», a component from this vault: its code runs inside this applet

with the lines for links, files, drafts and the microphone. «Garden» is the applet's word for the room; the id beside
it is what is enforced.

### Another area

Each area is its own applet record, with its own card: the same code, other values. With the installer:

```sh
node scripts/install-applets.ts --hub https://hub.example --vault home --token-file ~/token --applet area \
  --set relay=wss://relay.example --set uni=<Uni's key, hex> \
  --set area=Kitchen --set area_id=kitchen --set area_room=<the Kitchen room's id> [--apply]
```

It puts `Components/Room` in first if the vault doesn't have it, then `Applets/Kitchen`. When `area.tsx` or `room.tsx`
changes, run it again once per area; each area's card asks again. By an agent, it is two `create-record` calls: the component once per vault
(`applets/room.json`'s fields, `applets/room.tsx` as the body), then the applet (the record above with the Kitchen's
values, `applets/area.tsx` as the body). The room must exist on the relay with the person in it; the folder may be
empty, and the page says what to write first.

## What the person sees

1. The applet shows in Applets, beside its name and glyph.
2. The first time they open it, a card says what it asks for ("Read and add notes in Recipes/", "Open recipe notes in
   Recipes/ when you tap one"). Nothing runs until they tap **Allow**.
3. The app turns the TSX into JavaScript the first time that version is opened (before the card), and keeps it.
4. When you change the code or what it asks for, the card shows again before the new version runs (on Parachute Cloud a
   change of code alone, in an applet that reaches only its own vault, runs at once with a quiet line instead).

If the code doesn't compile, the app says so, with the reason, and runs nothing. If it imports something the app doesn't
provide, or throws while starting, the applet shows one line saying why.

## Changing one of Parachute's own

Vault, Journal, Capture, Recorder and Home are Parachute's, and their code is the app's: an AI can't edit them in place. When a
person asks you to change Parachute's Vault (or Journal, Capture, Recorder, Home), ask them to tap **Make it mine** (on the applet's ⋯
menu, or its row in Applets). That writes a copy of their own, `Applets/<Name>` in the home vault. Change that copy.
Vault is a folder (its main record and its own files, `Applets/Vault/helpers`, `…/sharing`, `…/styles` …): the copy
is too, so change the file that holds what you're changing, as for any [applet of several files](#an-applet-of-several-files).

The copy's record carries `copied_from`, in its fields, beside `applet`:

```json
"copied_from": { "publisher": "https://parachute.computer/applets/", "applet": "vault", "version": 5, "at": "2026-11-30T09:00:00Z" }
```

Leave it as it is. While the copy's code, its files and its fields (all but `copied_from`) are exactly what the app ships, it runs as
Parachute's own, with no card. Your first change makes it an ordinary applet, so its card asks once, as for any applet
you write; allowed, it runs. It stops following Parachute's updates: when Parachute's is newer, Applets says so, with
**Go back**, which puts Parachute's on the bar again and leaves the copy where it is. A record that says `copied_from` but
isn't Parachute's code gains nothing from it: it is an ordinary applet and its card asks
([design/PARACHUTE-SOURCE.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/design/PARACHUTE-SOURCE.md#make-it-mine)).

To change the screens around the notes instead (the list, a vault, a note), see
[CHANGE-YOUR-FRAME.md](https://github.com/ParachuteComputer/parachute/blob/f09dfb3373334e4c4d10677d285521ff70918aca/docs/CHANGE-YOUR-FRAME.md).

---

For people: https://parachute.computer/docs/build/reference/applet-examples/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: copied by scripts/docs-sync.mjs from ParachuteComputer/parachute docs/WRITE-AN-APPLET.md at f09dfb3

