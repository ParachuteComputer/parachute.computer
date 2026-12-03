# Your home, your pins, your applets

> What the app shows is a bundle, one record in your home vault, which you and your AI can change. A new person has none until they pin something.

**Parachute 0.8:** The pages as they were when 0.9.0 shipped: written for 0.9, saying where 0.8 differs (note tools and /api/notes instead of record tools and /api/records). Moving to 0.9: https://parachute.computer/docs/run/self-host/#from-08-to-09. Latest: https://parachute.computer/docs/use/your-home.md

The Parachute app is thin. It holds your key and your sign-ins, and shows what your vault tells it to: which applets (small screens in the app, [how it fits](https://parachute.computer/docs/v/0.8/use/how-it-fits.md)) you have, which are pinned on the bar, and which one opens first. That choice is a **bundle**: one record in your home vault.

## What you see

- **The home**: the applet the app opens on. Any applet in a vault of yours can be your home.
- **The bar**: your pins along the bottom, in order, then **Applets** and **Settings**. At first the bar holds **Vault** (your notes), **Applets** and **Settings**; nothing else is placed for you. Connect your AI in Settings → **Your AI**.
- **The list** (**Applets** on the bar): every applet you have in one plain list: what your AI just made first, marked **New**, then your own, newest first, then **From Parachute** (Vault, Journal, Capture, Home), each with **Pin** and **Make it mine**.
- **A note** opens in the applet that opens its kind (a `book` record in your reading applet), else as plain text. Long-press for **Open with…**.
- **Back** goes where you came from.

## Change it by hand

- Tap **Pin** on any applet in Applets (again to unpin). Long-press it for **Open on start**.
- Long-press a pin on the bar: **Move left**, **Move right**, **Unpin from the bar**.
- Settings → **Your bar** picks the bundle this device opens. It shows a chooser only when you have two or more. **See what a new person sees** shows the default with your data and writes nothing.

## Make it mine

Parachute's own applets are the app's code, so they can't be changed in place. On one of them, tap **Make it mine** (its ⋯ menu, or its row in Applets). One sheet asks, then a copy goes into your home vault as your own applet (such as `Applets/Vault`). It takes the original's place on your bar. The copy stops following Parachute's updates: when Parachute's is newer, Applets says so, with **Go back**, which puts Parachute's on the bar again (its ⋯ menu has **Go back** any time). The copy stays; nothing is deleted. To change one with your AI, tap **Make it mine** first, then ask it to change your copy.

## Change it with your AI

Ask: "Pin my journal and reading list, and open on the journal." Your AI writes the bundle record; the app reads it the next time it starts or shows the list. The record's format is in [Make a bundle](https://parachute.computer/docs/v/0.8/build/make-a-bundle.md).

## What a bundle can't do

Anyone who can write your vault can change a bundle, so the app takes only three things from it: the home, the pins and the list. None of them runs code. An applet still shows its card (what it asks for, [What Allow means](https://parachute.computer/docs/v/0.8/use/allowing-applets.md)) the first time you open it, and again when its code changes. A home only opens by itself once you have allowed its code *and* chosen it as home on that device. A bundle can make the app stricter (an idle lock, a passcode), never looser.

If a bundle is broken or missing, the app opens on Vault and says *Your bundle didn't load*, with Settings. You are never locked out.

*People still on an older bar (Vault, Journal and Capture; or Applets first) keep it until 2027-01-31.*

---

For people: https://parachute.computer/docs/use/your-home/ · All pages: https://parachute.computer/llms.txt · Search: https://parachute.computer/docs/index.json
Checked against the code: parachute docs/NAVIGATION.md (The four rules, Apps, Home, A way back), docs/design/APP-RECORD.md (What an unsigned record can change), src/shell/apps.ts appOf

