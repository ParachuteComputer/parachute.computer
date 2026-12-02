# Docs a person can follow: walks, causes, proposal (T-476, 2026-12-02)

Aaron, 12-02, after reading /docs himself: *"while they might work for an agent, as a human I found them very
confusing."* This note walks the docs as three made-up people and one AI, names the causes with counts, and proposes a
shape. The prototype branch (`t476-human-docs` on unforcedagi/parachute.computer) builds part of it. Nothing merged.

Method: three readers, each a fresh model given only the built site and its markdown (no other repo), told to quote
every sentence where the person gets lost and tag a cause. One more fresh model did tasks 2 and 3 from the docs alone
and marked every guess. Facts were then checked against the app (ParachuteComputer/parachute, `main` and `next`,
2026-12-02).

## 1. Walk notes

### Maya: a vault, and her AI connected (32 findings)

She gets an account; she stalls at connecting. The worst places, quoted:

- `start.md`: "In your AI app, add a connector and paste the address." The menu is behind a link to a closed fold on
  another page. **Dead end** for a person who doesn't know what a connector is.
- `connect-your-ai.md`, ChatGPT note: "Still testing (12 November 2026, a server of ours): sign-in, writes and lists
  pass; reading one note by its name fails on today's release." No menu path, no "go on or wait". A ChatGPT user stops here.
- `connect-your-ai.md`: "Tested end to end on claude.ai, 25 November 2026, against a server of ours on Parachute's next
  release." A QA record inside a how-to; she wonders whether Cloud works today.
- The screenshots, the most useful thing for her, are two folds deep, beside "What we haven't checked".
- Homepage: "Applets. Small apps your AI builds into your app." — no "app" has been introduced; "applet" is new.
- `connect-your-ai.md`: "Your AI starts each conversation knowing your vault's name and its types." — "types" never
  explained on her path. "To change its level" — "level" is on no screen she saw.
- Homepage says "Sign up"; `start.md` says "press **Sign in**".
- Worked: the three steps on the homepage, the exact button names in `start.md` ("Email me a sign-in link", "Make my
  vault"), "No password", the copy-ready prompts.

### Dev: a first applet, a reading list with a "mark read" tap (28 findings)

Could Dev build it from the pages alone? **Mostly no.**

- No entry point: the Build card on /docs/ showed "How it works", "Shape a vault", "Make a type"; the applet page was
  the tenth item.
- `how-it-works.md` (end): "An applet writes **only a record's body** … never fields, types or tags" — while
  `make-an-applet.md` says "**Keep state in fields** … (`fields: { book_status: "read" }`)". Both are true, for two
  releases of the app; neither page says which is which. That is exactly the "mark read" feature.
- `page-or-applet.md` and `make-an-applet.md` open with "*On a 0.8 server:* the tools are `create-note`…" before the
  first sentence.
- `page-or-applet.md`: "Ask in their words: never "artifact" or "applet" unless they said it" — instructions to an AI,
  read by a person.
- `make-an-applet.md`: "You can't approve it yourself, and you shouldn't try: tell the person what you made…" — Dev is
  both builder and person.
- The code appears twice, once as one escaped JSON string; the reading example has no "mark read" and asks only
  `read, create`; three spellings of a book's status across pages (`want/reading/done`, `want to read/reading/read`,
  `book_status: "read"`).
- The "Make it look like Parachute" lint (12-row table, CSS rules) sits between "The code" and "Get it approved".
- Worked: how-it-works follows Dev's own reading tracker; the example code is short and readable; the card's wording.

### Sam: an applet that reads a Buzz room and posts to a Techne circle (12 findings)

| Search (guides, not reference) | Hits |
|---|---|
| buzz | 0 |
| techne | 0 (0 in reference too) |
| service, relay, integration, external, api key | 0 |
| nostr | 3, all about the owner's sign-in on own-Cloudflare |

- `make-an-applet.md`: "No npm packages, no network, no storage of your own." Sam concludes it can't be done.
- The record table there has no `services` row. The only pointer: "(search, screens, servers, signals)", one word in a
  parenthesis at the foot.
