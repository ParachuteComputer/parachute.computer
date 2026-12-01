---
title: "Several vaults"
summary: "A vault is for an audience; a topic is a folder. With more than one vault, Vault lists them, a new note lands where you are, and your AI is told which vault is yours and which other people read."
door: use
order: 3.9
checked: "parachute-core next 1e5636a6 (core #191) packages/vault/core/src/account-brief.ts, packages/hub/src/vault-words.ts, contracts/suites/door/several-vaults.test.ts; parachute-cloud door/0.9 3f2f2b6 (cloud #478, #481, #484) workers/identity/src/vault-words.ts, account-mcp.ts sharedTarget; parachute next 81d9733 (app #270) applets/vault.tsx, src/vault/several.ts, src/vault/words.ts"
---

Most people need one vault. With one, the word never comes up: Vault says **Notes**, and nothing asks you to pick.

## When to make a second vault

A vault is for an audience: the people, AIs and apps that may see it. Make a new one when the audience is new:

- you share it with someone (the family's, a project's);
- someone shares theirs with you;
- something must not see the rest (an AI you keep away from your journal, a work app).

A topic, a project or a year is a folder in a vault you have. Search and links work inside one vault without help.

## What you see

With two or more, **Vault** opens on a short list:

- **Yours**, with your **main** vault marked. Your main vault is where a thing goes when you don't say where.
- **Shared with you**, with what you may do there.
- **Search all vaults**: each result says which vault it is in.

Tap a vault to open it. One the device hasn't opened yet says **not opened here**; the first tap asks its Parachute once, for reading. The first change you make asks for writing. Under a vault's name one line says who sees it: **Yours**, or **Shared** (and **Yours alone** or the names once its Sharing screen has been opened).

A new note lands in the vault you are in. From the list it goes to your main vault, and the list says so.

**Hide a vault** takes one off the list and out of the search. It is still yours; **Show** brings it back.

## What your AI is told

An AI you connect to all your vaults (the one address under **Connect**) is told, each time it connects:

- which vault is your main one, and that things go there unless you name another;
- which vaults other people read, and that a thought about a shared topic is yours until you say to put it with the shared notes;
- what each vault is for, in your own words.

Say what a vault is for in **Vault → the vault → Sharing → What your AI is told**: one line, like "the household's shopping, chores and trips". Only you can set it. A vault's own description is not used: other people can write that.

In our runs before this, an AI put 5 of 18 private notes into a vault someone else reads. With it, none of 18 (Claude Haiku and Sonnet, three vaults, made-up notes, 12-01). It lowers mistakes; it is not a wall. The wall is the next part.

## A vault shared with you starts at Read for your AI

Your AI can read a vault someone shares with you, through the same one address. It can't write there until you allow it, once, for that vault: other people read what it writes.

Ask it to add to a shared vault before that and it says it may only read it, gives you the link, and writes nothing anywhere else. The link opens your account's page for that vault: **Let my AI write there too**. You can take it back on the same page.

It is never more than you were given: if you can only read the vault, so can your AI. If the owner ends the share, your AI is out at its next call.

<details>
<summary>What isn't here yet</summary>

- Your main vault is chosen per device (Settings). Each device tells your Parachute its choice; they don't yet agree by themselves.
- Moving a note or a folder between vaults, and making a vault from a folder in one step.
- A vault on another Parachute that is shared with you shows in the list, and your AI reaches it, but the app doesn't open it yet.

</details>
