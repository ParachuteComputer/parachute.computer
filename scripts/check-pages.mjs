#!/usr/bin/env node
// npm run check:pages: the built site (_site) in a real browser, used as a person would. Exits 1 on any failure.
// - the homepage's stage plays its three turns in one flow (Claude files, ChatGPT finds, a local model ticks off),
//   Pause holds it, and with reduce-motion nothing plays and the three turns show together;
// - the homepage has no AI selectors: no button, tab or other control named after an AI, in any mode;
// - Connect your AI is one flow with no tabs; its notes for some apps open by a tap and by a link to them (the
//   homepage's included), and say how far each app is tested;
// - the homepage's three real screens (the app, an applet, a live page) load and fit at each width, a phone gets the
//   app's phone screen, and Start's three steps link to Cloud sign-up, self-host, Connect your AI and the guide;
// - the docs page's "All N pages" lists every page of its door;
// - none of these pages scrolls sideways, at 320, 390 or 1280 wide, and the way in stays on screen.
// CHROMIUM_PATH=/usr/bin/chromium uses a browser already on the machine instead of Playwright's own.
import fs from "node:fs";
import http from "node:http";
import path from "node:path";
import { chromium } from "playwright";

const SITE = "_site";
const TYPES = { ".html": "text/html; charset=utf-8", ".css": "text/css", ".js": "text/javascript", ".json": "application/json", ".svg": "image/svg+xml", ".webp": "image/webp", ".mp4": "video/mp4", ".png": "image/png", ".woff2": "font/woff2", ".md": "text/markdown; charset=utf-8", ".txt": "text/plain; charset=utf-8" };
const server = http.createServer((req, res) => {
  let p = path.join(SITE, decodeURIComponent(new URL(req.url, "http://x").pathname));
  if (!path.resolve(p).startsWith(path.resolve(SITE))) { res.writeHead(403).end(); return; }
  if (fs.existsSync(p) && fs.statSync(p).isDirectory()) p = path.join(p, "index.html");
  if (!fs.existsSync(p)) { res.writeHead(404).end("not found"); return; }
  res.writeHead(200, { "content-type": TYPES[path.extname(p)] || "application/octet-stream" }).end(fs.readFileSync(p));
});
await new Promise((ok) => server.listen(0, "127.0.0.1", ok));
const U = `http://127.0.0.1:${server.address().port}`;

const fails = [];
let passed = 0;
async function check(name, fn) {
  try { await fn(); passed++; } catch (e) { fails.push(`${name}: ${String(e.message || e).split("\n")[0]}`); }
}
const expect = (ok, what) => { if (!ok) throw new Error(what); };

const browser = await chromium.launch(process.env.CHROMIUM_PATH ? { executablePath: process.env.CHROMIUM_PATH } : {});
async function open(url, { watch, ...opts } = {}) {
  const ctx = await browser.newContext({ viewport: { width: 1280, height: 800 }, ...opts });
  const page = await ctx.newPage();
  // watch: record every state of the stage from the moment it exists
  if (watch) await page.addInitScript(() => {
    window.__states = [];
    new MutationObserver(() => {
      const stage = document.querySelector(".stage");
      if (!stage || stage.__watched) return;
      stage.__watched = true;
      window.__states.push(stage.dataset.vault);
      new MutationObserver(() => window.__states.push(stage.dataset.vault)).observe(stage, { attributes: true, attributeFilter: ["data-vault"] });
    }).observe(document, { childList: true, subtree: true });
  });
  const errors = [];
  page.on("pageerror", (e) => errors.push(String(e)));
  await page.goto(U + url, { waitUntil: "load" });
  return { page, errors, close: () => ctx.close() };
}
const vault = (page) => page.locator(".stage").getAttribute("data-vault");
const who = (page) => page.locator(".stage .scene:not(.sizer) .who").innerText();
// Anything a person could press or pick that is named after an AI, anywhere on the page. It works with whatever AI:
// one view, nothing to choose (Aaron, 11-29: the home page "still shows Claude, ChatGPT or Local Model as selectors
// even though they all show the same thing").
const aiSelectors = (page) => page.evaluate(() => {
  const AI = /claude|chatgpt|gpt|openai|gemini|local model|ollama|llama|mistral|grok|copilot/i;
  // a link inside the stage counts too (names that jump to a turn would be links or buttons), and anything marked data-ai
  const controls = '.stage a, [data-ai], [onclick], button, select, option, input, summary, [role="tab"], [role="radio"], [role="option"], [role="switch"], [role="menuitem"], [role="button"], [aria-pressed], [aria-selected], [aria-controls]';
  const named = [...document.querySelectorAll(controls)].filter((el) => AI.test([el.textContent, el.getAttribute("aria-label"), el.value, el.getAttribute("data-ai")].join(" ")));
  const groups = [...document.querySelectorAll('[role="tablist"], [role="radiogroup"], .ai-pick')];
  return [...named, ...groups].map((el) => `<${el.tagName.toLowerCase()}> ${(el.textContent || el.className).trim().slice(0, 40)}`);
});

