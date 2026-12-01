#!/bin/bash
# Nextcloud nightly backup: MariaDB dump + config -> 10T/Backups/nextcloud
set -e
BK=/var/home/eric/.mnt/10T/Backups/nextcloud
[ -d /var/home/eric/.mnt/10T ] || { echo "FATAL: 10T not mounted"; exit 1; }
mkdir -p "$BK/db"
F="$BK/db/nextcloud-db-$(date +%Y%m%dT%H%M%S).sql.gz"
podman exec nextcloud-db sh -c 'mariadb-dump --single-transaction -uroot -p"$MYSQL_ROOT_PASSWORD" --all-databases' | gzip > "$F.tmp" && mv "$F.tmp" "$F"
echo "OK: $F ($(du -h "$F" | cut -f1))"
rsync -a /var/home/eric/.local/share/nextcloud/ "$BK/config/" 2>/dev/null || true
ls -1t "$BK"/db/*.sql.gz | tail -n +31 | xargs -r rm --
