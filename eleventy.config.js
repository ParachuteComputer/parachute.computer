const fs = require("node:fs");

const ORIGIN = require("./_data/site.js").origin;
const VERSIONS = require("./_data/versions.json");

/** A docs page's markdown without its front matter (read once per page). */
const bodies = new Map();
const bodyOf = (doc) => {
  if (!bodies.has(doc.inputPath)) bodies.set(doc.inputPath, fs.readFileSync(doc.inputPath, "utf8").replace(/^---\r?\n[\s\S]*?\r?\n---\r?\n/, ""));
  return bodies.get(doc.inputPath);
};

/** A docs page as an agent reads it: the page's own markdown, its title and summary on top, no front matter.
 *  With a version (a /docs/v/<version>/ copy), links stay in that version and one line on top says which it is. */
function mdTwin(doc, version) {
  const base = version ? `${ORIGIN}/docs/v/${version.version}` : `${ORIGIN}/docs`;
  const raw = bodyOf(doc).trim()
    // a fold on the page (<details>) is plain text to an agent: its summary as a bold line, everything in it kept
    // (written as `<details>`, then `<summary>…</summary>` on its own line; `npm run check` fails on any other shape)
    .replace(/^<details[^>]*>[ \t]*\n<summary>(.*?)<\/summary>[ \t]*$/gm, "**$1**").replace(/^<\/details>[ \t]*(\n\n?|$)/gm, "")
    // links to other docs pages point at their markdown, with the host, so an agent can follow them (or ask the docs
    // tool for the same name); other site links get the host
    // (a page is a door and a name, `build/make-a-type`; a door alone, `/docs/build/`, has no twin and stays a page)
    .replace(/\]\(\/docs\/([a-z0-9-]+\/[a-z0-9/-]+?)\/?(#[^)]*)?\)/g, (_m, p, h = "") => `](${base}/${p}.md${h})`)
    .replace(/\]\(\/(?!\/)([^)]*)\)/g, `](${ORIGIN}/$1)`);
  const d = doc.data;
  const head = [`# ${d.title}`, "", `> ${d.summary}`, ""];
  if (version) head.push(`**Parachute ${version.version}${version.status === "current" ? " (current)" : ""}:** ${version.note} Latest: ${ORIGIN}/docs/${d.slug}.md`, "");
  if (d.status && d.status !== "current") head.push(`**${d.status === "next" ? "Next release" : "Coming"}:** ${d.status_note || ""}`, "");
  const foot = ["", "---", "", `For people: ${ORIGIN}/docs/${d.slug}/ · All pages: ${ORIGIN}/llms.txt · Search: ${ORIGIN}/docs/index.json`];
  if (d.checked) foot.push(`Checked against the code: ${d.checked}`);
  return [...head, raw, ...foot].join("\n") + "\n";
}

