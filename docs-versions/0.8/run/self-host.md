# Run your own

> One program, `parachute`, runs your vaults on a Mac or a Linux box. Install it, make a vault, sign in.

**Parachute 0.8:** Written for 0.9, which Parachute Cloud runs. Where 0.8 differs (note tools and /api/notes instead of record tools and /api/records), the page says so. Latest: https://parachute.computer/docs/run/self-host.md

Parachute is one program, `parachute` (npm package `@openparachute/core`, source [parachute-core](https://github.com/ParachuteComputer/parachute-core)). It is the server the app and your AI talk to, and it holds your vaults.

## Install

- **One line, on a fresh Linux box or a Mac:** `curl -fsSL https://parachute.computer/install/parachute.sh | bash`. It installs Parachute 0.9, starts it and, on a Linux box with a public address, sets up HTTPS. Then open the address it prints.
- **With npm** (needs Bun 1.4 or newer): `npm i -g @openparachute/core@beta`, then `parachute init` (`@latest` once 0.9.0 is out).
- **A release bundle** with its own Bun: download `parachute-core-<version>-<platform>.tar.gz` and `SHA256SUMS` from [the releases](https://github.com/ParachuteComputer/parachute-core/releases), check, unpack, run `bin/parachute install`.
- **An AI doing it for you:** give it the [install runbook](https://parachute.computer/install.md). It is written for an agent, with nothing to type by hand.

**Which version.** This page is 0.9, where notes are records and tags are types. The one line installs the newest 0.9 (a pre-release until 0.9.0 ships), and on a box that already runs 0.8 it keeps 0.8: moving that box is [its own step](#from-08-to-09). npm's `@latest` is still 0.8 until then ([releases](https://github.com/ParachuteComputer/parachute-core/releases)).

**On 0.8**

It works, with older names for half the commands below: `parachute vault create`, `parachute auth link-pubkey`, `parachute auth mint-token`, `parachute expose tailnet`, `parachute vault backup`. It has no `keys`, `changes` or `upgrade --check`, and its AI tools say notes and tags.

## Start it, and make your account

`parachute init` starts the server in the background (launchd on a Mac, systemd on Linux) and prints a setup token; the one-line installer runs it for you. On a machine with neither, `parachute serve` runs it in a terminal and prints the token there.

Open **http://127.0.0.1:1939** in a browser on that machine. Paste the token, choose a username and a password, name your first vault (`home` is a good name) and keep **Just this computer** for now. The last screen gives you your address for an AI. If `parachute status` says "probe: down", the server isn't started.

```bash
parachute status                       # is it up, where, which vaults
parachute vault new work               # another vault
```

## Open the Parachute app

- **In a browser:** go to [my.parachute.computer](https://my.parachute.computer), press **Sign in to another Parachute**, type your server's address, choose **Mine** and sign in with the username and password you made. The address has to be HTTPS: the page can't reach `http://127.0.0.1:1939` ("The hub didn't answer at that address"). So put your server on your tailnet first: `parachute setup expose tailnet` (with [Tailscale](https://tailscale.com) on the machine), then use your machine's `https://…ts.net` address. If your browser asks whether the page may reach devices on your network, allow it.
- **On the machine itself, with no HTTPS:** `http://127.0.0.1:1939` shows your records in the older web app that comes with the server. It reads and writes the same vault; applets and the rest of the new app need the step above.
- **Phone and Mac:** those builds are shared by hand for now. With one, a key can sign in: the app shows your `npub1…`, and `parachute user pubkey add --user <username> <npub1…>` lets it in.

## Connect your AI

[Connect your AI](https://parachute.computer/docs/v/0.8/use/connect-your-ai.md) has the steps; these are the addresses.

- **Claude Code, Cursor, or anything on the same machine:** `http://127.0.0.1:1939/mcp`. It opens the server's page in your browser; sign in, make sure **admin** is unticked, **Approve**.
- **claude.ai, ChatGPT and other web apps** connect from the internet, so they need a public HTTPS address, not a tailnet one: a server with a domain (the one-line installer sets that up), or `parachute setup expose public`, which is still exploratory.
- **A local model:** one vault's address, `http://127.0.0.1:1939/vault/home/mcp`, with a key as `Authorization: Bearer <key>`: `parachute keys new mymodel --vault home --can write` prints the key once.

## Day to day

| | |
|---|---|
| `parachute keys new <name> --vault <vault> --can read` | a key for a script ([Keys](https://parachute.computer/docs/v/0.8/build/keys-and-scopes.md)) |
| `parachute backup` | the vaults' backups (`now`, `list`, `schedule`). It needs a place to put them first: `backup now` names the setting |
| `parachute upgrade` | the newer release from this server's channel (`--check` tries it on a copy first) |
| `parachute doctor` | check; `--fix` repairs what is safe to repair |
| `parachute changes` | what 0.9 renamed, and what replaced it |

Every command: `parachute help`, and `parachute <command> --help`.

Advanced: [your own copy of the docs](https://parachute.computer/docs/v/0.8/run/own-docs.md), for your server's AI to read instead of parachute.computer; and [where your Parachute app is](https://parachute.computer/docs/v/0.8/run/app-address.md), for the links your AI hands you.

## From 0.8 to 0.9

A re-run of the one line leaves a 0.8 box on 0.8. To move it:

1. **Try it on a copy first**, while 0.8 keeps serving: `bunx @openparachute/core@beta upgrade --check`. It changes nothing, and it lists your busy plain tags (on 20 or more notes) with the call that makes one a type.
2. **Move:** `curl -fsSL https://parachute.computer/install/parachute.sh | bash -s -- --channel beta` (`--channel latest` once 0.9.0 is out). Or by hand: `parachute stop`, `bun add -g @openparachute/core@beta`, `parachute start`; 0.9 won't take the step while 0.8 still serves the home. Its first start backs the home up beside it (`parachute-upgrade/`) before it serves.
3. **What changes:** notes are records and tags with fields are types; every other tag stays a tag, and every query finds what it found. AIs connected on 0.8 keep working on the old tool names, and old commands still run and say what replaced them (`parachute changes`).
4. **The way back:** stop the server (`parachute stop`), then `parachute upgrade --rollback`. It keeps every write (0.9 moves no schema number) and says what to put back; on an npm or bun install that is `bun add -g @openparachute/core@0.8`, then `parachute start`. Details: [UPGRADE-0.9.md](https://github.com/ParachuteComputer/parachute-core/blob/main/docs/UPGRADE-0.9.md).

## On a box with Parachute 0.7

0.7 was two packages, `@openparachute/hub` and `@openparachute/vault`. Use the release bundle (it never touches the old install), then `parachute-core takeover` moves your vaults onto the new program. Don't `bun add -g @openparachute/core` there first: it silently takes over the `parachute` command.

---

For people: https://parachute.computer/docs/run/self-host/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: the one line's channel rules, dry runs on made-up 0.7, 0.8 and 0.9 boxes and installs in fresh containers, 2026-12-01 (T-476, scripts/check-installer.sh); upgrade, rollback and changes from parachute-core docs/UPGRADE-0.9.md and packages/cli/src/front.ts; a newcomer's walk of this page on a fresh home, 2026-11-30 (T-476): npm latest 0.8.0, npm beta 0.9.0-pre.2 and the 0.9.0-pre.3 candidate (install, init, setup in a browser, vault new, keys new, backup, upgrade --check, setup expose; Claude by sign-in at /mcp; a local model with a key; my.parachute.computer signed in to the server over HTTPS, and refused over http://127.0.0.1); install/parachute.sh run with latest and with --channel beta as far as init (the box had no systemd, so init's start and its token line are from packages/hub/src/commands/init.ts, and setup expose tailnet was not run with Tailscale); parachute-core README.md (Install), packages/cli/src/front.ts (0.9 command names); install-runbook.md

