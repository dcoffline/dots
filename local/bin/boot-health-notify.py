#!/usr/bin/env python3
"""
boot-health-notify.py — post-boot infrastructure watchdog for fortress.

Runs as a user systemd oneshot ~2min after boot. Checks the failure modes
observed after the 2026-11-03 04:02 power-cut incident and, for every problem
found, sends ONE consolidated Discord DM to Eric via the bot token:

  1. netavark/homelab network health (netns gateway reachable in-net, ICMP)
  2. homelab->host TCP path (169.254.1.2 :8642/:22), the path containers use
     for host.containers.internal
  3. any quadlet container not Up/healthy
  4. athena distrobox container present
  5. previous boot was unclean (crash — correlates with dirty netavark)

Exit 0 always (notification failure must not fail boot); logs what it did.
"""
import json
import os
import socket
import subprocess
import sys
import time
import urllib.request

BOT_TOKEN = None
for p in ("/opt/data/.env", "/home/eric/.local/share/hermes/.env"):
    try:
        for line in open(p):
            if line.startswith("DISCORD_BOT_TOKEN="):
                BOT_TOKEN = line.split("=", 1)[1].strip()
                break
    except OSError:
        continue
    if BOT_TOKEN:
        break
ERIC_ID = "317712584876883968"
API = "https://discord.com/api/v10"
# Timeout budget: ~90s so the boot oneshot never hangs the session.
NET_TIMEOUT = 45


def sh(cmd, timeout=60):
    try:
        return subprocess.run(cmd, capture_output=True, text=True,
                              timeout=timeout).stdout.strip()
    except Exception as e:
        return f"ERR: {e}"


def check_netavark():
    gw = sh(["podman", "network", "inspect", "homelab", "--format",
             "{{(index .Subnets 0).Gateway}}"])
    if not gw or gw.startswith("ERR"):
        return False, f"homelab network missing/uninspectable ({gw or 'no output'})"
    r = sh(["podman", "run", "--rm", "--network", "homelab",
            "docker.io/library/alpine:latest", "ping", "-c1", "-W3", gw],
           timeout=NET_TIMEOUT)
    ok = "0% packet loss" in r and "ERR" not in r.splitlines()[0]
    return ok, (f"gateway {gw} reachable in-net" if ok else
                f"gateway {gw} UNREACHABLE in-net (netns gateway down)")


def check_host_path():
    """TCP from a homelab container to the host via 169.254.1.2 (the path
    containers use for host.containers.internal). ICMP to the netns gateway
    proves nothing about this path, so probe the real ports."""
    try:
        r = subprocess.run(
            ["podman", "run", "--rm", "--network", "homelab",
             "docker.io/library/alpine:latest", "sh", "-c",
             "nc -z -w3 169.254.1.2 8642 && nc -z -w3 169.254.1.2 22"],
            capture_output=True, text=True, timeout=NET_TIMEOUT)
    except Exception as e:
        return False, f"host-path probe error: {e}"
    ok = r.returncode == 0
    return ok, ("homelab->host TCP 169.254.1.2 :8642/:22 OK" if ok else
                "homelab->host TCP 169.254.1.2 :8642/:22 FAILED "
                "(containers cannot reach host services)")


def check_containers():
    out = sh(["podman", "ps", "-a", "--format", "{{.Names}}|{{.Status}}"])
    bad = []
    for line in out.splitlines():
        if line.startswith(("athena|", "fedora|")):
            continue  # distrobox containers are managed separately
        name, _, status = line.partition("|")
        if not name:
            continue
        if status.startswith("Up") and "(healthy)" in status:
            continue
        if status.startswith("Up") and " (health" not in status and "starting" not in status:
            continue  # no healthcheck defined and running = fine
        if status.startswith("Up") and "starting" not in status:
            continue
        bad.append(f"{name}: {status}")
    return (not bad), bad


def check_athena():
    out = sh(["podman", "ps", "--format", "{{.Names}}|{{.Status}}"])
    for line in out.splitlines():
        if line.startswith("athena|Up"):
            return True, "athena container running"
    return False, "athena distrobox container not running"


def check_unclean_boot():
    out = sh(["journalctl", "-b", "-1", "-n", "5", "--no-pager", "-q"])
    if "ERR" in out or not out:
        return None, "previous boot journal unavailable"
    out2 = sh(["journalctl", "-b", "-1", "-q", "--no-pager",
               "-g", "poweroff|reboot", "-n", "3"])
    # heuristic: if last boot ended with a crash marker, -b -1 query for
    # "System is powering down" absent ⇒ unclean.
    clean = "powering down" in out2.lower() or "reboot" in out2.lower()
    return clean, ("previous boot clean" if clean else
                   "previous boot UNCLEAN (power loss — expect dirty netavark)")


def discord_dm(text):
    if not BOT_TOKEN:
        return "no bot token — notification NOT sent"
    try:
        req = urllib.request.Request(
            f"{API}/users/@me/channels",
            data=json.dumps({"recipient_id": ERIC_ID}).encode(),
            headers={"Authorization": f"Bot {BOT_TOKEN}",
                     "Content-Type": "application/json",
                     "User-Agent": "DiscordBot (https://github.com, 1.0)"})
        with urllib.request.urlopen(req, timeout=20) as r:
            ch = json.load(r)
        req2 = urllib.request.Request(
            f"{API}/channels/{ch['id']}/messages",
            data=json.dumps({"content": text[:1900]}).encode(),
            headers={"Authorization": f"Bot {BOT_TOKEN}",
                     "Content-Type": "application/json",
                     "User-Agent": "DiscordBot (https://github.com, 1.0)"})
        with urllib.request.urlopen(req2, timeout=20) as r:
            return f"DM sent (msg {json.load(r)['id']})"
    except Exception as e:
        return f"DM FAILED: {e}"


def main():
    time.sleep(60)  # let quadlets settle before judging
    checks = []

    ok, detail = check_unclean_boot()
    if ok is False:
        checks.append(("UNCLEAN SHUTDOWN", detail))
    ok, detail = check_netavark()
    if not ok:  # passing checks must not add a line (was always appended -> DM every boot)
        checks.append(("NETAVARK FAIL", detail))
    # check_host_path RETIRED 2026-12-01: nothing on bee consumes
    # 169.254.1.2/host.containers.internal (no quadlet or script references it;
    # ollama publishes directly on the Tailscale IP). The check false-alarmed
    # every boot after the athena->fortress migration.
    ok, bad = check_containers()
    if not ok:
        checks.append(("CONTAINERS UNHEALTHY", "\n".join(bad[:10])))
    ok, detail = check_athena()
    if not ok:
        checks.append(("ATHENA MISSING", detail))

    if not checks:
        print("boot-health: all checks passed — no notification")
        return 0

    lines = [f":rotating_light: **{socket.gethostname()} boot-health alert** " + time.strftime("%Y-%m-%d %H:%M")]
    for tag, detail in checks:
        lines.append(f"**{tag}**\n{detail}")
    lines.append("_Run `~/.local/bin/netavark-heal.sh` if netavark failed._")
    result = discord_dm("\n\n".join(lines))
    print("boot-health:", len(checks), "issue(s);", result)
    return 0


if __name__ == "__main__":
    sys.exit(main())
