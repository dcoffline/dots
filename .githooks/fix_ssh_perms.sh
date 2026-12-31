#!/usr/bin/env bash
# Git only tracks the exec bit, so pulls/checkouts can reset SSH files to 0644.
# Enforce 700 on home/.ssh and 600 on private keys & authorized_keys.
set -euo pipefail

top="$(git rev-parse --show-toplevel)"
ssh_dir="$top/home/.ssh"
[ -d "$ssh_dir" ] || exit 0

chmod 700 "$ssh_dir" 2>/dev/null || true
for f in "$ssh_dir/id_ed25519" "$ssh_dir/authorized_keys"; do
  if [ -f "$f" ]; then
    chmod 600 "$f"
  fi
done
