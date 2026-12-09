#!/bin/bash
# Nextcloud nightly backup: MariaDB dump + config -> bee:~/.mnt/1P/Backups/nextcloud
# (destination policy 2026-12-09: off-host to bee 1P, never fortress 10T).
set -euo pipefail
HOST=${BKP_HOST:-bee}
BASE=${BKP_BASE:-.mnt/1P/Backups}
RDB="$BASE/nextcloud/db"
RCFG="$BASE/nextcloud/config"

TS=$(date +%Y%m%dT%H%M%S)
TMP=$(mktemp /tmp/ncdump.XXXXXX); TMPG="$TMP.sql.gz"
trap 'rm -f "$TMP" "$TMPG"' EXIT
podman exec nextcloud-db sh -c 'mariadb-dump --single-transaction -uroot -p"$MYSQL_ROOT_PASSWORD" --all-databases' | gzip > "$TMPG"
if [ ! -s "$TMPG" ]; then
  echo "NEXTCLOUD BACKUP FAILED: empty db dump"; exit 1
fi

ssh "$HOST" "mkdir -p '$RDB' '$RCFG'"
F="$RDB/nextcloud-db-$TS.sql.gz"
rsync -a "$TMPG" "$HOST:$F"
SIZE=$(ssh "$HOST" "stat -c %s '$F'" 2>/dev/null || echo 0)
if [ "${SIZE:-0}" -lt 4096 ]; then
  echo "NEXTCLOUD BACKUP FAILED: shipped dump only ${SIZE}B — transfer problem"; exit 1
fi
echo "OK: $F ($(numfmt --to=iec-i --suffix=B "$SIZE" 2>/dev/null || echo "${SIZE}B"))"

# config is plain files — ship incrementally
rsync -a --delete /var/home/eric/.local/share/nextcloud/ "$HOST:$RCFG/" 2>/dev/null || true

# retention: keep 30 dumps
ssh "$HOST" "cd '$RDB' && ls -1t nextcloud-db-*.sql.gz 2>/dev/null | tail -n +31 | xargs -r rm -f --"
exit 0
