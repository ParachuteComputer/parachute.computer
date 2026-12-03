# Make a vault, move notes between them

> Make a vault from the app, share a folder as its own vault, move a note, choose where Journal and Capture work, and keep one main vault on every device.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/use/make-a-vault.md

A vault is where your notes live ([how it fits](https://parachute.computer/docs/v/0.8/use/how-it-fits.md)), and each vault is for an audience: the people, AIs and apps that may see it. A topic is a folder in a vault you have.

## Make a vault

Tap **New vault** on Vault's list of vaults, or in **Settings** beside *Add a Parachute* and *Accept an invite*. With one vault, it is among the buttons under your notes.

One screen asks **Who is it for?**

- **People I'll share it with.**
- **An AI or app I keep apart.**
- **Just me, for a topic.** This offers a folder in your main vault instead, and opens a new note in it.

For the first two, give it a name. "Podcast" becomes `podcast`. The name is part of its address and can't change later. You can add a line, **What it's for**, which your AI is told. **Make the vault** makes it on your Parachute and opens it in Vault.

On a Parachute you run yourself, making a vault needs your key. Without it, the app says to make it on that Parachute's own page. On Parachute Cloud it uses your sign-in and shows no page.

## A vault made somewhere else

A vault made in the Cloud console, on another device or by an AI shows in Vault's list as **not opened here** when you come back to the app or open the list. Nothing to reload. Tap it to open it.

## Share a folder

On an open top folder of one of your own vaults, **Share this folder** turns it into a vault of its own. One screen shows what moves (how many notes and the first names) and what doesn't carry:

- links to those notes from the old vault stop working;
- their history stays in the old vault.

Notes with pictures or files attached can't move yet. They are named before anything moves. One button makes the vault, moves the notes and opens its **Sharing**, to invite people. Words, fields, types, tags and dates carry.

## Move a note

On a note, **Move** goes two ways:

- **To another folder of the same vault.** The same note with a new path. Links and history are kept.
- **To another vault you may change.** A copy is made there, and the original is deleted only after the copy is there. Links from the old vault stop working. A published note must be unpublished first. Attached files don't move yet.

## Where Journal and Capture work

Journal and Capture are Parachute's own applets. In **Settings → Applets**, under *Parachute's applets*, each has a row: *Journal · Works in: kitchen · Change*. The sheet asks **Where does Journal work?** The applet's menu says **Where it works**.

Capture can work in several of your own vaults. With two or more ticked, one line over it says *to kitchen ▾*. Tap it to send this one note to another ticked vault. Capture starts on your main vault every time it opens.

## One main vault on every device

Choosing your main vault in **Settings** is signed with your key and kept in each of your vaults. Your other devices follow the newest choice when the app opens or comes back into view. A record no trusted key signed is ignored. A device without your key keeps its own choice.

---

For people: https://parachute.computer/docs/use/make-a-vault/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute app next, PRs #287, #289, #291 (src/views/NewVault.tsx, Settings, applets/vault.tsx, docs/VAULT.md, docs/ACCESS.md); parachute-cloud #488 (GET /account/vaults/<vault>/listing)