- The answer exists only in the generated reference (`reference/applet.md`, "Its servers"), in Nostr kind numbers:
  "publish: [9, 7, 40003, 5, 20002]", "nip98 (each request signed as you)", and file paths in another repo.
- "token (one you give the app)" — never says where or how.
- His four questions: built in? *partly, reference only; Techne not at all.* How does signing work? *scattered across
  two pages.* Another HTTP server with a token? *technically, thinly.* As easy as a component? *not answered.*

### The control: a fresh AI does tasks 2 and 3 from the docs alone

- Task 2 (reading list): confident it would work, 75%. Its top confusion was the same fields contradiction; it guessed
  right by trusting the newer page.
- Task 3 (Buzz + Techne): 10%. Buzz part 40% (subscribe callback shape, `ready().services`, filter format guessed).
  Techne part 10%: "The docs never mention Techne." It invented `kind: http` with `auth: token` for Techne, which the
  app refuses (Techne is `fields.techne`, its own sign-in). It found no way to say how a token reaches the app.
- It also found: `make-an-applet` "No `<form>` submits" vs the kit reference "A `<form>` works as you'd write it";
  components.md sends readers to an "Older apps" section of make-an-applet that is in the kit reference; `fields.app`
  lists 7 values in one place and 11 in another.

So the docs do work better for an AI than for a person, as Aaron said, but even the AI failed on services.

## 2. Causes, with counts

Tags over the 72 findings of the three walks (a finding may carry two):

| Cause | Count | What it looks like |
|---|---|---|
| **Structure** | 26 | The thing you came for is the tenth link, behind a fold, or on another page's closed fold; dead ends; two places for one thing. |
| **Jargon** | 23 | vault, applet, type, connector, scope, level, kit, the shell, kind numbers: used before they're explained. |
| **Reference mixed into guides** | 22 | Version patches before the first sentence, test-run records, lint tables, edge cases, AI-addressed rules, inside a step-by-step. |
| **No picture of how the pieces fit** | 15 | Nothing says where the app is, that an applet's code is a record, what the shell does, or that applets can talk to other servers. |
| **Missing** | 6 | Services, Buzz and Techne absent from every guide. |
| **Other** | 11 | Contradictions from two app releases on one page (4, plus 4 more the control found), audience written as an AI (5), small mismatches. |

Two things underlie most of them:

1. **The guides are written to an AI.** "Tell the person…", "Ask in their words…", "don't read a reply without a
   warning as proof". That suits the AI reading the twin; a person reads the same words.
2. **Two releases share one page without saying so.** Today's app and the next release differ (fields, forms, Techne);
   pages generated from the app's `next` sit beside pages written for today.

## 3. Proposal: the shape of human docs

1. **One picture page: "How Parachute fits together"** (`/docs/use/how-it-fits/`, built). Vault, your AI, the app (the
   shell), applets, services: one drawing, a line each, one example start to end, and the words once in a fold. Linked
   from /docs/, the five-minute guide, How it works, and the two new Build guides.
2. **Guides that do one thing each, written to a person.** A person does the step; where an AI does it, the guide
   says "ask your AI" and gives the words. Version notes go to one line at the end ("From the app's next release"), or
   the page's status line, never before the first sentence.
3. **Reference kept for AIs and builders, after the guides.** Each door lists its guides, then its reference. The
   recipe an AI follows (`make-an-applet`), the component catalogue, the worked examples and the packs move under
   Reference (built: `_data/doorPages.json` `reference`). Addresses don't change, so twins, `llms.txt`, `index.json`
   and core's `docs` tool keep working.
4. **One page on other services** (`/docs/build/other-services/`, built) answering Aaron's questions: what's built in
   (a Nostr relay such as Buzz; any https server with none, NIP-98 or a token; Techne from the next release), what the
   person sees, an example of each, and what a new kind takes (a change to the app, on purpose).