// ---- the homepage's stage ----
await check("home: the loop plays all three turns, each signed by its AI, and starts again", async () => {
  const { page, errors, close } = await open("/");
  // turn 1: the vault starts without the note, then Claude's note and task land in it
  await page.waitForFunction(() => document.querySelector(".stage").dataset.vault === "before", null, { timeout: 5000 });
  await page.waitForFunction(() => getComputedStyle(document.querySelector(".rec.note")).opacity === "0", null, { timeout: 2000 })
    .catch(() => { throw new Error("the note is in the vault before it was said"); });
  await page.waitForFunction(() => document.querySelector(".stage").dataset.vault === "landed", null, { timeout: 8000 });
  expect((await who(page)) === "Claude", "turn 1 is not Claude's");
  // turn 2: ChatGPT finds them; turn 3: the local model ticks the task off
  await page.waitForFunction(() => document.querySelector(".stage").dataset.vault === "found", null, { timeout: 12000 });
  expect((await who(page)) === "ChatGPT", "turn 2 is not signed ChatGPT");
  await page.waitForFunction(() => document.querySelector(".stage").dataset.vault === "done", null, { timeout: 12000 });
  expect((await who(page)).startsWith("Local model"), "turn 3 is not the local model's");
  expect(await page.locator(".rec.task .done").isVisible(), "the task doesn't show as done");
  // and round again
  await page.waitForFunction(() => document.querySelector(".stage").dataset.vault === "before", null, { timeout: 12000 });
  expect(!errors.length, errors[0]);
  await close();
});
await check("home: no AI selectors: one view, and Pause is the stage's only control", async () => {
  for (const opts of [{}, { reducedMotion: "reduce" }, { javaScriptEnabled: false }, { viewport: { width: 390, height: 800 } }]) {
    const { page, close } = await open("/", opts);
    if (opts.javaScriptEnabled !== false) await page.waitForTimeout(1500);
    const found = await aiSelectors(page);
    expect(!found.length, `the home page has a control named after an AI (${JSON.stringify(opts)}): ${found.join("; ")}`);
    const inStage = await page.locator(".stage").locator('button, a, [tabindex], [onclick], select, input, summary').evaluateAll((els) => els.map((el) => el.getAttribute("aria-label") || el.textContent.trim()));
    // the one link is the caption's, to how far each AI is tested
    expect(inStage.every((n) => n === "Pause" || n === "Play" || n === "How far each AI is tested"), `the stage has a control besides Pause: ${inStage.join(", ")}`);
    await close();
  }
});
await check("home: Pause holds the turn it is on, and Play goes on", async () => {
  const { page, close } = await open("/");
  await page.waitForFunction(() => document.querySelector(".stage").dataset.vault === "found", null, { timeout: 15000 });
  await page.getByRole("button", { name: "Pause" }).click();
  expect(await page.getByRole("button", { name: "Play" }).isVisible(), "Pause didn't become Play");
  await page.waitForTimeout(7000);   // longer than any turn's hold: a loop still running would have moved on
  expect((await vault(page)) === "found" && (await who(page)) === "ChatGPT", "the stage moved while paused");
  expect((await page.locator(".stage .scene:not(.sizer) .txt").innerText()).includes("garden gate"), "ChatGPT's answer isn't shown while paused");
  await page.getByRole("button", { name: "Play" }).click();
  await page.waitForFunction(() => document.querySelector(".stage").dataset.vault === "done", null, { timeout: 12000 });
  await close();
});
await check("home: with reduce-motion nothing plays, and the three turns show together as one thread", async () => {
  // every state the stage passes through is kept from the first frame: a loop that played would empty the vault ("before")
  const { page, close } = await open("/", { reducedMotion: "reduce", watch: true });
  await page.waitForTimeout(4000);
  const states = await page.evaluate(() => window.__states);
  expect(!states.includes("before") && !states.includes("found") && states[states.length - 1] === "done", `the stage moved with reduce-motion on (${states.join(" → ")})`);
  const names = await page.locator(".stage .scene:visible .who").allInnerTexts();
  expect(names.length === 3 && names[0] === "Claude" && names[1] === "ChatGPT" && names[2].startsWith("Local model"), `the thread is signed ${names.join(", ") || "by no one"}`);
  for (const said of ["Saved a note and a task", "garden gate. Still open", "ticked off"])
    expect(await page.locator(".stage .scene.sizer").getByText(said).first().evaluate((el) => { const r = el.getBoundingClientRect(); return r.height > 0 && getComputedStyle(el).opacity === "1" && getComputedStyle(el).visibility === "visible"; }), `"${said}…" isn't there to read`);
  expect(await page.locator(".stage .scene[aria-hidden]").count() === 0, "a turn that shows is hidden from a screen reader");
  expect(await page.locator(".rec.task .done").isVisible(), "the vault isn't as the last turn leaves it");
  expect(await page.locator(".ai-bar .pause").isHidden(), "Pause shows though nothing plays");
  await close();
});
await check("home: nothing below the stage moves when the turn changes, on a narrow phone", async () => {
  const { page, close } = await open("/", { viewport: { width: 320, height: 800 } });
  const heights = [];
  for (const state of ["landed", "found", "done"]) {
    await page.waitForFunction((s) => document.querySelector(".stage").dataset.vault === s, state, { timeout: 15000 });
    await page.waitForTimeout(900);   // the answer is in
    heights.push(await page.locator(".stage").evaluate((el) => Math.round(el.getBoundingClientRect().height)));
  }
  expect(new Set(heights).size === 1, `the stage is ${heights.join(", ")}px tall by turn`);
  // Pause has its 44px, and the label doesn't run under it
  const { pause, gap } = await page.locator(".ai-bar .pause").evaluate((el) => {
    const p = el.getBoundingClientRect();
    return { pause: p.width, gap: p.left - document.querySelector(".ai-label").getBoundingClientRect().right };
  });
  expect(pause >= 44, `Pause is ${pause}px wide`);
  expect(gap >= 0, `the label runs ${Math.round(-gap)}px under Pause`);
  await close();
});
await check("home: without script the first turn's last frame is there to read", async () => {
  const { page, close } = await open("/", { javaScriptEnabled: false });
  expect(await page.getByText("Saved a note and a task, linked to Maya.").isVisible(), "Claude's answer isn't shown");
  expect(await page.locator(".rec.note").evaluate((el) => getComputedStyle(el).opacity === "1"), "the note isn't in the vault");
  expect((await page.locator(".stage button:visible").count()) === 0, "a button that does nothing is shown");
  await close();
});

