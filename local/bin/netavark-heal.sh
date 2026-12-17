#!/usr/bin/env bash
# netavark self-heal — boot-time oneshot on fortress (netavark-heal.service).
# After an unclean power cut, rootless netavark/aardvark can come up dirty:
# the 'homelab' network exists in config but has no working bridge, so
# Network=homelab quadlets fail with "IPAM error / no static ips provided"
# or "network already exists".
#
# LESSON (2026-11-03 live incident): you CANNOT `network rm -f` while
# containers are attached — it corrupts netavark state. The heal order is:
#   1. probe health  2. stop attached services  3. rm/recreate net  4. start services
set -u
NET=homelab
SUBNET=10.89.0.0/24
log() { echo "[netavark-heal] $*"; }

svc_list() {
  grep -l "^Network=${NET}" ~/.config/containers/systemd/*.container 2>/dev/null \
    | xargs -r -n1 basename | sed 's/\.container$/.service/'
}

# 1. Health probe: gateway must answer ICMP **from inside the network**.
#    (Host-side ping is unreliable: the bridge only exists while a container
#    is attached, so probe with a throwaway container.)
GW=$(podman network inspect "$NET" --format '{{(index .Subnets 0).Gateway}}' 2>/dev/null)
if [ -n "$GW" ] && podman run --rm --network "$NET" docker.io/library/alpine:latest \
      ping -c1 -W3 "$GW" >/dev/null 2>&1; then
  log "network $NET healthy (gw $GW responds in-net)"
  exit 0
fi
log "network $NET unhealthy or missing (gw=${GW:-none}) — healing"

# 2. Do not fight live containers: this unit is a BOOT oneshot, but if it is
#    ever run manually with containers attached, stop the attached services
#    first. NEVER touch athena/fedora distrobox containers.
RUNNING=$(podman ps --format '{{.Names}}' | grep -vE '^(athena|fedora)$' || true)
if [ -n "$RUNNING" ]; then
  log "stopping running quadlet services before network surgery"
  for c in $RUNNING; do
    systemctl --user stop "$c.service" 2>/dev/null || true
  done
  sleep 3
fi

# 3. Remove + recreate the network (no containers attached now)
podman network rm -f "$NET" 2>/dev/null
podman network create --subnet "$SUBNET" "$NET" || exit 1

# 4. Bring the stack back
log "starting quadlet services"
svc_list=$(svc_list)
[ -n "$svc_list" ] && systemctl --user start $svc_list
log "done"
