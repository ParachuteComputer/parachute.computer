---
title: "Applet reference: the kit's parts"
summary: "Every part an applet imports, saved state, and links."
door: "build"
order: 22.5
nav: "Reference: the kit's parts"
checked: "copied by scripts/docs-sync.mjs from ParachuteComputer/parachute docs/WRITE-AN-APPLET.md at 5f847a7"
---
*Copied as it is from the app's own guide, [docs/WRITE-AN-APPLET.md](https://github.com/ParachuteComputer/parachute/blob/5f847a7ec6312fc4744f7eae7534a0c44f50eea8/docs/WRITE-AN-APPLET.md) at 5f847a7; a bundle is still called an "app" there. It describes the app's next release; where today's app differs, [Make an applet](/docs/build/make-an-applet/) says so, and a part's *level* is the app's version that has it (an applet that uses one gives its record `"needs": <level>`; today's app is level 1). Before: [the kit](/docs/build/reference/kit/). Next: [worked examples](/docs/build/reference/applet-examples/).*

### The parts (`import { … } from "parachute"`, TSX and JSX only)

The pieces to build a screen from, drawn in the app's look: they follow the person's theme, as the rest of the app
does. Each takes plain props; a newer prop is only ever added, never changed. This table is made from the catalogue
([Components](/docs/build/components/): each part with when to use it, what to use instead, its props by type and an
example), so the two can't differ; change a part's words in `src/kit/catalogue.ts`.

