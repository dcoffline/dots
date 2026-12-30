# .alias - Universal Shell Aliases

# ────── CONTAINER ALIASES ──────

if [ "$ENV_TYPE" = "container" ]; then

  # Set Podman socket path for Container
  export DOCKER_HOST="unix:///run/host/run/user/$(id -u)/podman/podman.sock"

  # Distrobox
  alias dex='distrobox-export --app'
  alias deb='distrobox-export --export-path $HOME/.local/bin --bin'
  alias dea='dhe distrobox enter athena'
  alias dear='dhe distrobox enter athena -e'

  # Rclone (Punching out to the host; rmount lives in ~/.local/bin/rmount)
  alias dhe='distrobox-host-exec'
  alias rcheck='dhe just --justfile "$HOME/.justfile" --working-directory "$HOME" check-mounts'
  alias rlsmount='dhe mount | grep rclone || echo "No rclone mounts active"'
  alias rremount='rumount; sleep 3; rmount'
  alias rumount='dhe just --justfile "$HOME/.justfile" --working-directory "$HOME" unmount'
  alias rupdate='dhe just --justfile "$HOME/.justfile" --working-directory "$HOME" update-rclone'

  # System Utils (Punching out to the host)
  alias btop='dhe btop'
  alias htop='dhe htop'
  alias sc='dhe systemctl'
  alias susc='dhe sudo systemctl'
  alias scu='dhe systemctl --user'
  alias suscdr='dhe sudo systemctl daemon-reload'
  alias scudr='dhe systemctl --user daemon-reload'
  alias jc='dhe journalctl'
  alias jcu='dhe journalctl --user -xeu'
  alias follow='dhe journalctl --user -fu'
  alias brew='dhe /var/home/linuxbrew/.linuxbrew/bin/brew'

# ──────  HOST ALIASES ──────

else

  # Set Podman socket path only when native Docker isn't active
  if [ ! -S /var/run/docker.sock ] && [ -S "/run/user/$(id -u)/podman/podman.sock" ]; then
    export DOCKER_HOST="unix:///run/user/$(id -u)/podman/podman.sock"
  fi

  # Distrobox
  alias def='distrobox enter fedora'
  alias defr='distrobox enter fedora -e'
  alias dea='distrobox enter athena'
  alias dear='distrobox enter athena -e'
  alias deu='distrobox enter ubuntu'
  alias deur='distrobox enter ubuntu -e'
  alias der='distrobox enter arch'
  alias derr='distrobox enter arch -e'

  # Rclone (Native; rmount lives in ~/.local/bin/rmount)
  alias rcheck='just --justfile "$HOME/.justfile" --working-directory "$HOME" check-mounts'
  alias rlsmount='mount | grep rclone || echo "No rclone mounts active"'
  alias rremount='rumount; sleep 3; rmount'
  alias rumount='just --justfile "$HOME/.justfile" --working-directory "$HOME" unmount'
  alias rupdate='just --justfile "$HOME/.justfile" --working-directory "$HOME" update-rclone'

  # System Utils (Native)
  alias sc='systemctl'
  alias susc='sudo systemctl'
  alias scu='systemctl --user'
  alias suscdr='sudo systemctl daemon-reload'
  alias scudr='systemctl --user daemon-reload'
  alias jc='journalctl'
  alias jcu='journalctl --user -xeu'
  alias follow='journalctl --user -fu'
  alias hc='hostnamectl'
fi

# ────── GLOBAL ALIASES ──────

# Fix for Ptyxis/VTE terminal color query leaks
[[ -n "${VTE_VERSION:-}" && "$TERM" == "xterm-256color" ]] && export TERM="vte-256color"
#alias wave="/var/home/eric/Applications/wave.appimage --ozone-platform=x11 --enable-transparent-visuals --ignore-gpu-blocklist"

# List recently installed packages
alias rip="expac --timefmt='%Y-%m-%d %T' '%l\t%n %v' | sort | tail -200 | nl"

# Podman Tools
alias d2q='podlet generate container podman run'
alias podip="podman inspect -f '{{range .NetworkSettings.Networks}}{{.IPAddress}}{{end}}'"
alias podclean='podman container prune -f ; podman image prune -f ; podman network prune -f ; podman volume prune -f'

# Exec shortcuts for interactive CLI tools
alias ollama='podman exec -it ollama ollama'
alias nc-occ='podman exec -it -u www-data nextcloud php occ'
alias nc-redis='podman exec -it nextcloud-redis redis-cli'
alias immich-redis='podman exec -it immich-redis redis-cli'

