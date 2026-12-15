---
title: "Build a website"
nav: "Build a website"
summary: "Connect a standalone website or web app to a person's Parachute vault with OAuth PKCE and @openparachute/surface-client, hosted anywhere."
door: build
order: 7.5
checked: "T-800 audit (RESEARCH.md, 2026-12-15) against ParachuteComputer/parachute at 7a95ce9d (e2e/website.spec.ts, packages/applet-kit/src/LinkParachute.tsx, docs/WRITE-AN-APPLET.md) and parachute-core at bf066c9e (packages/hub/src/cors.ts, oauth-handlers.ts, hub-server.ts, packages/vault/src/start-vault.ts), plus published @openparachute/surface-client@0.3.7 type definitions (dist/create-vault-surface.d.ts, dist/vault-client.d.ts, dist/vault-types.d.ts; the starter below type-checks against it), and Parachute Cloud's OAuth discovery, `/oauth/token` and `/oauth/register` preflights and vault CORS, read 2026-12-15"
---

A **standalone website** lets you build any web app — your own domain, any frontend framework, any npm package, live
calls to outside APIs — and let each visitor sign in to their own Parachute vault from the browser. There is no backend
to run and no OAuth client to pre-register: any static host works.

For a screen inside the Parachute app (folder-scoped, no host to run) or a quick view beside a Claude chat, see
[A page, an applet or a website](/docs/build/page-or-applet/).

## How sign-in works

1. Your site asks the visitor for their **hub address** (for example `https://my.parachute.computer` for Parachute Cloud,
   or their own server's URL) and **vault name** (for example `home`).
2. [`@openparachute/surface-client`](https://www.npmjs.com/package/@openparachute/surface-client) discovers the hub's
   OAuth endpoints, registers your site automatically with **Dynamic Client Registration (DCR)**, and starts an
   **OAuth 2.1 + PKCE** flow.
3. The visitor signs in on their hub and approves your site on its consent screen. Their consent approves the client
   right away — no separate admin approval step is needed.
4. The hub redirects back to `<your-site>/oauth/callback`. Your site exchanges the code for a token, stores it in the
   visitor's browser, and calls the vault over HTTPS with automatic token refresh.

Cross-origin calls are allowed by design: Parachute hubs echo CORS headers on `/oauth/*`, and vault REST and MCP
endpoints answer with `Access-Control-Allow-Origin: *` and Bearer auth.

## Install

```bash
npm install @openparachute/surface-client
```

Use `@openparachute/surface-client` directly with plain TypeScript/JavaScript or any UI framework (React, Vue, Svelte,
Vite, etc.). Do not try to install `@openparachute/applet-kit`, `@openparachute/applet-host`, or
`@openparachute/surface-render` from npm — those are not published as standalone packages.

## Starter

One self-contained TypeScript module (`src/main.ts` in any Vite or static project): sign in with OAuth PKCE + DCR,
handle `/oauth/callback`, list records, add one, toggle its status with conflict checking, and sign out.

```ts
import { createVaultSurface, type Note } from "@openparachute/surface-client";

const CFG_KEY = "my-reading-site:config";
type Config = { hubUrl: string; vaultName: string };

const loadConfig = (): Config | null => {
  try { return JSON.parse(localStorage.getItem(CFG_KEY) || "null"); }
  catch { return null; }
};

function surfaceFor({ hubUrl, vaultName }: Config) {
  return createVaultSurface({
    clientName: "My Reading Site",
    hubUrl: hubUrl.replace(/\/+$/, ""),
    vaultName,
    scope: `vault:${vaultName}:read vault:${vaultName}:write`,
    redirectUri: `${window.location.origin}/oauth/callback`,
    bootstrap: "dcr",
  });
}

async function start(): Promise<void> {
  const app = document.getElementById("app")!;
  const cfg = loadConfig();

  // 1. Finish OAuth when the hub redirects back to /oauth/callback
  if (window.location.pathname === "/oauth/callback") {
    let failed: unknown = null;
    try {
      if (cfg) await surfaceFor(cfg).handleCallback();
    } catch (err) {
      failed = err; // declined on the hub, or the link expired: start again from the form
      localStorage.removeItem(CFG_KEY);
    }
    window.history.replaceState({}, "", "/");
    if (failed) {
      await start();
      alert(`Sign-in didn't finish: ${failed instanceof Error ? failed.message : failed}`);
      return;
    }
  }

  // 2. Not signed in: ask for hub URL and vault name
  const surface = cfg ? surfaceFor(cfg) : null;
  const client = surface?.getClient() ?? null;
  if (!surface || !client) {
    app.innerHTML = `
      <form id="connect">
        <label>Hub URL <input name="hub" value="https://my.parachute.computer" required /></label>
        <label>Vault <input name="vault" value="home" required /></label>
        <button type="submit">Sign in with Parachute</button>
      </form>`;
    document.getElementById("connect")!.addEventListener("submit", async (e) => {
      e.preventDefault();
      const fd = new FormData(e.currentTarget as HTMLFormElement);
      const next: Config = {
        hubUrl: String(fd.get("hub") || "").trim().replace(/\/+$/, ""),
        vaultName: String(fd.get("vault") || "").trim(),
      };
      localStorage.setItem(CFG_KEY, JSON.stringify(next));
      await surfaceFor(next).login();
    });
    return;
  }

  // 3. Signed in: read and write records in the visitor's vault
  const render = async () => {
    const books: Note[] = await client.queryNotes({ tag: "book", includeMetadata: true, limit: 50 });
    app.innerHTML = `
      <p>Connected to <b id="vault-name"></b> <button id="out">Sign out</button></p>
      <form id="add"><input name="title" placeholder="Book title" required /><button>Add</button></form>
      <ul id="list"></ul>`;
    document.getElementById("vault-name")!.textContent = cfg!.vaultName;
    const list = document.getElementById("list")!;
    for (const b of books) {
      const status = String(b.metadata?.status ?? "want to read");
      const li = document.createElement("li");
      const btn = document.createElement("button");
      btn.textContent = `${status === "read" ? "✓" : "○"} ${(b.path || b.id).replace(/^Books\//, "")}`;
      btn.onclick = async () => {
        try {
          await client.updateNote(b.id, {
            if_updated_at: b.updatedAt,
            metadata: { status: status === "read" ? "want to read" : "read" },
          });
        } catch (err) {
          // Changed elsewhere since this list was read (or offline): say so, then show what's there now
          alert(`Not saved: ${err instanceof Error ? err.message : err}`);
        }
        await render();
      };
      li.append(btn);
      list.append(li);
    }
    document.getElementById("add")!.addEventListener("submit", async (e) => {
      e.preventDefault();
      const title = String(new FormData(e.currentTarget as HTMLFormElement).get("title") || "").trim();
      if (!title) return;
      try {
        await client.createNote({
          path: `Books/${title}`,
          content: "",
          tags: ["book"],
          metadata: { status: "want to read" },
        });
      } catch (err) {
        alert(`Not added: ${err instanceof Error ? err.message : err}`);
      }
      await render();
    });
    document.getElementById("out")!.addEventListener("click", () => {
      surface.logout();
      localStorage.removeItem(CFG_KEY);
      void start();
    });
  };
  await render();
}