/** A docs page's headings (## and ###) from its markdown, for the index an AI searches. */
function headingsOf(doc) {
  const raw = bodyOf(doc).replace(/```[\s\S]*?```/g, "");
  return [...raw.matchAll(/^#{2,3} +(.+?) *$/gm)].map((m) => m[1].replace(/`/g, ""));
}

/** docs/index.json: every page, the versions, and which page fixes which refusal (a page's `errors` front matter). */
function docsIndex(docs) {
  const errors = {};
  const pages = docs.map((doc) => {
    const d = doc.data;
    for (const [type, anchor] of Object.entries(d.errors || {})) {
      if (errors[type]) throw new Error(`error_type ${type} is on two pages: ${errors[type]} and ${d.slug}`);
      errors[type] = `${d.slug}${anchor ? "#" + anchor : ""}`;
    }
    return {
      topic: d.slug, title: d.title, summary: d.summary, door: d.door,
      md: `${ORIGIN}/docs/${d.slug}.md`, html: `${ORIGIN}/docs/${d.slug}/`,
      headings: headingsOf(doc), errors: Object.keys(d.errors || {}),
    };
  });
  return {
    about: "Parachute's docs, for an AI. Fetch a page's `md`; for a version, " + `${ORIGIN}/docs/v/<version>/<topic>.md` + " (major.minor, from `versions`). `errors` maps a refusal's error_type to the page (and section) with its fix.",
    origin: ORIGIN, current: VERSIONS.current,
    versions: VERSIONS.versions.map(({ version, status, note }) => ({ version, status, note, md: `${ORIGIN}/docs/v/${version}/<topic>.md` })),
    latest: `${ORIGIN}/latest.json`,
    pages, errors,
  };
}

module.exports = function (eleventyConfig) {
  eleventyConfig.addFilter("mdTwin", mdTwin);
  eleventyConfig.addFilter("docsIndex", docsIndex);
  // Every docs page under every version that isn't frozen: its markdown (frozen ones are copied from
  // docs-versions/<version>/ instead).
  eleventyConfig.addCollection("versionedDocs", (api) => {
    const docs = api.getFilteredByGlob("docs/**/*.md");
    return VERSIONS.versions.filter((v) => !v.frozen).flatMap((version) => docs.map((doc) => ({ version, doc })));
  });
  // Every version's address for a person, frozen or not (/docs/v/<version>/<page>/ is what a refusal's `docs` names):
  // a page that sends them to today's page.
  eleventyConfig.addCollection("versionedPages", (api) => {
    const docs = api.getFilteredByGlob("docs/**/*.md");
    return VERSIONS.versions.flatMap((version) => docs.map((doc) => ({ version, doc })));
  });
  eleventyConfig.addPassthroughCopy({ "docs-versions": "docs/v" });
  // The markdown a versioned address offers: that version's copy, or today's when a frozen version never had the page.
  eleventyConfig.addFilter("versionedMd", (slug, version) =>
    !version.frozen || fs.existsSync(`docs-versions/${version.version}/${slug}.md`) ? `/docs/v/${version.version}/${slug}.md` : `/docs/${slug}.md`);
  // A summary is a line of markdown: its `code` drawn as code on the page, and plain in a meta description.
  const esc = (t) => String(t ?? "").replace(/&/g, "&amp;").replace(/</g, "&lt;").replace(/>/g, "&gt;").replace(/"/g, "&quot;");
  // Inline code never breaks inside a name; a long one (an address, a call with its arguments) may break after a slash
  // or at a space, and nowhere else.
  const codeTag = (raw) => raw.length > 28
    ? `<code class="long">${esc(raw).replace(/\//g, "/<wbr>")}</code>`
    : `<code>${esc(raw)}</code>`;
  eleventyConfig.addFilter("inlineCode", (t) => String(t ?? "").split(/(`[^`]+`)/).map((part) => /^`[^`]+`$/.test(part) ? codeTag(part.slice(1, -1)) : esc(part)).join(""));
  eleventyConfig.addFilter("plainText", (t) => String(t ?? "").replace(/`([^`]+)`/g, "$1"));
  // The docs, in reading order: by door (use, build, run, fix), then `order`.
  const DOORS = ["use", "build", "run", "fix"];
  // A door's reference: the generated pages (docs/<door>/reference/) and the ones its door names in _data/doorPages.json
  // (`reference`: every key and part, for builders and their AI). A person reads the guides first; the reference comes
  // after them, in the door's list and in reading order. Read when the config loads: restart `--serve` after changing it.
  const REFS = new Set(JSON.parse(fs.readFileSync("./_data/doorPages.json", "utf8")).flatMap((d) => (d.reference ?? []).map((s) => `${d.door}/${s}`)));
  const slugOfItem = (d) => d.inputPath.replace(/^\.\/docs\//, "").replace(/\.md$/, "");
  const isRef = (d) => d.inputPath.includes("/reference/") || REFS.has(slugOfItem(d));
  eleventyConfig.addCollection("docs", (api) =>
    api
      .getFilteredByGlob("docs/**/*.md")
      .sort((a, b) => DOORS.indexOf(a.data.door) - DOORS.indexOf(b.data.door) || isRef(a) - isRef(b) || (a.data.order ?? 99) - (b.data.order ?? 99)));
  eleventyConfig.addFilter("door", (docs, door) => docs.filter((d) => d.data.door === door));
  // One door's labels (_data/doorPages.json) by its name.
  eleventyConfig.addFilter("doorOf", (doorPages, door) => doorPages.find((d) => d.door === door));
  // A reference page's name under the "Reference" heading, without saying "Reference: " again.
  eleventyConfig.addFilter("refName", (t) => { const n = String(t ?? "").replace(/^Reference: /, ""); return n.charAt(0).toUpperCase() + n.slice(1); });
  // A door's pages in two groups: the guides, then the reference (above).
  eleventyConfig.addFilter("guides", (docs) => docs.filter((d) => !isRef(d)));
  eleventyConfig.addFilter("refs", (docs) => docs.filter((d) => isRef(d)));
  // The pages before and after this one, in reading order (all the doors in a row).
  eleventyConfig.addFilter("pager", (docs, url) => {
    const i = docs.findIndex((d) => d.url === url);
    return { prev: i > 0 ? docs[i - 1] : null, next: i >= 0 && i < docs.length - 1 ? docs[i + 1] : null };
  });
  // A page's sections, for "On this page": its h2s, with the ids given below.
  eleventyConfig.addFilter("sections", (html) =>
    [...String(html ?? "").matchAll(/<h2\b[^>]*\sid="([^"]+)"[^>]*>([\s\S]*?)<\/h2>/g)].map((m) => ({ id: m[1], text: m[2].replace(/<[^>]+>/g, "") })));
  // Rendered markdown only (the .md twins are the files as written): every heading gets an id from its text, as
  // GitHub makes them, so `#saved-state` links work and sections can be linked; a table sits in a box that scrolls
  // sideways on a narrow screen rather than squeezing its columns.
  eleventyConfig.amendLibrary("md", (md) => {
    const slug = (t) => t.toLowerCase().trim().replace(/[^\p{L}\p{M}\p{N}_ -]/gu, "").replace(/ /g, "-");
    md.core.ruler.push("heading_ids", (state) => {
      // every heading gets an id, as on GitHub: ids written by hand first, then each heading's text, the next free
      // -1, -2 … for a repeat; the layouts' own ids are taken from the start
      const seen = new Set(["page-start", "doc-contents", "pchute", ...state.tokens.filter((t) => t.type === "heading_open" && t.attrGet("id")).map((t) => t.attrGet("id"))]);
      state.tokens.forEach((t, i) => {
        if (t.type !== "heading_open" || t.attrGet("id")) return;
        const text = state.tokens[i + 1].children.filter((c) => c.type === "text" || c.type === "code_inline").map((c) => c.content).join("");
        const base = slug(text) || "section";
        let id = base, n = 0;
        while (seen.has(id)) id = `${base}-${++n}`;
        seen.add(id);
        t.attrSet("id", id);
      });
    });
    md.renderer.rules.code_inline = (tokens, i) => codeTag(tokens[i].content);
    md.renderer.rules.table_open = () => '<div class="table-wrap"><table>\n';
    md.renderer.rules.table_close = () => "</table></div>\n";
  });
  // Pass through static assets (not processed as templates)
  eleventyConfig.addPassthroughCopy("style.css");
  eleventyConfig.addPassthroughCopy("CNAME");
  eleventyConfig.addPassthroughCopy("assets/**/*");
  eleventyConfig.addPassthroughCopy("archive/**/*");
  // Parachute as an app on Techne: its client metadata, which every sign-in to Techne names as client_id, one file
  // per Techne instance (techne.computer, and its staging under staging/), each made by the app's
  // tools/techne-client-metadata.ts. Served as they are; GitHub Pages names them application/json.
  eleventyConfig.addPassthroughCopy("techne/**/client-metadata.json");
  // Curl-able install scripts (served verbatim, e.g. /install/digitalocean.sh).
  // NB: /install/index.html is a redirect (_data/redirects.json, redirects.njk)
  // — passthrough files and that page land in the same dir without colliding.
  eleventyConfig.addPassthroughCopy("install/**/*");
  // Provider-neutral alias: /install/server.sh is the SAME source file as
  // digitalocean.sh, copied to a second name at build time (single source of
  // truth, byte-identical, never drifts). /start presents server.sh as the
  // one-liner; digitalocean.sh stays served so circulated links don't break.
  eleventyConfig.addPassthroughCopy({ "install/digitalocean.sh": "install/server.sh" });
  // Machine-readable site index (llmstxt.org convention). Since T-476
  // (llms.txt and llms-full.txt are generated from the docs: llms.njk, llms-full.njk.)
  // The agent-facing install runbook, emitted TWICE from ONE source file:
  //   • raw markdown at /install.md — the pasteable URL you hand an agent
  //     (this passthrough copies the file byte-for-byte), and
  //   • rendered HTML at /install/runbook/ — so a human opening it in a
  //     browser gets the site's typography rather than a plain-text dump.
  // 11ty templates the same .md through the normal pipeline; its frontmatter
  // lives in the sibling install-runbook.11tydata.json so the RAW copy carries
  // no YAML noise. Passthrough and template processing are independent, so the
  // two outputs coexist and can never drift — there is only one source.
  eleventyConfig.addPassthroughCopy({ "install-runbook.md": "install.md" });
  // Favicon + webclip + PWA icons at site root
  eleventyConfig.addPassthroughCopy("*.png");
  eleventyConfig.addPassthroughCopy("site.webmanifest");
  // The homepage. ONE self-contained file (all CSS/JS/SVG inlined) — a
  // repo-root artifact you can open directly AND the deployed homepage.
  // Not templated (templateFormats is njk/md only) — copied verbatim.
  // Promoted from the /v2/ candidate route 2026-07-02; /v2/ is now a
  // redirect (v2-redirect.njk) because the preview link circulated.
  // The old homepage is archived at /archive/home-v1/ (rendered snapshot
  // + source), per the archive convention.
  // Since T-476 the homepage is index.njk on the shared layout; the self-contained landing of 2026-07 is archived
  // at /archive/home-v2/.

  // Unlisted business plan. Self-contained HTML (all CSS inlined), copied
  // verbatim to /business-plan/ — not templated, not in any nav, and carries
  // <meta robots noindex> in its own <head>. Shared by direct link only
  // (friends-and-family round), same passthrough pattern as the homepage.
  eleventyConfig.addPassthroughCopy({ "business-plan.html": "business-plan/index.html" });

  // Ignore non-content files
  eleventyConfig.ignores.add("CLAUDE.md");
  // A worker's run files at the root (a brief, its progress and report, a walkthrough, handoff drafts) are never pages
  for (const f of ["BRIEF*.md", "PROGRESS.md", "CONVERSATION.md", "WALKTHROUGH.md", "*-HANDOFF.md", "walkthrough/**"]) eleventyConfig.ignores.add(f);
  eleventyConfig.ignores.add("DEPLOY-subscribe.md");
  eleventyConfig.ignores.add("blog/drafts/**");
  eleventyConfig.ignores.add("node_modules/**");
  eleventyConfig.ignores.add("archive/**");
  // frozen docs versions are files to copy as they are (passthrough above), never templates
  eleventyConfig.ignores.add("docs-versions/**");
  // Subscribe Worker backend assets — not part of the static site output.
  // The Worker deploys via `wrangler deploy` (a separate Cloudflare
  // origin); `migrations/` + `wrangler.toml` are its config, not content.
  eleventyConfig.ignores.add("worker/**");
  eleventyConfig.ignores.add("migrations/**");
  eleventyConfig.ignores.add("wrangler.toml");

  // Date formatting filter (uses UTC to avoid timezone offset issues)
  eleventyConfig.addFilter("dateDisplay", (dateObj) => {
    const d = new Date(dateObj);
    return d.toLocaleDateString("en-US", {
      year: "numeric",
      month: "long",
      day: "numeric",
      timeZone: "UTC",
    });
  });

  // Blog collection: all markdown files in blog/ (not drafts)
  eleventyConfig.addCollection("posts", (collectionApi) => {
    return collectionApi
      .getFilteredByGlob("blog/*.md")
      .sort((a, b) => b.date - a.date);
  });

  return {
    dir: {
      input: ".",
      output: "_site",
      includes: "_includes",
      data: "_data",
    },
    markdownTemplateEngine: "njk",
    htmlTemplateEngine: "njk",
    templateFormats: ["njk", "md"],
  };
};
