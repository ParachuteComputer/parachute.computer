#!/usr/bin/env bash
# Parachute — one setup script, Mac and Linux.
#
#   curl -fsSL https://parachute.computer/install/parachute.sh | bash
#
# Replaces two divergent paths: an Ubuntu-only `server.sh` that installed the
# retired scribe and never installed the app, and a Mac path that was a manual
# `bun add -g` requiring you to have already installed Bun yourself. Same
# command on both now, and both end at the same place: a hub, a vault, the app
# as the front door, and local transcription that has been proven to work.
#
# What it does, in order:
#   1. Prerequisites for this platform (bun, ffmpeg, and on Linux the base
#      packages a fresh cloud image lacks).
#   2. Installs Parachute (@openparachute/core: the hub and the vault as one
#      program): the newest 0.9 or later. A box that already runs 0.8 stays on
#      0.8, and one on 0.7 (@openparachute/hub) stays on 0.7; --v07 asks for
#      0.7 on a fresh box.
#   3. `parachute init` — starts the hub under launchd/systemd, sets up the
#      vault and installs the app, opens the setup wizard.
#   4. Local transcription (whisper.cpp + a model), verified end-to-end.
#   5. On a Linux server: Caddy + a real certificate for --domain, or for
#      <ip>.sslip.io with none, checked from outside before it's called live
#      (falls back to http://127.0.0.1:1939 if not). --local skips it.
#
# Options (flags or env — flags win):
#   --domain <host>        PARACHUTE_DOMAIN      public hostname; enables Caddy (Linux)
#   --channel <tag>        PARACHUTE_CHANNEL     npm dist-tag: latest (the current release) or beta (the
#                                                next release's pre-releases). Default: the newest 0.9 or
#                                                later (beta until 0.9.0 is latest); a 0.8 box keeps 0.8.
#                                                latest or rc with --v07
#   --v07                  PARACHUTE_V07=1       install 0.7 (@openparachute/hub + vault) instead
#   --no-transcription     PARACHUTE_NO_TRANSCRIPTION=1
#   --local                PARACHUTE_LOCAL=1     stay on http://127.0.0.1:1939; skip public HTTPS (Linux)
#   --dry-run              PARACHUTE_DRY_RUN=1   print every step, change nothing
#   --help
#
# NEVER prompts. `curl | bash` means stdin is the pipe, not your terminal, so a
# prompt would either hang forever or silently read a line of the script itself.
# Everything is a flag or an environment variable.

set -euo pipefail
# cloud-init runs User Data with HOME unset; everything below lives under it.
export HOME="${HOME:-$(getent passwd "$(id -un)" 2>/dev/null | cut -d: -f6)}"
export HOME="${HOME:-/root}"

# ── output ───────────────────────────────────────────────────────────────────
if [ -t 1 ]; then
  BOLD=$'\033[1m'; RESET=$'\033[0m'; BLUE=$'\033[34m'
  GREEN=$'\033[32m'; YELLOW=$'\033[33m'; RED=$'\033[31m'
else
  BOLD=""; RESET=""; BLUE=""; GREEN=""; YELLOW=""; RED=""
fi
step() { printf "\n%s==>%s %s%s%s\n" "$BLUE" "$RESET" "$BOLD" "$1" "$RESET"; }
info() { printf "    %s\n" "$1"; }
ok()   { printf "    %s✓%s %s\n" "$GREEN" "$RESET" "$1"; }
warn() { printf "    %s!%s %s\n" "$YELLOW" "$RESET" "$1"; }
die()  { printf "\n%serror:%s %s\n" "$RED" "$RESET" "$1" >&2; exit 1; }

# ── options ──────────────────────────────────────────────────────────────────
DOMAIN="${PARACHUTE_DOMAIN:-}"
CHANNEL="${PARACHUTE_CHANNEL:-}"
V07="${PARACHUTE_V07:-}"
# Testing only: install core from this spec (a .tgz path or name@version) instead of npm's dist-tag.
CORE_SPEC="${PARACHUTE_CORE_SPEC:-}"
NO_TRANSCRIPTION="${PARACHUTE_NO_TRANSCRIPTION:-}"
LOCAL_ONLY="${PARACHUTE_LOCAL:-}"
DRY_RUN="${PARACHUTE_DRY_RUN:-}"
DOMAIN_KEPT=""

usage() {
  if [ -f "$0" ] && head -1 "$0" | grep -q bash; then
    sed -n '2,40p' "$0" | sed 's/^# \{0,1\}//'
  else
    # Under `curl … | bash` there's no file to read the header from.
    printf '%s\n' "Options: --domain <host>  --local  --no-transcription  --channel <latest|beta>  --v07  --dry-run" \
      "Details: curl -fsSL https://parachute.computer/install/parachute.sh | head -40"
  fi
  exit 0
}

while [ $# -gt 0 ]; do
  case "$1" in
    --domain)  DOMAIN="${2:-}"; [ -n "$DOMAIN" ] || die "--domain needs a hostname"; shift 2 ;;
    --channel) CHANNEL="${2:-}"; [ -n "$CHANNEL" ] || die "--channel needs a dist-tag (latest, beta; rc with --v07)"; shift 2 ;;
    --v07)     V07=1; shift ;;
    --no-transcription) NO_TRANSCRIPTION=1; shift ;;
    --local)   LOCAL_ONLY=1; shift ;;
    --dry-run) DRY_RUN=1; shift ;;
    --help|-h) usage ;;
    *) die "unknown option: $1  (try --help)" ;;
  esac
done