start().catch((err) => {
  document.getElementById("app")!.textContent = `Could not connect: ${err instanceof Error ? err.message : String(err)}`;
});
```

Two details to keep in mind when building on this starter:

- **In React (or any render loop):** call `surface.getClient()` once and keep the `VaultClient` in state, a ref, or
  `useMemo` rather than calling `getClient()` on every render. The client refreshes its token automatically on `401`.
- **Method names:** `@openparachute/surface-client` uses the `/api/notes` wire names (`queryNotes`, `createNote`,
  `updateNote`, with `content` and `metadata`), which 0.9 hubs and Parachute Cloud continue to serve alongside
  `/api/records`. Pass `if_updated_at: note.updatedAt` on updates so you never overwrite a change made elsewhere. For
  read-only sites, request `scope: "vault:<name>:read"`.

## Serve `/oauth/callback`

The hub redirects the browser to `<your-site>/oauth/callback?code=…&state=…`, so your static host must return
`index.html` for `/oauth/callback` (rather than a 404). Vite's dev server does this automatically. On common static
hosts:

- **Cloudflare Pages or Netlify:** put a `_redirects` file in your `public/` folder:
  ```text
  /oauth/callback  /index.html  200
  ```
- **Vercel:** add a rewrite in `vercel.json`:
  ```json
  { "rewrites": [{ "source": "/oauth/callback", "destination": "/index.html" }] }
  ```

## What a website can and can't do

- **Whole-vault scope:** an OAuth token for a standalone website grants read (or read and write) across the chosen
  vault, not per-folder access like a Parachute applet. Only link a vault you trust the website with.
- **One vault at a time:** each sign-in links one vault. App-only features — other vaults, app services and relays,
  voice recording, signals, and the app's offline queue — stay inside the Parachute app.
- **Never ship a personal vault key in browser code:** a script or cron job uses a bearer key
  ([Scripts and the REST API](/docs/build/scripts/)), whereas a website always signs each visitor in with OAuth PKCE so
  every person reaches only their own vault.
