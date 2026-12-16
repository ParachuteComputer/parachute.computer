---
title: "Share a vault with someone"
summary: "Invite a person by email: they type a code we mail them and they're in your vault. End it, or they leave, any time."
door: use
order: 3.8
checked: "parachute (the app) releases and next read 2026-12-10 (the installed app: Android, Mac, Linux from the next release); parachute-cloud door/0.9 14d3605 workers/identity/src/vault-members.ts (T-476 sharing by email); rc.285 214c915, live 2026-12-16, account-mcp.ts sharedTarget and readOnlyRefusal (your AI on a shared vault, read until you allow writing at /account/shared-vault); parachute 63d4784 applets/vault.tsx Sharing, src/views/AcceptInvite.tsx, src/views/Settings.tsx (Shared with you), docs/design/SHARING.md"
---

On Parachute Cloud you can let someone into one of your vaults by their email. They need no password, no app and no key, and it's free for them.

## Invite someone

1. Open the vault, then **Sharing**.
2. **Invite someone**: their email, what you call them, and whether they **Can change** or **Can only read**.
3. **Send**. Parachute mails them the invite.

The invite works for 7 days. Until they accept, it shows under People as **invited**, with **Take back**.

## What they do

1. They open the invite from the mail. It says who invited them, to which vault, and what they may do. Opening it lets nobody in.
2. **Join as** their address: we mail them a 6-digit code.
3. They type the code, and the vault opens in their browser, as yours.

A forwarded invite lets nobody in: the code goes only to the address you invited.

## Who did what

Everything they write carries the name you gave them, in **Changes** and in each note's history. A record can be put back to an earlier version, whoever changed it.

## End it, or leave

- **End**, on their row under People: their next request is refused, on every device. What they wrote stays, under their name.
- **Leave**, in Settings, on that vault's row ("Shared with you"): they can **Take a copy** first (the vault as Markdown files, in a `.tar`).
- Handing the vault to another account, or deleting it, ends everyone on it.

<details>
<summary>The fine print</summary>

- A person on your vault reads, or reads and changes, every record. They can't change types, make keys, invite others or change settings.
- At most 10 people on one vault, counting invites not taken yet.
- They sign in by email. If they link their own Parachute key to their Cloud account, their row says "signs in with their key", and an invite to their address reaches that key too.
- For now a vault shared with you opens in the browser; the installed app comes next.
- Your own AI reaches a vault shared with you through your one address, `https://my.parachute.computer/mcp`, if you gave that connection every vault (the default). It starts at read. To let it write there, open the link it gives you when a write is refused ("Let my AI write there too"); only you can allow it, and never above your own level.
- Your own Cloudflare door can't invite people yet: it sends no mail, and it gets its own gate first (invited people only). A Parachute on your own computer invites by a link you send and the person's own key.

</details>
