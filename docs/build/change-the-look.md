---
title: "Change the look"
summary: "One theme record sets the look of the whole app and every applet: Paper or Ink, an accent, corners, density, light or dark, colours, fonts, and per-setup overlays."
door: build
order: 6
checked: "T-798 audit (DESIGN-PROPOSAL.md, 2026-12-15) against ParachuteComputer/parachute at 1ea8d2aa (src/theme/theme.ts, derive.ts, store.ts, views/ThemeSettings.tsx, kit/frameCss.ts, docs/THEME.md, docs/CHANGE-YOUR-FRAME.md) and parachute-core at bf066c9e (packages/vault/core/src/builtin-types.ts THEME_FIELDS, tag-kind.ts, store.ts)"
---

You can change how the whole app looks — Paper or Ink, an accent colour, corners, density, light or dark, motion, custom colours and fonts — in the app (Settings → **Look**) or by asking your AI ("make my Parachute app Ink with a plum accent, round corners and roomy spacing").

The whole app (its own screens, the list, every applet) takes its look from one record: `Parachute/Theme` in your home vault. Changes apply live across the app and every open applet, with no approval card. With no theme record, the app uses its built-in theme: Paper under the hour's sky, Fraunces for display titles, Literata for reading and Instrument Sans for the app's own words.

## The looks

A theme starts from one of two built-in looks:

| Look | What it is |
|---|---|
| `paper` | The default: warm paper with hairlines, the hour's sky at the head of each place, light cards and coral on the main action. |
| `ink` | Higher contrast on a quiet ground, crisp rules and darker edges. |

**Daylight** is usually a per-screen choice rather than something stored in the synced record: the record syncs to every device, and only an e-paper screen (or a screen you switch to Daylight) should go black on white with heavier rules, no tints or shadows, and no motion. Settings → Look → **This screen** sets Daylight on that device alone and writes nothing. A screen that reports itself as e-paper gets Daylight automatically until you choose.

## The record

**Read `Parachute/Theme` first and write in the shape it has.** On a current (schema-34) vault, `Parachute/Theme` has type `parachute/theme` and its keys sit at the top level of `fields`; `list-types { "name": "parachute/theme" }` finds the type and its fields. On an older vault that type isn't there: the record is tagged `parachute-theme` and the same keys sit nested inside `fields.theme`. A record in the wrong shape is ignored without an error.

When the record already exists, send `update-record` with `if_updated_at` set to its `updatedAt`. `fields` merges one level deep: on a current vault send the whole `colors`, `dark` or `fonts` object when you change one of its keys; on an older vault send the whole `theme` object. A partial one replaces the old.

```json
create-record {
  "path": "Parachute/Theme",
  "types": ["parachute/theme"],
  "fields": {
    "look": "ink",
    "accent": "plum",
    "corners": "round",
    "density": "roomy",
    "scheme": "dark",
    "dark": {
      "bg": "#151922",
      "surface": "#1c2230",
      "accent": "#8fbad3"
    }
  }
}
```

