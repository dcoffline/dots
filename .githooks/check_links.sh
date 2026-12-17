#!/usr/bin/env bash
# Stow-link integrity check for the dots repo.
# Single implementation shared by two triggers (do not fork this logic):
#   - `just check-links` (interactive guard)
#   - .githooks/pre-push step (c) (publish gate)
# Healthy = every tracked dots file resolves (readlink -f) into the repo from
# its $HOME stow location via a RELATIVE symlink. Catches symlink-destroying
# atomic-rename edits (2026-10-14 + 2026-10-15 incidents: editing through
# ~/.justfile replaced the symlink with a regular file and the repo copy
# silently diverged) AND absolute stow links (2026-10-16: stow 2.3.1 skips
# absolute links during unstow, then aborts restow with "existing target is
# not owned by stow" — took down `update all`).
set -euo pipefail

# DOTS resolution order: env override -> git CWD -> house default.
# Env-first lets the pre-push hook pin it to the repo being pushed. It is
# deliberately NEVER derived from the justfile path: when the stow link is
# destroyed, that path IS the broken file (naive derivation false-greens
# with "OK: 0 files" — fault-injection verified 2026-10-15).
if [ -z "${DOTS:-}" ]; then
  top="$(git rev-parse --show-toplevel 2>/dev/null || true)"
  DOTS="${top:-$HOME/src/dots}"
fi
DOTS="$(readlink -f "$DOTS")"
if ! git -C "$DOTS" rev-parse --git-dir >/dev/null 2>&1; then
  echo "check-links: $DOTS is not a git repo — set DOTS or restore ~/src/dots" >&2
  exit 1
fi

failed=0; abs=0; checked=0
is_mac="$(uname -s)"
allow_missing=0

for arg in "$@"; do
  case "$arg" in
    --pre-stow|--allow-missing)
      allow_missing=1
      ;;
  esac
done

# Check if the fortress container set is opted-in. Mode detection: any live
# stow link under ~/.config/containers resolving into $DOTS/containers means
# --containers mode (systemd per-file links or the archive fold). A systemd
# fold into $DOTS/ollama is --ollama mode (bee) — containers/ stays exempt.
check_containers="${INCLUDE_CONTAINERS:-0}"
if [ "$check_containers" -eq 0 ] && [ -d "$HOME/.config/containers" ]; then
  while IFS= read -r link; do
    rt="$(readlink -f "$link" 2>/dev/null || true)"
    case "$rt" in
      "$DOTS/containers"/*) check_containers=1; break ;;
    esac
  done < <(find "$HOME/.config/containers" -maxdepth 2 -type l 2>/dev/null)
fi

# Check if Omarchy desktop overrides are opted-in (--omarchy).
check_omarchy="${INCLUDE_OMARCHY:-0}"
if [ "$check_omarchy" -eq 0 ]; then
  for probe in "$HOME/.config/omarchy/plugins/eric.agents" "$HOME/.config/hypr/personal.lua" "$HOME/.local/share/applications/omarchy-agent.desktop"; do
    if [ -L "$probe" ]; then
      rt="$(readlink -f "$probe" 2>/dev/null || true)"
      case "$rt" in
        "$DOTS/omarchy-desktop" | "$DOTS/omarchy-desktop"/*) check_omarchy=1; break ;;
      esac
    fi
  done
fi

while IFS= read -r path; do
  pkg="${path%%/*}"; rest="${path#*/}"
  case "$pkg" in
    home)       base="$HOME" ;;
    config)     base="$HOME/.config" ;;
    local)      base="$HOME/.local" ;;
    Library)    base="$HOME/Library" ;;
    containers) base="$HOME/.config/containers" ;;
    omarchy-desktop) base="$HOME" ;;
    omarchy-local) base="$HOME/.local" ;;
    user)       base="$HOME/.config" ;;
    share)      base="$HOME/.local/share" ;;
    *) continue ;;
  esac
  # Exemptions: home/.secrets is the git-crypt reinstall backup (the live
  # ~/.secrets is authoritative, never stowed); Library/ is macOS-only;
  # containers/ is opt-in (--containers); the antigravitycli session
  # link deliberately points outside dots; local/share container dirs are
  # ignored by stow (STOW_LOCAL_ARGS) and persistent-linked on host.
  case "$path" in
    home/.secrets) continue ;;
    Library/*) [ "$is_mac" = "Darwin" ] || continue ;;
    containers/*) [ "$check_containers" -eq 1 ] || continue ;;
    omarchy-desktop/*) [ "$check_omarchy" -eq 1 ] || continue ;;
    omarchy-local/*) [ "$check_omarchy" -eq 1 ] || continue ;;
    config/environment.d/.antigravitycli/*) continue ;;
  esac
  t="$base/$rest"
  checked=$((checked+1))
  # Healthy = exists AND resolves into the repo. NOT "-L required": files
  # under folded directory symlinks resolve fine without being links.
  # readlink -f alone false-greens on ABSOLUTE links (2026-10-15 'update
  # all' outage): they resolve fine here but stow 2.3.1 cannot restow them,
  # so require stow-style relative links whenever the live node is a link.
  if [ -e "$t" ] && { [ "$t" -ef "$DOTS/$path" ] || [ "$(readlink -f "$t" 2>/dev/null)" = "$(readlink -f "$DOTS/$path" 2>/dev/null)" ]; }; then
    if [ -L "$t" ]; then
      lt="$(readlink "$t")"
      case "$lt" in
        /*) echo "ABSOLUTE LINK (stow-hostile, must be relative): $t -> $lt"
            abs=$((abs+1)); failed=1 ;;
      esac
    fi
    continue
  fi
  if [ -L "$t" ]; then
    echo "BROKEN LINK: $t -> $(readlink "$t")"
    failed=1
  elif [ -e "$t" ]; then
    echo "REGULAR FILE (link destroyed): $t"
    failed=1
  else
    if [ "$allow_missing" -eq 1 ]; then
      continue
    fi
    echo "MISSING: $t (dots/$path not stowed)"
    failed=1
  fi
done < <(git -C "$DOTS" ls-files home/ config/ local/ Library/ containers/ omarchy-desktop/ omarchy-local/)

if [ "$failed" -eq 0 ]; then
  echo "OK: $checked tracked dots files all resolve into $DOTS (relative links)"
  exit 0
fi
echo "Re-stow: stow -R -t \"$HOME\" home; stow -R -t \"$HOME/.config\" config; stow -R -t \"$HOME/.local\" local; stow -R -t \"$HOME/Library\" Library" >&2
if [ "$abs" -gt 0 ]; then
  echo "Absolute-link fix — from the directory that holds the link, run:" >&2
  echo "  ln -sfn \"\$(realpath --relative-to=. $DOTS/<pkg>/<path>)\" <linkname>" >&2
fi
exit 1
