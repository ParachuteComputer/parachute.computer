---
title: "Shape a vault"
summary: "What a good record looks like, and when to make a type, a field, a folder, a tag or a link. For an AI filing things for someone, and for a person doing it by hand."
door: build
order: 1.5
checked: "parachute-core next (create-record, manage-types, list-types, the connect-time brief, the Getting Started note); simulated across Claude models, a local model and claude.ai on throwaway vaults (parachute-core contracts/evals/shape)"
---

*On a 0.8 server (Parachute Cloud today):* `create-record` is `create-note`, `manage-types` is `update-tag`, a record's `body` is `content` and its `fields` are `metadata`.

A vault takes any shape. These are the choices that kept vaults easy to use a week later, when another chat, another AI or the person's own app came back to them.

First of all: when the person tells you something to keep, write it down in the same turn. A kind reply with nothing saved was the most common way a vault failed.

## A record

One record per thing: a book, a person, a session, a day of a journal.

```json
create-record { "path": "Books/Piranesi", "types": ["book"],
  "fields": { "author": "Susanna Clarke", "status": "finished", "rating": 5 },
  "body": "Loved it. The house, the tides, the statues." }
```

- **Path**, always: `Folder/Title`. The folder is the kind in the plural (`Books/`, `People/`). The title is what the person calls it. A dated thing starts with its date: `Journal/2026-11-02`, `Sessions/2026-11-02 Dana Whitlock`. A record with no path has no name in the app.
- **Type**: what it is, one per record, a short singular word (`book`). The app lists records by type and shows the type's name as a heading.
- **Fields**: the facts someone will filter, sort, count or tick: a status, a date, a number, who. Plain lower-case names (`author`, `status`, `due`): the app shows them as column headings. Dates as `YYYY-MM-DD`, numbers as numbers.
- **Body**: the rest, in the person's words. Don't repeat the fields or the title in it.

## When to make what

| Make | When | Not when |
|---|---|---|
| A **type** | there will be several things of one kind with the same facts (the second book) | a one-off: a wifi password, a paint colour, an idea. That is a plain record with a clear path |
| A **field** | the fact will recur and someone will filter or sort by it | a detail of one record: put it in the body |
| A **record of its own** | something happens at a time (a session, a visit, a workout), or has a state of its own (a task that gets done) | a line you could add to the thing it is about, and never look up alone |
| A **folder** | to hold one kind of thing, or the plain records on one subject (`Home/`) | to say something the type already says twice (`Books/Fiction/Read/`) |
| A **tag** | a mark that cuts across kinds: `pinned`, `to-review` | the type or the folder again (`reading` on every book) |
| A **link** | one record is about another: a session and its client, a task and its project | a name mentioned once in passing |

Declare a type before its first record ([Make a type](/docs/build/make-a-type/)), with its fields. A field with a few fixed values takes an `enum`: the app then gives the person a list to pick from instead of a box to type in, and a second chat can't spell `done` three ways.

## Keeping it in shape

- **Look before you add.** `list-types { "include_schema": true }`, and read a record or two of the kind. Reuse the type and its fields as they are. Never a second type for the same kind of thing (`todo` beside `task`), or a second field for the same fact (`due_date` beside `due`).
- **One list per kind of thing.** Not a checklist note and a set of records for the same tasks: they drift apart.
- **Write what the person said.** No tasks, dates or details they didn't give. A later chat reads everything in a record as theirs.
- **Field kinds agree across the vault.** `rating` is a number everywhere or text everywhere; the vault refuses a second kind and names the type that has the first. Two types can each have a `status` with its own values.
- **When the person changes their mind, change what is there**: rename the type or the field, move the records. A parallel structure beside the old one is how a vault gets messy. Renames and merges need a connection that can manage the vault.
- **`doctor`** lists names one letter apart and fields holding two kinds of value. Run it when asked to tidy.

## What the person sees

In the app a type is a table: one row per record, a column per field, the record's body beside it. The person never needs the words type, field or tag from their AI. "I'll keep each book as its own note, with author, status and rating" says it.
