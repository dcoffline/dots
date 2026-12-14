#!/usr/bin/env bash
# bee-desktop: KDE Plasma (KWin) gaps configuration for host 'bee'.
# Gives maximized/quick-tiled windows a 10px margin on all sides — parity with
# Omarchy/Hyprland's general:gaps_out=10 on 'dell'.
# Uses the Kgaps KWin script (vendored, github.com/fellis-cp/Kgaps, GPL-3.0).
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENV="DBUS_SESSION_BUS_ADDRESS=unix:path=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/bus"

echo "[ bee-desktop ] registering Kgaps KWin script (stowed files)"
if ! env $ENV kpackagetool6 --type=KWin/Script -u "$SCRIPT_DIR/.local/share/kwin/scripts/kgaps" 2>/dev/null; then
  # Either not installed yet (-i) or already installed as stowed symlinks (-i fails on existing dir).
  if ! env $ENV kpackagetool6 --type=KWin/Script -i "$SCRIPT_DIR/.local/share/kwin/scripts/kgaps" 2>/dev/null; then
    if [ -f "$HOME/.local/share/kwin/scripts/kgaps/metadata.json" ]; then
      echo "[ bee-desktop ] kgaps already present (stowed); using it as-is"
    else
      echo "[ bee-desktop ] ERROR: kgaps not installed and not stowed" >&2
      exit 1
    fi
  fi
fi

echo "[ bee-desktop ] writing kwinrc settings (10px gaps, match dell gaps_out)"
set_kwin() { kwriteconfig6 --file kwinrc --group "$1" --key "$2" "$3"; }
set_kwin Script-kgaps gapTop 10
set_kwin Script-kgaps gapBottom 10
set_kwin Script-kgaps gapLeft 10
set_kwin Script-kgaps gapRight 10
set_kwin Script-kgaps compensateDock false
set_kwin Script-kgaps applyToQuickTile true
set_kwin Script-kgaps quickTileInnerGap 10
set_kwin Plugins kgapsEnabled true

echo "[ bee-desktop ] reconfiguring KWin"
env $ENV dbus-send --session --print-reply --dest=org.kde.KWin /KWin org.kde.KWin.reconfigure >/dev/null
sleep 2
loaded=$(env $ENV dbus-send --session --print-reply --dest=org.kde.KWin \
  /Scripting org.kde.kwin.Scripting.isScriptLoaded string:kgaps 2>/dev/null | tail -1)
echo "[ bee-desktop ] kgaps loaded: $loaded"
echo "[ bee-desktop ] done — maximize a window to see the 10px margin."
