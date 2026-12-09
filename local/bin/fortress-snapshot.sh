#!/bin/bash
# fortress nightly snapshot -> bee:~/.mnt/1P/fortress-snapshots (detachable HDD backup target)
# Fails loudly if the bee 1P mount is missing (unless BKP_SNAP_DEST override is
# set — interim/staging runs). State-only: excludes regenerable bloat.
set -euo pipefail
BEE=bee
SSH="ssh -o ConnectTimeout=10"
RS="rsync -a --delete"
H=/var/home/eric/.local/share/hermes
DEST=${BKP_SNAP_DEST:-/var/home/eric/.mnt/1P/fortress-snapshots}

log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> /var/home/eric/.local/state/fortress-snapshot.log; }

# 1. Guard: bee's 1P must be mounted, or this is a silent no-op
if ! $SSH -o ConnectTimeout=10 "$BEE" 'mountpoint -q /var/home/eric/.mnt/1P' 2>/dev/null; then
  if [ -n "${BKP_SNAP_DEST:-}" ]; then
    log "WARN: bee 1P not mounted — BKP_SNAP_DEST override set, shipping to $DEST instead"
  else
    log "FATAL: bee 1P not mounted — snapshot aborted (is the Passport plugged in?)"
    exit 1
  fi
fi

# 2. hermes state (state.db, crons, skills)
$SSH "$BEE" "mkdir -p $DEST/hermes-state"
for d in crons skills; do
  [ -e "$H/$d" ] && $RS "$H/$d" "$BEE:$DEST/hermes-state/" >/dev/null
done
$RS "$H/state.db" "$BEE:$DEST/hermes-state/" >/dev/null

# 3. Obsidian vault (Hemati notes)
$RS /var/home/eric/.mnt/10T/Documents/Notes/Hemati/ "$BEE:$DEST/vault/" >/dev/null

# 4. vaultwarden data
$RS /var/home/eric/.local/share/vaultwarden/ "$BEE:$DEST/vaultwarden/" >/dev/null

# 5. dots repo
$RS /var/home/eric/src/dots/ "$BEE:$DEST/dots/" >/dev/null

log "snapshot complete: $($SSH "$BEE" "du -sh $DEST 2>/dev/null | cut -f1")"
