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

# 2b. REMOVED 2026-12-02: honcho moved to its own per-service timer
# (honcho-backup.timer, pg_dump -> 10T/Backups/honcho-db) and podman volumes to
# local-state-backup.timer / per-service DB dumps. Snapshot is state-only now.

# 3. Obsidian vault (crown jewels, includes keys.md)
$RS /var/home/eric/.mnt/10T/Documents/Notes/Hemati/ "$BEE:$DEST/vault/" >/dev/null

# 4. Vaultwarden data (passwords)
$RS /var/home/eric/.local/share/vaultwarden/ "$BEE:$DEST/vaultwarden/" >/dev/null

# 5. REMOVED 2026-12-02: podman-volumes mega-tar replaced by per-service DB
# dumps (immich/nextcloud/honcho/shlink timers) + local-state-backup.timer for
# bind-mount state. Regenerate from units, not from a nightly full-volume tar.

# 6. dots repo (stowed configs + user systemd units + this script)
$RS /var/home/eric/src/dots/ "$BEE:$DEST/dots/" >/dev/null

log "snapshot complete: $($SSH "$BEE" 'du -sh /var/home/eric/.mnt/1P/fortress-snapshots 2>/dev/null | cut -f1')"
