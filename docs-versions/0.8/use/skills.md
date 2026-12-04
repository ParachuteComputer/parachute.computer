# Skills in your vault

> A skill is a record that teaches your AI how to do one thing your way. Every connected AI may follow it, so only an admin key or a pack you install can add or change one.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/use/skills.md

A **skill** is a record of type `skill`. Its body is instructions, its `description` says when to use it, and every AI connected to your vault may read it and follow it: how you write product copy, how you check in with a client, how you file a receipt.

## How your AI finds them

- **Every AI.** Once your vault has a skill it can see, the connection tells your AI so. It lists them with `query-records { type: "skill" }` and reads the one a task matches before it starts.
- **Claude Code**, with Skills over MCP on: it lists them as skills (`<connector name>:<skill>`, e.g. `parachute:shop-copy`) and loads one only when a task matches. Beside yours it gets two from Parachute: `vault-guide` (your vault's types and fields, made fresh from the vault) and `pages-and-applets` (how to build a screen over your vault, [a live page or an applet](https://parachute.computer/docs/v/0.8/build/page-or-applet.md), and how to choose). Where it isn't on, the way every AI uses (above) works.
- **claude.ai.** When it connects, it lists your vault's skills beside its own, and Parachute's two. In our runs Claude used one unprompted when a task matched: asked for a product card, it loaded the shop's "Brand Design" skill and wrote in its colours and sign-off; asked "How did my week go?", it followed "Weekly Review" step by step. Duet (claude.ai's agent) finds them as records instead.

**Where this works today**

- Parachute's two skills come with 0.9.0 (and 0.9.0-pre.3); a 0.8, 0.9.0-pre.1 or pre.2 server of your own serves only your own skills.
- Skills over MCP in Claude Code: Anthropic is rolling it out. It is on by default for Pro, Max and Ultra; on Team an owner turns it on, and a server you add yourself stays off there unless an admin allows it; Enterprise is coming. `claude -p` gets no skills.
- Asked for an applet (2026-11-28), claude.ai loaded `pages-and-applets` and its applet recipe by itself.

![claude.ai: a product card for Fernhill Pottery's speckled oat mugs, written after Claude read the vault's brand skill, signed "Fired with care."](https://parachute.computer/assets/shots/claude-skill.webp)

## Make one

Your AI needs admin on that vault, the highest of the three levels (read, write, admin) you choose when you connect it ([Keys and what they reach](https://parachute.computer/docs/v/0.8/build/keys-and-scopes.md)): connect it through the vault's own address and give it admin there. At Write it is refused. Then ask it: "Make a skill for how I write product copy: short sentences, say what it's made of and who made it." Or write it yourself:

```
create-record {
  path: "Skills/Shop copy",
  types: ["skill"],
  fields: { description: "How to write product copy for the shop. Use when writing a listing or a caption." },
  body: "# Shop copy\n\nShort sentences. Say what it's made of and who made it. Read [the voice notes](voice.md)."
}
```

- Its name is the last part of its path as a slug (`shop-copy`), or a `name` field.
- Its files are skill records under its path: `Skills/Shop copy/voice` is `voice.md`. Only skill records count, so nobody can slip a file in beside it. A file without the `skill` type is left out without a warning, and Claude says it "wouldn't open": give each file the type.
- A body that starts with `---` frontmatter is taken whole as a `SKILL.md`, so you can paste one from elsewhere.
- A skill without a `description` isn't listed.

## Who may add or change one

Only an admin key, or a pack you install. A skill is instructions every connected AI may follow, so a skill planted by anyone who can write would keep steering your AI. Any other key is refused with `skill_needs_admin`, which says why. Reading and following skills needs no admin. Deleting one is like deleting any record: history keeps it.

**What the admin rule covers**

It covers making a skill, changing its words or fields, taking the type off, defining the `skill` type itself, and records of a type an admin made under `skill` (`query-records` lists its subtypes with it). An admin key limited to some tags counts as a write key here: a skill reaches every AI on the vault. A rename by a non-admin key never rewrites a skill that links to the renamed record, and a recording attached to a skill never has its transcript written into it.

The generated `vault-guide` shows your types and fields only by name. Anyone who can write may add a type, so it never repeats a type's description as instructions.

## Limits

- **Your own server** has skills and the admin rule once you update to the Parachute release that carries them. **Parachute Cloud has both:** it lists `vault-guide`, `pages-and-applets` and your own, and keeps skill writes to admin.
- **claude.ai reads the list once, when it connects.** A skill added or changed after that isn't seen as a skill in that session (in our runs, Claude noticed the change and read the record instead). Ask it to read the skill by name. Removing the connector and adding it again should refresh the list (not tried yet).
- **Claude Code asks you to allow each version** of a skill (when it isn't in auto mode). A changed skill asks again.

---

For people: https://parachute.computer/docs/use/skills/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: a claude.ai run of 2026-11-28 (T-476 buildskills: skills/get and resources/read of pages-and-applets and its applet.md, unprompted); claude.ai runs of 2026-11-25 (T-476 claudereal RESULTS2 §5: skills/list on 2026-07-28, Brand Design and Weekly Review used unprompted, a file without the type, one list per connection); parachute-core packages/vault/core/src/skills.ts, core/src/skill-files.ts, core/src/vault-projection.ts (SKILLS_LINE), src/mcp-skills.ts, src/mcp-modern.ts; contracts/suites/door/skills.test.ts

