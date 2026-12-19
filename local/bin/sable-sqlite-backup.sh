#!/usr/bin/env bash
# Sable: safe-copy SQLite into the state dir before nightly rsync lane.
set -euo pipefail
podman exec sable-langapp node -e '
const { DatabaseSync } = require("node:sqlite");
const { unlinkSync } = require("node:fs");
try { unlinkSync("/data/app.db.bak"); } catch {}
const s = new DatabaseSync("/data/app.db");
s.exec("VACUUM INTO \x27/data/app.db.bak\x27");
console.log("sqlite backup ok");
'
