# Start from a pack

> Start a vault with one tap: people and projects, clients and sessions, or a reading list; new records start from a template, and any record can become one.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/use/templates-and-packs.md

A **pack** adds a set of kinds of record (*types*: a person, a meeting, a book) to a vault, each with its fields and a template. A **template** is how a new record starts.

## Add a pack

In the app, open **Vault**, then your vault, then **Add a pack** (on your own server, **Start here** leads there while your home vault holds nothing of yours). Each pack lists what it adds before you tap **Add**, and says afterwards what it added and what it left as you had it:

- [**Core types**](https://parachute.computer/docs/v/0.8/build/packs/core-types.md): people, projects, meetings and tasks, a template for each, and a view of open tasks.
- [**Clients and sessions**](https://parachute.computer/docs/v/0.8/build/packs/clients.md): for a practice (a coach, a tutor, a therapist): clients, a note for each session, the follow-ups you agreed, and a view of the open ones by client.
- [**Reading list**](https://parachute.computer/docs/v/0.8/build/packs/reading.md): books, with a template for notes and a view of what you're reading now.

**Installed packs** shows what a vault has. Adding a pack again changes nothing. A pack makes types, which the app can do today on [your own server](https://parachute.computer/docs/v/0.8/run/self-host.md); on Parachute Cloud and your own Cloudflare it says it can't yet and changes nothing, until their next update. Coming from Notion? [Import your workspace](https://parachute.computer/docs/v/0.8/use/from-notion.md): it lands the same way.

Or ask your AI: "Apply the Core types pack from parachute.computer/docs/build/packs/core-types.md to my vault." It reads [the same pack](https://parachute.computer/docs/v/0.8/build/packs/core-types.md) and adds the same things.

## Start from a template

**New meeting** starts from the meeting template: its headings are there for you to fill in. The template is an ordinary record in `Templates/meeting/`: change it, and new meetings start from your version. Records you made before keep what they have.

## Make your own

On any record, **Make this a template** keeps its headings and makes a template of them. The first template for a kind of record is the one **New** uses.

---

For people: https://parachute.computer/docs/use/templates-and-packs/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute applets/vault.tsx (Packs, New from the template, Make this a template), docs/PACKS.md, src/kit/packs/*.json, e2e/packs.spec.ts, e2e/start.spec.ts

