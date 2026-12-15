---
title: "Applet reference: the code"
summary: "The applet's code: something for the person, a section of Settings, and writing it on the kit."
door: "build"
order: 21.5
nav: "Reference: the code"
checked: "copied by scripts/docs-sync.mjs from ParachuteComputer/parachute docs/WRITE-AN-APPLET.md at ee22ec4"
---
*Copied as it is from the app's own guide, [docs/WRITE-AN-APPLET.md](https://github.com/ParachuteComputer/parachute/blob/ee22ec4963aa1ca096855eea4ba9865d6c8bfe30/docs/WRITE-AN-APPLET.md) at ee22ec4; a bundle is still called an "app" there. A part's *level* is the app's version that has it: an applet that uses one gives its record `"needs": <level>`, so an older app asks the person to update instead of breaking. Before: [the record](/docs/build/reference/applet/). Next: [the kit](/docs/build/reference/kit/).*

## The code

For `tsx` or `jsx`: one module. Its **default export is a React component** (a function, or what `memo` returns), and
the app renders it. It may `await` at its top level. It may import only these:

| Import | What it is |
|---|---|
| `react` | React 19 (`useState`, `useEffect`, …) |
| `react-dom`, `react-dom/client` | ReactDOM, if you need it (the app already renders your default export) |
| `parachute` | The app's kit, below |

Nothing else: no npm packages, no files but its own (below), no network, no storage. Put CSS in a `<style>` element inside your
component, or in `style={…}`. Write plain, working code: types are stripped, not checked.

For `html`: a page, run as written, with the same kit on `window.parachute`.

### Something for the person (`fields.signals`)

