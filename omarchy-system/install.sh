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
#   omarchy-system/install.sh --capture-seeds  # copy live shell.json/calendars.json back into dots
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PLUGINS_DIR="$HOME/.config/omarchy/plugins"

DO_SYSTEM=0
FORCE_SEEDS=0
CAPTURE_SEEDS=0

for arg in "$@"; do
  case "$arg" in
    --system)        DO_SYSTEM=1 ;;
    --force-seeds)   FORCE_SEEDS=1 ;;
    --capture-seeds) CAPTURE_SEEDS=1 ;;
    -h|--help)
      sed -n '2,13p' "$0"
      exit 0
      ;;
    *)
      echo "Unknown option: $arg" >&2
      exit 1
      ;;
  esac
done

# ── Capture live GUI-managed configs back into dots ───────────────────────────
if [ "$CAPTURE_SEEDS" -eq 1 ]; then
  if [ -f "$HOME/.config/omarchy/shell.json" ]; then
    cp -p "$HOME/.config/omarchy/shell.json" "$SCRIPT_DIR/seed/.config/omarchy/shell.json"
    echo "[ 📸 Captured ~/.config/omarchy/shell.json -> omarchy-system/seed ]"
  fi
  if [ -f "$HOME/.config/omarchy/calendars.json" ]; then
    install -m 600 "$HOME/.config/omarchy/calendars.json" "$SCRIPT_DIR/seed/.config/omarchy/calendars.json"
    echo "[ 📸 Captured ~/.config/omarchy/calendars.json -> omarchy-system/seed (git-crypt) ]"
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
