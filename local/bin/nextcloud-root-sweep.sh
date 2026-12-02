#!/usr/bin/env bash
# nextcloud-root-sweep.sh — move new root-level files in ~/Documents|Music|Pictures|Videos
# into the Nextcloud rclone mount and symlink them back.
# Companion to `just restow-nextcloud` (which only links entries already in Nextcloud).
# Scheduled by nextcloud-root-sweep.timer (every 5 min). Linux systemd user units only.
set -euo pipefail

DOTS="${DOTS:-$HOME/src/dots}"
# shellcheck source=../../../config/just/lib/common.sh
source "$HOME/.config/just/lib/common.sh"

SRC="$RCLONE_BASE_MOUNT/Nextcloud"
DIRS=(Documents Music Pictures Videos)
# Same ignore set as restow-nextcloud, plus in-flight download suffixes
SKIP_RE='(^\._.*|\.DS_Store$|^\.localized$|^\.~lock\.|\.part$|\.crdownload$|\.partial$|\.tmp$|\.download$|^Thumbs\.db$)'
# Don't touch files younger than this — catches editors/browsers mid-atomic-rename
MIN_AGE_SEC=30
LOG_TAG="nextcloud-root-sweep"

log() { echo "[$LOG_TAG] $*"; }

# 1. Mount liveness (same guard as restow-nextcloud)
if [[ ! -d "$SRC" ]] || ! run_with_timeout 5 ls "$SRC" >/dev/null 2>&1; then
  log "Nextcloud mount unresponsive — no-op this run."
  exit 0
fi

moved=0
for dir in "${DIRS[@]}"; do
  target="$HOME/$dir"
  dest="$SRC/$dir"
  [[ -d "$target" && -d "$dest" ]] || continue

  # Root-level regular files only (dirs/symlinks are restow's job)
  while IFS= read -r -d '' f; do
    name="$(basename "$f")"
    if [[ "$name" =~ $SKIP_RE ]]; then
      continue
    fi
    # Debounce: skip files modified/created too recently
    if (( $(date +%s) - $(stat -c %Y "$f" 2>/dev/null || echo 0) < MIN_AGE_SEC )); then
      continue
    fi
    # Skip files currently open by any process (fuser: 0 = in use)
    if command -v fuser >/dev/null 2>&1 && fuser -s "$f" 2>/dev/null; then
      continue
    fi

    if [[ -e "$dest/$name" ]]; then
      log "⚠️  $dir/$name exists in Nextcloud already — leaving local copy in place."
      continue
    fi

    rel="$(realpath --relative-to="$dest" "$f")"
    mv "$f" "$dest/$name"
    ln -s "$rel" "$target/$name"
    log "moved $dir/$name -> Nextcloud/$dir (symlinked back)"
    moved=$((moved + 1))
  done < <(find "$target" -maxdepth 1 -type f -print0 2>/dev/null)
done

if (( moved == 0 )); then
  log "nothing to do."
fi
