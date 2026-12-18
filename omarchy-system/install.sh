#!/usr/bin/env bash
# Omarchy non-stow bootstrapper:
#   - User phase (default): clones missing third-party plugins from plugins.list,
#     applies local plugin patches, and seeds GUI-rewritten configs (shell.json,
#     git-crypt-encrypted calendars.json) if missing.
#   - System phase (--system): installs /etc boot splash (Hemati wordmark) and
#     suspend-then-hibernate drop-ins, rebuilding the boot image only if the
#     boot splash files changed.
#
# Usage:
#   omarchy-system/install.sh                  # user-level plugins + seeds
#   omarchy-system/install.sh --system         # also install /etc tweaks (sudo)
#   omarchy-system/install.sh --force-seeds    # overwrite live shell.json/calendars.json
#   omarchy-system/install.sh --capture        # capture active plugins.list, seeds, omaclick patch, and /etc files into dots
#   omarchy-system/install.sh --capture-seeds  # capture only shell.json/calendars.json seeds into dots
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOTS_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
PLUGINS_DIR="$HOME/.config/omarchy/plugins"

DO_SYSTEM=0
FORCE_SEEDS=0
CAPTURE_SEEDS=0
CAPTURE_ALL=0

for arg in "$@"; do
  case "$arg" in
    --system)        DO_SYSTEM=1 ;;
    --force-seeds)   FORCE_SEEDS=1 ;;
    --capture)       CAPTURE_ALL=1; CAPTURE_SEEDS=1 ;;
    --capture-seeds) CAPTURE_SEEDS=1 ;;
    -h|--help)
      sed -n '2,14p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

# ── Capture live Omarchy state back into dots ─────────────────────────────────
if [ "$CAPTURE_SEEDS" -eq 1 ]; then
  if [ -f "$HOME/.config/omarchy/shell.json" ]; then
    cp -p "$HOME/.config/omarchy/shell.json" "$SCRIPT_DIR/seed/.config/omarchy/shell.json"
    echo "[ 📸 Captured ~/.config/omarchy/shell.json -> omarchy-system/seed ]"
  fi
  if [ -f "$HOME/.config/omarchy/calendars.json" ]; then
    install -m 600 "$HOME/.config/omarchy/calendars.json" "$SCRIPT_DIR/seed/.config/omarchy/calendars.json"
    echo "[ 📸 Captured ~/.config/omarchy/calendars.json -> omarchy-system/seed (git-crypt) ]"
  fi

  if [ "$CAPTURE_ALL" -eq 1 ]; then
    # Derive plugins.list strictly from active plugins in shell.json that are external git repos
    if [ -f "$HOME/.config/omarchy/shell.json" ]; then
      python3 - "$HOME/.config/omarchy/shell.json" "$PLUGINS_DIR" "$DOTS_DIR" "$SCRIPT_DIR/plugins.list" <<'PYEOF'
import json, os, subprocess, sys

shell_path, plugins_dir, dots_dir, out_path = sys.argv[1:5]
dots_real = os.path.realpath(dots_dir)

with open(shell_path, encoding="utf-8") as f:
    cfg = json.load(f)

disabled = set(cfg.get("disabledPlugins") or [])
ids = set()

layout = (cfg.get("bar") or {}).get("layout") or {}
for items in layout.values():
    if isinstance(items, list):
        for entry in items:
            if isinstance(entry, dict) and entry.get("id"):
                ids.add(entry["id"])

for entry in (cfg.get("plugins") or []):
    if isinstance(entry, dict) and entry.get("id"):
        ids.add(entry["id"])
    elif isinstance(entry, str) and entry:
        ids.add(entry)

rows = []
for pid in sorted(ids - disabled):
    pdir = os.path.join(plugins_dir, pid)
    if not os.path.isdir(pdir):
        continue
    # Skip plugins stowed from dots (e.g. eric.agents, eric.memory)
    if os.path.realpath(pdir).startswith(dots_real + os.sep):
        continue
    if not os.path.isdir(os.path.join(pdir, ".git")):
        continue
    res = subprocess.run(
        ["git", "-C", pdir, "remote", "get-url", "origin"],
        capture_output=True, text=True,
    )
    url = res.stdout.strip()
    if res.returncode == 0 and url:
        rows.append(f"{pid} {url}")

header = (
    "# Active third-party Omarchy plugins replayed by omarchy-system/install.sh\n"
    "# Generated from active plugins in ~/.config/omarchy/shell.json via `just sync-omarchy`\n"
    "# Format: <plugin-id> <git-url>\n"
)
with open(out_path, "w", encoding="utf-8") as f:
    f.write(header)
    for row in rows:
        f.write(row + "\n")

