#!/bin/bash

# The Fortress Bootstrapper
set -e

# Determine the directory where this script is located
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPT_DIR_REAL="$(readlink -f "$SCRIPT_DIR")"

# =========================================================
# PARSE CLI FLAGS
# =========================================================
INCLUDE_CONTAINERS=0
INCLUDE_OLLAMA=0
INCLUDE_OMARCHY=0
INCLUDE_KDE=0
NO_APPS=0

for arg in "$@"; do
  case "$arg" in
  --containers | -c)
    INCLUDE_CONTAINERS=1
    ;;
  --ollama)
    INCLUDE_OLLAMA=1
    ;;
  --omarchy)
    INCLUDE_OMARCHY=1
    ;;
  --kde)
    INCLUDE_KDE=1
    ;;
  --no-apps)
    NO_APPS=1
    ;;
  --help | -h)
    echo "Usage: $(basename "$0") [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  -c, --containers   Stow the fortress container set (~/.config/containers + fortress systemd user units)"
    echo "      --ollama       Stow ONLY the ollama quadlet (bee); conflicts with --containers"
    echo "      --omarchy      Stow Omarchy desktop overrides (eric.agents, hypr/personal.lua, omarchy-agent.desktop),"
    echo "                     skip brew/Flatpak/GNOME, and install Brewfile CLI tools via omarchy-pkg-add unless --no-apps"
    echo "      --kde          Stow bee-desktop KDE overrides (Kgaps maximized-window margins) and configure kwinrc"
    echo "      --no-apps      Skip installing CLI tools, packages, and apps (only stow symlinks)"
    echo "  -h, --help         Show this help message"
    exit 0
    ;;
  *)
    echo "Unknown option: $arg"
    echo "Run '$(basename "$0") --help' for usage."
    exit 1
    ;;
  esac
done

# Export all environment variables sourced from configuration
mkdir -p "$HOME/.local/bin" "$HOME/.local/lib" "$HOME/.local/share" "$HOME/.config/systemd/user"
set -a
[ -f "$SCRIPT_DIR/config/environment.d/envvars.conf" ] && source "$SCRIPT_DIR/config/environment.d/envvars.conf"
[ -f "$SCRIPT_DIR/config/bash/os.bash" ] && source "$SCRIPT_DIR/config/bash/os.bash"
set +a

# =========================================================
# ENVIRONMENT DETECTION
# =========================================================
if [ "$ENV_TYPE" == "container" ]; then
  echo "[ 🏗️  Container environment detected ]"
elif [ "$INCLUDE_KDE" -eq 1 ]; then
  KDE_BACKUP=1
fi
if [ "${IS_MAC:-0}" -eq 1 ]; then
  echo "[ 🍏 macOS host detected ]"
elif [ "$ENV_TYPE" == "immutable" ]; then
  echo "[ 🛡️  Immutable host detected ]"
else
  echo "[ 💻 Standard mutable host detected ]"
fi

echo "🛡️  Bootstrapping the Fortress..."

# Activate repo-managed git hooks (secret scanner, git-crypt gate, link check)
if [ -d "$SCRIPT_DIR/.githooks" ] && command -v git >/dev/null 2>&1; then
  git -C "$SCRIPT_DIR" config core.hooksPath .githooks 2>/dev/null || true
fi

# =========================================================
# 1. ENSURE STOW IS INSTALLED
# =========================================================
if ! command -v stow >/dev/null 2>&1; then
  echo "[ Stow not found. Installing... ]"
  if [ "$ENV_TYPE" == "immutable" ]; then
    if command -v brew >/dev/null 2>&1; then
      brew install stow
    else
      echo "Error: Homebrew is required on immutable systems."
      exit 1
    fi
  elif command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y stow
  elif command -v apt-get >/dev/null 2>&1; then
    sudo apt-get install -y stow
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm stow
  else
    echo "Error: Could not install stow automatically."
    exit 1
  fi
fi

# =========================================================
# HELPER FUNCTIONS FOR BACKING UP EXISTING TARGETS
# =========================================================

