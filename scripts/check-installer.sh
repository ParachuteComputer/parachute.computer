#!/usr/bin/env bash
# Which Parachute the one-liner (install/parachute.sh) installs, on each kind of box, with each npm answer.
# Runs the script with --dry-run in a throwaway HOME whose Bun globals are made up (a 0.7 box, a 0.8 box, …), and npm's
# dist-tags from a file, then checks the `bun add -g` line it would run. Nothing is installed; nothing is fetched.
#
#   npm run check:installer
#
# The rules it holds: a fresh box gets the newest 0.9 or later (beta while latest is 0.8, latest once it is 0.9);
# a box on 0.8 or 0.7 is never moved by a re-run; --channel moves one only when asked.
set -uo pipefail
cd "$(dirname "$0")/.."
SCRIPT="$PWD/install/parachute.sh"
T="$(mktemp -d "${TMPDIR:-/tmp}/check-installer.XXXXXX")"
trap 'rm -rf "$T"' EXIT
# A PATH without bun or parachute, so the script's own probes see a box with neither on it.
mkdir -p "$T/bin"
for b in bash sh env sed grep sort cut head tail tr uname id getent curl cat ls printf mkdir dirname basename seq sleep sudo; do
  p="$(command -v "$b" 2>/dev/null)" && ln -sf "$p" "$T/bin/$b"
done
# The base packages the script checks for on Linux, present (it would install them otherwise).
for b in unzip gpg; do printf '#!/bin/sh\nexit 0\n' > "$T/bin/$b"; chmod +x "$T/bin/$b"; done
fail=0; n=0

# tags <name> <json>: an npm dist-tags answer, served from a file:// registry (curl reads %2F there as /).
tags() { mkdir -p "$T/reg/$1/-/package/@openparachute/core"; printf '%s' "$2" > "$T/reg/$1/-/package/@openparachute/core/dist-tags"; }
tags today '{"next":"0.8.0-pre.4","latest":"0.8.0","beta":"0.9.0-pre.3"}'
tags moved '{"next":"0.9.0-pre.4","latest":"0.8.0","beta":"0.9.0-pre.3"}'
tags stable '{"next":"0.9.0-pre.4","latest":"0.9.0","beta":"0.9.0-pre.3"}'
tags later '{"next":"0.9.1-pre.1","latest":"0.9.0","beta":"0.10.0-pre.1"}'
tags none ''

# box <name> [hub <v>] [core <v>]: a HOME with those packages installed under Bun's globals.
box() {
  local h="$T/home-$1"; shift
  rm -rf "$h"; mkdir -p "$h/.bun/install/global/node_modules/@openparachute"
  while [ $# -gt 0 ]; do
    mkdir -p "$h/.bun/install/global/node_modules/@openparachute/$1"
    printf '{\n  "name": "@openparachute/%s",\n  "version": "%s"\n}\n' "$1" "$2" > "$h/.bun/install/global/node_modules/@openparachute/$1/package.json"
    shift 2
  done
  echo "$h"
}

# expect <what> <home> <registry> <wanted line, a regex> [script args…]
expect() {
  local what="$1" home="$2" reg="$3" want="$4"; shift 4
  n=$((n + 1))
  local out
  out="$(env -i HOME="$home" PATH="$T/bin" TMPDIR="$T" PARACHUTE_DRY_RUN=1 PARACHUTE_LOCAL=1 PARACHUTE_NO_TRANSCRIPTION=1 \
    PARACHUTE_NPM_REGISTRY="file://$T/reg/$reg" bash "$SCRIPT" "$@" 2>&1)"
  if printf '%s\n' "$out" | grep -qE -- "$want"; then
    printf 'ok   %s\n' "$what"
  else
    printf 'FAIL %s\n     wanted: %s\n' "$what" "$want"
    printf '%s\n' "$out" | grep -E 'bun add|error:|channel|!' | sed 's/^/     | /'
    fail=$((fail + 1))
  fi
}

fresh="$(box fresh)"
expect "fresh box, latest is 0.8: installs 0.9 from beta" "$fresh" today 'bun add -g @openparachute/core@beta$'
expect "fresh box, next serves 0.9: installs the newer 0.9 on next" "$fresh" moved 'bun add -g @openparachute/core@next$'
expect "fresh box, 0.9.0 is latest: installs latest" "$fresh" stable 'bun add -g @openparachute/core@latest$'
expect "fresh box, a later line on beta: still latest" "$fresh" later 'bun add -g @openparachute/core@latest$'
expect "fresh box, a saved --channel next: the same default" "$fresh" today 'bun add -g @openparachute/core@beta$' --channel next
expect "fresh box, --channel latest: latest as asked" "$fresh" today 'bun add -g @openparachute/core@latest$' --channel latest
expect "fresh box, npm unreadable: stops and says how to choose" "$fresh" none "error: couldn't read which Parachute is newest"
expect "fresh box, npm unreadable, --channel beta: installs it" "$fresh" none 'bun add -g @openparachute/core@beta$' --channel beta

b08="$(box b08 core 0.8.0)"
expect "0.8.0 box, re-run: stays on 0.8" "$b08" today 'bun add -g @openparachute/core@~0.8.0$'
expect "0.8.0 box, re-run after 0.9.0 ships: still 0.8" "$b08" stable 'bun add -g @openparachute/core@~0.8.0$'
expect "0.8.0 box, re-run: says it stays" "$b08" today 'keeps it on 0.8'
expect "0.8.0 box, --channel beta: moves, and says so" "$b08" today 'moves it to 0.9' --channel beta
expect "0.8.0 box, --channel beta: installs beta" "$b08" today 'bun add -g @openparachute/core@beta$' --channel beta
b08pre="$(box b08pre core 0.8.0-pre.4)"
expect "0.8 pre-release box, re-run: stays on 0.8" "$b08pre" moved 'bun add -g @openparachute/core@~0.8.0$'

b07="$(box b07 hub 0.7.9 vault 0.7.9)"
expect "0.7 box, re-run: stays on 0.7" "$b07" today 'bun add -g @openparachute/hub@latest @openparachute/vault@latest$'
expect "0.7 box, re-run after 0.9.0 ships: still 0.7" "$b07" stable 'bun add -g @openparachute/hub@latest @openparachute/vault@latest$'
b0708="$(box b0708 hub 0.7.9 core 0.8.0)"
expect "0.7 and 0.8 both, home not moved: stops" "$b0708" today 'error: this box has both Parachute 0.7'

b09="$(box b09 core 0.9.0-pre.2)"
expect "0.9 pre-release box, re-run: newest 0.9" "$b09" today 'bun add -g @openparachute/core@beta$'
expect "0.9 pre-release box, --channel latest before 0.9.0: warns" "$b09" today "newer than 'latest'" --channel latest
expect "0.9 pre-release box, re-run after 0.9.0 ships: latest" "$b09" stable 'bun add -g @openparachute/core@latest$'

echo "$((n - fail)) of $n passed"
[ "$fail" -eq 0 ]
