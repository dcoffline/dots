# 🛡️ The Fortress: Cheat Sheet

Quick reference for everyday commands, aliases, container shortcuts, and system maintenance tasks.

---

## 🚀 Bootstrap & Uninstallation

| Action | Command | Details |
| :--- | :--- | :--- |
| **Install / Bootstrap** | `./install.sh` | Installs Stow, backs up conflicting files to `*.bak`, symlinks dotfiles, and installs packages. Flags: `--containers` (fortress Quadlets), `--ollama` (bee Quadlet only), `--omarchy` (Omarchy desktop overrides + Arch/Omarchy CLI tools, skips brew/Flatpak/GNOME), `--no-apps` (symlinks only) |
| **Omarchy Symlinks Only** | `./install.sh --omarchy --no-apps` | Stows core dotfiles + `omarchy-desktop` (`eric.agents`, `hypr/personal.lua`, `omarchy-agent.desktop`) without installing any packages |
| **Clean Uninstall** | `./uninstall.sh` | Unlinks all Stow packages (including `containers`, `ollama`, `omarchy-desktop`), removes lingering repo links, restores `*.bak` backups. Packages, GNOME extensions, and dconf are not reverted |

---

## 🛠️ Ongoing Maintenance & System Status

| Command / Alias | Target | Description |
| :--- | :--- | :--- |
| `update` | `just update` | Complete maintenance: Git pull, package upgrades (Brew/DNF/APT/Pacman), state dump (Brewfile/dconf), re-stow, and Git push snapshot |
| `status` | `just status` | Visual health check of system & user systemd units with failed service diagnostics |
| `dots` | `cd $DOTS` | Jump directly to dotfiles repository (`~/src/dots`) |
| `dotup "<msg>"` | Custom function | Stages all changes in `$DOTS`, commits with timestamp or message, and pushes to GitHub |
| `gitup "<msg>"` | Custom function | Stages all changes in current repo, commits with timestamp or message, and pushes |

---

## 📝 Config Editing & Live Reload

Editing aliases automatically save, source the changes immediately into the current shell, and commit/push to GitHub:

| Edit Command | Target Config File | Reload Only (No Edit) |
| :--- | :--- | :--- |
| `ebrc` | `home/.bashrc` | `sbrc` |
| `eali` | `config/bash/alias.bash` | `sali` |
| `efun` | `config/bash/function.bash` | `sfun` |

---

## ⚡ `just` Task Runner Reference

Run `just` with no arguments to list all available recipes, or run any of the following:

```bash
# System & Maintenance
just status                          # Health report on systemd host and user services
just update                          # Full Fortress maintenance protocol (update, sync, push)
just check-links                     # Validates GNU Stow symlink integrity against dots repo

# Cloud Storage (Rclone)
just mount                           # Mounts cloud storage remotes (macOS & Linux auto-aware)
just unmount                         # Gracefully stops all rclone mounts & clears PIDs
just check-mounts                    # Health check watchdog verifying rclone mount responsiveness
just sync-gdrive                     # Bidirectional bisync between local Nextcloud & Google Drive
just resync-gdrive                   # Force initial / recovery bisync with Google Drive

# Backups & Disaster Recovery
just backup-athena [target_dir]      # Snapshot dev projects, Hermes state, Quadlets, units, Gemini, secrets
just restore-athena [backup_path]    # Interactive snapshot restoration (defaults to latest)
just backup-immich                   # Dumps Immich PostgreSQL database, uploads, and Quadlets
just backup-honcho                   # Dumps Honcho PostgreSQL cognitive memory database
just backup-nextcloud                # Dumps MariaDB, config directory, and Quadlet definitions

# Development & Speech Tools
just install-agy                     # Installs Google Antigravity CLI
just clean-apple [target_dir]        # Scans and deletes macOS sidecar files (._*) and .DS_Store
```

---

## ☁️ Cloud Storage (Rclone) Shortcuts

| Alias | Underlying Command | Description |
| :--- | :--- | :--- |
| `rmount` | `just mount` *(or `dhe just mount`)* | Mounts Archive, Backup, GDrive, Nextcloud, OneDrive, and Timeline |
| `rumount` | `just unmount` | Unmounts all active rclone endpoints |
| `rlsmount` | `mount \| grep rclone` | Lists currently mounted rclone filesystems |
| `rcheck` | `just check-mounts` | Verifies mount responsiveness and restarts dead mounts |
| `rremount` | `rumount; sleep 3; rmount` | Full remount cycle |
| `rlog` | `tail /tmp/rclone-mount.log` | Displays recent rclone mount activity logs |

