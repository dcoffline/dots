#!/bin/bash
# Scrob Postgres nightly backup -> 10T (systemd user timer on fortress, 03:00).
# Replaces the hermes cron that died in the bee->fortress migration (Nov 2026).
# Cron no_agent contract preserved: silent on success, prints on failure.
set -u
DEST=/var/home/eric/.mnt/10T/Backups/scrob-db
KEEP=14
LOG=/var/home/eric/.local/state/scrob-db-backup.log
mkdir -p "$DEST" "$(dirname "$LOG")"
export PODMAN_IGNORE_NOT_IN_CONTAINER=1

TS=$(date +%Y-%m-%d_%H%M)
OUT="$DEST/scrob-db_$TS.sql.gz"
TMP="$OUT.tmp"

if ! podman exec scrob-db pg_dump -U scrob -d scrob 2>"$LOG" | gzip > "$TMP"; then
  echo "SCROB BACKUP FAILED: pg_dump errored — $(tail -2 "$LOG" | tr '\n' ' ')"
  rm -f "$TMP"
  exit 0
fi

if [ ! -s "$TMP" ]; then
  echo "SCROB BACKUP FAILED: empty dump"
  rm -f "$TMP"
  exit 0
fi

mv "$TMP" "$OUT"
echo "ok $(date '+%F %T') -> $OUT ($(du -h "$OUT" | cut -f1))" >> "$LOG"

ls -1t "$DEST"/scrob-db_*.sql.gz 2>/dev/null | tail -n +$((KEEP + 1)) | xargs -r rm -f

NEWEST=$(ls -1t "$DEST"/scrob-db_*.sql.gz 2>/dev/null | head -1)
AGE_H=$(( ( $(date +%s) - $(stat -c %Y "$NEWEST") ) / 3600 ))
if [ "$AGE_H" -gt 26 ]; then
  echo "SCROB BACKUP STALE: newest backup ${AGE_H}h old ($NEWEST)"
fi
exit 0
