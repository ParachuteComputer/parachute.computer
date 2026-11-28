# parachute.computer

Public site + blog for Parachute Computer, built with Eleventy (11ty), served at
**parachute.computer**. The blog is the primary public communication channel.
Standard 11ty repo — `eleventy.config.js` and `_includes/` show how it builds;
this file only carries what the repo can't tell you.

## Gotchas

- **Blog post dates need the `T12:00:00` suffix** (`date: 2026-02-15T12:00:00`).
  A bare date parses as UTC midnight and Eleventy renders it a day early in
  US timezones — the off-by-one is silent and only visible on the rendered site.
- **The header nav lives in two places**: the homepage (`landing-preview.html`)
  and every other page (`_includes/base.njk`). They must stay identical — when
  editing the nav, change both in lockstep.
- **The docs (`/docs/`) wear the new look ahead of the rest of the site** (T-476): their own layout
  (`_includes/docs-base.njk`, with its own nav) and styles (`assets/site.css`, `assets/docs-style.css`). Every other
  page, the homepage included, keeps `base.njk` and `style.css` as they are until the redesign ships (PR #187 makes
  `docs-base.njk` the one layout and drops `docs-style.css`). The docs' markdown tweaks (heading ids, table boxes,
  long code) apply only to files under `docs/`. `npm run check` fails if a page outside `/docs/` loads the docs' styles.
- **The docs are `docs/<door>/<page>.md`** (door: use, build, run, fix), each with `title`,
  `summary`, `door`, `order` and `checked` (the code it was checked against) in its front
  matter. Every page is also served as markdown at `/docs/<door>/<page>.md`
  (`docs-md.njk`), and `/llms.txt` and `/llms-full.txt` are generated from them: write a
  page once and both readers get it. The MCP `docs` tool in parachute-core reads these
  `.md` addresses, so a page's address is a contract: rename one only with a redirect.
  `docs/build/reference/` is generated (`npm run docs:sync`): don't edit it by hand.
- **What an AI reads, besides the twins** (a contract with core's and Cloud's `docs` tool, T-476):
  `/docs/v/<version>/<page>.md` for each version in `_data/versions.json` (major.minor), `/docs/index.json` (every
  page, its headings, and `errors`: each refusal `error_type` → the page and section with its fix, from a page's
  `errors:` front matter; the Fix door's pages carry them) and `/latest.json` (npm dist-tags of `@openparachute/core`
  at build; deploy.yml rebuilds main daily so it follows npm). A refusal's `docs` link is
  `/docs/v/<version>/<page>/#<section>`: renaming a Fix page's heading breaks it. At a release, run
  `npm run docs:freeze -- <old version>` before the pages move on, then add the new version as `current`.
  `SITE_ORIGIN=<url>` builds a copy whose machine-read links point at itself (a preview, or a self-hoster's docs).
- **`npm run check` after a build** (in CI on every PR, and before each deploy): every link on the live pages, the
  twins, llms.txt and llms-full.txt resolves, anchors included; every page exists under every version; every mapped
  refusal lands on a section; the docs' word budgets hold. archive/ and design/ are dated records and aren't checked.
  **`npm run check:pages`** (CI too) drives the docs in a browser at 320, 390 and 1280 wide.
  `CHROMIUM_PATH=/usr/bin/chromium` uses a browser already on the machine.
- **Don't publish fast-changing metrics** — file counts, version numbers, test
  counts — anywhere on the site or in this file. They go stale silently and then
  read as truth; link to GitHub for anything that changes frequently.

Architecture design notes live in `design/`; update them when the shape they
describe changes, not per commit.
