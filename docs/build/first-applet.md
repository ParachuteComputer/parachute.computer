---
title: "Your first applet"
nav: "Your first applet"
summary: "A reading list in your Parachute app, from one ask to your AI: what to ask, what to check on its card, and how to change it."
door: build
order: 0.5
checked: "parachute (the app) next 2026-12-06 (ee22ec4): docs/WRITE-AN-APPLET.md (records, the card, vault.updateRecord with fields), src/applet/manifest.ts, opens.ts, code.ts and kit/conformance.ts (the record below passes them); this site's make-an-applet and packs/reading pages, 2026-12-06"
---

An applet is a small screen in your Parachute app. Its code is a record in your vault, so there is nothing to install
or build: your AI writes the record, and the app runs it once you allow it
([how it fits together](/docs/use/how-it-fits/)).

You need a vault, your AI connected with **Read & write** ([five-minute guide](/docs/use/start/)), and the Parachute app
open (in your browser at my.parachute.computer).

## 1. Ask for it

Say to your AI:

> Make me a Parachute applet called Reading list: my books from Books/, grouped by shelf (want to read, reading, read),
> a box to add a book, and a tap on a book to mark it read. Use my book type if I have one.

Your AI reads how in these docs, makes a *book* type if your vault has none (or add the
[Reading list pack](/docs/build/packs/reading/) first: Vault, your vault, **Add a pack**), and saves the applet. It
gives you a link.

## 2. Read its card, then Allow

Open the link, or **Applets** in the app, where it is marked **New**. Before it runs, the app shows its card: what it
asks for, in words. This one should ask to read, add and change notes in Books/, and nothing else.

Press **Allow** and it runs. A new applet sits on your bar by itself; pin it to keep it there, or say **Not now**
([your bar](/docs/use/your-home/)).

A card that asks for more than the applet needs (every folder, a server, your files) is your cue to say **Not now** and
ask your AI why. [What Allow means](/docs/use/allowing-applets/).

## 3. Change it

Ask in plain words: "In Reading list, show the author under each title." Your AI saves the new code, and the app asks
you again before it runs changed code. Read the card, press **Allow**.


<details>
<summary>Write it yourself: the record, laid out</summary>

An applet is one record: at `Applets/<Name>`, with the extension `tsx` and the tag `applet`. Its card is in
`fields.applet`, and its code, React with the app's kit (`parachute`), is the record's text. This one uses the shelves
of the [Reading list pack](/docs/build/packs/reading/); if your *book* type has other words, change `SHELVES` and
`READ`. A book it adds gets the type `book` (`types`), which its `opens` names for `Books/`; marking one read changes the
`status` field, which takes `update` in its `access`.

```json
{
  "path": "Applets/Reading list",
  "extension": "tsx",
  "tags": ["applet"],
  "fields": {
    "applet": {
      "contract": 2, "id": "reading-list", "name": "Reading list", "glyph": "❧", "note": "your books, by shelf",
      "access": [{ "vault": "here", "allow": [{ "path": "Books/", "verbs": ["read", "create", "update"] }] }]
    },
    "opens": [{ "type": "book", "path": "Books/" }]
  },
  "body": "the code below"
}
```

```tsx
import { useEffect, useState } from "react";
import { Empty, Field, List, Loading, Page, ready, toast, vault } from "parachute";

type Book = { id: string; path: string; updatedAt: string; fields?: { author?: string; status?: string } };
const READ = "read";
const SHELVES = [["reading", "Reading"], ["want to read", "Want to read"], [READ, "Read"]];

export default function ReadingList() {
  const [books, setBooks] = useState<Book[] | null>(null);
  const load = () => vault.queryRecords({ pathPrefix: "Books/", type: "book", includeFields: true }).then(setBooks);
  useEffect(() => { ready().then(load); }, []);
  const add = async (title: string) => {
    await vault.createRecord({ path: `Books/${title}`, body: "", types: ["book"], fields: { status: "want to read" } });
    await load();
  };
  const markRead = async (b: Book) => {
    // refused when the book changed since the list was read (409): say so, and read the list again
    try { await vault.updateRecord(b.id, { if_updated_at: b.updatedAt, fields: { status: READ } }); }
    catch { toast("Couldn't mark it read. Try again.", { error: true }); }
    await load();
  };
  const title = (b: Book) => b.path.replace("Books/", "");
  return (
    <Page title="Reading list" onRefresh={load}>
      <Field label="Add a book" placeholder="A title" action="Add" onAction={add} />
      {books === null ? <Loading /> : books.length === 0 ? <Empty>No books yet. Add one above, or ask your AI.</Empty>
        : SHELVES.map(([status, label]) => {
            const shelf = books.filter((b) => (b.fields?.status ?? "want to read") === status);
            return shelf.length ? <List key={status} label={label} rows={shelf.map((b) => ({
              key: b.id, title: title(b), meta: b.fields?.author,
              check: status === READ, onPress: status === READ ? undefined : () => markRead(b),
            }))} /> : null;
          })}
    </Page>
  );
}
```

Save it with your AI (`create-record`, the whole of it) or from a script ([the REST API](/docs/build/scripts/)). Every
key the record may hold: [the whole recipe](/docs/build/make-an-applet/). The parts: [components](/docs/build/components/).

</details>

Next: [make it feel good](/docs/build/make-it-feel-good/), [connect an applet to other services](/docs/build/other-services/),
or copy from [three applets](/docs/build/applet-examples/).
