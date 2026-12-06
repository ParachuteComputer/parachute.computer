---
title: "How it works"
summary: "One reading tracker, followed through every layer, from the vault to the screen."
door: build
order: 1
checked: "a run on a parachute-core 0.9.0-pre.1 hub (manage-types, create-record, query-records, POST /api/notes); parachute docs/WRITE-AN-APPLET.md, docs/NAVIGATION.md, src/applet/modules/vault.ts (createRecord and updateRecord with types and fields, next at ee22ec4); manage-types `name`: parachute-core pull request #230 (on next, carried by Parachute Cloud), 2026-12-06"
---

One reading list, followed from your ask to your screen: what your AI writes into your vault at each step, and what
the app checks. The pieces themselves, in one picture: [how it fits together](/docs/use/how-it-fits/).

| Step | In the reading list |
|---|---|
| **A type** | `book`, with an author and a status. |
| **Records** | Your books, under `Books/`. |
| **An applet** | `Applets/Reading`: the books by shelf, a line to add one, and a tap that marks one read. |
| **The bundle** | Reading pinned on your bar. |

Your AI writes all four over its connector. You press **Allow** once.

## 1. The type

Your AI asks the vault what types it has (`list-types`), finds no `book`, and makes one:

```json
manage-types { "name": "book", "description": "A book I am reading or have read",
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
import { Empty, Field, List, Loading, Page, ready, toast, vault } from "parachute";
// … the rest is in Make an applet
```

The manifest asks to **read, add and change** in `Books/` and to **open** `book` records there. The applet adds a book with the type `book` and `status: want to read` (`vault.createRecord`), and a tap moves it to *Read* by changing that field (`vault.updateRecord`), the same field your AI reads.

## 4. The bundle and the card

Your AI pins Reading on the bar by writing the bundle record. The next time you open Reading, the app shows its card: *Read, add and change notes in Books/. Open book notes in Books/ when you tap one.* You press **Allow**; the app signs that yes with your key, and your other devices run the same code without asking again.

## Where each part is checked

- The vault checks types and fields, and who may read and write (the connection's scope).
- The app checks the applet: its manifest (an unknown key refuses the whole applet), every call against its folders, its code's hash against the signed approval.
- Nobody but you makes code run.

## What an applet can't do, and who does it instead

An applet never deletes, and writes only in the folders on its card. It writes a record's body and fields there, and
only the types its card opens in that folder (`fields.opens`): a tap moves a book to *Read*, and your AI reads the same
`status`. Deleting a book is your AI's (`delete-record`) or yours, in Vault.
