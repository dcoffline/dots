#!/usr/bin/env python3
"""second-brain-alert.py — OnFailure hook for second-brain-ingest.service.
Sends ONE Discord DM to Eric with the failure, mirroring boot-health-notify.py.
"""
import json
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


def main():
    unit = "second-brain-ingest.service"
    log = ""
    try:
        with open("/var/home/eric/src/projects/second-brain/ingest.log") as f:
            log = f.read().strip().splitlines()[-1][:500]
    except OSError:
        pass
    body = f"⚠ second-brain ingest FAILED on fortress\nlast log: {log or 'no log lines'}\njournal: `journalctl --user -u {unit} -n 20`"
    if not BOT_TOKEN:
        print("no DISCORD_BOT_TOKEN found; alert not delivered:", body)
        return
    req = urllib.request.Request(
        f"https://discord.com/api/v10/users/@me/channels",
        data=json.dumps({"recipient_id": ERIC_ID}).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bot {BOT_TOKEN}"},
        method="POST")
    with urllib.request.urlopen(req, timeout=30) as r:
        chan = json.loads(r.read())["id"]
    req = urllib.request.Request(
        f"https://discord.com/api/v10/channels/{chan}/messages",
        data=json.dumps({"content": body}).encode(),
        headers={"Content-Type": "application/json", "Authorization": f"Bot {BOT_TOKEN}"},
        method="POST")
    urllib.request.urlopen(req, timeout=30)
    print("alert delivered")


if __name__ == "__main__":
    try:
        main()
    except Exception as e:
        print(f"alert delivery failed: {e}")