# Which Parachute. 0.8 is @openparachute/core; 0.7 is @openparachute/hub + @openparachute/vault. A box that
# already runs 0.7 stays on it: `bun add -g @openparachute/core` there would silently take over the
# `parachute` command while the running hub and its data stay 0.7's (parachute-core README, "On a machine
# with Parachute 0.7"). Moving a running home to 0.8 is a deliberate step, not a side effect of a re-run.
# The oldest line a new box gets (with no --channel). 0.9 renamed notes to records and tags to types; a newcomer
# starts there, never on 0.8.
NEWCOMER_LINE="0.9"
# npm_tag <tag>: that dist-tag's version from $DIST_TAGS, or nothing.
npm_tag() { printf '%s' "${DIST_TAGS:-}" | grep -oE "\"$1\" *: *\"[^\"]+\"" | head -1 | sed 's/.*: *"\(.*\)"/\1/' || true; }
# line_at_least <version> <X.Y>: is the version's X.Y that line or a later one?
line_at_least() {
  [ -n "$1" ] || return 1
  [ "$(printf '%s\n%s\n' "$2" "$(printf '%s' "$1" | cut -d. -f1,2)" | sort -V | head -1)" = "$2" ]
}
# ver_gt <a> <b>: is version a newer than b? X.Y.Z first, then a release above its own pre-releases, then pre.N by
# number (sort -V alone puts 0.9.0 below 0.9.0-pre.3). False when either is empty.
ver_gt() {
  [ -n "$1" ] && [ -n "$2" ] && [ "$1" != "$2" ] || return 1
  local ca="${1%%-*}" cb="${2%%-*}" pa="" pb=""
  case "$1" in *-*) pa="${1#*-}" ;; esac
  case "$2" in *-*) pb="${2#*-}" ;; esac
  if [ "$ca" != "$cb" ]; then
    [ "$(printf '%s\n%s\n' "$ca" "$cb" | sort -V | tail -1)" = "$ca" ]; return
  fi
  [ -z "$pa" ] && return 0
  [ -z "$pb" ] && return 1
  [ "$(printf '%s\n%s\n' "$pa" "$pb" | sort -V | tail -1)" = "$pa" ]
}
export BUN_INSTALL="${BUN_INSTALL:-$HOME/.bun}"
GLOBAL_MODULES="$BUN_INSTALL/install/global/node_modules/@openparachute"
HAS_07=""; HAS_08=""; INSTALLED_CORE=""; CORE_TAG=""; STAYING_08=""; MOVING_08=""; DIST_TAGS=""
[ -d "$GLOBAL_MODULES/hub" ] && HAS_07=1
[ -d "$GLOBAL_MODULES/core" ] && HAS_08=1
if [ -n "$V07" ] && [ -n "$HAS_08" ]; then
  die "--v07 on a box that already has Parachute 0.8 (@openparachute/core) isn't supported."
fi
# Both installed: fine once `parachute-core takeover` has moved the home to 0.8 (the old programs stay
# installed, off). Without that record, 0.7 still owns the data, and this script won't guess.
if [ -n "$HAS_07" ] && [ -n "$HAS_08" ] && [ -z "$V07" ] \
   && ! grep -q '"state": *"taken-over"' "${PARACHUTE_HOME:-$HOME/.parachute}/takeover.json" 2>/dev/null; then
  die "this box has both Parachute 0.7 (@openparachute/hub) and 0.8 (@openparachute/core), and its home hasn't been moved to 0.8. Run \`parachute-core takeover --dry-run\` to see which one owns it."
fi
STAYING_07=""
if [ -z "$V07" ] && [ -n "$HAS_07" ] && [ -z "$HAS_08" ]; then
  V07=1; STAYING_07=1
fi
if [ -n "$V07" ]; then
  CHANNEL="${CHANNEL:-latest}"
  case "$CHANNEL" in
    latest|rc) ;;
    next) CHANNEL="latest" ;;   # 0.7 has no `next`; its newest stable is `latest`
    *) die "--channel for 0.7 must be 'latest' or 'rc' (got '$CHANNEL')" ;;
  esac
