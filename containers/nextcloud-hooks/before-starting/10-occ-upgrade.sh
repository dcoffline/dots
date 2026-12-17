#!/bin/sh
set -eu

# Wait for Nextcloud/DB to respond to `occ status` (e.g. cold boot alongside MariaDB)
status=""
ok=0
attempt=0
while [ "$attempt" -lt 15 ]; do
  if status="$(php /var/www/html/occ status 2>&1)"; then
    ok=1
    break
  fi
  attempt=$((attempt + 1))
  echo "[before-starting] Waiting for Nextcloud/DB ($attempt/15)..."
  sleep 2
done

if [ "$ok" -ne 1 ]; then
  echo "[before-starting] ERROR: php occ status failed after 15 attempts:" >&2
  printf '%s\n' "$status" >&2
  exit 1
fi

if printf '%s\n' "$status" | grep -q 'installed: true'; then
  if printf '%s\n' "$status" | grep -q 'needsDbUpgrade: true'; then
    echo "[before-starting] needsDbUpgrade=true detected — running occ upgrade..."
    php /var/www/html/occ upgrade
    echo "[before-starting] occ upgrade complete."
  else
    echo "[before-starting] Nextcloud DB is up to date."
  fi
else
  echo "[before-starting] Nextcloud not yet installed — skipping occ upgrade."
fi