# Log shortcuts (tails active output)
alias logs-gnome='journalctl /usr/bin/gnome-shell -f -o cat'
alias logs-athena='journalctl --user -fu athena.service'
alias logs-hermes='journalctl --user -fu athena.service'
alias logs-ollama='podman logs -f --tail 100 ollama'
alias logs-openwebui='podman logs -f --tail 100 open-webui'
alias logs-nc='podman logs -f --tail 100 nextcloud'
alias logs-immich='podman logs -f --tail 100 immich-server'
alias logs-tunnel='podman logs -f --tail 100 cloudflared'

# Directly launch database shells
alias nc-sql='podman exec -it nextcloud-db mariadb -u root -p'
alias immich-sql='podman exec -it immich-db psql -U postgres -d immich'

# Formatted Podman listings
alias psl='podman ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'

# Quick shell access helper
pshell() {
  podman exec -it "$1" /bin/bash 2>/dev/null || podman exec -it "$1" /bin/sh
}

# Editor
alias vi=$EDITOR
alias nano=$EDITOR
alias svi='sudo $EDITOR'
alias ted='flatpak run org.gnome.TextEditor'

# System Utils (Global)
alias status='just status'
command -v gdctl &>/dev/null && alias gd=gdctl
alias yey=paru
alias bb=busybox
alias j=jotta-cli
alias ff=fastfetch
alias lg=lazygit
alias ios=blueferry-tui
alias gsettings='/usr/bin/gsettings'
alias openports='ss -tulanp'
alias lzd='lazydocker'
alias cid="echo $CONTAINER_ID"
alias rlog="tail /tmp/rclone-mount.log"
alias macboot='sudo fdesetup authrestart'
alias sunshine-macboot='launchctl kickstart -k gui/$(id -u)/sh.brew.sunshine'
alias omacursor='~/.config/omarchy/plugins/io.github.smoothpixels.cursor-accent/cursor-accent'
alias lc=linecast
alias lco='omarchy-launch-tui --app-id=TUI.float --title=Linecast linecast'

# File Management
alias cat=bat
alias cp='cp -i'
alias mv='mv -i'
command -v trash &>/dev/null && alias rm='trash -v'
alias mkdir='mkdir -p'
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias da='date "+%Y-%m-%d %A %T %Z"'
alias h='history | grep'
alias p='ps aux | grep'
alias mx='chmod a+x'
alias dots='cd $DOTS'
alias logs='cd $LOGS'
alias obs='cd $LOGS'
alias vich='command -v'
alias la='eza -la --icons=auto --group-directories-first'

# Ghostty Terminal
[ "$OS_TYPE" = "linux" ] && [ -x "$HOME/AppImages/ghostty.appimage" ] && alias ghostty="$HOME/AppImages/ghostty.appimage"

# LFM-Bench
[ "$OS_TYPE" = "mac" ] && alias lfm-off='launchctl bootout gui/$(id -u) ~/Library/LaunchAgents/com.eric.lfm-llama.plist'
[ "$OS_TYPE" = "mac" ] && alias lfm-on='launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/com.eric.lfm-llama.plist'
[ "$OS_TYPE" = "mac" ] && alias lfm-restart='launchctl kickstart -k gui/$(id -u)/com.eric.lfm-llama'
[ "$OS_TYPE" = "mac" ] && alias lfm-status='launchctl list | grep lfm-llama; curl -s http://100.112.41.10:8081/health; tail -f ~/.local/share/lfm-llama/logs/launchd.log'

# Chris Titus Linux Utilities (curl one-liner; linutil is no longer installed)
alias linutil='curl -fsSL https://christitus.com/linux | sh'

# (Gelato removed 2026-12-24; debrid media now via zurg/RD WebDAV)

# ────── BLUEFIN CLI BLING ──────

# ls aliases
if [ "$(command -v eza)" ]; then
  alias ll='eza -l --icons=auto --group-directories-first'
  alias l.='eza -d .*'
  alias ls='eza'
  alias l1='eza -1'
fi

# ugrep for grep
if [ "$(command -v ug)" ]; then
  alias grep='ug'
  alias egrep='ug -E'
  alias fgrep='ug -F'
  alias xzgrep='ug -z'
  alias xzegrep='ug -zE'
  alias xzfgrep='ug -zF'
fi
