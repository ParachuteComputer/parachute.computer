# Coming from Notion

> Bring your Notion workspace in as one file: tables stay tables, pages stay pages, and they are yours.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/use/from-notion.md

Your Notion workspace comes in as one file.

## 1. Export it from Notion

The whole workspace, on the web or the desktop app: **Settings**, under **Workspace** choose **General**, then **Export all workspace content**, and choose Markdown & CSV. Notion emails you a link to the .zip (a big workspace can take hours); it lasts 7 days.

One page and what is inside it: **•••** at the top right of the page, **Export**, **Markdown & CSV**, and switch on **Include subpages**. The .zip downloads.

Keep the .zip as it is, without unzipping it.

## 2. Bring it in

In the Parachute app: **Vault**, your vault, **Import from Notion**, and choose the .zip (up to 200 MB of pages and tables, and 150 MB of images and files). On your own server, while your home vault holds nothing of yours, the first screen leads there: **Start here**, **Bring in what you have**.

An export with databases makes types (Parachute's kind of table, below), which today needs [your own server](https://parachute.computer/docs/v/0.8/run/self-host.md). On Parachute Cloud and your own Cloudflare the app says the server doesn't let it make types yet, and changes nothing; that comes with their next update. An export of pages only comes in anywhere.

## What becomes what

| In Notion | In Parachute |
|---|---|
| A database, say Reading List | A type, `reading-list`. Its columns are its fields: dates, numbers, yes/no, lists, and links to other rows stay what they were. Rows a view hid come too. If a column changed kind since your last export, the values that no longer fit go to a text field beside it, and the app says so. |
| A row | A record of that type. The row's page is its words. |
| A page | A record at the same place in the tree |
| A link between pages | A link between records |
| Images and attachments | Files on the record they belong to, linked from its words. Vault shows the pictures. A file over 25 MB, or past 150 MB in all, stays in your export, and the app says which. |

Your pages and tables land under `Notion/<your workspace>/`, so nothing of yours is touched, and a second workspace keeps its own types. Importing the same export again changes nothing. It is listed in Vault under **Packs**, **Installed packs**.

## Then

Open a type in Vault: it is a table you can sort, filter and group, and save as a view, as you would a Notion database. [Connect your AI](https://parachute.computer/docs/v/0.8/use/connect-your-ai.md) and ask it about your work: "Which client work is due next?"

---

For people: https://parachute.computer/docs/use/from-notion/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute applets/vault.tsx (Import from Notion, a record's pictures), src/kit/notion.ts, docs/PACKS.md (From Notion), docs/design/PICTURES.md, e2e/notion.spec.ts; Notion's help page Export your content (www.notion.com/help/export-your-content), read 2026-11-22

