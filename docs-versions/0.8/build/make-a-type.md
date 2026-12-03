# Make a type

> A type names a kind of record and its fields. Make one before you write records of a new kind.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/build/make-a-type.md

A **type** is a kind of record: `book`, `meeting`, `recipe`. It has a description and fields. A record has any number of types (usually one), plus any number of **tags** (plain labels, no fields).

Your AI makes types with the tools below. Ask it, say, "Make a book type with author, status and finished", or run the calls yourself; this page shows what they do.

## First, look

```json
list-types {}
```

Every type and tag, with counts. `list-types { "name": "book" }` gives one with its fields. Reuse a type that fits; make a new one when none does. Don't stretch the nearest one.

## Make it

```json
manage-types {
  "tag": "book",
  "description": "A book I am reading or have read",
  "fields": {
    "author": { "type": "string" },
    "status": { "type": "string", "enum": ["want to read", "reading", "read"], "default": "want to read", "indexed": true },
    "finished": { "type": "date" }
  }
}
```

- `tag` is the type's name, lower case. A `/` in a name (`media/film`) only groups it; `parent_names` (below) is what makes a subtype.
- `fields`: each has a `type` (`string`, `number`, `integer`, `boolean`, `date`, `reference`, `array`, `object`), and may have `enum`, `default` and `indexed`.
- Name fields plainly, in lower case: `author`, `status`, `due`. The app shows them as column headings. A field with an `enum` becomes a list the person picks from. One name is one kind of value across the vault (two types can each have a `status` with its own values); more in [Shape a vault](https://parachute.computer/docs/v/0.8/build/shape-a-vault.md).
- `indexed: true` makes queries on that field fast. Index the fields you filter by.
- Checks are advice by default: a record that breaks one is still written, and its `validation_status` says what's wrong. Add `"strict": true` to a field to refuse such writes.
- `parent_names: ["media"]` makes `book` a subtype of `media`: a query for `media` finds books.

With a connection that can write, `manage-types`:

- makes a type nobody has defined yet;
- grows any type: a new field, more values in an `enum` (send the field's whole definition, every old value kept), a description it lacks;
- makes a tag the vault already uses into a type: `"kind": "type"`, no fields in that call.

Anything that can lose something needs admin: changing or removing a field, changing its kind, dropping a value from a list, and the actions below. So does `manage-types` at the one address for all vaults (`https://<server>/mcp`): use the vault's own address. It also renames (`action: "rename"`), merges and deletes types, drops unused indexes (`prune`) and changes a field's values (`migrate`); `prune` and `migrate` are dry runs until you pass `"apply": true`.

**Fields that bind records**

A field that binds records (`required`, `strict`, a `default`, or a new index) only goes on a type that connection made, whose records are all its own; `published` never.

## Then write records of it

```json
create-record { "path": "Books/Piranesi", "types": ["book"], "fields": { "author": "Susanna Clarke" } }
```

`status` comes back as `want to read`, the default. Next: [Write records](https://parachute.computer/docs/v/0.8/build/write-records.md).

## If you skip this step

A record written with a type that declares no fields yet declares the fields it carries, each kind read off its value: text, number, date (`YYYY-MM-DD`) or yes/no. The reply says what was declared. A list of values isn't guessed: declare a status's `enum` yourself. The first record sets each kind for the whole vault, so write `"rating": 4`, not `"4 stars"`. With write access you can add fields later, not change a kind: a connection with admin converts the values and changes it (`manage-types { "action": "migrate" }`, then the update).

*On a 0.8 server:* `manage-types` is `update-tag` (the same `tag`, `description`, `fields`, `parent_names`), `list-types` is `list-tags`, and `create-record` is `create-note` (types go in `tags`, fields in `metadata`).

---

For people: https://parachute.computer/docs/build/make-a-type/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute-core next (T-476, 11-30): manage-types, list-types, create-record; core/src/type-write.ts (what write may do), core/src/type-declare.ts (fields a new type takes from its records)