else
  # Which release a run installs when it isn't told (parachute-core RELEASING.md, "Channels"):
  #   - a fresh box: the newest release of NEWCOMER_LINE or later on npm. That is `latest` once `latest` is 0.9.0 or
  #     newer; until then the newer of `next` and `beta` that is 0.9 (0.9's pre-releases went to `beta`, and go to
  #     `next` once next serves 0.9). So the default becomes `latest` by itself when 0.9.0 ships.
  #   - a box on 0.9 or later: the first of `latest`, `next`, `beta` that isn't older than what it runs, so a box on a
  #     pre-release newer than `latest` is never moved back.
  #   - a box on 0.8 (0.8.x or an 0.8 pre-release): the newest 0.8.x, never 0.9. Moving a running home to a new line is
  #     a deliberate step (--channel), not a side effect of a re-run.
  # Never an older release than the box runs, asked for or not: it won't open the home (going back is
  # `parachute upgrade --rollback`).
  # `next` was 0.8's pre-release tag; a saved line that says it gets the same default, so it never installs an older
  # program. The installed version is read from its package.json, not by running `parachute` (its wrapper needs bun
  # on PATH, which a fresh shell may not have yet).
  if [ "$CHANNEL" = next ]; then CHANNEL=""; fi
  case "$CHANNEL" in
    ""|latest|beta) ;;
    *) die "--channel must be 'latest' or 'beta' (got '$CHANNEL'); leave it out for the newest release; --v07 installs 0.7" ;;
  esac
  # npm's dist-tags of @openparachute/core: {"latest":"0.8.0","next":"…","beta":"0.9.0-pre.3"}.
  # PARACHUTE_NPM_REGISTRY is for testing only (a file:// copy of the answer).
  DIST_TAGS="$(curl -fsS --max-time 15 "${PARACHUTE_NPM_REGISTRY:-https://registry.npmjs.org}/-/package/@openparachute%2Fcore/dist-tags" 2>/dev/null || true)"
  LATEST_V="$(npm_tag latest)"; NEXT_V="$(npm_tag next)"; BETA_V="$(npm_tag beta)"
  if [ -n "$HAS_08" ]; then
    INSTALLED_CORE="$(sed -n 's/^  "version": *"\([^"]*\)".*/\1/p' "$GLOBAL_MODULES/core/package.json" 2>/dev/null | head -1 || true)"
    if [ -z "$CHANNEL" ]; then
      case "$INSTALLED_CORE" in
        0.8.*) CHANNEL="0.8"; CORE_TAG="~0.8.0"; STAYING_08=1 ;;
        "") die "can't tell which Parachute this box runs ($GLOBAL_MODULES/core/package.json). Say which to install: --channel latest (the current release) or --channel beta (the next one's pre-releases)." ;;
        *) for t in latest next beta; do
             v="$(npm_tag "$t")"
             if [ -n "$v" ] && ! ver_gt "$INSTALLED_CORE" "$v"; then CHANNEL="$t"; break; fi
           done
           [ -n "$CHANNEL" ] || die "this box runs Parachute ${INSTALLED_CORE}, and npm's latest, next and beta are older or couldn't be read (${PARACHUTE_NPM_REGISTRY:-https://registry.npmjs.org}). Say which to install: --channel latest or --channel beta." ;;
      esac
    else
      case "$INSTALLED_CORE" in 0.8.*) MOVING_08=1 ;; esac
    fi
  fi
  if [ -z "$CHANNEL" ]; then
    if line_at_least "$LATEST_V" "$NEWCOMER_LINE"; then
      CHANNEL="latest"
    elif line_at_least "$NEXT_V" "$NEWCOMER_LINE" && { ! line_at_least "$BETA_V" "$NEWCOMER_LINE" || ! ver_gt "$BETA_V" "$NEXT_V"; }; then
      CHANNEL="next"
    elif line_at_least "$BETA_V" "$NEWCOMER_LINE"; then
      CHANNEL="beta"
    else
      die "couldn't read which Parachute is newest from npm (${PARACHUTE_NPM_REGISTRY:-https://registry.npmjs.org}). Check the network and run again, or say which to install: --channel latest (the current release) or --channel beta (the next one's pre-releases)."
    fi
  fi
  CORE_TAG="${CORE_TAG:-$CHANNEL}"
  TARGET_V="$(npm_tag "$CORE_TAG")"
  # A box on 0.9 or later must know what the tag holds before anything is installed over it.
  if [ -z "$TARGET_V" ] && [ -z "$STAYING_08" ] && line_at_least "$INSTALLED_CORE" 0.9; then
    die "this box runs Parachute ${INSTALLED_CORE}, and npm couldn't be read to check that '${CORE_TAG}' isn't older (${PARACHUTE_NPM_REGISTRY:-https://registry.npmjs.org}). Nothing was changed; run again when npm answers."
  fi
  if ver_gt "$INSTALLED_CORE" "$TARGET_V"; then
    die "this box runs Parachute ${INSTALLED_CORE}; '${CORE_TAG}' is ${TARGET_V}, which is older and won't open this home. Nothing was changed. Going back to an older release is \`parachute upgrade --rollback\` (https://github.com/ParachuteComputer/parachute-core/blob/main/docs/UPGRADE-0.9.md)."
  fi
fi

# Every mutating command goes through `run`, which is what makes --dry-run
# trustworthy: there is no second path that could quietly do something.
run() {
  if [ -n "$DRY_RUN" ]; then
    printf "    %s[dry-run]%s %s\n" "$YELLOW" "$RESET" "$*"
    return 0
  fi
  "$@"
}

# ── platform ─────────────────────────────────────────────────────────────────
OS="$(uname -s)"
ARCH="$(uname -m)"
case "$OS" in
  Darwin) PLATFORM="mac" ;;
  Linux)  PLATFORM="linux" ;;
  *) die "unsupported platform: $OS. Parachute self-hosts on macOS and Linux." ;;
esac

# Only Linux needs sudo — a Mac install is entirely in the user's home.
SUDO=""
if [ "$PLATFORM" = "linux" ] && [ "$(id -u)" -ne 0 ]; then
  command -v sudo >/dev/null 2>&1 || die "not root and no sudo — re-run as root."
  SUDO="sudo"
fi

if [ -n "$V07" ]; then VERSION_LINE=" 0.7"; else VERSION_LINE=""; fi
step "Parachute${VERSION_LINE} setup — ${PLATFORM} (${ARCH}), channel ${CHANNEL}"
[ -n "$DRY_RUN" ] && warn "DRY RUN — nothing will be installed or changed."
if [ -n "$STAYING_07" ]; then
  warn "This box already runs Parachute 0.7 (@openparachute/hub), so this run keeps it on 0.7."
  warn "Moving a running box to 0.9 isn't automatic; see https://github.com/ParachuteComputer/parachute-core#install"
fi
if [ -n "$STAYING_08" ]; then
  warn "This box runs Parachute ${INSTALLED_CORE}, so this run keeps it on 0.8 (the newest 0.8.x)."
  warn "Moving it to 0.9 is a step of its own: https://parachute.computer/docs/run/self-host/#from-08-to-09"
