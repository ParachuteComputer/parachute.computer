# parachute.computer

Public site + blog for Parachute Computer, built with Eleventy (11ty), served at
**parachute.computer**. The blog is the primary public communication channel.
Standard 11ty repo — `eleventy.config.js` and `_includes/` show how it builds;
this file only carries what the repo can't tell you.

## Gotchas

- **Blog post dates need the `T12:00:00` suffix** (`date: 2026-02-15T12:00:00`).
  A bare date parses as UTC midnight and Eleventy renders it a day early in
  US timezones — the off-by-one is silent and only visible on the rendered site.
- **One layout, one nav** (`_includes/base.njk`), the homepage included (since T-476; the
  2026-07 self-contained landing is archived at `archive/home-v2/`). The nav is four plain words (Docs, Pricing,
  Blog, GitHub) and Start free, which goes straight to the Cloud sign-in at `https://my.parachute.computer/` (where
  a new email makes an account), as does the homepage's main button; the five-minute guide (`/docs/use/start/`) is linked from the
  homepage's Start steps, the docs page and the footer; the docs' four doors are on `/docs/` and beside every docs page.
- **Guides are written to a person** (T-476, Aaron's yes of 12-02): "you", the words to ask your AI, a term said plainly
  or linked to [How it fits together](docs/use/how-it-fits.md) on first use. What only an AI needs (the rule it
  follows, a template, tool shapes) is in a fold or on a reference page; the twin still carries all of it. Write for
  today's release; where the app's next release differs, one line "From the app's next release: …", never above the
  first sentence. A version patch for older servers (*On a 0.8 server:*) goes at the end of the page.
- **The pages a newcomer reads stay light** (the homepage had grown to several times the old one's length and read as heavy; a
  person should get the information without being buried in it). The homepage shows the product instead of describing it: a feeling first
  ("A soft place for your *thoughts* to land.") over the product line ("One vault. Any AI.") and a stage where three AIs take turns over one vault (`index.njk`, `assets/home-loop.js`), then three real
  screens (the app in a browser, an applet being used, a live page: `assets/shots/app-*`, `chat-live-page.webp`; the app's
  are from the app's web build on a throwaway server seeded with the stage's own story, the applet written from the
  recipe's example; retake them when the app's look changes) and the three steps to start. It carries no docs
  index. Depth goes behind a fold, never onto the page: in a docs page write a plain `<details>` with a `<summary>`
  (blank lines inside, so the markdown renders); the markdown twin gives an AI all of it, the summary as a bold line.
  `npm run check` holds the homepage, `/docs/`, Start and Connect your AI to a word budget (words showing before any
  fold is opened); when one fails, cut or fold, don't raise it.
- **It works with whatever AI: one flow, no view per AI.** Parachute is one vault for any AI app that takes an MCP
  connector; Claude is the first tested path, not the only one, and no page gets a tab, card or section per AI. The homepage's stage has no AI names to press
  either: three AIs take their turn in one flow, and Pause is its only control (with reduce-motion the three turns show
  together as one thread). `npm run check` and `check:pages` fail if a control named after an AI appears on the homepage (a button, tab or picker anywhere, or a link in the stage).
  `docs/use/connect-your-ai.md` is one flow (the address, three steps) with its notes for some apps in one fold: where
  the menu is in Claude, ChatGPT and Gemini, how local-model apps connect, one plain line each on how well it works ("Works",
  or "Works" and its one known gap), and Claude's screens beside its menu. The dated test record, and what isn't
  checked yet, is in the page's `checked:` line, not the how-to (a test log reads as doubt to a newcomer). The fine
  print is in a second fold, by topic, not by AI. Change a works line only when a run changes it, and don't claim more
  for ChatGPT, Gemini or local models than the `checked:` line supports. A link to a fold (`…#notes-for-some-apps`) opens it (`_includes/doc.njk`).
- **The docs are `docs/<door>/<page>.md`** (door: use, build, run, fix), each with `title`,
  `summary`, `door`, `order` and `checked` (the code it was checked against) in its front
  matter. Every page is also served as markdown at `/docs/<door>/<page>.md`
  (`docs-md.njk`), and `/llms.txt` and `/llms-full.txt` are generated from them: write a
  page once and both readers get it. The MCP `docs` tool in parachute-core reads these
  `.md` addresses, so a page's address is a contract: rename one only with a redirect.
  `docs/build/reference/` is generated (`npm run docs:sync`): don't edit it by hand. Three more places are generated
  the same way: `docs/build/components.md` (`docs:sync -- components`, from the app's `docs/COMPONENTS.md`, which the
  app makes from its kit), `docs/build/applet-examples.md` and the section between the `<!-- look -->` marks in
  `docs/build/make-an-applet.md` (`docs:sync -- recipes`, from parachute-core's `build-recipes.ts`). Change the
  source, then sync. While their sources are unreleased, the sync writes "not in a release yet" and "From the app's
  next release": drop those clauses in `scripts/docs-sync.mjs` at the release that carries them.
- **What an AI reads, besides the twins** (a contract with core's and Cloud's `docs` tool, T-476):
  `/docs/v/<version>/<page>.md` for each version in `_data/versions.json` (major.minor), `/docs/index.json` (every
  page, its headings, and `errors`: each refusal `error_type` → the page and section with its fix, from a page's
  `errors:` front matter; the Fix door's pages carry them) and `/latest.json` (npm dist-tags of `@openparachute/core` at build; `null` with the reason when npm can't be read; deploy.yml rebuilds main daily so it follows npm). At a release, run
  `npm run docs:freeze -- <old version>` before the pages move on, then add the new version as `current`.
  `SITE_ORIGIN=<url>` builds a copy whose machine-read links point at itself (a preview, or a self-hoster's docs).
- **`npm run check` after a build** (and in CI on every PR): every link on the live pages, the twins, llms.txt and
  llms-full.txt resolves, anchors included; every page exists under every version; every mapped refusal lands on a
  section; the word budgets hold. archive/ and design/ are dated records and aren't checked.
  **`npm run check:pages`** (CI too) drives the built site in a browser: the homepage's stage, Connect your AI, the docs
  page's folds, and no sideways scroll at 320, 390 and 1280. `CHROMIUM_PATH=/usr/bin/chromium` uses a browser already
  on the machine (CI uses the runner's own Chrome this way).
- **Don't publish fast-changing metrics** — file counts, version numbers, test
  counts — anywhere on the site or in this file. They go stale silently and then
  read as truth; link to GitHub for anything that changes frequently. A docs page's
  `checked:` line may name the version it was checked against: that is a dated record of
  a check, not a claim about today.
- **The look is `assets/site.css`**: the app's palette and motion tokens under the app's names, one type scale
  (`--fs-*`), and three open faces served from `assets/fonts/` (SIL OFL, licences beside them). `style.css` is the
  older pages' layer underneath it. The parachute itself is orange (`--canopy`: the mark, the favicon, the large mark
  over the homepage's first line). Since the 11-29 polish the values are the app's Paper look: paper `#fbf8f1`, white
  cards with a soft shadow (`--lift`), the sky's ink for links and ticks (`--accent`), coral for the one action and the
  homepage's italic word (`--primary`; style.css's `--coral*` names point at it), Fraunces for names and the one big
  line (`--display`). Since T-751 (Aaron, 12-15, the warmer feel of the earlier home) a full-width wash runs behind
  every page: sky `#dcebf3` at the head, paper through the middle, sand `#f4ecdd` where it lands, then a band of
  ground as the footer. A slow screen (e-ink, `update: slow`) gets flat paper, no shadows and darker edges. When the
  app's theme moves (`parachute: src/theme/theme.ts`), move these with it.
- **Door labels live in `_data/doorPages.json`** (the docs page's cards, the door pages, the list beside every docs
  page and llms.txt all read them). So does each door's `reference` list: hand-written pages (the applet recipe,
  components, examples, packs) that are listed after the guides, with the generated `reference/` pages, so a person
  meets the guides first. Addresses don't change.

Architecture design notes live in `design/`; update them when the shape they
describe changes, not per commit.
