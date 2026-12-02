# T-476 human docs: the calls for Aaron

What's judged: whether the docs' new shape is right before more pages are rewritten. Look at the prototype's /docs/,
"How it fits together", "Your first applet" and "Buzz, Techne and other servers". The study is
`design/2026-12-02-human-docs.md` (walk notes with quotes, causes with counts, the outline).

**What we found, short:** 72 places three made-up readers got lost. The causes: structure 26, jargon 23, reference
inside guides 22, no picture of how the pieces fit 15, services missing 6. Underneath: the guides are written to an AI,
and today's app and the next release share pages without saying which is which. Services, Buzz and Techne appear in no
guide; a fresh AI building a Buzz + Techne applet from the docs put its odds at 10%.

## The calls

1. **One picture page as the start of understanding** (`/docs/use/how-it-fits/`): vault, your AI, the app (the
   shell), applets, services, in one drawing. *Lean: yes, linked from /docs/, the five-minute guide and Build.*
2. **Guides written to a person; the AI's recipe kept as reference.** Make-an-applet, Components, the worked examples
   and the packs move under each door's Reference heading, after the guides. No address changes, so twins, llms.txt,
   index.json and core's `docs` tool keep working. *Lean: yes. Next step after this: give "A page or an applet" and
   "Connect your AI" the same treatment.*
3. **"Your first applet" asks your AI, with the code in a fold.** A person rarely writes the record by hand; the
   guide says what to ask, what the card should say, and when to say Not now. *Lean: yes.*
4. **The services page says plainly that a new kind is an app change, on purpose.** A new server of a built-in kind
   (relay, https, Techne) is a few lines, as easy as a component; a new protocol or sign-in is Rust and a release,
   because the app holds the key. *Lean: keep it that way; no plugin mechanism for signing.*
5. **Techne is documented now, marked "From the app's next release".** It exists only on the app's `next` branch.
   *Lean: publish with the mark, so the page is ready when the release lands. Alternative: hold the Techne section
   until the release.*
6. **The connector step: one generic sentence on the page, menus still in the fold.** The site's rule is one flow, no
   section per AI. The dead end was "add a connector" with no hint where; the prototype says "in your AI app's
   settings, find its connectors (some apps say MCP server, or plugin)". *Lean: this, and move the screenshots out of
   the second fold. Alternative: name Claude's menu inline, which bends the one-flow rule.*
7. **Test records out of the how-to.** "Tested end to end on claude.ai, 25 November 2026…" and the ChatGPT "Still
   testing" note read as doubt to a newcomer. *Lean: one plain line per app ("works", "works, one known gap: …"), the
   dated record in the page's `checked` line.*
8. **Two releases on one page.** Pages generated from the app's `next` sit beside pages written for today; a person
   can't tell. *Lean: write for today's release, with one line "From the app's next release: …" where it differs;
   the generated reference keeps its own marks.*
9. **One set of words for a book's shelf.** How it works and Make a type say `want`, `reading`, `done`; the Reading
   list pack says `want to read`, `reading`, `read`; the first-applet code follows the pack and says how to change it.
   *Lean: the pack's words everywhere (make-an-applet's example, how-it-works, make-a-type), in a follow-up.*

## Left for a follow-up (named, not fixed here)

- The kit reference (from the app's `next`) says "A `<form>` works"; this site's make-an-applet says "No `<form>`
  submits". Same cause as call 8; fix with it.
- Components (generated from the app's `docs/COMPONENTS.md`) sends readers to an "Older apps" section of
  make-an-applet; it is in the kit reference. Owner: the app repo, then `npm run docs:sync -- components`.
- `fields.app` lists 7 values on make-an-applet and 11 in the applet reference.