fi
if [ -n "$MOVING_08" ] && line_at_least "$(npm_tag "$CHANNEL")" "$NEWCOMER_LINE"; then
  info "This box runs Parachute ${INSTALLED_CORE}; --channel ${CHANNEL} moves it to 0.9. Its first start backs the home up, and \`parachute upgrade --rollback\` goes back: https://parachute.computer/docs/run/self-host/#from-08-to-09"
fi
[ -n "$DOMAIN" ] && info "Public hostname: ${DOMAIN}"

# ── 1. prerequisites ─────────────────────────────────────────────────────────
# apt wrapper that survives cloud-init's early boot: on first boot, cloud-init's
# own apt run (and unattended-upgrades) hold the dpkg locks for a minute or two.
# `DPkg::Lock::Timeout=120` WAITS for the lock instead of failing instantly with
# "Could not get lock" — the single most common unattended-install failure.
apt_get() {
  run $SUDO env DEBIAN_FRONTEND=noninteractive apt-get -o DPkg::Lock::Timeout=120 "$@"
}

install_pkgs_linux() {
  [ $# -gt 0 ] || return 0
  if command -v apt-get >/dev/null 2>&1; then
    apt_get update -qq
    apt_get install -y -qq "$@"
  elif command -v dnf >/dev/null 2>&1; then
    run $SUDO dnf install -y -q "$@"
  elif command -v pacman >/dev/null 2>&1; then
    run $SUDO pacman -Sy --noconfirm "$@"
  else
    warn "No apt/dnf/pacman found — install these yourself: $*"
    return 1
  fi
}

step "Checking prerequisites"
if [ "$PLATFORM" = "linux" ]; then
  NEED=""
  command -v curl  >/dev/null 2>&1 || NEED="$NEED curl"
  command -v unzip >/dev/null 2>&1 || NEED="$NEED unzip"
  command -v gpg   >/dev/null 2>&1 || NEED="$NEED gnupg"   # Caddy's apt key; Debian cloud images lack it
  [ -f /etc/ssl/certs/ca-certificates.crt ] || NEED="$NEED ca-certificates"
  if [ -n "$NEED" ]; then
    info "Installing base packages:$NEED"
    # shellcheck disable=SC2086  # intentional word-split: one arg per package
    install_pkgs_linux $NEED || die "couldn't install base packages"
  fi
  ok "Base packages present"
fi

# Was this box already answering on HTTPS before this run touched anything? Then a failed check later (a slow
# restart, a blip) must not reset the origin and stop Caddy on a box that worked.
WAS_LIVE=""
PRE_HOST="$DOMAIN"
if [ -z "$PRE_HOST" ] && [ "$PLATFORM" = "linux" ] && [ -f /etc/caddy/Caddyfile ]; then
  PRE_HOST="$(sed -n '2s/^\([^ {]*\).*/\1/p' /etc/caddy/Caddyfile)"
fi
if [ -z "$DRY_RUN" ] && [ -n "$PRE_HOST" ] \
   && curl -fsS --max-time 5 "https://${PRE_HOST}/health" 2>/dev/null | grep -q '"db":"ok"'; then
  WAS_LIVE=1
fi

# Bun. On Mac this was the documented manual prerequisite ("You'll need Bun 1.3
# or later") and the single most common reason a Mac install stalled before it
# began. Installing it is one line; making someone go read another site first is
# the friction this script exists to delete.
if command -v bun >/dev/null 2>&1; then
  ok "bun $(bun --version) already installed"
elif [ -x "$BUN_INSTALL/bin/bun" ]; then
  export PATH="$BUN_INSTALL/bin:$PATH"
  ok "bun $(bun --version) found in $BUN_INSTALL"
else
  info "Installing bun…"
  run bash -c 'curl -fsSL https://bun.sh/install | bash'
  export PATH="$BUN_INSTALL/bin:$PATH"
  if [ -z "$DRY_RUN" ]; then
    command -v bun >/dev/null 2>&1 || die "bun install finished but bun isn't on PATH ($BUN_INSTALL/bin)"
    ok "bun $(bun --version) installed"
  fi
fi
# Parachute runs on Bun 1.4 or newer (@openparachute/core's engines). Update a Bun this script's installer
# put in $BUN_INSTALL; leave any other (Homebrew, a distro package) to its owner.
if [ -z "$V07" ] && [ -z "$DRY_RUN" ] && command -v bun >/dev/null 2>&1; then
  BUN_V="$(bun --version)"
  if [ "$(printf '%s\n' 1.4.0 "$BUN_V" | sort -V | head -1)" != "1.4.0" ]; then
    if [ "$(command -v bun)" = "$BUN_INSTALL/bin/bun" ]; then
      info "Parachute needs Bun 1.4 or newer (found ${BUN_V}); updating it…"
      run bun upgrade || die "couldn't update Bun — run: bun upgrade"
      ok "bun $(bun --version)"
    else
      die "Parachute needs Bun 1.4 or newer; $(command -v bun) is ${BUN_V}. Update it (brew upgrade bun, or bun upgrade) and re-run."
    fi
  fi
fi

# ffmpeg — required for transcription regardless of provider, because voice
# recordings arrive as webm/opus and every local engine wants 16 kHz mono WAV.
# Checked here rather than inside `transcription install` so a missing system
# package surfaces before a 400 MB model download, not after.
if [ -n "$NO_TRANSCRIPTION" ]; then
  info "Skipping ffmpeg (transcription disabled)"
elif command -v ffmpeg >/dev/null 2>&1; then
  ok "ffmpeg present"
elif [ "$PLATFORM" = "mac" ]; then
  if command -v brew >/dev/null 2>&1; then
    info "Installing ffmpeg via Homebrew…"
    run brew install ffmpeg || warn "ffmpeg install failed — transcription will be off until you install it"
  else
    warn "No Homebrew — install ffmpeg yourself for transcription (https://brew.sh, then: brew install ffmpeg)"
  fi
else
  info "Installing ffmpeg…"
  install_pkgs_linux ffmpeg || warn "ffmpeg install failed — transcription will be off until you install it"
fi

EXPOSE_CMD="parachute expose"; VAULT_WHAT="your notes, tags, and attachments"

# ── 2. parachute ─────────────────────────────────────────────────────────────
# What ran before this run, so an update can restart the hub onto the new version (init won't: it leaves a
# hub that already answers alone).
# shellcheck disable=SC2046  # unquoted on purpose: a missing parachute-vault (0.8) leaves no stray space
installed_versions() { echo $(parachute --version 2>/dev/null || true) $(parachute-vault --version 2>/dev/null || true); }
BEFORE_VERSION="$(installed_versions)"
if [ -n "$V07" ]; then
  step "Installing Parachute 0.7 (hub + vault, channel: ${CHANNEL})"
  run bun add -g "@openparachute/hub@${CHANNEL}" "@openparachute/vault@${CHANNEL}"
  ok "hub + vault installed"
  LINKS="bun parachute parachute-vault"
  VAULT_CMD=(parachute-vault)
  INIT_CHANNEL="$CHANNEL"
else
  step "Installing Parachute (@openparachute/core, channel: ${CHANNEL})"
  run bun add -g "${CORE_SPEC:-@openparachute/core@${CORE_TAG}}"
  # 0.8.0-pre.1 and pre.2 set up a fresh box with the 0.7 vault from npm. The build that runs its own vault
  # carries core-host.ts; refuse anything older rather than leave a half-0.7 box behind, and take it off
  # again if this run put it there, so --v07 works next.
  if [ -z "$DRY_RUN" ] && [ ! -f "$GLOBAL_MODULES/core/packages/hub/src/core-host.ts" ]; then
    if [ -n "$HAS_08" ]; then
      die "the @openparachute/core on '${CHANNEL}' is older than this script needs. Your running Parachute is untouched; put the package back with: bun add -g @openparachute/core@${INSTALLED_CORE:-latest}"
    fi
    bun remove -g @openparachute/core >/dev/null 2>&1 || true
    die "the @openparachute/core on '${CHANNEL}' can't set up a fresh box yet (it would pull the 0.7 vault from npm). For now, run again with --v07 to install Parachute 0.7."
  fi
  # (on a dry run, the version the tag names, so the lines below read as they would)
  if [ -n "$DRY_RUN" ]; then INSTALLED_V="$(npm_tag "$CORE_TAG")"; else INSTALLED_V="$(parachute --version 2>/dev/null || true)"; fi
  ok "Parachute${INSTALLED_V:+ $INSTALLED_V} installed"
  LINKS="bun parachute parachute-core"
  VAULT_CMD=(parachute vault)
  # 0.9's names for what this script suggests (old names still run there, with a line saying what replaced them).
  if line_at_least "${INSTALLED_V##* }" 0.9; then
    EXPOSE_CMD="parachute setup expose"; VAULT_WHAT="your records, their types, and attachments"
  fi
  # init's --channel picks the app's dist-tag; the app has no `next`.
  INIT_CHANNEL="latest"
fi

# Put bun + parachute on the system PATH NOW, so `parachute …` works in this
# very shell rather than only after a re-login. Idempotent and non-fatal.
if [ "$PLATFORM" = "linux" ]; then
  for b in $LINKS; do
    src="$BUN_INSTALL/bin/$b"
    [ -x "$src" ] || [ -n "$DRY_RUN" ] || continue
    run $SUDO ln -sf "$src" "/usr/local/bin/$b" 2>/dev/null \
      || warn "couldn't symlink $b into /usr/local/bin — parachute still works after 'source ~/.bashrc'"
  done
fi
export PATH="$BUN_INSTALL/bin:$PATH"

# ── 3. init: hub up, vault + app installed, wizard ready ─────────────────────
# `parachute init` is the one place that knows how to bring the hub up under
# this platform's process manager, install the vault and the app, and open the
# wizard. Reimplementing any of that here would be a second copy that drifts.
step "Starting the hub and installing your vault + app"
# --no-expose-prompt is NOT optional here. `parachute init` offers an
# interactive exposure question when it detects a terminal, and under
# `curl … | bash` stdin is the PIPE — the prompt would either hang or consume a
# line of this script as its answer. Exposure is this script's job anyway
# (--domain, below), so the question is redundant as well as dangerous.
#
# --no-browser on a server: there's no browser to open, and init would just
# print a failed `xdg-open`. Locally we let it open the wizard, which is the
# whole point of finishing here.
INIT_ARGS=(--no-expose-prompt --channel "$INIT_CHANNEL")
if [ "$PLATFORM" = "linux" ]; then
  # No browser to open on a server, and the public origin isn't resolved yet
  # (sslip.io needs the IP), so the HTTPS step below sets it with
  # `parachute hub set-origin` once the hostname is known.
  INIT_ARGS+=(--no-browser)
fi
# A release that moves the home (0.8 → 0.9, or one 0.9 pre-release to the next) backs it up and records the step at
# its first start, and refuses while the older release still serves it (exit 7). So when the server that answers runs
# an older version than the one now installed, restart it onto the new one first. `parachute restart` reaches whichever
# unit serves the home (a takeover's included), and init then finds the server up and leaves it be. Only forward (an
# older release never gets this far, above), and only for a server of 0.8 or later: a 0.7 hub answering is the old
# program, which a restart wouldn't move.
HEALTH_URL="${PARACHUTE_HEALTH_URL:-http://127.0.0.1:1939/health}"   # testing only: a file:// stand-in
health_version() { curl -fsS --max-time 3 "$HEALTH_URL" 2>/dev/null | grep -oE '"version" *: *"[^"]+"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/' || true; }
NOW_CORE=""; RUNNING_V=""; MOVED=""
if [ -z "$V07" ]; then
  if [ -n "$DRY_RUN" ]; then NOW_CORE="$(npm_tag "$CORE_TAG")"
  else NOW_CORE="$(sed -n 's/^  "version": *"\([^"]*\)".*/\1/p' "$GLOBAL_MODULES/core/package.json" 2>/dev/null | head -1 || true)"; fi
  RUNNING_V="$(health_version)"
fi
if line_at_least "$RUNNING_V" 0.8 && ver_gt "$NOW_CORE" "$RUNNING_V"; then
  info "Moving this box from ${RUNNING_V} to ${NOW_CORE}: restarting the server onto it (its first start backs the home up)"
  run parachute restart || warn "couldn't restart the server"
  if [ -z "$DRY_RUN" ]; then
    for _ in $(seq 1 60); do [ "$(health_version)" = "$NOW_CORE" ] && break; sleep 2; done
    if [ "$(health_version)" != "$NOW_CORE" ]; then
      parachute start >/dev/null 2>&1 || true
      die "the server didn't come back as ${NOW_CORE} (it answers: $(health_version || true)). See \`parachute status\` and \`parachute logs\`; the way back is \`parachute upgrade --rollback\` (https://parachute.computer/docs/run/self-host/#from-08-to-09)."
    fi
  fi
  MOVED=1
fi
run parachute init "${INIT_ARGS[@]}"
AFTER_VERSION="$(installed_versions)"
if [ -z "$DRY_RUN" ] && [ -z "$MOVED" ] && [ -n "${BEFORE_VERSION// /}" ] && [ "$BEFORE_VERSION" != "$AFTER_VERSION" ]; then
  info "Updated ${BEFORE_VERSION} → ${AFTER_VERSION}; restarting the hub onto it"
  run parachute restart || warn "couldn't restart the hub — run: parachute restart"
fi
ok "hub running; vault + app installed"

# ── 4. transcription ─────────────────────────────────────────────────────────
# Turns voice memos into text locally. `transcription install` picks a model
# sized to this host's RAM, downloads it, and VERIFIES a real transcription
# before reporting success — so a green line here means it actually works.
if [ -n "$NO_TRANSCRIPTION" ]; then
  step "Skipping transcription (--no-transcription)"
  info "Set it up later with: ${VAULT_CMD[*]} transcription install"
else
  step "Setting up local transcription"
  # Short-circuit when it's already done. `transcription install` re-downloads
  # the model and re-runs verification unconditionally, which on a re-run costs
  # several minutes and a few hundred MB to arrive back where it started. This
  # script's header promises safe re-runs; "safe" should also mean "cheap", and
  # on a small box the re-verify is the heaviest thing it does.
  #
  # Probes the FILESYSTEM rather than parsing `transcription status` output.
  # Tried the latter first and it didn't match: the readiness line it looks for
  # only exists in a vault version that isn't released yet, so on every real box
  # the skip would silently never fire — a no-op that looks like a feature.
  # Model + engine + ffmpeg on disk IS what "ready" means, and those paths are
  # stable across versions.
  TRANSCRIPTION_HOME="${PARACHUTE_HOME:-$HOME/.parachute}/transcription"
  if [ -z "$DRY_RUN" ] \
     && command -v ffmpeg >/dev/null 2>&1 \
     && ls "$TRANSCRIPTION_HOME"/models/*.bin >/dev/null 2>&1 \
     && { ls "$TRANSCRIPTION_HOME"/bin/*whisper* >/dev/null 2>&1 \
          || ls "$TRANSCRIPTION_HOME"/bin/*parakeet* >/dev/null 2>&1 \
          || command -v whisper-cli >/dev/null 2>&1 \
          || command -v parakeet-cli >/dev/null 2>&1; }; then
    ok "Transcription already set up — skipping"
  elif run "${VAULT_CMD[@]}" transcription install --yes; then
    ok "Transcription ready"
  else
    # Never fatal: a working Parachute that can't transcribe is still a working
    # Parachute, and failing the whole install over an optional extra would be
    # a much worse outcome than a warning.
    warn "Transcription setup didn't complete — everything else is fine."
    warn "Retry any time: ${VAULT_CMD[*]} transcription install"
  fi
fi

# ── 5. public HTTPS (Linux) ──────────────────────────────────────────────────
# A Linux box gets HTTPS with or without a domain of your own. Without one we
# use sslip.io — wildcard DNS that resolves `<ip>.sslip.io` straight to <ip>, so
# Let's Encrypt's HTTP-01 challenge succeeds with ZERO DNS configuration. That
# zero-config path is what makes "paste one line into a fresh box" actually end
# at a working HTTPS URL, so it is not an optional nicety.
fetch_public_ip() {
  # Cloud metadata first (link-local, only reachable from inside the instance),
  # then public echo services in case metadata is disabled or this isn't a cloud
  # box at all. Every call is time-boxed: a hung metadata endpoint must not
  # wedge the install.
  PUBLIC_IP="$(curl -fsS --max-time 5 \
    http://169.254.169.254/metadata/v1/interfaces/public/0/ipv4/address 2>/dev/null || true)"
  [ -n "$PUBLIC_IP" ] || PUBLIC_IP="$(curl -fsS --max-time 5 https://ifconfig.me 2>/dev/null || true)"
  [ -n "$PUBLIC_IP" ] || PUBLIC_IP="$(curl -fsS --max-time 5 https://icanhazip.com 2>/dev/null || true)"
  PUBLIC_IP="$(printf '%s' "$PUBLIC_IP" | tr -d '[:space:]')"
}

# A re-run without --domain keeps the address an earlier run or `parachute hub set-origin` wrote to the
# Caddyfile, instead of replacing a domain of your own with <ip>.sslip.io.
if [ -z "$DOMAIN" ] && [ -z "$LOCAL_ONLY" ] && [ "$PLATFORM" = "linux" ] \
   && head -1 /etc/caddy/Caddyfile 2>/dev/null | grep -q '^# Managed by Parachute install'; then
  KEPT="$(sed -n '2s/^\([^ {]*\).*/\1/p' /etc/caddy/Caddyfile)"
  if printf '%s' "$KEPT" | grep -qE '^[A-Za-z0-9]([A-Za-z0-9.-]*[A-Za-z0-9])?$'; then
    DOMAIN="$KEPT"; DOMAIN_KEPT=1
    info "Keeping the address set up earlier: ${DOMAIN} (pass --domain to change it)"
  fi
fi
PUBLIC_HOST="$DOMAIN"
if [ -n "$LOCAL_ONLY" ] && [ -z "$DOMAIN" ]; then
  info "--local: staying on http://127.0.0.1:1939 (no public HTTPS)."
elif [ "$PLATFORM" = "linux" ] && [ -z "$PUBLIC_HOST" ]; then
  fetch_public_ip
  # Shape-check the IPv4 — guards against a metadata blip returning an error
  # page, which would otherwise become a nonsense hostname Caddy can't serve.
  if printf '%s' "${PUBLIC_IP:-}" | grep -qE '^([0-9]{1,3}\.){3}[0-9]{1,3}$'; then
    PUBLIC_HOST="${PUBLIC_IP}.sslip.io"
    info "No --domain given — using ${PUBLIC_HOST} (sslip.io wildcard DNS, no setup needed)"
    info "Heads up: sslip.io shares one Let's Encrypt rate limit across all users."
    info "A domain of your own is sturdier: re-run with --domain yours.example.com"
  else
    warn "Couldn't determine a public IP — staying on localhost."
    warn "Expose it later with: ${EXPOSE_CMD} tailnet"
  fi
elif [ -n "$DOMAIN" ] && [ "$PLATFORM" = "linux" ] && [ -z "${DOMAIN_KEPT:-}" ]; then
  info "Point an A-record for ${DOMAIN} at this box before/while this runs,"
  info "or Let's Encrypt's challenge fails. Re-run once DNS lands — it's idempotent."
fi

if [ -n "$PUBLIC_HOST" ] && [ "$PLATFORM" = "linux" ]; then
  DOMAIN="$PUBLIC_HOST"
  step "Serving ${DOMAIN} over HTTPS"
  [ "$PRE_HOST" = "$DOMAIN" ] || WAS_LIVE=""
  if command -v caddy >/dev/null 2>&1; then
    ok "Caddy already installed"
  else
    info "Installing Caddy…"
    if command -v apt-get >/dev/null 2>&1; then
      run bash -c "curl -fsSL 'https://dl.cloudsmith.io/public/caddy/stable/gpg.key' | $SUDO gpg --batch --yes --dearmor -o /usr/share/keyrings/caddy-stable-archive-keyring.gpg"
      run bash -c "curl -fsSL 'https://dl.cloudsmith.io/public/caddy/stable/debian.deb.txt' | $SUDO tee /etc/apt/sources.list.d/caddy-stable.list >/dev/null"
      apt_get update -qq
      apt_get install -y -qq caddy
    else
      install_pkgs_linux caddy || warn "install Caddy yourself, then re-run with --domain"
    fi
  fi
  if [ -z "$DRY_RUN" ]; then
    # Line 1 MUST be this marker. `parachute hub set-origin` matches the prefix
    # "# Managed by Parachute install" to decide whether the Caddyfile is its
    # own to rewrite; without it, set-origin reports "No Parachute-managed
    # Caddyfile", sets the origin in hub_settings, and silently loses the
    # ability to update the vhost later. Observed on a real box: HTTPS worked,
    # but the two halves disagreed about who owned the file.
    # This Caddy is the edge: strip the trust signals only a real Cloudflare / Tailscale edge may set, or a
    # client could send Tailscale-User-Login and be labelled "tailnet" (as server.sh does).
    printf '# Managed by Parachute install — edits may be overwritten\n%s {\n\treverse_proxy 127.0.0.1:1939 {\n\t\theader_up -Cf-Ray\n\t\theader_up -Cf-Connecting-Ip\n\t\theader_up -Tailscale-Funnel-Request\n\t\theader_up -Tailscale-User-Login\n\t}\n}\n' "$DOMAIN" | $SUDO tee /etc/caddy/Caddyfile >/dev/null
  else
    info "[dry-run] write /etc/caddy/Caddyfile for ${DOMAIN} → 127.0.0.1:1939"
  fi
  # enable as well as start: an earlier run may have disabled it on fallback
  run $SUDO systemctl -q enable caddy || true
  run $SUDO systemctl reload caddy 2>/dev/null || run $SUDO systemctl restart caddy || warn "couldn't reload Caddy"
  # The hub's OAuth issuer must match the public origin, or every token it mints
  # is rejected at the door it was minted for.
  run parachute hub set-origin "https://${DOMAIN}" || warn "couldn't set the hub origin — run: parachute hub set-origin https://${DOMAIN}"
  # Don't claim "live" on faith. A box behind a home router finds the router's
  # public IP, but the certificate challenge never reaches it. Check for real,
  # and if it isn't reachable, fall back to loopback so setup still works.
  LIVE=""
  if [ -n "$DRY_RUN" ]; then
    LIVE=1
  else
    info "Checking https://${DOMAIN} from this box (up to 2 minutes)…"
    # Time-boxed, not count-boxed: a pending certificate fails fast, and a slow
    # first ACME order deserves the full two minutes.
    PROBE_END=$((SECONDS + 120))
    while [ "$SECONDS" -lt "$PROBE_END" ]; do
      HEALTH="$(curl -fsS --max-time 5 "https://${DOMAIN}/health" 2>/dev/null || true)"
      case "$HEALTH" in *'"db":"ok"'*) LIVE=1; break ;; esac
      sleep 5
    done
  fi
  if [ -n "$LIVE" ]; then
    ok "https://${DOMAIN} is live"
  elif [ -n "$WAS_LIVE" ]; then
    # It answered before this run: a slow restart or a blip, not a box nobody can reach. Leave it as it was.
    warn "https://${DOMAIN} answered before this run but not just now. Leaving the HTTPS setup as it was."
    warn "Check in a minute: curl -s https://${DOMAIN}/health"
  else
    warn "https://${DOMAIN} isn't reachable yet (no certificate, or ports 80/443 don't reach this box)."
    warn "Staying on http://127.0.0.1:1939 for now, so setup still works."
    warn "Behind a home router? Forward ports 80 and 443 here, or use: ${EXPOSE_CMD} tailnet"
    warn "Have a domain? Point its A record here, then re-run with --domain yours.example.com"
    run parachute hub set-origin "http://127.0.0.1:1939" --no-caddy || warn "couldn't reset the origin — run: parachute hub set-origin http://127.0.0.1:1939 --no-caddy"
    # Stop Caddy too: if the certificate lands later, it would serve a hub whose
    # sign-in issuer is loopback, and keep retrying ACME against a shared limit.
    run $SUDO systemctl disable --now caddy 2>/dev/null || true   # and keep it off across reboots
    warn "Once the address is reachable, re-run this script to switch to HTTPS."
    DOMAIN=""
  fi
elif [ -n "$DOMAIN" ]; then
  warn "--domain is a Linux-server option; on a Mac use: parachute expose public --cloudflare --domain ${DOMAIN}"
fi

# ── done ─────────────────────────────────────────────────────────────────────
step "Done"
if [ -n "$DOMAIN" ] && [ "$PLATFORM" = "linux" ]; then
  info "Open  https://${DOMAIN}  to finish setup in your browser."
else
  info "Open  http://127.0.0.1:1939  to finish setup in your browser."
fi
# The browser wizard asks for a one-time setup token. The hub hands it to
# loopback callers at /admin/setup (the same read server.sh uses), on every
# platform. It changes on each hub restart, so read it now, after the last one,
# and retry briefly while the restarted hub comes up. No token means an admin
# already exists (a re-run): nothing to print.
if [ -z "$DRY_RUN" ]; then
  BOOT_TOKEN=""
  for _ in $(seq 1 10); do
    SETUP_JSON="$(curl -fsS --max-time 3 -H 'Accept: application/json' http://127.0.0.1:1939/admin/setup 2>/dev/null || true)"
    BOOT_TOKEN="$(printf '%s' "$SETUP_JSON" | grep -oE 'parachute-bootstrap-[A-Za-z0-9_-]+' | head -1 || true)"
    [ -n "$BOOT_TOKEN" ] && break
    case "$SETUP_JSON" in '{'*'"hasAdmin":true'*) break ;; esac   # the hub answered JSON with no token: an admin exists
    sleep 2
  done
  if [ -n "$BOOT_TOKEN" ]; then
    info "Setup token, for the first screen only:"
    info "  ${BOOT_TOKEN}"
  else
    case "$SETUP_JSON" in
      '{'*'"hasAdmin":true'*) ;;   # already set up: sign in instead
      *) info "Setup token: curl -s -H 'Accept: application/json' http://127.0.0.1:1939/admin/setup | grep -o 'parachute-bootstrap-[A-Za-z0-9_-]*'" ;;
    esac
  fi
fi
if [ -z "$V07" ] && [ -z "$DRY_RUN" ]; then
  info "Parachute $(parachute version 2>/dev/null || echo "${INSTALLED_V:-}")"
fi
EXPOSE_LINE="$(printf '%-38s%s' "${EXPOSE_CMD} tailnet" "reach it from your phone")"
cat <<NEXT

    What you have:
      hub          the coordinator, on :1939
      vault        ${VAULT_WHAT}
      app          the front door — "/" lands here
      transcribe   voice memos become text, locally

    Useful next:
      parachute status                      what's installed and running
      parachute doctor                      check health, get the one fix
      ${VAULT_CMD[*]} transcription status  is transcription working
      ${EXPOSE_LINE}

NEXT
