#!/bin/bash
# fortress nightly snapshot -> bee:~/.mnt/1P/fortress-snapshots (detachable HDD backup target)
# Fails loudly if the bee 1P mount is missing. State-only: excludes regenerable bloat.
set -euo pipefail
BEE=eric@100.91.54.39
KEY=/var/home/eric/.ssh/id_ed25519
KH=/var/home/eric/.ssh/known_hosts
SSH="ssh -i $KEY -o UserKnownHostsFile=$KH -o BatchMode=yes"
DEST=/var/home/eric/.mnt/1P/fortress-snapshots
LOG=/var/home/eric/.local/state/fortress-snapshot.log
mkdir -p "$(dirname "$LOG")"
export HOME=/var/home/eric

log() { echo "[$(date '+%F %T')] $*" | tee -a "$LOG"; }

# 1. Guard: bee's 1P must be mounted, or this is a silent no-op
if ! $SSH -o ConnectTimeout=10 "$BEE" 'mountpoint -q /var/home/eric/.mnt/1P' 2>/dev/null; then
  log "FATAL: bee 1P not mounted — snapshot aborted (is the Passport plugged in?)"
  exit 1
fi

$SSH "$BEE" 'mkdir -p /var/home/eric/.mnt/1P/fortress-snapshots'
RS="rsync -a --delete --exclude=.cache --exclude=tmp"

log "snapshot start"
export PODMAN_IGNORE_NOT_IN_CONTAINER=1

# 2. Hermes state (crons/memory/skills/plugins/profiles/projects — no installs/cache/venvs/tools)
H=/var/home/eric/.local/share/hermes
$SSH "$BEE" 'mkdir -p /var/home/eric/.mnt/1P/fortress-snapshots/hermes-state'
for d in crons memory skills plugins profiles projects scripts cron; do
  [ -e "$H/$d" ] && $RS "$H/$d" "$BEE:$DEST/hermes-state/" >/dev/null
done
# core state files (state.db is sqlite; copy via consistent-ish snapshot)
$RS "$H/state.db" "$BEE:$DEST/hermes-state/" >/dev/null

# 2b. Honcho config/data. NOTE: db/ and redis/ are subuid-owned (uid 590822) and
# unreadable as eric — the DB ships via a transactionally-consistent pg_dump
# instead of a raw volume copy (raw rsync of db/ used to kill the whole run
# with exit 23, skipping vault/vaultwarden/volumes/dots below).
$RS --exclude=db --exclude=redis /var/home/eric/.local/share/honcho/ "$BEE:$DEST/honcho/" >/dev/null
podman exec honcho-db pg_dump -U postgres -d honcho | gzip | $SSH "$BEE" "cat > $DEST/honcho/honcho_db.sql.gz"

# 3. Obsidian vault (crown jewels, includes keys.md)
$RS /var/home/eric/.mnt/10T/Documents/Notes/Hemati/ "$BEE:$DEST/vault/" >/dev/null

# 4. Vaultwarden data (passwords)
$RS /var/home/eric/.local/share/vaultwarden/ "$BEE:$DEST/vaultwarden/" >/dev/null

# 5. Podman volumes — podman unshare tar-pipe reads subuid-owned files (no sudo needed)
$SSH "$BEE" "rm -rf $DEST/podman-volumes && mkdir -p $DEST/podman-volumes"
podman unshare tar -C /var/home/eric/.local/share/containers/storage/volumes -cf - . | $SSH "$BEE" "tar -xf - -C $DEST/podman-volumes"

# 6. dots repo (stowed configs + user systemd units + this script)
$RS /var/home/eric/src/dots/ "$BEE:$DEST/dots/" >/dev/null

log "snapshot complete: $($SSH "$BEE" 'du -sh /var/home/eric/.mnt/1P/fortress-snapshots 2>/dev/null | cut -f1')"