// ---- Connect your AI ----
const CONNECT = "/docs/use/connect-your-ai/";
const NOTES = "#notes-for-some-apps";
await check("connect: one flow for any AI, with notes for some apps one tap away", async () => {
  const { page, errors, close } = await open(CONNECT);
  // the flow is there without opening anything: the address, and the three steps
  expect((await page.locator(".doc-body pre").first().innerText()).trim() === "https://my.parachute.computer/mcp", "the address isn't the first thing to copy");
  expect(await page.locator(".doc-body .code-frame .copy-btn").first().isVisible(), "the address has no Copy");
  expect((await page.locator(".doc-body > ol").first().locator("> li").count()) === 3, "the flow isn't three steps");
  expect((await page.getByRole("tab").count()) === 0, "there are tabs: the page is one flow");
  // the notes are folded, and say how far each app is tested
  const notes = page.locator(NOTES);
  expect(!(await notes.locator("li").first().isVisible()), "the notes are open before anyone asked");
  await notes.locator("summary").click();
  // one plain line per app on how well it works (T-476: the dated test records are in the page's `checked`, not here)
  for (const app of ["Claude.", "ChatGPT.", "Local-model apps."]) {
    const line = notes.locator("li", { has: page.locator("strong", { hasText: app }) }).first();
    expect(await line.isVisible(), `the notes have no line for ${app}`);
    expect(/\bWorks\b/.test(await line.innerText()), `the notes don't say how well ${app} works`);
  }
  expect(await notes.locator("img").count() >= 3, "the screens aren't in the notes");
  expect(!errors.length, errors[0]);
  await close();
});
await check("connect: a link to the notes opens them, below what is pinned, on a phone too", async () => {
  for (const width of [320, 390, 1280]) {
    const { page, close } = await open(CONNECT + NOTES, { viewport: { width, height: 800 } });
    await page.waitForFunction((id) => document.querySelector(id).open, NOTES, { timeout: 2000 }).catch(() => { throw new Error(`at ${width} the link didn't open the notes`); });
    const { top, covered } = await page.evaluate((id) => {
      const fold = document.querySelector(id).getBoundingClientRect();
      const over = [...document.querySelectorAll(".site-nav, .toc")].map((el) => [getComputedStyle(el).position, el.getBoundingClientRect()])
        .filter(([pos, r]) => ["sticky", "fixed"].includes(pos) && r.left < fold.right && r.right > fold.left);   // pinned, and above the fold's column
      return { top: fold.top, covered: over.length ? Math.max(...over.map(([, r]) => r.bottom)) : NaN };
    }, NOTES);
    expect(!Number.isNaN(covered), "nothing is pinned above the page: has the nav been renamed?");
    expect(top >= covered - 1 && top < 800, `at ${width} the notes sit at ${Math.round(top)}, under what is pinned to ${Math.round(covered)}`);
    await close();
  }
});
await check("connect: the homepage's link about testing lands on the open notes", async () => {
  const { page, close } = await open("/", { reducedMotion: "reduce" });
  await page.locator(".stage figcaption a").click();
  await page.waitForURL("**" + CONNECT + NOTES);
  await page.waitForFunction((id) => document.querySelector(id).open, NOTES, { timeout: 2000 }).catch(() => { throw new Error("the notes aren't open"); });
  await close();
});
await check("connect: a bad #fragment harms nothing, and without script the notes still open", async () => {
  const bad = await open(CONNECT + "#%");
  expect(!bad.errors.length, bad.errors[0]);
  await bad.close();
  const { page, close } = await open(CONNECT, { javaScriptEnabled: false });
  await page.locator(NOTES + " summary").click();
  expect(await page.locator(NOTES).locator("li").first().isVisible(), "the notes don't open without script");
  await close();
});

