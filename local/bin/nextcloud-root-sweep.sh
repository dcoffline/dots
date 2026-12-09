#!/usr/bin/env bash
# nextcloud-root-sweep.sh — move new root-level files in ~/Documents|Music|Pictures|Videos
# into the Nextcloud rclone mount (~/.mnt/rclone/Nextcloud/<dir>) and symlink them back.
# Companion to `just restow-nextcloud` (which links entries already in Nextcloud).
# Scheduled every 5 min via nextcloud-root-sweep.timer (Linux) or
# Library/LaunchAgents/com.eric.nextcloud-root-sweep.plist (macOS).
# Kept Bash 3.2-compatible so macOS stock /bin/bash works.
set -euo pipefail

DOTS="${DOTS:-$HOME/src/dots}"
# shellcheck source=../../../config/just/lib/common.sh
source "$HOME/.config/just/lib/common.sh"

SRC="${NEXTCLOUD_SWEEP_SRC:-$RCLONE_BASE_MOUNT/Nextcloud}"
DIRS=(Documents Music Pictures Videos)
# Same ignore set as restow-nextcloud, plus in-flight download suffixes
SKIP_RE='(^\._.*|\.DS_Store$|^\.localized$|^\.~lock\.|^\.Trash-|\.part$|\.crdownload$|\.partial$|\.tmp$|\.download$|^Thumbs\.db$)'
# Don't touch files younger than this — catches editors/browsers mid-atomic-rename
MIN_AGE_SEC=30
LOG_TAG="nextcloud-root-sweep"

log() { echo "[$LOG_TAG] $*"; }

file_mtime() {
  if [[ "$(uname -s)" == "Darwin" ]]; then
    stat -f %m "$1" 2>/dev/null || echo 0
  else
    stat -c %Y "$1" 2>/dev/null || echo 0
  fi
}

file_in_use() {
  if [[ "$(uname -s)" == "Darwin" ]]; then
    command -v lsof >/dev/null 2>&1 && lsof -t -- "$1" >/dev/null 2>&1
  else
    command -v fuser >/dev/null 2>&1 && fuser -s "$1" 2>/dev/null
  fi
}

rel_link_target() {
  local target_dir="$1" dest_file="$2"
  # Compute symlink value relative to target_dir (e.g. ../.mnt/rclone/Nextcloud/Documents/foo)
  if realpath -s --relative-to="$target_dir" "$dest_file" 2>/dev/null; then
    return 0
  fi
  python3 -c 'import os, sys; print(os.path.relpath(sys.argv[1], sys.argv[2]))' "$dest_file" "$target_dir"
}

# 1. Mount liveness (never sweep into an unmounted stub or wedged FUSE mount)
if [[ ! -d "$SRC" ]]; then
  log "Nextcloud mount missing ($SRC) — no-op this run."
  exit 0
fi
if [[ "${NEXTCLOUD_SWEEP_ALLOW_UNMOUNTED:-0}" != "1" ]] && ! is_mounted "$SRC"; then
  log "Nextcloud mount not mounted ($SRC) — no-op this run."
  exit 0
fi
if ! run_with_timeout 5 ls "$SRC" >/dev/null 2>&1; then
  log "Nextcloud mount unresponsive ($SRC) — no-op this run."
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
    if (( $(date +%s) - $(file_mtime "$f") < MIN_AGE_SEC )); then
      continue
    fi
    # Skip files currently open by any process
    if file_in_use "$f"; then
      continue
    fi

    if [[ -e "$dest/$name" ]]; then
      log "⚠️  $dir/$name exists in Nextcloud already — leaving local copy in place."
      continue
    fi

    rel="$(rel_link_target "$target" "$dest/$name")"
    mv "$f" "$dest/$name"
    ln -s "$rel" "$target/$name"
    log "moved $dir/$name -> Nextcloud/$dir (symlinked back as $rel)"
    moved=$((moved + 1))
  done < <(find "$target" -maxdepth 1 -type f -print0 2>/dev/null)
done

if (( moved == 0 )); then
  log "nothing to do."
fi