What counts as something for the person: the count is the badge on the bar while the applet is closed, and on a phone
the same count is the notification while Parachute is closed ([design/APP-RECORD.md](https://github.com/ParachuteComputer/parachute/blob/ee22ec4963aa1ca096855eea4ba9865d6c8bfe30/docs/design/APP-RECORD.md), "Signals").
Up to four, each a line on the card:

```yaml
signals:
  - id: for-you                     # lower-case words joined by -
    name: mentions and messages from Uni   # the notification's words: "Rooms · 3 new"
    from: { service: rooms }        # a relay service with notify: its gateway counts what it would tell you about
  - id: unread
    name: unread mail
    from: { service: mail, feed: unread }   # an http service's number: the applet sets it while it runs
    via: https://push.example/      # the gateway the count goes to, for your other devices and your closed phone
  - id: new
    name: new ideas from others
    from: { vault: here, path: Ideas/, others: true }   # notes in a folder it may read, made since you last opened it
    via: https://push.example/
```

Nothing of the applet runs to count. Notes in its vault are counted by the app, live, from the vault (`others`: only
notes someone else made); a relay's by its push gateway; a feed by the applet itself, with `signal(id, count)` while
it runs (its own number wins: Mail knows what is unread). Opening the applet makes its counts 0. A gateway gets your
public key, the applet as a number it can't read back, the signal's id and the count: never what was counted. An
applet in someone else's vault may count only its notes, and the count goes nowhere.

### A section of Settings (`fields.settings`)

For the small things a person looks for in Settings (how much of their Claude accounts is used, say), an applet can
draw a section there. It names a heading and one of its `screens`:

```yaml
settings:
  name: Claude usage   # the section's heading, one line, 40 characters at most
  screen: usage        # one of its screens: what it draws there
```

Settings draws the heading, then that screen of the applet in a small frame at its content's height (up to 640 px, never shrinking),
after Settings' own sections, with a line above it saying whose it is, which leads to the applet. There `ready()` says `place: "settings"`
and `screen: "usage"`: draw the short view, not the whole applet. A section **only reads**, in the folders its card
allowed. It has the theme and nothing else: no `create` or `update`, no app words, no servers, no saved state, no
counts, no microphone. Write it as a glance, with the kit's parts (`List`, `Empty`, `when`), and leave the actions to
its own screen.

Settings draws nothing of it, not even its heading, until the person has allowed it on this device as it is now (the
card says "Shows a section in Settings, «Claude usage» … from «Claude accounts»"). Where applets run as approved code rather than sealed, a
section does too, as its own screen does: the person allowed it under that warning, and Settings says whose it is. The section is in the card's
key on this device: adding it, renaming it, naming another screen or renaming the applet (Settings says whose it is)
asks again. It is left out of the approval your other devices read (so a
device on an older build and one on a newer agree on it); an approval from another device covers it only when that
device's card said it (its name, its screen and the applet's name), else the card asks here; such an approval is taken
up the first time the applet is opened on this device, and from then on Settings shows the section. Changed code takes the section away until it
is allowed again; a Revoke on another device revokes it here too, as soon as the home vault's answer shows it (also
when this device read the approvals before). The section keeps the most room it has
taken while Settings is open, even when its frame stops or goes or the applet leaves the list, so nothing above it moves under a tap. Only an applet in a vault of the person's own, offered by the open bundle, has one; an HTML applet,
or one that imports a component or has embeds, gets a line saying it can't. A bad `settings` costs the applet its
section, not the applet. Older apps leave the field out and show nothing ([design/VERSIONS.md](https://github.com/ParachuteComputer/parachute/blob/ee22ec4963aa1ca096855eea4ba9865d6c8bfe30/docs/design/VERSIONS.md)).

### Write it on the kit

The kit is the standard library: for each thing an applet needs, there is one part, and every applet uses it, so they
all look and behave as one app and follow the person's theme. The one place to look is the catalogue,
[Components](/docs/build/components/): every part with when to use it, what to use instead, its props and an example. It is
made from the kit itself (`src/kit/catalogue.ts`, `npm run catalogue`), and the app draws it live in the person's look
at Applets › Parts for building applets. Reach for the part before writing your own:

| To | Use |
|---|---|
| lay out the screen: its width, title, a way back, pull to refresh | `Page` |
| say a date or a time | `when` (`when.short(t)`, `when.day`, `when.time`, …): never `Intl`, `toLocale…` or `getHours` |
| show rows of things, short or long | `List` (a long one draws only what is on screen; `more` for the next page) |
| say it is reading, there is nothing yet, or it failed | `Loading`, `Empty`, `Problem` (with Try again) |
| say what an action did ("Saved", "Not sent: …") | `Said` where the tap was (a setting, a form that stays); `toast` after an action that leaves |
| choose one of two to four (a setting) | `Choice` (it says what the chosen one does) |
| show a choice, a short form or a detail over the page | `Drawer` |
| take words: a line, a box, a chat's composer | `Field`, `Write` |
| search | `Search` |
| switch between places in one screen | `Tabs` |
| a button | `Button` (`kind="primary"` for the one main action; a row's or a card's own action is plain and `small`) |
| put buttons side by side, or groups in columns | `<div className="pa-actions">`, `<div className="pa-grid">` (with `Page wide` for a board) |
| record a voice note | `Record` with `note` (the hub writes the words in), and `useTranscripts` while they come |
| link to a note, or open one | `Link`, `Linked`, `Note`, `link.open` |
| keep a draft, or where it was | `useSaved` |
| colour and size | the theme's CSS variables and the type scale (`--fs-title` … `--fs-label`, [THEME.md](https://github.com/ParachuteComputer/parachute/blob/ee22ec4963aa1ca096855eea4ba9865d6c8bfe30/docs/THEME.md)) |
| space things | the steps `--s1` … `--s6` (4, 8, 12, 16, 24, 32 px), the density's `--pad` and `--gap`; a row someone taps is at least `--row` tall |
| move something | nothing, mostly: the parts already arrive, give under a press and rise as sheets. Your own: `transform` and `opacity` on the theme's curves and times (`--ease-out`, `--t-state`, …) |

By default, build from the kit's parts and use the theme's CSS variables (`pa-grid` and `pa-actions` for columns and rows of buttons) so your applet matches the rest of the app automatically. When the person asks for their own colours, fonts or aesthetic, you may style the applet directly (your unlayered CSS wins over the kit) or update `Parachute/Theme` for the whole app ([Change the look](/docs/build/change-the-look/)). For a custom applet style, follow [Your own style](/docs/build/make-an-applet/#your-own-style): guard custom colours with `:root:not([data-daylight="true"])`, provide light and dark values, respect `still()` / reduced motion, and fetch nothing from the network (embed custom fonts or images as `data:` URLs).

What makes a screen feel good, as short rules an agent can check its work against, is in [Make it feel good](/docs/build/make-it-feel-good/) and [DESIGN-RULES.md](https://github.com/ParachuteComputer/parachute/blob/ee22ec4963aa1ca096855eea4ba9865d6c8bfe30/docs/DESIGN-RULES.md). The applets the app repo ships itself are held to strict token-only rules (`src/kit/conformance.ts` in `npm test`, with `EXCEPTIONS` in `conformance.test.ts`); for a person's own applet with a requested style, those colour and font checks are advice, not a runtime limit.