# Helper: check if a target is a symlink pointing into the dotfiles repository
is_link_to_dots() {
  local target="$1"
  if [ -L "$target" ]; then
    local link_target
    link_target="$(readlink -f "$target" 2>/dev/null || readlink "$target")"
    if [[ "$link_target" == "$SCRIPT_DIR"* || "$link_target" == "$SCRIPT_DIR_REAL"* ]]; then
      return 0
    fi
    # If link is relative, normalize and check
    if [[ "$link_target" != /* ]]; then
      local parent_dir
      parent_dir="$(cd "$(dirname "$target")" 2>/dev/null && pwd -P || dirname "$target")"
      local combined="$parent_dir/$link_target"
      if [[ "$combined" == "$SCRIPT_DIR"* || "$combined" == "$SCRIPT_DIR_REAL"* || "$combined" == *"/src/dots/"* || "$combined" == *"/dots/"* ]]; then
        return 0
      fi
    fi
    # Same repo accessed via a different path prefix (e.g. /var/home vs /home)
    if [[ "$link_target" == *"/src/dots/"* || "$link_target" == *"/dots/"* ]]; then
      return 0
    fi
  fi
  return 1
}

# Helper: clean up dead/broken symlinks that point into this repository
prune_broken_dots_links() {
  local target_dir="$1"
  local max_depth="${2:-4}"
  [ -d "$target_dir" ] || return 0

  while IFS= read -r link; do
    [ -L "$link" ] || continue
    if [ ! -e "$link" ] && is_link_to_dots "$link"; then
      echo "[ 🧹 Pruning dead dotfiles symlink: $link ]"
      rm -f "$link"
    fi
  done < <(find "$target_dir" -maxdepth "$max_depth" -type l 2>/dev/null || true)
}

# Helper: check if a target is an external directory with dotfiles-managed symlinks (e.g. .env on 2T)
is_external_dir_with_dots_link() {
  local target="$1"
  if [ -L "$target" ] && [ -d "$target" ]; then
    if [ -e "$target/.env" ] && is_link_to_dots "$target/.env"; then
      return 0
    fi
  fi
  return 1
}

# Helper: recursively inspect and backup existing non-symlink files/directories
backup_item_recursive() {
  local src="$1"
  local dst="$2"

  [ -e "$src" ] || return 0

  # If dst exists and already links to our dots repo, skip
  if is_link_to_dots "$dst"; then
    return 0
  fi

  # If dst is an external directory with dots links (e.g., container data on 2T with stowed .env), skip
  if is_external_dir_with_dots_link "$dst"; then
    return 0
  fi

  # If both src and dst are directories (and dst is not a symlink), traverse down
  if [ -d "$src" ] && [ -d "$dst" ] && [ ! -L "$dst" ]; then
    for child in "$src"/* "$src"/.[!.]* "$src"/..?*; do
      [ -e "$child" ] || continue
      local child_name="$(basename "$child")"
      [[ "$child_name" == ".DS_Store" || "$child_name" == "._*" || "$child_name" == "*" ]] && continue
      backup_item_recursive "$child" "$dst/$child_name"
    done
  elif [ -e "$dst" ] || [ -L "$dst" ]; then
    # dst is a real file or leaf directory that would conflict with stow
    echo "[ 📦 Backing up existing: $dst -> ${dst}.bak ]"
    rm -rf "${dst}.bak"
    mv "$dst" "${dst}.bak"
  fi
}

# Stow the share package (per-service .env files). Dirs in the repo whose only
# content is dotfiles (.env) are pre-created as REAL dirs under ~/.local/share so
# stow lays the .env link INSIDE the container's support dir instead of tree-
# folding the whole dir into a symlink (folds break containers that mount
# subpaths like immich/db — fortress, 2026-12-03). Dirs with full tracked
# content (e.g. homepage) keep stow's natural fold/descend behavior.
stow_share_envs() {
  local ignores=()
  [ -d "$SCRIPT_DIR/share" ] || return 0
  for d in "$SCRIPT_DIR/share"/*; do
    [ -d "$d" ] || continue
    # non-dotfile content present -> full content dir, let stow handle it
    [ -n "$(ls -A "$d" 2>/dev/null | grep -v '^\.' || true)" ] && continue
    name="$(basename "$d")"
    target="$HOME/.local/share/$name"
    if [ ! -e "$target" ] && [ ! -L "$target" ]; then
      mkdir -p "$target"
    elif [ -L "$target" ] && ! readlink "$target" | grep -q "dots"; then
      # external-storage dir (e.g. immich/nextcloud/paperless on 2T) — the .env
      # inside is managed by hand; exclude from stow like the old local pass did
      ignores+=("--ignore=^${name}\$" "--ignore=^${name}/")
    fi
  done
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" "${ignores[@]}" -R -t "$HOME/.local/share" share
}

# Unstow the share package (per-service .env files + service dirs) and remove
# any now-empty support dirs that stow_share_envs pre-created.
unstow_share_envs() {
  local ignores=()
  [ -d "$SCRIPT_DIR/share" ] && [ -d "$HOME/.local/share" ] || return 0
  for d in "$SCRIPT_DIR/share"/*; do
    [ -d "$d" ] || continue
    name="$(basename "$d")"
    target="$HOME/.local/share/$name"
    if [ -L "$target" ] && ! is_link_to_dots "$target"; then
      ignores+=("--ignore=^${name}\$" "--ignore=^${name}/")
    fi
  done
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" "${ignores[@]}" -D -t "$HOME/.local/share" share >/dev/null 2>&1 || true
  for d in "$SCRIPT_DIR/share"/*; do
    [ -d "$d" ] || continue
    name="$(basename "$d")"
    target="$HOME/.local/share/$name"
    if [ -d "$target" ] && [ ! -L "$target" ]; then
      rmdir "$target" 2>/dev/null || true
    fi
  done
}

# Backup existing files and directories for a stow package
backup_package() {
  local pkg_name="$1"
  local target_base="$2"
  local pkg_dir="$SCRIPT_DIR/$pkg_name"

  [ -d "$pkg_dir" ] || return 0

  for item in "$pkg_dir"/* "$pkg_dir"/.[!.]* "$pkg_dir"/..?*; do
    [ -e "$item" ] || continue
    local name="$(basename "$item")"
    [[ "$name" == ".DS_Store" || "$name" == "._*" || "$name" == "*" ]] && continue
    backup_item_recursive "$item" "$target_base/$name"
  done
}

# =========================================================
# 2. PRUNE DEAD LINKS & BACKUP CONFLICTING TARGETS
# =========================================================
echo "[ Pruning dead dotfiles symlinks... ]"
prune_broken_dots_links "$HOME" 2
prune_broken_dots_links "$HOME/.local" 4
prune_broken_dots_links "$HOME/.config" 4
if [ "$INCLUDE_KDE" -eq 1 ]; then
  backup_package "bee-desktop" "$HOME"
fi
if [ "${IS_MAC:-0}" -eq 1 ]; then
  prune_broken_dots_links "$HOME/Library" 4
fi

echo "[ Checking for existing configurations to back up (*.bak)... ]"
backup_package "home" "$HOME"
backup_package "local" "$HOME/.local"
backup_package "config" "$HOME/.config"
if [ "$INCLUDE_CONTAINERS" -eq 1 ] || [ "$INCLUDE_OLLAMA" -eq 1 ]; then
  backup_package "containers" "$HOME/.config"
  backup_package "user" "$HOME/.config"
fi
if [ "$INCLUDE_CONTAINERS" -eq 1 ]; then
  backup_package "share" "$HOME/.local/share"
fi
if [ "$INCLUDE_OMARCHY" -eq 1 ]; then
  backup_package "omarchy-desktop" "$HOME"
  backup_package "omarchy-local" "$HOME/.local"
fi
if [ "$INCLUDE_KDE" -eq 1 ]; then
  backup_package "bee-desktop" "$HOME"
fi
if [ "${IS_MAC:-0}" -eq 1 ]; then
  backup_package "Library" "$HOME/Library"
fi

# =========================================================
# 3. APPLY DOTFILES WITH STOW
# =========================================================
echo "[ Applying dotfiles with Stow... ]"
# Unfold if a previous stow -D folded ~/.config/systemd(/user) into the repo
if [ -L "$HOME/.config/systemd" ] && is_link_to_dots "$HOME/.config/systemd"; then
  rm -f "$HOME/.config/systemd"
elif [ -L "$HOME/.config/systemd/user" ] && is_link_to_dots "$HOME/.config/systemd/user"; then
  rm -f "$HOME/.config/systemd/user"
fi
mkdir -p "$HOME/.config/systemd/user" "$HOME/.local/bin" "$HOME/.local/lib" "$HOME/.local/share" "$HOME/.config/rclone"
stow -d "$SCRIPT_DIR" --ignore='.DS_Store' --ignore='^\._' -R -t "$HOME" home

# SSH keys: git tracks only the exec bit, so fresh checkouts/pulls land private
# keys at 644 and ssh refuses to load them ("UNPROTECTED PRIVATE KEY FILE", or a
# silent no-auth denial). Enforce 600 after every stow. (2026-12-04 fleet ~/.ssh)
if [ -f "$SCRIPT_DIR/home/.ssh/id_ed25519" ]; then
  chmod 600 "$SCRIPT_DIR/home/.ssh/id_ed25519" "$SCRIPT_DIR/home/.ssh/authorized_keys"
fi

# Collect any local/share directories that are symlinked to external storage (e.g. 2T SSD)
# so Stow does not attempt to clobber the external directory links with repository symlinks
local_stow_ignores=("--ignore=.DS_Store" "--ignore=^\._")
if [ -d "$SCRIPT_DIR/local/share" ]; then
  for d in "$SCRIPT_DIR/local/share"/*; do
    [ -d "$d" ] || continue
    name="$(basename "$d")"
    target="$HOME/.local/share/$name"
    if is_external_dir_with_dots_link "$target"; then
      local_stow_ignores+=("--ignore=^${name}$" "--ignore=${name}$")
    fi
  done
fi
stow -d "$SCRIPT_DIR" "${local_stow_ignores[@]}" -R -t "$HOME/.local" local

# SELinux: container-mounted .env files must be container_file_t (fresh checkouts
# get user_home_t, which blocks container reads even with :Z on the mount)
if command -v chcon >/dev/null 2>&1; then
  find "$SCRIPT_DIR/share" -name '.env' -exec chcon system_u:object_r:container_file_t:s0 {} \; 2>/dev/null
fi

# Apply config package
stow -d "$SCRIPT_DIR" --ignore='.DS_Store' --ignore='^\._' -R -t "$HOME/.config" config

# Podman Quadlet container symlinks (Host-only opt-in) — three mutually exclusive modes:
#   (bare)            no container symlinks at all
#   --containers      fortress container set (everything EXCEPT ollama)
#   --ollama          bee: ONLY the ollama quadlet
STOW_FLAGS=(--ignore='.DS_Store' --ignore='^\._')
CT_SYSTEMD="$HOME/.config/containers/systemd"
# Single-owner package mapping (verified sandbox 2026-12-03): stow 2.3.1's restow
# path probes sibling dirs named like a target basename and hard-errors on
# missing matches, so package dir names must not collide with target basenames
# (a package named "share" broke restows of `local`, sandbox 2026-12-03).
#   containers -> ~/.config/containers (quadlets)
#   user       -> ~/.config/systemd/user (fortress units; package mirrors systemd/user
#              target-relative path so stow's cross-package probe resolves)
#   envs       -> ~/.local/share (envs + homepage, --containers-gated)
if [ "$INCLUDE_CONTAINERS" -eq 1 ] && [ "$INCLUDE_OLLAMA" -eq 1 ]; then
  echo "Error: --containers and --ollama are mutually exclusive." >&2
  exit 1
fi
if [ "$INCLUDE_CONTAINERS" -eq 1 ]; then
  echo "[ 🐳 Stowing fortress container set (--containers, no ollama)... ]"
  # fortress never runs ollama — remove it first if a previous --ollama stow left it
  if [ -L "$CT_SYSTEMD" ] && is_link_to_dots "$CT_SYSTEMD"; then
    rm -f "$CT_SYSTEMD"
  elif [ -d "$CT_SYSTEMD" ]; then
    stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$CT_SYSTEMD" ollama >/dev/null 2>&1 || true
  fi
  mkdir -p "$CT_SYSTEMD"
  # Sentinel keeps the target dir non-empty so stow lays per-file symlinks
  # (this stow build has no --no-folding; an empty target tree-folds into one
  # symlink and locks out any other package targeting the same dir).
  touch "$CT_SYSTEMD/.stow-keep"
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -R -t "$HOME/.config/containers" containers
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -R -t "$HOME/.config" user
  stow_share_envs
  rm -f "$CT_SYSTEMD/.stow-keep"
elif [ "$INCLUDE_OLLAMA" -eq 1 ]; then
  echo "[ 🦙 Stowing ollama quadlet only (--ollama)... ]"
  # bee runs nothing else — remove any fortress-set symlinks from a previous run
  [ -d "$HOME/.config/containers" ] && stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME/.config/containers" containers >/dev/null 2>&1 || true
  # Sentinel prevents `stow -D user` from refolding ~/.config/systemd(/user)
  # into a single symlink to $DOTS/config/systemd when only `config` links remain.
  if [ -d "$HOME/.config/systemd/user" ] && [ ! -L "$HOME/.config/systemd" ] && [ ! -L "$HOME/.config/systemd/user" ]; then
    touch "$HOME/.config/systemd/user/.stow-keep"
    stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME/.config" user >/dev/null 2>&1 || true
    rm -f "$HOME/.config/systemd/user/.stow-keep"
  fi
  unstow_share_envs
  # If stow -D above folded systemd/ into a symlink to $DOTS/ollama, unfold it
  # before stowing into it (otherwise touch writes into the repo and stow aborts).
  if [ -L "$CT_SYSTEMD" ] && is_link_to_dots "$CT_SYSTEMD"; then
    rm -f "$CT_SYSTEMD"
  fi
  mkdir -p "$CT_SYSTEMD"
  # If a previous install copied quadlets in as regular files (bee pre-2026-12-03),
  # stow would abort on them — back them up first (backup_item_recursive is a no-op
  # when targets are already dots links).
  backup_item_recursive "$SCRIPT_DIR/ollama" "$CT_SYSTEMD"
  touch "$CT_SYSTEMD/.stow-keep"
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -R -t "$CT_SYSTEMD" ollama
  rm -f "$CT_SYSTEMD/.stow-keep"
else
  echo "[ ⏭️  Skipping container symlinks (pass --containers or --ollama)... ]"
  # bee guard (2027-01-02): a bare run used to UNSTOW the ollama quadlet, wiping
  # ~/.config/containers/systemd on bee (caused the 2026-12-29 syncthing outage;
  # agent sessions compounded it by rm-ing links directly). If live links still
  # resolve into $SCRIPT_DIR/ollama, leave them alone — the host is in bee mode.
  ollama_links_live=0
  if [ -d "$CT_SYSTEMD" ]; then
    for _l in "$CT_SYSTEMD"/*; do
      [ -L "$_l" ] || continue
      case "$(readlink -f "$_l" 2>/dev/null)" in
        "$SCRIPT_DIR"/ollama/*|"$SCRIPT_DIR_REAL"/ollama/*)
          ollama_links_live=1
          ;;
      esac
    done
  fi
  if [ "$ollama_links_live" -eq 1 ]; then
    echo "[ 🦙 ollama quadlet links detected — keeping them (pass --containers to switch modes) ]"
  elif [ -L "$CT_SYSTEMD" ] && is_link_to_dots "$CT_SYSTEMD"; then
    rm -f "$CT_SYSTEMD"
  elif [ -d "$CT_SYSTEMD" ]; then
    stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$CT_SYSTEMD" ollama >/dev/null 2>&1 || true
  fi
  [ -d "$HOME/.config/containers" ] && stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME/.config/containers" containers >/dev/null 2>&1 || true
  # Sentinel prevents `stow -D user` from refolding ~/.config/systemd(/user)
  # into a single symlink to $DOTS/config/systemd when only `config` links remain.
  if [ -d "$HOME/.config/systemd/user" ] && [ ! -L "$HOME/.config/systemd" ] && [ ! -L "$HOME/.config/systemd/user" ]; then
    touch "$HOME/.config/systemd/user/.stow-keep"
    stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME/.config" user >/dev/null 2>&1 || true
    rm -f "$HOME/.config/systemd/user/.stow-keep"
  fi
  unstow_share_envs
  rmdir "$HOME/.config/containers/systemd" "$HOME/.config/containers/archive" 2>/dev/null || true
  if is_link_to_dots "$HOME/.config/containers"; then
    rm -rf "$HOME/.config/containers"
  fi
fi
if [ "$INCLUDE_KDE" -eq 1 ]; then
  backup_package "bee-desktop" "$HOME"
fi
if [ "${IS_MAC:-0}" -eq 1 ]; then
  stow -d "$SCRIPT_DIR" --ignore='.DS_Store' --ignore='^\._' -R -t "$HOME/Library" Library
fi

# Omarchy desktop overrides (opt-in via --omarchy)
if [ "$INCLUDE_OMARCHY" -eq 1 ]; then
  echo "[ 🖥️  Stowing Omarchy desktop overrides (--omarchy)... ]"
  mkdir -p \
    "$HOME/.config/omarchy/plugins" \
    "$HOME/.config/omarchy/branding" \
    "$HOME/.config/omarchy/extensions" \
    "$HOME/.config/hypr" \
    "$HOME/.local/share/applications"
  # Sentinels prevent stow from tree-folding shared user dirs into the repo on
  # fresh installs (plugins, branding, extensions, hypr, and desktop entries must stay real dirs).
  touch "$HOME/.config/omarchy/plugins/.stow-keep" \
        "$HOME/.config/omarchy/branding/.stow-keep" \
        "$HOME/.config/omarchy/extensions/.stow-keep" \
        "$HOME/.config/hypr/.stow-keep" \
        "$HOME/.local/share/applications/.stow-keep"
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -R -t "$HOME" omarchy-desktop
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -R -t "$HOME/.local" omarchy-local
  rm -f "$HOME/.config/omarchy/plugins/.stow-keep" \
        "$HOME/.config/omarchy/branding/.stow-keep" \
        "$HOME/.config/omarchy/extensions/.stow-keep" \
        "$HOME/.config/hypr/.stow-keep" \
        "$HOME/.local/share/applications/.stow-keep"

  # Wire require("hypr.personal") and require("hypr.omacast") into ~/.config/hypr/hyprland.lua if missing
  HYPRLAND_LUA="$HOME/.config/hypr/hyprland.lua"
  if [ -f "$HYPRLAND_LUA" ] && ! grep -qF 'require("hypr.personal")' "$HYPRLAND_LUA"; then
    echo "[ 🔗 Adding require(\"hypr.personal\") to $HYPRLAND_LUA ]"
    if grep -qF 'require("hypr.bindings")' "$HYPRLAND_LUA"; then
      awk '{
        if (!inserted && index($0, "require(\"hypr.bindings\")") > 0) {
          print "require(\"hypr.personal\")"
          inserted = 1
        }
        print
      }' "$HYPRLAND_LUA" >"${HYPRLAND_LUA}.tmp" && mv "${HYPRLAND_LUA}.tmp" "$HYPRLAND_LUA"
    else
      printf '\nrequire("hypr.personal")\n' >>"$HYPRLAND_LUA"
    fi
  fi
  if [ -f "$HYPRLAND_LUA" ] && ! grep -qF 'require("hypr.omacast")' "$HYPRLAND_LUA"; then
    echo "[ 🔗 Adding require(\"hypr.omacast\") to $HYPRLAND_LUA ]"
    printf '\n-- omacast launcher (Super+Space); omacast.lua is stowed from dots\nrequire("hypr.omacast")\n' >>"$HYPRLAND_LUA"
  fi
  if [ -x "$SCRIPT_DIR/omarchy-system/install.sh" ]; then
    "$SCRIPT_DIR/omarchy-system/install.sh"
  fi
  if command -v update-desktop-database >/dev/null 2>&1; then
    update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
  fi
else
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME" omarchy-desktop >/dev/null 2>&1 || true
  [ -d "$HOME/.local" ] && stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME/.local" omarchy-local >/dev/null 2>&1 || true
fi

# KDE Plasma desktop overrides for bee (opt-in via --kde)
if [ "$INCLUDE_KDE" -eq 1 ]; then
  echo "[ 🖥️  Stowing KDE desktop overrides (--kde)... ]"
  mkdir -p "$HOME/.local/share/kwin/scripts" "$HOME/.config/systemd/user"
  touch "$HOME/.local/share/kwin/scripts/.stow-keep" "$HOME/.config/systemd/user/.stow-keep"
  stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -R -t "$HOME" bee-desktop
  rm -f "$HOME/.local/share/kwin/scripts/.stow-keep" "$HOME/.config/systemd/user/.stow-keep"
  # Register Kgaps script + kwinrc settings (10px gaps, parity with xps gaps_out)
  "$SCRIPT_DIR/bee-desktop/install.sh"
else
  if [ -d "$HOME/.config/systemd/user" ] && [ ! -L "$HOME/.config/systemd" ] && [ ! -L "$HOME/.config/systemd/user" ]; then
    touch "$HOME/.config/systemd/user/.stow-keep"
    stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME" bee-desktop >/dev/null 2>&1 || true
    rm -f "$HOME/.config/systemd/user/.stow-keep"
  else
    stow -d "$SCRIPT_DIR" "${STOW_FLAGS[@]}" -D -t "$HOME" bee-desktop >/dev/null 2>&1 || true
  fi
fi

# =========================================================
# 4. RUN PACKAGE INSTALLER
# =========================================================
if [ "$NO_APPS" -eq 1 ]; then
  echo "[ ⏭️  Skipping package installer (--no-apps)... ]"
elif [ "$INCLUDE_OMARCHY" -eq 1 ]; then
  echo "[ 📦 Installing Brewfile CLI equivalents from Arch/Omarchy repos (skipping brew)... ]"
  OMARCHY_CLI_PACKAGES=(
    7zip age android-tools asciiquarium atuin bat btop cava chafa cliamp
    cmatrix direnv dysk eza fastfetch fd ffmpeg ffmpegthumbnailer foot gcc
    git git-crypt github-cli glab go htop imagemagick jq kew lazydocker lf
    make micro miniupnpc mpv neovim newsboat nodejs numactl php pkgconf
    pnpm poppler portaudio python-pipx rclone resvg ripgrep rust scrcpy
    shellcheck sops starship stow stress-ng sysstat television trash-cli 
    ugrep which wol yazi yq yt-dlp zoxide
  )
  if command -v omarchy-pkg-add >/dev/null 2>&1; then
    omarchy-pkg-add "${OMARCHY_CLI_PACKAGES[@]}"
  elif command -v pacman >/dev/null 2>&1; then
    sudo pacman -S --noconfirm --needed -- "${OMARCHY_CLI_PACKAGES[@]}"
  fi
elif [ -f "$SCRIPT_DIR/install-pkg.sh" ]; then
  echo "[ Running package installer... ]"
  bash "$SCRIPT_DIR/install-pkg.sh"
fi

# =========================================================
# 5. GNOME SHELL EXTENSIONS (GNOME hosts only; no-op elsewhere)
# =========================================================
if [ "$NO_APPS" -eq 0 ] && [[ "${XDG_CURRENT_DESKTOP:-}" == *GNOME* ]] && command -v gsettings >/dev/null 2>&1 && gsettings list-schemas 2>/dev/null | grep -q "^org\.gnome\.shell$"; then
  echo "[ Configuring GNOME Shell extensions... ]"
  current_extensions=$(gsettings get org.gnome.shell enabled-extensions 2>/dev/null || echo "[]")
fi

echo "✅ Fortress bootstrap complete!"
