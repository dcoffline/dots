# =============================================================================
# DEVELOPMENT & SYSTEM TOOL INSTALLERS
# =============================================================================

# Installs CLI tools from $DOTS/Brewfile and $DOTS/install-pkg.sh on Omarchy via `omarchy pkg add` (--dry-run, --aur)
install-omarchy-cli *args:
    #!/usr/bin/env bash
    exec bash "$HOME/.config/just/lib/install-omarchy-cli.sh" {{args}}

# Installs the Antigravity CLI
install-agy:
    curl -fsSL https://antigravity.google/cli/install.sh | bash