// ---- the docs page ----
await check("docs: All N pages lists every page of its door", async () => {
  const { page, close } = await open("/docs/");
  const index = JSON.parse(fs.readFileSync(path.join(SITE, "docs/index.json"), "utf8"));
  for (const door of ["use", "build", "run", "fix"]) {
    const card = page.locator(".door-card", { has: page.locator(`h2 a[href="/docs/${door}/"]`) });
    const want = index.pages.filter((p) => p.door === door).length;
    await card.locator("summary").click();
    const got = await card.locator("details li a").count();
    expect(got === want, `${door}: the fold lists ${got} pages, the door has ${want}`);
    expect((await card.locator("summary").innerText()).includes(String(want)), `${door}: the fold's label doesn't say ${want}`);
  }
  await close();
});

// ---- the homepage's real screens and its three steps ----
for (const width of [320, 390, 1280]) {
  await check(`home at ${width}: the three real screens load and fit, and the three steps lead where they say`, async () => {
    const { page, close } = await open("/", { viewport: { width, height: 800 }, reducedMotion: "reduce" });
    const shots = page.locator(".home-see img:visible, .home-see video:visible");
    expect(await shots.count() === 3, "the app, an applet and a live page aren't all shown");
    for (let i = 0; i < 3; i++) {
      await shots.nth(i).scrollIntoViewIfNeeded();
      // a picture has loaded; the recording shows its first frame until it plays (that frame is fetched below)
      await shots.nth(i).evaluate((el) => el.tagName === "VIDEO" || (el.complete && el.naturalWidth > 0) || new Promise((ok, no) => { el.onload = ok; el.onerror = () => no(new Error(el.currentSrc + " didn't load")); }));
      const box = await shots.nth(i).boundingBox();
      expect(box.x >= 0 && box.x + box.width <= width, `screen ${i + 1} runs off the page`);
      expect(box.width >= Math.min(width, 280) - 40, `screen ${i + 1} is only ${Math.round(box.width)}px wide: too small to read`);
    }
    const poster = await page.request.get(U + await page.locator(".see-loop").getAttribute("poster"));
    expect(poster.ok(), "the recording's first frame is missing");
    // a phone gets phone-size screens (the applet as a still); wider, the applet is its recording, still with reduce-motion
    const names = await shots.evaluateAll((els) => els.map((el) => (el.poster || el.currentSrc).split("/").pop()));
    const want = width <= 720 ? ["app-vault-phone.webp", "app-applet-phone.webp", "chat-live-page-phone.webp"] : ["app-vault.webp", "app-applet-tick.webp", "chat-live-page.webp"];
    expect(String(names) === String(want), `at ${width} the screens are ${names}`);
    if (width > 720) {
      await page.locator(".see-loop").scrollIntoViewIfNeeded();
      await page.waitForTimeout(600);
      expect(await page.locator(".see-loop").evaluate((v) => v.paused && v.currentTime === 0), "the recording played with reduce-motion on");
      // but a press is the reader asking for it: then it plays
      await page.locator(".see-loop").click();
      await page.waitForFunction(() => { const v = document.querySelector(".see-loop"); return !v.paused && v.currentTime > 0.2; }, null, { timeout: 8000 });
    }
    // Start goes to the sign-up, not to a docs page (T-476: Aaron's Start kept landing on the guide)
    for (const sel of [".site-nav a.btn-primary", ".hero-actions a.btn-primary"])
      expect(await page.locator(sel).getAttribute("href") === "https://my.parachute.computer/", `${sel} doesn't go to the Cloud sign-up`);
    expect(await page.locator(".hero-actions a.link-arrow").getAttribute("href") === "/docs/run/self-host/", "self-host isn't beside Start");
    const hrefs = await page.locator(".home-start .steps a").evaluateAll((as) => as.map((a) => a.getAttribute("href")));
    for (const h of ["https://my.parachute.computer", "/docs/run/self-host/", "/docs/use/connect-your-ai/", "/docs/use/start/"])
      expect(hrefs.includes(h), `Start has no link to ${h}`);
    await close();
  });
}

