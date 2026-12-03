# How it works

> One reading tracker, followed through every layer, from the vault to the screen.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/how-it-works.md

One reading list, followed from your ask to your screen: what your AI writes into your vault at each step, and what
the app checks. The pieces themselves, in one picture: [how it fits together](https://parachute.computer/docs/v/0.8/use/how-it-fits.md).

| Step | In the reading list |
|---|---|
| **A type** | `book`, with an author and a status. |
| **Records** | Your books, under `Books/`. |
| **An applet** | `Applets/Reading`: the books by shelf, and a line to add one. |
| **The bundle** | Reading pinned on your bar. |

Your AI writes all four over its connector. You press **Allow** once.

## 1. The type

Your AI asks the vault what types it has (`list-types`), finds no `book`, and makes one:

```json
manage-types { "tag": "book", "description": "A book I am reading or have read",
  "fields": { "author": { "type": "string" },
              "status": { "type": "string", "enum": ["want to read", "reading", "read"], "default": "want to read", "indexed": true } } }
```

## 2. Records

```json
create-record { "path": "Books/The Overstory", "types": ["book"],
  "fields": { "author": "Richard Powers", "status": "reading" }, "body": "Started on the train." }
```

`query-records { "type": "book", "fields": { "status": { "eq": "reading" } } }` finds it again. The record is plain markdown with its fields; it exports as a file.

## 3. The applet

One record, tagged `applet`. Its fields are the manifest (what it may do); its body is the code, one TSX module on the app's kit:

```tsx
import { useEffect, useState } from "react";
import { Empty, Field, List, Loading, Page, ready, vault } from "parachute";
// … the rest is in Make an applet
```

The manifest asks to **read and add** in `Books/` and to **open** `book` records there. A book the applet adds gets the type `book`, and the type's default fills `status: want to read`.

## 4. The bundle and the card

Your AI pins Reading on the bar by writing the bundle record. The next time you open Reading, the app shows its card: *Read and add notes in Books/. Open book notes in Books/ when you tap one.* You press **Allow**; the app signs that yes with your key, and your other devices run the same code without asking again.

## Where each part is checked

- The vault checks types and fields, and who may read and write (the connection's scope).
- The app checks the applet: its manifest (an unknown key refuses the whole applet), every call against its folders, its code's hash against the signed approval.
- Nobody but you makes code run.

## What an applet can't do, and who does it instead

An applet never deletes, and writes only in the folders on its card. In today's app it writes **only a record's body**,
never fields, types or tags: so your AI moves a book to *Read* (`update-record` with `"fields": {"status": "read"}`).

From the app's next release: an applet changes fields, types and tags too (`vault.updateRecord`,
[the kit](https://parachute.computer/docs/v/0.8/build/reference/kit.md)), so a tap can move the book.

---

For people: https://parachute.computer/docs/build/how-it-works/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: a run on a parachute-core 0.9.0-pre.1 hub (manage-types, create-record, query-records, POST /api/notes); parachute docs/WRITE-AN-APPLET.md, docs/NAVIGATION.md, src/applet/modules/vault.ts

