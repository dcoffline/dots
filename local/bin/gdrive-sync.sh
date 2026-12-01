#!/bin/bash
# GDrive <-> 10T/Documents bisync (migrated from bee 2026-11-30)
set -u
L1=/var/home/eric/.mnt/10T/Documents
LOG=/var/home/eric/.local/share/hermes/logs/gdrive-sync.log
[ -d "$L1" ] || { echo "FATAL: 10T not mounted — gdrive sync aborted" | tee -a "$LOG"; exit 1; }
mkdir -p "$(dirname "$LOG")"
RCLONE_DRIVE_SKIP_GDOC=true rclone bisync "$L1" GDrive: --slow-hash-sync-only --resilient --recover \
  --conflict-resolve newer --conflict-suffix conflict --tpslimit 10 \
  --exclude "._*" --exclude ".DS_Store" --exclude "**/.trash/**" --exclude "**/.Trash*/**" --exclude "**/.Trash-1000/**" \
  --drive-skip-shortcuts --drive-skip-dangling-shortcuts \
  --log-file "$LOG" --log-level INFO >> "$LOG" 2>&1 \
  || echo "[$(date '+%F %T')] BISYNC FAILED (rc=$?) — may need 'rclone bisync $L1 GDrive: --resync'" >> "$LOG"
echo "[$(date '+%F %T')] run done rc=$?" >> "$LOG"