5. **Fix the contradictions at their source** (how-it-works fields line fixed here; forms, "Older apps", `fields.app`
   come from the app's docs and belong to it).

### Outline: where every page goes

Built in the prototype: **bold**. The rest is the plan.

- **Use** — guides: **Five-minute guide** (revised: no dead end at the connector, "Sign in (a new email makes an
  account)", why Read & write), **How it fits together** (new), Connect your AI (next: screenshots out of the second
  fold; test records to the page's `checked`), Your home, Live pages (claude-artifacts: cut to the person's half; the
  artifact recipe to Build's reference), Skills, Start from a pack, Coming from Notion, Share a vault, What Allow means.
- **Build** — guides: **Your first applet** (new), **Buzz, Techne and other servers** (new), How it works (**fixed
  contradiction**; next: its layer table defers to the picture page), A page or an applet (next: a person's version
  first, the AI's rule in a fold), Shape a vault, Make a type, Write records, Make a bundle, Change the look, Make it
  feel good, Keys and scopes, Scripts and the REST API. Reference: **Applet recipe, in full** (make-an-applet),
  **Components**, **Three applets to copy from**, **the three packs**, and the generated reference (unchanged).
- **Run**, **Fix**: unchanged in shape. Run's own-cloudflare (1,959 words) wants the same split later.

### Subtract

The picture page replaces the layer table's job as the place that explains the pieces (how-it-works keeps the walk).
"Your first applet" replaces make-an-applet as the person's entry; make-an-applet stays as the AI's recipe. No new
mechanism: reference grouping reuses the existing Guides/Reference split, widened from `reference/` to a list.

## 4. Built, and walked again (12-02, after Aaron's yes to the nine calls)

Aaron said yes to all nine leans. Built on top of the prototype: Connect your AI (step one generic, one plain "Works"
line per app, the dated test record in `checked`, Claude's screens beside its menu, own-server words in the fine
print); Live pages (the person's half first; the rules and the template in a fold, still at `use/claude-artifacts`
because core's docs tool and its contract test read the template there, so it did not move to Build's reference);
A page or an applet (the AI's rule in a fold); How it works (the table points to the picture; written to "you"); the
version patches at the end of every page; the pack's shelf words everywhere; the Build guides that told an AI what to do
now say what your AI does; a light pass on the Use guides. Follow-ups: the form contradiction and `fields.app` are
written for today's app with one next-release line (today's `main` has 7 words and no form submit; `next` has 12 and
forms); the Components "Older apps" pointer was already fixed upstream (it links the app's guide, which has the
section); the generated applet reference now says it describes the next release and that today's app is level 1.

**The re-walk.** Same three readers and the control, with prompts rebuilt from §1's method (the original transcripts
weren't reachable), run on `main` (before) and on this branch (after), each a fresh model reading only the built site.

| Run | Maya | Dev | Sam | Total |
|---|---|---|---|---|
| main, first run | 15 | 16 | 16 | 47 |
| main, second run | 29 | 25 | 20 | 74 |
| branch, before the re-walk fixes | 28 | 17 | 15 | 60 |
| branch, final | 14 | 17 | 18 | 49 |

The same site walked twice gave 47 and 74, so a single count says little; the study's 72 used other prompts. What
moved is clearer than the totals:

- **Dev**: on `main` both runs named the same worst place, "mark read" answered both ways (How it works vs Make an
  applet) and the pack's shelf words not matching the example. On the branch the answer is one ("not in today's app;
  from the next release"), said right after the ask; the shelf words match. His walks still want a picture of the card.
- **Sam**: on `main` his four questions were answered partly, partly, partly, not, all from the reference. On the
  branch: answered, partly, answered, answered, from one guide. Left: no way for an applet to summarise (no model of its
  own), whether an applet runs unattended, the Techne method table and how to find a circle's id are off-site.
- **Maya**: the ChatGPT test log and the self-host words inside her steps are gone. Left: ChatGPT has no menu path
  (not walked step by step: it says so in `checked`), "MCP connector" on the homepage, and How it fits reads as builder
  material to her.
- **The control** (a fresh AI, docs only): first applet 75% on today's app for everything but the tap, which it now
  knows fails today (5%), and 75–80% on the next release; Buzz + Techne 3–5% on today's app (correctly: Techne is in
  the next release and a browser can't sign), 40–45% on the next release, against 10% in the study. Its guesses left:
  the relay event's shape, whether `access: []` is valid, the room and circle ids.