| Key | What it sets |
|---|---|
| `look` | `paper` (default) or `ink`: the base palettes and how parts are drawn. |
| `scheme` | `system`, `light` or `dark`. |
| `accent` | `terracotta` (default), `slate`, `sage`, `plum`, `ochre`, `graphite`, or a colour as `#rrggbb`. |
| `corners` | `sharp`, `soft` (default) or `round`. |
| `density` | `compact`, `regular` or `roomy`: padding, gaps and spacing. |
| `motion` | `flowing` or `still` (nothing moves). A device set to reduce motion, a slow e-paper screen, or Daylight on the screen is still whatever this says. |
| `daylight` | `true` or `false`: black on white with no tints, shadows or motion. Usually left off in the record and chosen per screen in Settings → Look. |
| `colors` | Explicit light-mode colour overrides: `bg` (the page), `surface` (raised parts), `text`, `muted`, `line`, `accent`, `danger`. |
| `dark` | The same seven colour overrides for dark mode. |
| `fonts` | `display` (a place's name, the one big line of a screen), `serif` (names, headings, reading), `sans` (labels, buttons, the bar), `mono`: each a list of family names, such as `"Space Grotesk", sans-serif` (end with `serif`, `sans-serif` or `monospace` as the fallback). The app carries Fraunces, Literata and Instrument Sans; any other font must already be installed on the device. |

Every key is optional. Anything left out, or written in a form the app doesn't read, falls back to the built-in value while the rest still apply.

- **Allowed colour formats:** hex (`#rrggbb`), `rgb()`, `hsl()`, `oklch()`, or `oklab()` with plain numbers. Font values cannot contain `url()`, `@import`, or `var()`, so a theme can never fetch files from the network.
- **Who can write it:** `Parachute/Theme` is a builder record in the person's home vault. An AI connected with normal write access to their own vault can create or update it (a tag-scoped key or a member of a shared vault cannot).
- **Live updates:** the app watches `Parachute/Theme` live, so every screen and every open applet restyles as soon as the write lands. Daylight drops colour overrides, so e-paper stays black on white.
- **Keep it readable:** the app doesn't yet check the contrast of colours you set in `colors` or `dark` (the dials are checked). Keep `text` and `muted` readable on `bg` and `surface` (at least 4.5:1), in both light and dark, and note the record's earlier values so you can put them back if it reads badly.

## A different look for one setup

A setup record (`Parachute/Setups/<id>`, or older `Parachute/Bundles/<id>` / `Parachute/Apps/<id>`) can carry a `theme` object with the same keys above. While that setup is active, its `theme` is laid over the personal theme in `Parachute/Theme`. That lets one setup carry its own look without changing the rest of Parachute. Read the setup record first to match its shape, and send the whole setup object when updating it.

## In an applet

The kit's parts draw on the theme's CSS variables, so an applet built from parts follows the person's look automatically ([Components](/docs/build/components/)). The frame receives these CSS variables at first paint and on every live change:

- **Palette and roles:** `--bg`, `--surface`, `--text`, `--muted`, `--line`, `--accent`, `--danger`, `--primary`, `--on-primary`, `--tint`, `--card-fill`, `--field-fill`, `--entry-fill`, `--button-fill`, `--label-ink`.
- **Type:** `--display`, `--serif`, `--sans`, `--mono`, and the scale `--fs-display` … `--fs-label`.
- **Space, lines, corners and depth:** `--pad`, `--gap`, `--radius`, `--size`, `--leading`, `--measure`, `--line-head`, `--line-row`, `--line-card`, `--line-quote`, `--radius-card`, `--radius-field`, `--radius-entry`, `--radius-button`, `--shadow-card`, `--shadow-sheet`.
- **Motion:** `--ease-out`, `--ease-in-out`, `--ease-drawer`, and `--t-press`, `--t-state`, `--t-sheet`, `--t-step`, `--t-swap`, all `0` when the theme, the device or the screen is still; motion your own code runs asks `still()` first ([Make it feel good](/docs/build/make-it-feel-good/)).

Use Parachute's look by default. When the person asks for their own colours, fonts or aesthetic on one applet, offer to update `Parachute/Theme` (or the setup's `theme`) first if they want the whole app to match; for a style meant for one applet alone, follow [Your own style](/docs/build/make-an-applet/#your-own-style).

## The order of styles

Every applet's frame gets its styles in four steps, each over the one before:

1. **The theme's variables**, as CSS variables on `:root`.
2. **The base**: plain HTML drawn in the theme. A bare `<h1>`, `<p>`, `<button>`, `<input>`, `<table>` or `<blockquote>` comes out as the kit draws it, in the kit's column and margins (not in an embed, nor in a page with embeds: each is sized to what it draws).
3. **The parts**: the `pa-` classes the kit's parts are drawn with. An HTML applet can use them too: `<button class="pa-button pa-primary">`.
4. **The applet's own CSS**, in no layer. It wins over all of the above, whatever its specificity: `button { border-radius: 4px }` changes every button in the applet, the kit's included.

To style one applet when the person asks for it:

- **Set the theme's variables on `body`, guarded for Daylight:** set theme variables on `:root:not([data-daylight="true"]) body` (not on `:root`, which the app updates when the theme changes), so Daylight stays black on white and kit parts like `Drawer` and `toast` follow your palette. Name any variables of your own `--my-…`.
- **Edge to edge** (a map, a board): `body { margin: 0 }`. The kit's column is the body's margin, in place of the browser's own 8px; `<Page wide>` lets a board grow to 1240 px.
- **Styles a later rule can still override:** put them in a layer of your own (`@layer mine { … }`).

An embed in someone else's page gets the same look, with each colour as `#rrggbb` and the built-in fonts.

## The screens around the notes

Use `Parachute/Theme` for a look, and a custom **frame** (`Parachute/Frame`) only when you want different *screens* (the list of applets, a vault view, a note): a frame can read all your vaults, requires a signed **Allow** on every code change, and follows the theme anyway. Settings → Frame → **Make this mine** copies the built-in frame into your home vault to start from. The bar stays the app's.

*On the Parachute app 0.9.0 or older:* its looks and keys differ from these; update the app first. *On an older vault (before schema 34):* `Parachute/Theme` is tagged `parachute-theme` with the same keys nested under `fields.theme`. *On a 0.8 server:* `create-note`, with `metadata.theme` for `fields.theme`.