---

## 🤖 Podman Quadlets & AI Tools

### Interactive Shells & Access
| Alias | Action |
| :--- | :--- |
| `athena` | Open interactive chat session with Hermes Agent (`hermes chat`) |
| `athena-tui` | Open Athena TUI (`pi --provider athena --model hermes-agent`) |
| `omarchy-agent-user` | Launch default Omarchy coding agent, supporting custom `athena` alongside built-in harnesses |
| `thena` | Open Hermes chat in headless/raw mode (`hermes chat -z`) |
| `hermes` | Exec into Hermes CLI environment |
| `ollama` | Exec into Ollama CLI environment |
| `nc-occ` | Run Nextcloud `occ` command within container as `www-data` |
| `nc-sql` | Open MariaDB interactive prompt for Nextcloud |
| `nc-redis` | Connect to Nextcloud Redis CLI |
| `immich-sql` | Open PostgreSQL interactive shell for Immich |
| `immich-redis` | Connect to Immich Redis CLI |
| `pshell <name>` | Open `/bin/bash` or `/bin/sh` inside any running container |

### Logs & Diagnostics
| Command | Action |
| :--- | :--- |
| `psl` | Formatted container status table (Name, Status, Ports) |
| `podip <name>` | Inspect and print container IP address |
| `podclean` | Prune all stopped containers, dangling images, networks, and volumes |
| `lzd` | Launch LazyDocker TUI |
| `logs-athena` / `logs-hermes` | Tail latest logs from Athena / Hermes Agent service |
| `logs-ollama` / `logs-openwebui` | Tail latest 100 log lines from local LLM and WebUI |
| `logs-nc` / `logs-immich` / `logs-tunnel` | Tail latest 100 log lines from Nextcloud, Immich, or Cloudflared |
| `monitor-streams` | Tmux split-screen monitoring streaming middleware logs |

---

## 📦 Distrobox & Host Integration

### When Inside a Distrobox Container
- `dhe <command>`: Execute command on the host (`distrobox-host-exec`)
- `dex <app>`: Export container application desktop entry to host (`distrobox-export --app`)
- `deb <binary>`: Export container binary to `$HOME/.local/bin` (`distrobox-export --bin`)
- `susc <args>`: Host `sudo systemctl`
- `scu <args>`: Host `systemctl --user`
- `scudr`: Host `systemctl --user daemon-reload`
- `brew`: Host Homebrew is directly accessible via `$PATH` inside containers (shared `/home`)

### When On the Host
- `dea` / `dear`: Enter Athena AI development container (user / root)
- `deu` / `deur`: Enter Ubuntu container (user / root)
- Native CLI: All standard tools (`git-crypt`, `gh`, `glab`, `eza`, `bat`, `yazi`, etc.) execute natively on the host via Homebrew without Distrobox shims

---

## 📂 Architecture Reference

| Component | Repository Path | Target Location | Purpose |
| :--- | :--- | :--- | :--- |
| **Home Package** | `home/` | `~` | Shell entrypoints (`.bashrc`, `.bash_profile`), `.justfile` |
| **Config Package** | `config/` | `~/.config/` | Shell modules (`bash/`, `just/`), systemd units (`systemd/user/`), app configs |
| **Containers Package** | `containers/` | `~/.config/containers/` | Podman Quadlets (`systemd/`) and retired ones (`archive/`). Opt-in with `--containers` |
| **Ollama Package** | `ollama/` | `~/.config/containers/systemd/` | Standalone Ollama + Syncthing Quadlets for `bee`. Opt-in with `--ollama` |
| **Omarchy Desktop** | `omarchy-desktop/` | `~` | `eric.agents` bar plugin, `hypr/personal.lua`, and `omarchy-agent.desktop`. Opt-in with `--omarchy` |
| **Local Package** | `local/` | `~/.local/` | Custom binaries & scripts (`bin/`), local libs (`lib/`) |
| **Share Package** | `share/` | `~/.local/share/` | App data (`homepage/`) and per-service `.env` files (git-crypt) |
| **macOS Library** | `Library/` | `~/Library/` | macOS LaunchAgents (`LaunchAgents/com.eric.*.plist`) |
| **Secrets** | Transparent git-crypt | `home/.secrets`, `share/**/*.env`, `*.secret` | Sensitive credentials & per-container environment files (encrypted in repo) |
