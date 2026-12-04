# Your first applet

> A reading list in your Parachute app, from one ask to your AI: what to ask, what to check on its card, and how to change it.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/first-applet.md

An applet is a small screen in your Parachute app. Its code is a record in your vault, so there is nothing to install
or build: your AI writes the record, and the app runs it once you allow it
([how it fits together](https://parachute.computer/docs/v/0.8/use/how-it-fits.md)).

You need a vault, your AI connected with **Read & write** ([five-minute guide](https://parachute.computer/docs/v/0.8/use/start.md)), and the Parachute app
open (in your browser at my.parachute.computer).

## 1. Ask for it

Say to your AI:

> Make me a Parachute applet called Reading list: my books from Books/, grouped by shelf (want to read, reading, read),
> a box to add a book, and a tap on a book to mark it read. Use my book type if I have one.

Your AI reads how in these docs, makes a *book* type if your vault has none (or add the
[Reading list pack](https://parachute.computer/docs/v/0.8/build/packs/reading.md) first: Vault, your vault, **Add a pack**), and saves the applet. It
gives you a link.

Today's app lets an applet change only a record's text, so the tap to mark a book read says to ask your AI instead
("mark Piranesi read"). From the app's next release the tap does it.

## 2. Read its card, then Allow

Open the link, or **Applets** in the app, where it is marked **New**. Before it runs, the app shows its card: what it
asks for, in words. This one should ask to read, add and change notes in Books/, and nothing else.

Press **Allow** and it runs. A new applet sits on your bar by itself; pin it to keep it there, or say **Not now**
([your bar](https://parachute.computer/docs/v/0.8/use/your-home.md)).

A card that asks for more than the applet needs (every folder, a server, your files) is your cue to say **Not now** and
ask your AI why. [What Allow means](https://parachute.computer/docs/v/0.8/use/allowing-applets.md).

## 3. Change it

Ask in plain words: "In Reading list, show the author under each title." Your AI saves the new code, and the app asks
you again before it runs changed code. Read the card, press **Allow**.


**Write it yourself: the record, laid out**

An applet is one record: at `Applets/<Name>`, with the extension `tsx` and the tag `applet`. Its card is in
`fields.applet`, and its code, React with the app's kit (`parachute`), is the record's text. This one uses the shelves
of the [Reading list pack](https://parachute.computer/docs/v/0.8/build/packs/reading.md); if your *book* type has other words, change `SHELVES` and
`READ`.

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
  const load = () => vault.queryRecords({ pathPrefix: "Books/", tag: "book", includeFields: true }).then(setBooks);
  useEffect(() => { ready().then(load); }, []);
  const add = async (title: string) => {
    await vault.createRecord({ path: `Books/${title}`, body: "" });
    await load();
  };
  const markRead = async (b: Book) => {
    // today's app refuses a write with fields (bad_params): say so rather than doing nothing
    try { await vault.updateRecord(b.id, { if_updated_at: b.updatedAt, fields: { status: READ } }); }
    catch { toast("Couldn't mark it read here. Ask your AI to.", { error: true }); }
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

Save it with your AI (`create-record`, the whole of it) or from a script ([the REST API](https://parachute.computer/docs/v/0.8/build/scripts.md)). Every
key the record may hold: [the whole recipe](https://parachute.computer/docs/v/0.8/build/make-an-applet.md). The parts: [components](https://parachute.computer/docs/v/0.8/build/components.md).

Next: [make it feel good](https://parachute.computer/docs/v/0.8/build/make-it-feel-good.md), [connect an applet to other services](https://parachute.computer/docs/v/0.8/build/other-services.md),
or copy from [three applets](https://parachute.computer/docs/v/0.8/build/applet-examples.md).

---

For people: https://parachute.computer/docs/build/first-applet/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute (the app) next 2026-12-02: docs/WRITE-AN-APPLET.md (records, the card, vault.updateRecord with fields), src/applet/manifest.ts, opens.ts, code.ts and kit/conformance.ts (the record below passes them); this site's make-an-applet and packs/reading pages, 2026-12-02

