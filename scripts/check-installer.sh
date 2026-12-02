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

# serving <version>: the server on this box answers /health as that version (a file the script reads instead of
# 127.0.0.1:1939); `serving` alone: nothing answers.
HEALTH="$T/health.json"
serving() { if [ -n "${1:-}" ]; then printf '{"status":"ok","service":"parachute-hub","version":"%s","db":"ok"}' "$1" > "$HEALTH"; else rm -f "$HEALTH"; fi; }

# expect [!]<what> <home> <registry> <wanted line, a regex> [script args…]   (a leading ! : that line must NOT appear)
expect() {
  local what="$1" home="$2" reg="$3" want="$4" not=""; shift 4
  case "$what" in '!'*) not=1; what="${what#!}" ;; esac
  n=$((n + 1))
  local out
  out="$(env -i HOME="$home" PATH="$T/bin" TMPDIR="$T" PARACHUTE_DRY_RUN=1 PARACHUTE_LOCAL=1 PARACHUTE_NO_TRANSCRIPTION=1 \
    PARACHUTE_NPM_REGISTRY="file://$T/reg/$reg" PARACHUTE_HEALTH_URL="file://$HEALTH" bash "$SCRIPT" "$@" 2>&1)"
  local hit=""
  printf '%s\n' "$out" | grep -qE -- "$want" && hit=1
  if { [ -n "$hit" ] && [ -z "$not" ]; } || { [ -z "$hit" ] && [ -n "$not" ]; }; then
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
expect "0.9 pre-release box, --channel latest before 0.9.0: refuses, changes nothing" "$b09" today "error: this box runs Parachute 0.9.0-pre.2; 'latest' is 0.8.0, which is older" --channel latest
expect "!0.9 pre-release box, --channel latest before 0.9.0: installs nothing" "$b09" today 'bun add' --channel latest
expect "0.9 pre-release box, re-run after next moved: next" "$b09" moved 'bun add -g @openparachute/core@next$'
expect "0.9 pre-release box, re-run after 0.9.0 ships: latest" "$b09" stable 'bun add -g @openparachute/core@latest$'
expect "0.9 box, npm unreadable, --channel latest: stops before installing" "$b09" none "error: this box runs Parachute 0.9.0-pre.2, and npm couldn't be read" --channel latest
b091="$(box b091 core 0.9.1-pre.1)"
expect "box on a pre-release newer than latest: stays on next, not back to latest" "$b091" later 'bun add -g @openparachute/core@next$'
b010="$(box b010 core 0.10.0-pre.1)"
expect "box on a later line's pre-release: stays on beta" "$b010" later 'bun add -g @openparachute/core@beta$'
expect "box on 0.9.0, --channel beta older than it: refuses" "$(box b090 core 0.9.0)" stable "error: this box runs Parachute 0.9.0; 'beta' is 0.9.0-pre.3, which is older" --channel beta

# Moving the server onto the new release: only forward, only when one answers.
serving 0.8.0
expect "0.8.0 serving, --channel beta: restarts the server onto 0.9 before init" "$b08" today '\[dry-run\] parachute restart' --channel beta
expect "!0.8.0 serving, re-run: no restart (0.8 stays)" "$b08" today '\[dry-run\] parachute restart'
serving 0.9.0-pre.2
expect "0.9.0-pre.2 serving, next has pre.4: restarts onto it" "$b09" moved 'Moving this box from 0.9.0-pre.2 to 0.9.0-pre.4'
serving 0.7.19
tko="$(box tko hub 0.7.19 core 0.8.0)"; mkdir -p "$tko/.parachute"; printf '{\n  "state": "taken-over"\n}\n' > "$tko/.parachute/takeover.json"
expect "a taken-over box (0.7 and 0.8 installed) goes the 0.8 way" "$tko" today 'bun add -g @openparachute/core@beta$' --channel beta
expect "!a 0.7 hub answering a taken-over home: not restarted" "$tko" today '\[dry-run\] parachute restart' --channel beta
serving 0.9.0-pre.3
expect "!0.9.0-pre.3 serving, beta is pre.3: no restart" "$(box b093 core 0.9.0-pre.3)" today '\[dry-run\] parachute restart'
serving

# The closing lines use the names of the release installed.
expect "fresh box: 0.9's names at the end" "$fresh" today 'parachute setup expose tailnet +reach it'
expect "0.8 box: 0.8's names at the end" "$b08" today 'parachute expose tailnet +reach it'

echo "$((n - fail)) of $n passed"
[ "$fail" -eq 0 ]
