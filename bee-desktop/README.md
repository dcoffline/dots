# bee-desktop

KDE Plasma desktop configuration for host `bee` (Plasma 6 / KWin 6.8 on Fedora KDE).

## What it does

Gives maximized and quick-tiled windows a **10px margin on all sides** — parity
with Omarchy/Hyprland on `dell`, which achieves the same via
`general:gaps_out = 10 10 10 10` (`gaps_in = 5`).

KWin has no built-in maximized-margin option, so this vendors the
[Kgaps](https://github.com/fellis-cp/Kgaps) KWin script (GPL-3.0, Plasma 6
Wayland-native). Unlike older "maximized window gaps" scripts, it assigns the
inset `frameGeometry` directly while the window stays maximized, so native
un-maximize/restore keeps working.

## Install

```bash
~/src/dots/install.sh --kde        # stows bee-desktop (if wired into install.sh)
# or standalone:
~/src/dots/bee-desktop/install.sh
```

The installer stows `bee-desktop` into `$HOME` (so `~/.local/share/kwin/scripts/kgaps`
is symlinked from this repo), registers the script with kpackagetool6, writes the
`[Script-kgaps]` group + `Plugins/kgapsEnabled` into `~/.config/kwinrc`, and
reconfigures KWin.

Config lives in `~/.config/kwinrc`:

- `[Script-kgaps]` gapTop/Bottom/Left/Right = 10, applyToQuickTile = true,
  quickTileInnerGap = 10, compensateDock = false
- `[Plugins]` kgapsEnabled = true
