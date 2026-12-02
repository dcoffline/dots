#!/bin/bash
# Generic MariaDB/MySQL backup: dump from a podman container -> gzipped dump with retention.
# Uses the container's own MYSQL_ROOT_PASSWORD/MYSQL_DATABASE env, so no creds on the host.
# Usage: mariadb-backup.sh <container> <dest_dir> [keep=14]
# Contract: silent on success; prints on failure; exit 1 if dump failed/empty.
set -euo pipefail
C=$1; DEST=$2; KEEP=${3:-14}
export PODMAN_IGNORE_NOT_IN_CONTAINER=1
mkdir -p "$DEST"
TS=$(date +%Y%m%d_%H%M%S)
OUT="$DEST/${C}_${TS}.sql.gz"
TMP="$OUT.tmp"

podman exec "$C" sh -c 'mariadb-dump -uroot -p"$MYSQL_ROOT_PASSWORD" "$MYSQL_DATABASE"' 2>"$TMP.err" | gzip > "$TMP"
if [ ! -s "$TMP" ]; then
  echo "MARIADB BACKUP FAILED ($C): empty dump — $(tail -2 "$TMP.err" | tr '\n' ' ')"
  rm -f "$TMP" "$TMP.err"; exit 1
fi
rm -f "$TMP.err"
mv "$TMP" "$OUT"

ls -1t "$DEST"/${C}_*.sql.gz 2>/dev/null | tail -n +$((KEEP + 1)) | xargs -r rm -f
NEWEST=$(ls -1t "$DEST"/${C}_*.sql.gz | head -1)
AGE_H=$(( ( $(date +%s) - $(stat -c %Y "$NEWEST") ) / 3600 ))
[ "$AGE_H" -gt 26 ] && echo "MARIADB BACKUP STALE ($C): newest ${AGE_H}h old ($NEWEST)"
exit 0
