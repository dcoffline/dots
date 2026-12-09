#!/bin/bash
# Generic Postgres backup: pg_dump from a podman container -> gzipped dump
# shipped OFF-HOST to bee:~/.mnt/1P (destination policy 2026-12-09: never
# back up fortress onto itself; 10T is the data disk, not a backup target).
# Usage: pg-backup.sh <container> <pguser> <db> <subdir> [keep=14]
#   <subdir> is relative to BKP_BASE. Defaults: BKP_HOST=bee,
#   BKP_BASE=.mnt/1P/Backups. Override both env vars for interim runs.
# Contract: silent on success; prints on failure; exit 1 if dump failed/empty.
set -euo pipefail
C=$1; U=$2; D=$3; SUB=${4:?subdir required}; KEEP=${5:-14}
HOST=${BKP_HOST:-bee}
BASE=${BKP_BASE:-.mnt/1P/Backups}
RDIR="$BASE/$SUB"
# Guard: if shipping to 1P, it must actually be mounted (else we'd silently
# write under the mountpoint onto bee's internal disk).
if [[ "$BASE" == *".mnt/1P"* ]]; then
  ssh "$HOST" "mountpoint -q /var/home/eric/.mnt/1P" || {
    echo "FATAL: bee 1P not mounted — backup aborted (is the Passport plugged in?)"; exit 1; }
fi
export PODMAN_IGNORE_NOT_IN_CONTAINER=1
TS=$(date +%Y%m%d_%H%M%S)
TMP=$(mktemp /tmp/pgdump.XXXXXX); TMPG="$TMP.sql.gz"; TMPERR="$TMP.err"
trap 'rm -f "$TMP" "$TMPG" "$TMPERR"' EXIT

podman exec "$C" pg_dump -U "$U" -d "$D" 2>"$TMPERR" | gzip > "$TMPG"
if [ ! -s "$TMPG" ]; then
  echo "PG BACKUP FAILED ($C): empty dump — $(tail -2 "$TMPERR" | tr '\n' ' ')"
  exit 1
fi

ssh "$HOST" "mkdir -p '$RDIR'"
OUT="$RDIR/${C}_${TS}.sql.gz"
rsync -a "$TMPG" "$HOST:$OUT"
SIZE=$(ssh "$HOST" "stat -c %s '$OUT'" 2>/dev/null || echo 0)
if [ "${SIZE:-0}" -lt 4096 ]; then
  echo "PG BACKUP FAILED ($C): shipped dump only ${SIZE}B — transfer problem"
  exit 1
fi

# retention: keep newest KEEP dumps
ssh "$HOST" "cd '$RDIR' && ls -1t ${C}_*.sql.gz 2>/dev/null | tail -n +$((KEEP + 1)) | xargs -r rm -f --"
exit 0
