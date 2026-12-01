#!/usr/bin/env bash
# Full system snapshot dump — human- and LLM-readable.
# Called by the `snapshot` recipe in system.just; output is plain text.
set -uo pipefail

section() { printf '\n=== %s ===\n' "$1"; }

section "IDENTITY"
echo "hostname:    $(hostname)"
echo "date:        $(date -Is)"
echo "uptime:      $(uptime -p 2>/dev/null), since $(uptime -s 2>/dev/null)"
echo "os:          $(. /etc/os-release 2>/dev/null && echo "$PRETTY_NAME")"
echo "kernel:      $(uname -r)"
echo "arch:        $(uname -m)"
[ -f /sys/class/dmi/id/product_name ] && echo "hardware:    $(cat /sys/class/dmi/id/product_name) $(cat /sys/class/dmi/id/board_name 2>/dev/null)"

section "CPU"
lscpu 2>/dev/null | grep -E '^(Model name|CPU\(s\)|Thread|Core|Socket)' | sed 's/^/  /'

section "MEMORY"
free -h | sed 's/^/  /'
echo "  swap:"
swapon --show 2>/dev/null | sed 's/^/    /' || echo "    none"

section "GPU"
command -v lspci >/dev/null && lspci 2>/dev/null | grep -Ei 'vga|3d controller|display' | sed 's/^/  /'

section "NETWORK"
echo "  interfaces:"
ip -brief addr show 2>/dev/null | sed 's/^/    /'
echo "  default route: $(ip route show default 2>/dev/null | head -2 | tr '\n' '; ')"
echo "  dns: $(grep '^nameserver' /etc/resolv.conf 2>/dev/null | awk '{print $2}' | tr '\n' ' ')"
command -v tailscale >/dev/null && echo "  tailscale ip: $(tailscale ip -4 2>/dev/null | head -1)"
echo "  public ip: $(curl -4 -s --max-time 5 https://api.ipify.org 2>/dev/null || echo 'lookup failed')"

section "STORAGE (lsblk)"
lsblk -o NAME,SIZE,TYPE,FSTYPE,MOUNTPOINT,MODEL 2>/dev/null | sed 's/^/  /'

section "FILESYSTEMS (df)"
df -h --output=source,fstype,size,used,avail,pcent,target -x tmpfs -x devtmpfs -x efivarfs -x overlay 2>/dev/null | sed 's/^/  /'

section "ZFS/BTRFS"
command -v zpool >/dev/null && zpool list 2>/dev/null | sed 's/^/  /'
command -v btrfs >/dev/null && (btrfs filesystem usage / 2>/dev/null | head -8 | sed 's/^/  /')

section "TOP PROCESSES (by cpu)"
ps -eo pid,user,pcpu,pmem,comm --sort=-pcpu | head -11 | sed 's/^/  /'
echo "  --- by memory ---"
ps -eo pid,user,pcpu,pmem,comm --sort=-pmem | head -11 | sed 's/^/  /'

section "LOAD"
cat /proc/loadavg
command -v uprecords >/dev/null && uprecords -m 2>/dev/null | head -5 | sed 's/^/  /'

section "SYSTEMD (system)"
systemctl is-system-running 2>&1 | sed 's/^/  status: /'
systemctl list-units --state=failed --no-pager --no-legend 2>/dev/null | sed 's/^/  FAILED: /' || true
echo "  services running: $(systemctl list-units --type=service --state=running --no-legend 2>/dev/null | wc -l)"

section "SYSTEMD (user)"
systemctl --user is-system-running 2>&1 | sed 's/^/  status: /'
systemctl --user list-units --state=failed --no-pager --no-legend 2>/dev/null | sed 's/^/  FAILED: /' || true
echo "  services running: $(systemctl --user list-units --type=service --state=running --no-legend 2>/dev/null | wc -l)"

section "PODMAN CONTAINERS"
if command -v podman >/dev/null; then
  podman ps --format '{{.Names}}\t{{.Image}}\t{{.Status}}' 2>/dev/null | sed 's/^/  /'
  podman ps -a --filter status=exited --format '{{.Names}}\t{{.Image}}\t{{.Status}}' 2>/dev/null | head -10 | sed 's/^/  exited: /'
fi

section "LOGIN/SESSIONS"
who 2>/dev/null | sed 's/^/  /'
last -n 5 2>/dev/null | head -5 | sed 's/^/  /'

section "RECENT ERRORS (journal)"
timeout 10 journalctl -p err -S -24h --no-pager -n 20 2>/dev/null | tail -15 | sed 's/^/  /' || echo "  (journalctl unavailable or timed out)"