print(f"[ 🔌 Captured {len(rows)} active third-party plugins -> omarchy-system/plugins.list ]")
PYEOF
    fi

    # Refresh omaclick patch if present and modified
    OMACLICK_DIR="$PLUGINS_DIR/io.github.shayanshahravi.omaclick"
    if [ -d "$OMACLICK_DIR/.git" ]; then
      patch_tmp="$(mktemp)"
      git -C "$OMACLICK_DIR" -c diff.mnemonicPrefix=false diff -- config/MenuEntries.js > "$patch_tmp" || true
      if [ -s "$patch_tmp" ]; then
        mv -f "$patch_tmp" "$SCRIPT_DIR/patches/omaclick-next-wallpaper.patch"
        echo "[ 🩹 Captured omaclick MenuEntries.js patch ]"
      else
        rm -f "$patch_tmp"
      fi
    fi

    # Refresh omacast no-superwhisper patch if present and modified
    OMACAST_DIR="$PLUGINS_DIR/typecraft.omacast"
    if [ -d "$OMACAST_DIR/.git" ]; then
      patch_tmp="$(mktemp)"
      git -C "$OMACAST_DIR" -c diff.mnemonicPrefix=false diff -- ui/LauncherWindow.qml > "$patch_tmp" || true
      if [ -s "$patch_tmp" ]; then
        mv -f "$patch_tmp" "$SCRIPT_DIR/patches/omacast-no-superwhisper.patch"
        echo "[ 🩹 Captured omacast LauncherWindow.qml patch ]"
      else
        rm -f "$patch_tmp"
      fi
    fi

    # Refresh readable /etc customization copies
    for rel in \
      omarchy-splash/Logo.qml \
      initcpio/install/hemati-splash \
      mkinitcpio.conf.d/zz-hemati-splash.conf \
      systemd/logind.conf.d/40-suspend-then-hibernate.conf \
      systemd/sleep.conf.d/10-suspend-then-hibernate.conf; do
      if [ -r "/etc/$rel" ]; then
        mkdir -p "$(dirname "$SCRIPT_DIR/etc/$rel")"
        cp -p "/etc/$rel" "$SCRIPT_DIR/etc/$rel"
      fi
    done
    echo "[ 📄 Synced readable /etc customization files -> omarchy-system/etc ]"
  fi
  exit 0
fi

# ── 1. Replay third-party plugins from plugins.list ───────────────────────────
mkdir -p "$PLUGINS_DIR"
if [ -f "$SCRIPT_DIR/plugins.list" ]; then
  while read -r id url; do
    [[ -z "$id" || "$id" == \#* ]] && continue
    dest="$PLUGINS_DIR/$id"
    if [ ! -e "$dest" ]; then
      echo "[ 🔌 Cloning Omarchy plugin: $id ]"
      git clone --depth 1 "$url" "$dest"
    fi
  done < "$SCRIPT_DIR/plugins.list"
fi

# ── 2. Apply local plugin patches idempotently ────────────────────────────────
OMACLICK_DIR="$PLUGINS_DIR/io.github.shayanshahravi.omaclick"
OMACLICK_PATCH="$SCRIPT_DIR/patches/omaclick-next-wallpaper.patch"
if [ -d "$OMACLICK_DIR" ] && [ -f "$OMACLICK_PATCH" ]; then
  if ! grep -qF "omarchy-wallhaven-next" "$OMACLICK_DIR/config/MenuEntries.js" 2>/dev/null; then
    echo "[ 🩹 Applying omaclick Next Wallpaper patch ]"
    git -C "$OMACLICK_DIR" apply "$OMACLICK_PATCH"
  fi
fi

OMACAST_DIR="$PLUGINS_DIR/typecraft.omacast"
OMACAST_PATCH="$SCRIPT_DIR/patches/omacast-no-superwhisper.patch"
if [ -d "$OMACAST_DIR" ] && [ -f "$OMACAST_PATCH" ]; then
  if ! grep -qF "if (superwhisperFrame.running)" "$OMACAST_DIR/ui/LauncherWindow.qml" 2>/dev/null; then
    echo "[ 🩹 Applying omacast no-superwhisper patch ]"
    git -C "$OMACAST_DIR" apply "$OMACAST_PATCH"
  fi
fi

# ── 3. Seed GUI-rewritten configs (atomic-rename safe: real files, not links) ─
seed_file() {
  local rel="$1" mode="$2"
  local src="$SCRIPT_DIR/seed/$rel"
  local dst="$HOME/$rel"
  [ -f "$src" ] || return 0
  # Skip if encrypted blob hasn't been unlocked with git-crypt yet
  if head -c 10 "$src" 2>/dev/null | tr -d '\0' | grep -q "GITCRYPT"; then
    echo "[ 🔒 Skipping locked git-crypt seed: $rel (run 'git-crypt unlock' first) ]"
    return 0
  fi
  if [ ! -f "$dst" ] || [ "$FORCE_SEEDS" -eq 1 ]; then
    mkdir -p "$(dirname "$dst")"
    install -m "$mode" "$src" "$dst"
    echo "[ 🌱 Seeded ~/$rel ]"
  fi
}

seed_file ".config/omarchy/shell.json" 600
seed_file ".config/omarchy/calendars.json" 600

# ── 4. System-level /etc tweaks (opt-in via --system) ─────────────────────────
if [ "$DO_SYSTEM" -eq 1 ]; then
  echo "[ 🛠️  Installing Omarchy /etc customizations (sudo)... ]"
  splash_changed=0

  install_etc() {
    local rel="$1" track_splash="${2:-0}"
    local src="$SCRIPT_DIR/etc/$rel"
    local dst="/etc/$rel"
    [ -f "$src" ] || return 0
    if [ -f "$dst" ] && cmp -s "$src" "$dst"; then
      return 0
    fi
    sudo install -Dm644 "$src" "$dst"
    echo "[ 📄 Installed $dst ]"
    [ "$track_splash" -eq 1 ] && splash_changed=1
  }

  install_etc "omarchy-splash/Logo.qml" 1
  install_etc "initcpio/install/hemati-splash" 1
  install_etc "mkinitcpio.conf.d/zz-hemati-splash.conf" 1
  install_etc "systemd/logind.conf.d/40-suspend-then-hibernate.conf" 0
  install_etc "systemd/sleep.conf.d/10-suspend-then-hibernate.conf" 0

  if [ "$splash_changed" -eq 1 ] && command -v omarchy-boot-rebuild >/dev/null 2>&1; then
    echo "[ 🔄 Boot splash changed — rebuilding boot image... ]"
    sudo omarchy-boot-rebuild
  fi
fi
