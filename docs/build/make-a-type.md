---
title: "Make a type"
summary: "A type names a kind of record and its fields. Make one before you write records of a new kind."
door: build
order: 2
checked: "parachute-core next at 9016a6b (pull request #230, T-581, 12-05; on Parachute Cloud since its rc.268): manage-types, list-types, create-record; packages/vault/docs/contracts/write-defines-types.md and core/src/type-write.ts (what write may do), core/src/type-declare.ts (fields a new type takes from its records)"
---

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
  "name": "book",
  "description": "A book I am reading or have read",
  "fields": {
    "author": { "type": "string" },
    "status": { "type": "string", "enum": ["want to read", "reading", "read"], "default": "want to read", "indexed": true },
    "finished": { "type": "date" }
  }
}
```

- `name` is the type's name, lower case (`tag` is the same word, from before). Several at once: `types: [{ "name": …, "fields": … }, …]`. A `/` in a name (`media/film`) only groups it; `parent_names` (below) is what makes a subtype.
- `fields`: each has a `type` (`string`, `number`, `integer`, `boolean`, `date`, `reference`, `array`, `object`), and may have `enum`, `default` and `indexed`.
- Name fields plainly, in lower case: `author`, `status`, `due`. The app shows them as column headings. A field with an `enum` becomes a list the person picks from. One name is one kind of value across the vault (two types can each have a `status` with its own values); more in [Shape a vault](/docs/build/shape-a-vault/).
- `indexed: true` makes queries on that field fast. Index the fields you filter by.
- Checks are advice by default: a record that breaks one is still written, and its `validation_status` says what's wrong. Add `"strict": true` to a field to refuse such writes.
- `parent_names: ["media"]` makes `book` a subtype of `media`: a query for `media` finds books.

## Change it later

The vault's owner, connected with **write**, changes any type in it as long as nothing is lost:

- a new field, a description, `parent_names`;
- more values in an `enum` (send the field's whole definition), or dropping a value no record holds;
- a field's kind, when every value it holds already fits (`string` to `reference` when each value names one record);
- a tag the vault already uses made a type: `"kind": "type"`;
- `action: "rename"`, `"merge"` and `"migrate"` (a field's values; a dry run until `"apply": true`), and `"delete"` of a type no record carries.

A refusal names the values in the way and the `migrate` call that fixes them. **Admin** stays for what can lose or
bind your records: deleting a type records carry, removing a field, a change that some values don't fit, dropping a
value in use, `required`, `strict`, `default`, `indexed` or `cardinality` on a field that exists, `prune`, and keys and sharing.
A key limited to some tags, and a person a vault is shared with, change no type. At the one address for all vaults
(`https://<server>/mcp`) `manage-types` needs admin: use the vault's own address.

<details>
<summary>Fields that bind records</summary>

A field that binds records (`required`, `strict`, a `default`, or a new index) only goes on a type that connection made, whose records are all its own; `published` never.

</details>

## Then write records of it

```json
create-record { "path": "Books/Piranesi", "types": ["book"], "fields": { "author": "Susanna Clarke" } }
```

`status` comes back as `want to read`, the default. Next: [Write records](/docs/build/write-records/).

## If you skip this step

A record written with a type that declares no fields yet declares the fields it carries, each kind read off its value: text, number, date (`YYYY-MM-DD`) or yes/no. The reply says what was declared. A list of values isn't guessed: declare a status's `enum` yourself. The first record sets each kind for the whole vault, so write `"rating": 4`, not `"4 stars"`. With write access you can change a kind once every value fits it: `manage-types { "action": "migrate" }` converts the values, then the update.

*On a self-hosted 0.9.0 server:* write `tag` for `name`, one type a call (no `types: [...]` batch). Write makes a type and grows one (a new field, more `enum`
values, a description it lacks, a tag made a type); every other change needs admin. Parachute Cloud and core's next
release have the rules above.

*On a 0.8 server:* `manage-types` is `update-tag` (the same `tag`, `description`, `fields`, `parent_names`), `list-types` is `list-tags`, and `create-record` is `create-note` (types go in `tags`, fields in `metadata`).
