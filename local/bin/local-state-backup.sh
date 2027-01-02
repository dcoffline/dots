#!/bin/bash
# Local-state backup: rsyncs all bind-mount service state dirs (eric-owned, plain
# files — no DB consistency needed) OFF-HOST to bee:~/.mnt/1P/Backups/local-state
# (destination policy 2026-12-09), hardlink-incremental via --link-dest
# (keeps 7 snapshots without duplicating data).
# Coverage list is authoritative — the backup_watch.py coverage auditor checks
# every running container against the regimen; add new services HERE.
set -euo pipefail
HOST=${BKP_HOST:-bee}
BASE=${BKP_BASE:-.mnt/1P/Backups}
RROOT="$BASE/local-state"
RHOME="/home/eric"   # bee home (dest of ~ on $HOST)
# Guard: if shipping to 1P, it must actually be mounted (else we'd silently
# write under the mountpoint onto bee's internal disk).
if [[ "$BASE" == *".mnt/1P"* ]]; then
  ssh "$HOST" "mountpoint -q /var/home/eric/.mnt/1P" || {
    echo "FATAL: bee 1P not mounted — backup aborted (is the Passport plugged in?)"; exit 1; }
fi
TS=$(date +%Y%m%d_%H%M%S)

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
  "sable:.local/share/sable"
  "qdrant:.local/share/qdrant"
  "family-site-state:/var/home/eric/.local/share/containers/storage/volumes/family-site-state"
)

for entry in "${SERVICES[@]}"; do
  name="${entry%%:*}"
  dir="${entry#*:}"
  case "$dir" in /*) SRC="$dir";; *) SRC="/var/home/eric/$dir";; esac
  DEST="$RROOT/$name/$TS"
  ssh "$HOST" "mkdir -p '$DEST'"
  if [ "$name" = "family-site-state" ]; then
    # subuid-owned podman volume — unreadable as eric; tar-pipe via podman unshare
    podman unshare tar -C "$SRC" -cf - . | ssh "$HOST" "tar -xf - -C '$DEST'"
  else
    # cache/log dirs are regenerable — never back them up (jellyfin cache ~1G, logs 44M)
    PREV=$(ssh "$HOST" "readlink '$RROOT/$name/latest'" 2>/dev/null || true)
    LINKDEST=()
    if [ -n "${PREV:-}" ]; then
      LINKDEST=(--link-dest="$RHOME/$RROOT/$name/$PREV")
    fi
    # cache/log dirs are regenerable — never back them up
    # `|| true`: subuid-owned dirs (honcho db/redis) emit exit 23 on unreadable
    # members by design — warnings tolerated, service must not die on them
    rsync -a --delete "${LINKDEST[@]}" \
      --exclude='cache/' --exclude='transcodes/' --exclude='log/' \
      "$SRC/" "$HOST:$DEST/" 2>&1 | grep -v "^$" || true
  fi
  ssh "$HOST" "ln -sfn '$DEST' '$RROOT/$name/latest'"
done

# retention: keep 7 timestamped sets per service
ssh "$HOST" "for svc_dir in '$RROOT'/*/; do svc=\$(basename \"\$svc_dir\"); [ \"\$svc\" = latest ] && continue; ls -1dt \"\$svc_dir\"20* 2>/dev/null | tail -n +8 | xargs -r rm -rf; done"
exit 0
