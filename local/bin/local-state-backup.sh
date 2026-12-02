#!/bin/bash
# Local-state backup: rsyncs all bind-mount service state dirs (eric-owned, plain
# files — no DB consistency needed) to the 10T backup drive, hardlink-incremental
# via --link-dest (keeps 7 snapshots without duplicating data).
# Coverage list is authoritative — the backup_watch.py coverage auditor checks
# every running container against the regimen; add new services HERE.
set -euo pipefail
BACKUP_ROOT=/var/home/eric/.mnt/10T/Backups/local-state
TS=$(date +%Y%m%d_%H%M%S)
LATEST="$BACKUP_ROOT/latest"

# service -> state dir (paths under /var/home/eric/.local/share unless absolute)
SERVICES=(
  "honcho-config:.local/share/honcho"
  "paperless:.local/share/paperless"
  "actualbudget:.local/share/actualbudget"
  "homebox:.local/share/homebox"
  "vaultwarden:.local/share/vaultwarden"
  "jellyfin:.local/share/jellyfin"
  "freellmapi:.local/share/freellmapi/data"
  "open-seo:.local/share/open-seo"
  "vane:.local/share/vane"
  "open-webui:.local/share/open-webui"
  "family-site-state:/var/home/eric/.local/share/containers/storage/volumes/family-site-state"
)

PREV=""
[ -d "$LATEST" ] && PREV="--link-dest=$LATEST"
for entry in "${SERVICES[@]}"; do
  name="${entry%%:*}"
  dir="${entry#*:}"
  case "$dir" in /*) SRC="$dir";; *) SRC="/var/home/eric/$dir";; esac
  DEST="$BACKUP_ROOT/$name/$TS"
  mkdir -p "$DEST"
  if [ "$name" = "family-site-state" ]; then
    # subuid-owned podman volume — unreadable as eric; tar-pipe via podman unshare
    podman unshare tar -C "$SRC" -cf - . | tar -xf - -C "$DEST"
  else
    # cache/log dirs are regenerable — never back them up (jellyfin cache ~1G, logs 44M)
    rsync -a --delete $PREV \
      --exclude='cache/' --exclude='transcodes/' --exclude='log/' \
      "$SRC/" "$DEST/" 2>&1 | grep -v "^$" || true
  fi
  ln -sfn "$DEST" "$LATEST"
done

# retention: keep 7 timestamped sets per service
for svc_dir in "$BACKUP_ROOT"/*/; do
  svc=$(basename "$svc_dir")
  [ "$svc" = "latest" ] && continue
  ls -1dt "$svc_dir"20* 2>/dev/null | tail -n +8 | xargs -r rm -rf
done

# prune stale snapshots of local-state (older than 30h -> the watchdog alerts)
exit 0
