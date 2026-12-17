# Omarchy plugin set

Active third-party plugins are replayed automatically by `omarchy-system/install.sh` from `omarchy-system/plugins.list`. Custom plugins (`eric.agents`, `eric.memory`) are stowed directly from `omarchy-desktop/`.

## Tracked in `dots` (stowed)
| Plugin | Purpose |
|---|---|
| `eric.agents` | Custom agents panel |
| `eric.memory` | Lightweight RAM bar widget (opens `btop` on click) |

## Active third-party plugins (`omarchy-system/plugins.list`)
| Plugin | Repo | Purpose |
|---|---|---|
| `ashuttl.linecast` | `https://github.com/ashuttl/omarchy-linecast` | Weather / linecast bar widget |
| `io.github.dcoffline.cliamp-deck` | `https://github.com/dcoffline/omarchy-cliamp-deck` | Cliamp v3 headless music deck bar panel |
| `io.github.mtolhuys.fathom` | `https://github.com/mtolhuys/fathom` | Alt+Tab window switcher overlay |
| `io.github.shayanshahravi.omaclick` | `https://github.com/shayanshahravi/omaclick` | Desktop right-click menu (+ `omarchy-system/patches/omaclick-next-wallpaper.patch`) |
| `io.github.smoothpixels.cursor-accent` | `https://github.com/smoothpixels/cursor-accent` | Recolors cursor per theme (called by `cursor-accent.sh` hooks) |
| `io.github.twiking.omacontrol` | `https://github.com/twiking/omacontrol` | System control panel (monitor/device state stays per-machine) |
| `lutfi.eco` | `https://github.com/lutfi-zain/omarchy-eco-mode` | Eco / power mode tray widget |
| `promaa.clock` | `https://github.com/promaaa/sync-calendar-omarchy` | Calendar-synced clock widget (seeded via encrypted `calendars.json`) |
| `tornikegomareli.spaces` | `https://github.com/tornikegomareli/omarchy-spaces` | Workspace switcher with app icons & agent status |
| `typecraft.omacast` | `https://github.com/typecraft-dev/oma-cast` | Launcher overlay (`Super+Space` via `hypr/omacast.lua`) |

## Optional / tried on disk (not active in `shell.json`)
| Plugin | Repo |
|---|---|
| `io.github.thetrueferret.decent-workspaces` | `https://github.com/TheTrueFerret/omarchy-decent-workspaces` |
| `jacobsennando.workspace-lens` | `https://github.com/JacobsenNando/workspace-lens` |
| `tjcelaya.workspace-icons` | `https://github.com/tjcelaya/omarchy-workspace-icons` |
