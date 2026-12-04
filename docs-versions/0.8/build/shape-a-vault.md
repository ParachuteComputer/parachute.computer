# Shape a vault

> What a good record looks like, and when to make a type, a field, a folder, a tag or a link. For you filing things by hand, and for your AI filing them for you.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/shape-a-vault.md

Your vault holds your records: one note per thing, each with a few facts on it ([how it fits together](https://parachute.computer/docs/v/0.8/use/how-it-fits.md)). It takes any shape. These are the choices that kept vaults easy to use a week later, when another chat, another AI or your own app came back to them. Your AI follows them when it files for you; you can follow them by hand.

First of all: when you tell your AI something to keep, it writes it down in the same turn. A kind reply with nothing saved was the most common way a vault failed.

## A record

One record per thing: a book, a person, a session, a day of a journal.

```json
create-record { "path": "Books/Piranesi", "types": ["book"],
  "fields": { "author": "Susanna Clarke", "status": "finished", "rating": 5 },
  "body": "Loved it. The house, the tides, the statues." }
```

- **Path**, always: `Folder/Title`. The folder is the kind in the plural (`Books/`, `People/`). The title is what you call it. A dated thing starts with its date: `Journal/2026-11-02`, `Sessions/2026-11-02 Dana Whitlock`. A record with no path has no name in the app.
- **Type**: what it is, usually one per record, a short singular word (`book`). The app lists records by type and shows the type's name as a heading.
- **Fields**: the facts you will filter, sort, count or tick: a status, a date, a number, who. Plain lower-case names (`author`, `status`, `due`): the app shows them as column headings. Dates as `YYYY-MM-DD`, numbers as numbers.
- **Body**: what you said, in your words, even where a field says it too.

## When to make what

- **A type** when there will be several things of one kind with the same facts: the second book. Not for a one-off (a wifi password, a paint colour, an idea): that is a plain record with a clear path.
- **A field** when the fact will recur and you will filter or sort by it. A detail of one record goes in the body.
- **A record of its own** when something happens at a time (a session, a visit, a workout) or has a state of its own (a task that gets done). Not for a line you would never look up alone.
- **A folder** to hold one kind of thing, or the plain records on one subject (`Home/`). Not to say again what a field says (`Books/Read/`).
- **A tag** for a mark that cuts across kinds: `pinned`, `to-review`. Not the type or the folder again (`reading` on every book).
- **A link** when one record is about another: a session and its client, a task and its project. Not for a name mentioned once in passing.

Declare a type before its first record when you can ([Make a type](https://parachute.computer/docs/v/0.8/build/make-a-type.md)), with its fields. A field with a few fixed values takes an `enum`: the app then gives you a list to pick from instead of a box to type in, and a second chat can't spell `done` three ways. If you don't, the first record declares the fields it carries, each kind read off its value: so write `"rating": 5`, not `"5 stars"`.

## Keeping it in shape

- **Look before you add.** `list-types { "include_schema": true }`, and read a record or two of the kind. Reuse the type and its fields as they are. Never a second type for the same kind of thing (`todo` beside `task`), or a second field for the same fact (`due_date` beside `due`).
- **One list per kind of thing.** Not a checklist note and a set of records for the same tasks: they drift apart.
- **Write only what you said.** Your AI adds no tasks, dates or details you didn't give. A later chat reads everything in a record as yours.
- **Field kinds agree across the vault.** `rating` is a number everywhere or text everywhere, and indexed everywhere or nowhere; the vault refuses a second kind and names the type that has the first. Two types can each have a `status` with its own values.
- **When you change your mind, change what is there**: rename the type or the field, move the records. A parallel structure beside the old one is how a vault gets messy. Renames and merges need a connection that can manage the vault; adding a field, or a value to a status list, doesn't: grow the type in place.
- **`doctor`** lists names one letter apart and fields holding two kinds of value. Your AI runs it when you ask it to tidy.

## What the person sees

In the app a type is a table: one row per record, a column per field, the record's body beside it. You never need the words type, field or tag from your AI. "I'll keep each book as its own note, with author, status and rating" says it.

*On a 0.8 server:* `create-record` is `create-note`, `manage-types` is `update-tag`, `list-types` is `list-tags`; a record's `body` is `content` and its `fields` are `metadata`; types go in `tags`.

---

For people: https://parachute.computer/docs/build/shape-a-vault/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute-core next (create-record, manage-types, list-types, doctor); simulated on throwaway vaults (parachute-core contracts/evals/shape); core/src/type-write.ts and type-declare.ts (T-476, 11-30)