<!-- parts table: made from src/kit/catalogue.ts by `npm run catalogue`; don't edit between the marks -->
| Part | What it draws |
|---|---|
| `<Page title? kicker? aside? back? onRefresh? wide? scroll? start? className?>…</Page>` | The applet's screen: a column that scrolls, as any phone app's ([LOOK.md](https://github.com/ParachuteComputer/parachute/blob/5f847a7ec6312fc4744f7eae7534a0c44f50eea8/docs/LOOK.md)), with the hour's sky behind the title at its head; one width and margin for every applet (`--measure`: 760 px, 700 in Book), its title in the display serif on the type scale (a small `kicker` above, `aside` at its right, `back: { label, onPress }` a way back above it: the older way; a screen of your own uses `onBack`, which the app's bar names, and Parachute's own Vault has no `back` since 12-01), with `onRefresh` pull down at the top to read again (and the page is drawn at once from what it read before, then `onRefresh` runs again by itself when the vault's answer differs: `onFresh`). `wide` lets it grow to 1240 px on a computer, for a board or a table; put what sits side by side in a `<div className="pa-grid">`. `start="first"` opens it at its top each time it is shown (a home), `start="last"` at its foot (the newest). `scroll` is kept for applets written when places turned like pages (level 7, 11-22 to 11-23); every page scrolls now. ([example](/docs/build/components/#page)) |
| `<Tabs label tabs current onChange />` | Places to switch between in one screen (Inbox, Later, Sent): `tabs` is `[{ key, label, count? }]`, the one shown is marked. ([example](/docs/build/components/#tabs)) |
| `<Drawer open onClose title? label?>…</Drawer>` | A panel that rises from the foot of the screen over the page (level 4): a choice, a short form, a record's detail. Show it with `open`; `onClose` is asked to put it away (dragged down by its grip, or anywhere while its content fits; a tap outside; Escape; or your own button). It follows the finger; focus goes into it and back. In a page drawn at its content's height (one with embeds) it opens in place instead. ([example](/docs/build/components/#drawer)) |
| `<Pages start? name? handle? className?>…</Pages>` | A part of a screen that scrolls on its own, filling the room its box gives it (a talk between a head and the line you write in). `start="last"` opens at its foot (the newest) and stays there as more comes in while you are at the foot; scrolled up, a new line doesn't move you. `handle` (a ref) gives `toElement(el)`, `toEnd()` and `toStart()`. `name` is no longer drawn. Level 7: on an older app fall back to a box that scrolls (`const Talk = Pages ?? Scroller`). ([example](/docs/build/components/#pages)) |
| `<List label? hideLabel? rows more? />` | Rows under a label. A row is `{ key?, title, meta?, aside?, glyph?, check?, go?, onPress?, badge?, strong?, current?, under?, label?, data? }`: `meta` a line under the title, `aside` a word at the right (a date, a count), `glyph` one character in a mark at the left, `check` a box to tick in that mark (`true` the tick, `false` the same circle empty; a button row says pressed or not), `badge` a small count after the title, `strong` bold (what is new), `current` the row open now, `under` words across the row's foot in the colour of what to do next (`--primary`: coral in Paper, the text's own colour in the other looks) (what wants the person: `under: "Late"`, not `true`), `go` a › at its end, for a row that opens a page of its own, `label` what a screen reader says for it; one with `onPress` is a button. A long list costs little (a row off screen isn't drawn); `more: { label, onPress }` asks for the next page; `hideLabel` says the label to a screen reader only. ([example](/docs/build/components/#list)) |
| `<Card title?>…</Card>` | A block that stands apart, with a title: a summary, one thing's detail, a choice to make. Buttons in it go in a `<div className="pa-actions">`. Rows of things are a `List`, not cards. ([example](/docs/build/components/#card)) |
| `<Table label columns rows? groups? sort? onSort? more? />` | Records as rows and columns (level 3). `columns` is `[{ key, label, align?, width?, sortable? }]`, a row `{ key, cells: { [column key]: text }, onPress?, current?, label? }`; the first column stays in view as the rest scroll across, a header's tap calls `onSort(key)` (show it with `sort: { by, dir }`), `groups: [{ key, label, count?, rows }]` draws headings, and `more` reads the next page by itself as the foot comes near. A row off screen isn't drawn. ([example](/docs/build/components/#table)) |
| `<Fields label? fields onSave? />` | A record's fields, name and value (level 3). A field is `{ name, label?, kind?, choices?, value, readOnly? }`, `kind` one of `text`, `number`, `yesno`, `choice`, `date`, `list`, `long`; with `onSave(name, value)` each is changed where it stands (a choice, a box for yes or no, a number, a date) and saved on Enter, on leaving it or on the pick, the value typed back by its kind (`""` is `null`). ([example](/docs/build/components/#fields)) |
| `<Days counts? times? days? label? inline? />` | What changed, a day at a time: a column of ink marks per day, weeks set apart, today marked. Give `times` (ISO times, counted by day) or `counts` (one number a day, oldest first, today last: `1` and `0` for done or not). It shows; it is not a control. `days` defaults to 28; `inline` draws it inside a line (a row, a link). ([example](/docs/build/components/#days)) |
| `<Figure label value note? />` | A figure that matters, with its name (level 12): `label` its name, `value` the figure (a number or words, drawn large in the display face with figures that line up), `note` a quiet line under it. It stands apart as a card does; several go side by side in a `pa-grid`. ([example](/docs/build/components/#figure)) |
| `<Tag wants?>…</Tag>` | A status as a word in a quiet box (level 12): the word is its children. `wants` draws it in the colour of what to do next (`--primary`: coral in Paper, the text's own colour in the other looks), for the one that wants the person. It is never colour alone. ([example](/docs/build/components/#tag)) |
| `<Meter value of label />` | How far along, as a bar (level 12): `value` of `of`, drawn full past it and empty for `of` 0. `label` is what a screen reader says (it is a `progressbar` with its values). It moves only by `transform`, on the theme's times, so under still it changes at once. ([example](/docs/build/components/#meter)) |
| `<Row quiet?>…</Row>` | Things on one line, apart (level 12): its children at each end, wrapping under one another when there is no room. `quiet` draws them in the small quiet text, as the line under a card's title. ([example](/docs/build/components/#row)) |
| `<Field label placeholder? action? onAction? value? onChange? clearOnAction? />` | A line to write on, and one action (its button, or Enter): `onAction(text)` gets what was written. It keeps its own text unless `value` is given, and clears after the action unless `clearOnAction` is false. `onAction` should catch its own errors and show them: a failed action leaves the text as it was. ([example](/docs/build/components/#field)) |
| `<Write label labelled? value onChange onSend? send? sendLabel? canSend? busy? enter? line? dock? maxLength? placeholder? inputRef? onKeyDown?>…</Write>` | A box to write in and its action (Ctrl or ⌘ Enter; with `enter="send"`, Enter alone on a computer, as in a chat). `labelled` shows the label above it, as a Field's. Your own buttons (`Record`) sit beside the action; `line` makes it one line that grows; `dock` pins it at the foot of the screen, as a chat's box, always in reach as the page scrolls under it; `sendLabel` names the action for a screen reader, `canSend` says there is something to send without words (a file). ([example](/docs/build/components/#write)) |
| `<Search label placeholder? value? onChange? onSearch live? />` | A search box: Enter searches (each pause in typing, with `live` ms); emptying it searches for "". ([example](/docs/build/components/#search)) |
| `<Record note? onRecorded? label? max_s? disabled? kind? small?>…</Record>` | The microphone button: the app's own recorder (needs `reach: [voice]`), for as long as the person records. With `note(body, at)`, a voice note (`at`: when the recording began): the record is made your way when there is something to put in it, a long one is sent while it records so its words are mostly there by Send, and `onRecorded({ note, type, duration })` follows. Without, `onRecorded({ bytes, type, duration })` on Send (the whole of it; a long one also `parts`, its pieces). Held pressed while it records; another tap on it changes nothing. ([example](/docs/build/components/#record)) |
| `<Button kind? small? busy? onClick>…</Button>` | A button in the app's look: `primary` (the one main action), `plain` (the default) or `quiet`. ([example](/docs/build/components/#button)) |
| `toast(text, { error? }?)` | A short word after an action ("Saved"), rising at the foot of the screen, gone by itself (held while pointed at or while the app is away; a tap or a swipe down puts it away). With `{ error: true }` it says what failed after an action. ([example](/docs/build/components/#toast)) |
| `<Choice label options value onChange disabled? />` | One of two to four, side by side, and under it one line saying what the chosen one does (level 10): `options` is `[{ value, label, says? }]`. More than four, or long words: a `List` of rows with `check`. ([example](/docs/build/components/#choice)) |
| `<Said then?>…</Said>` | The one line that says what a tap just did, under the thing tapped, in ink with a tick (level 10): "Motion is Still now." `then` adds what follows, quieter. Empty, it says nothing. After an action that leaves the screen, `toast`. ([example](/docs/build/components/#said)) |
| `<Empty>…</Empty>` | What shows when there is nothing yet: a sprig and a line. ([example](/docs/build/components/#empty)) |
| `<Loading>…</Loading>` | The quiet line while something is read: by itself it says Reading, unless you give it words. ([example](/docs/build/components/#loading)) |
| `<Problem error? onRetry?>…</Problem>` | What went wrong, said once: your words, Try again with `onRetry`, and the error's own words (an address, a code, the hub's answer) under Details. With no words of yours, the error's are said. ([example](/docs/build/components/#problem)) |
| `<Note id? body path? tags? fields? onLink? fetchBlob? />` | A record's text (give it the record's `body`) as the app's note view draws it: markdown, and rich notes (a recipe with servings and timers, tasks, logs, callouts, charts from tables); give the record's `tags` and `fields` so a typed note (tagged `recipe`) draws as its type, and its `path`, which tells one note from the next. Its links are the kit's ([Links](#links)): a `[[wikilink]]`, a `<vault>:<ULID>` and a note's address open the note in the app, a web address the browser. With `onLink(target)` a tap goes there instead, with a wikilink's target as written (`[[Green herb rice]]` gives `Green herb rice`), the `<vault>:<ULID>` or the address: open it yourself, or hand it to `link.follow`. Give the record's `id` and it draws the pictures attached to it that its words link (`![owl](/api/storage/…)`), from `vault.file`. `fetchBlob(src)` (a `Blob` for a `/api/storage/…` src, kept the same between draws: `useCallback`) takes `id`'s place: Vault gives `src => vaults.file(vault, id, src)` for a record of any vault. Without either, or in an app from before 11-23, each picture's name shows in its place; a picture linked but not attached to the record says so; a web picture is never loaded (it shows as a link). The renderer is large, so the app loads it only for an applet that imports `Note`. It is drawn again only when what it is given changes, so a page of many notes stays quick to type in: keep `tags`, `fields`, `onLink` and `fetchBlob` the same between draws (the record's own arrays; `useCallback`). ([example](/docs/build/components/#note)) |
| `<MailBody html? text? pictures? onShowPictures? inline? />` | A message's body as a good mail app draws it ([design/MAIL-READING.md](https://github.com/ParachuteComputer/parachute/blob/5f847a7ec6312fc4744f7eae7534a0c44f50eea8/docs/design/MAIL-READING.md)). `html`: cleaned (DOMPurify, vendored, and the kit's own rules) and drawn in a shadow root inside another, so its CSS and the app's don't meet and nothing in it leaves its box; as tall as it is, narrowed to fit a phone when the sender made it wider; on paper when it sets colours of its own, in the app's look when it doesn't. No script, form, frame or media runs; its links open in the browser (the applet needs `links`), showing where they go while pointed at or held. Web pictures and CSS backgrounds wait for `pictures` (with the app's `pictures`); until then it draws "Show pictures" when it has some and `onShowPictures` is given (Mail remembers the sender). Tracking pixels (drawn 3 px or less, or hidden on the picture) never load. `inline(cid)`: one of the message's own parts as a `Blob`, for an inline (`cid:`) picture, shown at once. `text` (when there is no `html`): wrapped, its web and mail addresses links, a quoted reply at its end folded. Level 9. ([example](/docs/build/components/#mailbody)) |
| `<Link to from?>…</Link>` | One link: a note's address, `<vault>:<ULID>`, `[[target]]` (with `from`, the path of the note it is in) or a web address. See [Links](#links). ([example](/docs/build/components/#link)) |
| `<Linked text web? />` | Plain text with its note links drawn as `Link`s: a message, a mail. With `web`, its other web addresses too (they open only with `links`). ([example](/docs/build/components/#linked)) |
| `link (.to, .follow, .open, .parse, .find)` | The links as calls: `await link.to(record)` is the address to write for a note of the applet's vault; `link.follow(target, { from })` opens one on a tap; `link.open(record)` opens a note of its own vault on a tap (a row's `onPress`); `link.parse(text)` says what a link names (or null); `link.find(text)` gives the links in plain text. ([example](/docs/build/components/#link-1)) |
| `when (.time, .day, .date, .short, .full, .ago, .stamp, .path, .parse)` | Dates and times, one way in every applet, in the person's language: `when.short(t)` is "9:41 AM" today, "Yesterday", "Mon", "Nov 17"; `when.day(t)` "Today", "Yesterday" or the date; `when.date(t)` "Saturday, November 21"; `when.time(t)` "9:41 AM"; `when.full(t)` the date and time; `when.ago(t)` "now", "5m", "3h", then as `short`; `when.parse(t)` a `Date` (or null). `t` is a Date, an ISO string, milliseconds or seconds; a date alone (`"2026-11-21"`, as a field holds one) is that day on this device, not midnight in London. Today as a field holds a date: `when.stamp(Date.now()).slice(0, 10)` (`when.stamp` is `"2026-11-21 09-41"`, this device's day and time). ([example](/docs/build/components/#when)) |
| `useSaved(key, initial)` | `useState` that the app keeps on this device: a draft, the box it was on, the item open. See [Saved state](#saved-state). ([example](/docs/build/components/#usesaved)) |
| `useSettings(name, defaults, opts?)` | `useSettings(name, defaults, { explain?, title?, store? })` is `[choices, save, { ready, saved, error, reload }]`: the defaults at first, then the record's choices once read (each default's own kind of value; what the record lacks stays the default). Reading writes nothing. `save(next)` shows the new choices at once and keeps them in `Settings/<name>`: its fields the choices, its body what they mean (`explain`). Ask for the record in `access`: `{ path: "Settings/<name>", verbs: [read, create, update] }`. See [Its settings](#its-settings). Level 14. ([example](/docs/build/components/#usesettings)) |
| `settings (.vaults)` | `settings(name, defaults, { explain?, title?, store? })` gives `{ path, read(), save(values), body(values) }`. `read()` is `{ values, saved }`: the defaults until the record is there (nothing is written by reading). `save` makes the record the first time and after that changes it, naming the version it read (`if_updated_at`; one changed meanwhile is read again). The store is the applet's own vault through `vault` (the record named in `access`); `settings.vaults(key)` keeps it in a vault reached through `vaults`; any `{ get(path), create(rec), update(id, change) }` does. See [Its settings](#its-settings). Level 14. ([example](/docs/build/components/#settings)) |
| `useTheme()` | The look as values (`accent`, `bg`, …, `scheme`, `density`, `motion`), or null until the app has sent it. Most applets need only the CSS variables. ([example](/docs/build/components/#usetheme)) |
| `still()` | Whether nothing should move now: the device asks for less motion, an e-paper screen, Daylight on this screen, or a still theme ([LOOK.md](https://github.com/ParachuteComputer/parachute/blob/5f847a7ec6312fc4744f7eae7534a0c44f50eea8/docs/LOOK.md)). Ask it before any motion your own code makes (a `requestAnimationFrame` loop, `element.animate`, a drag that follows the finger): under still, land at once, and let a drag of 48 px do what letting go would. CSS on the theme's times (`--t-state`, …) needs nothing: they are 0 then. Level 7. ([example](/docs/build/components/#still)) |
| `voiceNote(recording, create)` | A recording made a note: `create(body)` makes the record (its path is yours), the recording is attached with transcription asked, and the hub writes the words in. A Record given `note` does this itself, and sends a long one while it records. ([example](/docs/build/components/#voicenote)) |
| `useTranscripts(bodies, reload, { every?, times? }?)` | While a voice note waits for its words: reads again a few times; `say(body)` is the line to show, `strip(body)` the text without the hub's marker, `again()` after a new recording. ([example](/docs/build/components/#usetranscripts)) |
| `pa-actions`, `pa-grid`, `pa-tight` (class names) | Layout with no CSS of yours: `pa-actions`, buttons side by side, wrapping when there is no room: a card's, a drawer's, a form's; `pa-grid`, lists or cards side by side where there is room (about 280 px each), stacked on a phone. With `Page wide` for a board; `pa-tight`, for buttons your own CSS stacks with no gap (a picker's choices): on a phone each tap stays in its own button. It lays nothing out. |
<!-- /parts table -->

**Keep state in fields.** A box the person ticks is a field on the record (`fields: { book_status: "read" }`), not a
`- [x]` in its body: the vault, the note view and any AI connected to the vault then read the same value. The type and
its fields are the AI's to define (`manage-types` over MCP; write access may make a new type). Field values are plain:
text, numbers, yes/no, or a list of those (never `published`). The only types an applet gives or takes away are the
ones its card names for that folder, what it opens there (`fields.opens`): a tag can put a note on the web, so no other.
It never changes a note of the app's own (`applet`, `component`, `parachute-*`). An app from before this (T-476) refuses a write
with fields, types or tags (`bad_params`), and its note view doesn't list fields.

An HTML applet has no parts as components, but it is drawn in the look all the same: plain HTML (a title, a list, a
`<button>`, an `<input>`, a `<table>`) comes out in the theme with no CSS of its own, and the parts' classes work in it
(`<button class="pa-button pa-primary">`). It has the kit's calls and the CSS variables; what your own CSS says wins over the
kit's ([THEME.md](https://github.com/ParachuteComputer/parachute/blob/5f847a7ec6312fc4744f7eae7534a0c44f50eea8/docs/THEME.md#the-order-of-styles)).

**Older apps.** An applet lives in the vault, and each device's app updates on its own time, so an applet meets
older apps ([docs/design/VERSIONS.md](https://github.com/ParachuteComputer/parachute/blob/5f847a7ec6312fc4744f7eae7534a0c44f50eea8/docs/design/VERSIONS.md)). Each part has the level of the app it came in. All the
parts above are level 1, the floor: the kit of 11-20, with every prop it lists, but `Table` and `Fields`, which are level 3
(as are the `vaults` and `sharing` words), and `Drawer`, level 4; `vaults.changes`, `compare`, `restore`, `remove` and
the `changes` word are level 5; `vaults.reach`, `manage`, `giveKey`, `endReach` and `stopManaging` are level 6; `still` and `Pages`, and `Page`'s `scroll` and `start` and `Write`'s `dock`, are level 7 (an older app ignores the props; fall back for `still`: `import { still as kitStill } from "parachute"`, then `const still = kitStill ?? (() => getComputedStyle(document.documentElement).getPropertyValue("--t-state").trim() === "0ms")`, which asks what the kit's own `still()` asks); `techne` (and `fields.techne`) is level 8. `Choice`, `Said` and a List row's `go` are level 10; `voice.start` and the calls beside it are level 11; `Figure`, `Tag`, `Meter` and `Row` are level 12; an applet of several files is level 13; `settings`, `useSettings`, a rule naming a settings record and `vaults.move` within a vault are level 14. A newer prop counts as a newer part,
and an older app ignores it. If an applet uses a part above the floor, either fall back for it, or put
`"needs": <its level>` beside `applet` in the fields (`"fields": { "applet": { … }, "needs": 4 }`, a bare number). With `needs`, an older app lists the applet and says "Update
Parachute to open …" instead of running it (`src/kit/olderApp.test.ts` checks the shipped applets do one or the other).
If an applet touches a part this app doesn't have and then stops, the frame says to update rather than that it broke.
A fallback:

```tsx
import { Newer as KitNewer } from "parachute";
const Newer = KitNewer ?? (({ children }: { children?: unknown }) => <>{children}</>);
```

### Saved state

An applet can stop at any moment and lose nothing. The app may unload it to make room (it keeps 6 running on a phone,
12 on a computer), the person may close the app, the phone may restart. What the applet gives the kit to save comes
back when it starts again, before its first paint:

```tsx
const [draft, setDraft] = useSaved("draft", "");      // what is being written
const [tab, setTab] = useSaved("tab", "inbox");        // where it was
<Write label="Your note" value={draft} onChange={setDraft} />
```

- **Saved as it changes.** The kit sends what changed 250 ms after the last change (at most a second while the person
  keeps typing; at once when the applet is hidden), and the app writes it to the device's disk then: a file of the
  applet's own in the app, localStorage in a browser. Nothing waits for a way out, so a force-stop or leaving the
  applet loses at most that last moment. A write that fails is tried again; keys are 1 to 100 plain characters.
- **Setting it back to `initial` forgets it.** Clear a draft when it is sent.
- **Where the page was scrolled** is kept by itself and put back once the page is tall enough again.
- **A new version of the applet waits for typed words.** When its code changes while it is open (the person's AI
  changed it), the app follows at once (the new version, or its card when it must be allowed again), unless the person
  has words typed in a field of it: then a line says a new version is ready, and it is taken once those fields are
  empty or on the person's tap. Clear a field when its words are sent, so a new version isn't held for nothing; keep a
  draft with `useSaved`, so it comes back in the new version.
- **On this device only**, never synced and never in a vault. A draft that should follow the person to another device
  is a note, written by the applet in its own folder. A choice of how the applet works is its settings (below).
- **Gone with Revoke.** When the person revokes the applet (its menu, Settings, or on another device with their key) or
  signs out of its vault, what it saved here is removed: a draft isn't left on the device for whatever is allowed there
  next. A new version the person allows keeps it.
- **256 KB per applet**, the same store as `storage` (`storage.get/set` and `useSaved` see each other's keys). Every
  applet that runs has it, someone else's too; no word in `fields.app` is needed.
- A plain `useState` is lost when the applet stops, as before. In an HTML applet, the calls are
  `parachute.saved.get(key)` (after `ready()`), `parachute.saved.set(key, value)` and `parachute.saved.flush()`.

### Its settings

**The one way an applet keeps the person's choices** (where things land, what shows, a default type): a record of their
own beside it, `Settings/<Name>`. Its fields hold the choices; its body says in plain words what they mean, so the person
reading their vault, and their AI, know what it is and can change it. Not in the applet's own record (a change there
changes its code's fingerprint, asks to be allowed again, and an update to the applet would write over the choices),
and not in `useSaved` (one device only: choices follow the person to every device). Level 14: give the record
`"needs": 14`.

Ask for the record in `access` like any note; a rule may name this one record (no trailing `/`), and it reaches that
note alone, never a folder of that name or a note beside it. Name it for the applet (its manifest's `name`): the card
then says *Keep its settings in the note Settings/Recipe cards*, quietly; any other name under `Settings/` is said as a
note it reads and changes, stressed.

```yaml
access:
  - vault: here
    allow:
      - { path: Recipes/, verbs: [read, create, update] }
      - { path: Settings/Recipe cards, verbs: [read, create, update] }
```

The kit does the rest (`settings` and `useSettings`):

```tsx
const DEFAULTS = { sort: "name", show: ["soup", "bread"] };
const explain = (c: typeof DEFAULTS) => `Recipes are sorted by ${c.sort}; the shelf shows ${c.show.join(", ")}.`;
const [choices, save, { ready, saved }] = useSettings("Recipe cards", DEFAULTS, { explain });
<Button onClick={() => void save({ ...choices, sort: "date" })}>Sort by date</Button>
```

- **Nothing until saved.** With no record, `choices` are the defaults and nothing is written; the first `save` makes
  `Settings/<Name>`, later ones change it. A save reads the record just before it writes and names that version
  (`if_updated_at`, read again if it changes in between): what the person saves last is what holds, over a change
  their AI made while the screen was open.
- **Read as written.** Each default takes the record's value when it holds one of the same kind (text, a number,
  yes/no, a list); a value of another kind, or a choice the applet dropped, leaves the default. A value of the right
  kind is handed over as it is: the person or their AI may have written it, so check it as you would their words
  (Capture reads a folder without its slash as that folder, and one it can't use as `Inbox/`).
- **Named for the applet.** `Settings/<name>` is keyed by the applet's name: two applets of the same name share it.
- **Through `vaults`.** An applet held to the vault the person picked passes `store: settings.vaults(key)` (the record
  goes in that vault, through `vaults.*`); any `{ get(path), create(rec), update(id, change) }` does.
- Outside a screen: `settings(name, DEFAULTS, { explain }).read()` and `.save(values)`.

Capture is the worked case (`applets/capture.tsx`, `Settings/Capture`): where captures land, which chips show under
the box, and a type or tag for every capture.

### Links

A link to a note is written one way, and stored that way: **the note's address on its hub**,

```
https://<hub>/vault/<vault>/view/<id>
```

the page the hub itself serves for the note (to anyone when the note is published, and to someone with a key for that
vault otherwise). So the link works outside Parachute too, and inside the app it opens the note. Get it with
`await link.to(record)` (a note of the applet's own vault) and put it in the text you write; never build it by hand.

The kit also reads two short forms, which applets read but never write:

- `<vault>:<ULID>`, a vault by its name and a note's id: `uni:01KA3Z9V6B2W8XQJ4M7N5P0R1S`, as Uni writes in chat.
- `[[Path or Title]]` inside a note: a note in the same vault, by its path, or beside the note it is in, and only in the
  folders the applet may read (a path can be guessed: the app won't say what is there to an applet that can't read it).

And the address Parachute's web app shows for a note (`https://<hub>/surface/parachute/v/<vault>/n/<id>`), or its path alone
(`/surface/parachute/v/<vault>/n/<ULID>`, read as `<vault>:<ULID>`).

And an applet's address in the web app, as an AI hands it to the person after making one:
`https://<app>/v/<vault>/a/<applet's record id>`, with `?note=<id>` for a record opened in it. A tap opens the applet
in the app (handed the record when its `opens` claims it). Anything else of that shape (an id that isn't an applet's,
a vault they haven't added) is a web address like any other.

Draw links only with the kit: `Linked` for text you show as it is (a message, a mail), `Link` for one link you place,
and `Note` for a note's text. Each asks the app what a note link leads to, and the app answers from the vaults the
person has, without telling the applet which those are:

| The link | What the person sees | A tap |
|---|---|---|
| a note in a vault they have | a link | opens the note in the app: in the applet whose `opens` takes its kind, else the plain note view |
| a note in the applet's own vault whose Parachute can't be read now (off the network or the tailnet, say) | a link | opens the note's screen, which says why plainly, with Try again |
| an address of a vault they haven't added | a link | the app's link screen, which says so and offers to add that Parachute |
| an address in a vault they have whose note part isn't an id, or whose note isn't there | a link | the app's link screen, which opens what the vault has at that address, or says it isn't there |
| a `<vault>:<ULID>` of a vault they don't have, or of a note that isn't there (or, in another vault, that can't be asked now); a `[[wikilink]]` to nothing | plain text, asked again when they come back to the applet (at most once a minute) | nothing: no guess |
| any other web address | a link | the browser (with `links`) |

The app looks a note up by its id only: an address or short form that names a path or a title is never asked for, and
a note found some other way doesn't count, so an applet can't learn which notes exist outside what it may read.

A long-press (a right-click on a computer) on a note link asks with **Open with…** instead. Note links need `open` in
`fields.app`; without it they are drawn as text (an address as a web address). The shipped applets link only through
the kit (`src/kit/links.test.ts` checks it): no `<a>` of their own, no `app.openLink` of their own, and no `app.open` but in a home applet (one that asks for `pins` or `recent`), for the app's own places.