await check("home: the applet's recording plays once it is on screen, and a press pauses it", async () => {
  const { page, errors, close } = await open("/");
  const clip = page.locator(".see-loop");
  expect(await clip.evaluate((v) => v.paused), "the recording plays before anyone has scrolled to it");
  await clip.scrollIntoViewIfNeeded();
  await page.waitForFunction(() => { const v = document.querySelector(".see-loop"); return !v.paused && v.currentTime > 0.3; }, null, { timeout: 8000 });
  // a press holds it, from the keyboard too, and the next press lets it go on
  await clip.focus();
  await page.keyboard.press("Enter");
  const held = await clip.evaluate((v) => v.currentTime);
  await page.waitForTimeout(700);
  expect(await clip.evaluate((v, at) => v.paused && Math.abs(v.currentTime - at) < 0.05, held), "Enter didn't pause the recording");
  await clip.click();
  await page.waitForFunction(() => !document.querySelector(".see-loop").paused, null, { timeout: 3000 });
  expect(!errors.length, errors[0]);
  await close();
});

// ---- widths ----
for (const width of [320, 390, 1280]) for (const url of ["/", "/docs/", "/docs/use/start/", CONNECT]) {
  await check(`${url} at ${width}: nothing scrolls sideways, the way in is on screen`, async () => {
    const { page, close } = await open(url, { viewport: { width, height: 800 }, reducedMotion: "reduce" });
    const over = await page.evaluate(() => document.documentElement.scrollWidth - innerWidth);
    expect(over <= 0, `the page is ${over}px wider than the screen`);
    for (const name of ["Docs", "Start free"]) {
      const box = await page.locator(".site-nav").getByRole("link", { name, exact: true }).boundingBox();
      expect(box && box.x >= 0 && box.x + box.width <= width, `"${name}" in the nav is off screen`);
    }
    await close();
  });
}

await browser.close();
server.close();
if (fails.length) {
  console.log(fails.map((f) => "FAIL " + f).join("\n"));
  console.log(`${fails.length} failed, ${passed} passed`);
  process.exit(1);
}
console.log(`PASS: ${passed} checks in a browser (the stage, the real screens and Start, Connect your AI, the docs page, three widths)`);
