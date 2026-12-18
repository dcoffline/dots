# =============================================================================
# DESKTOP, DISPLAY & STREAMING MAINTENANCE
# =============================================================================

# Upgrades Sunshine, reapplies KMS/uhid capabilities, fixes Qt plugin links, and restarts the service
update-sunshine:
    #!/usr/bin/env bash
    set -euo pipefail

    echo "==> Upgrading Sunshine Game Stream Host..."
    brew unpin sunshine 2>/dev/null || true
    trap 'brew pin sunshine 2>/dev/null || true' EXIT

    brew upgrade sunshine

    POSTINST="$(brew --prefix sunshine)/bin/postinst"
    if [ -x "$POSTINST" ]; then
        echo "==> Running post-install setup (requires sudo for capabilities and udev rules)..."
        sudo "$POSTINST"
    elif [ -x /usr/libexec/sunshine-postinst ]; then
        echo "==> Running Bazzite sunshine-postinst..."
        sudo /usr/libexec/sunshine-postinst
    else
        echo "==> Applying KMS capture capabilities..."
        sudo setcap cap_sys_admin,cap_sys_nice+p "$(readlink -f "$(which sunshine)")"
    fi

    # Refresh KWin Screencast Wayland permission desktop file with current Cellar path
    mkdir -p "$HOME/.local/share/applications"
    cat <<EOF > "$HOME/.local/share/applications/dev.lizardbyte.app.Sunshine.kwin.desktop"
    [Desktop Entry]
    Exec=$(readlink -f "$(which sunshine)")
    X-KDE-Wayland-Interfaces=zkde_screencast_unstable_v1
    Type=Application
    Name=dev.lizardbyte.app.Sunshine-kwin-wayland-permission
    Comment=Sunshine KWin screencast permission
    NoDisplay=true
    EOF
    command -v kbuildsycoca6 >/dev/null 2>&1 && kbuildsycoca6 2>/dev/null || true

    # Fix potential Homebrew Qt plugin collisions on ostree/Silverblue
    if brew list qtbase >/dev/null 2>&1; then
        brew link --overwrite qtbase >/dev/null 2>&1 || true
    fi
    if brew list qtsvg >/dev/null 2>&1; then
        brew link --overwrite qtsvg >/dev/null 2>&1 || true
    fi

    echo "==> Restarting Sunshine user service..."
    systemctl --user restart sunshine.service

    echo "==> Sunshine update completed successfully!"
    systemctl --user status sunshine.service --no-pager

# Recovers Moonlight/Sunshine streaming by restarting plasmashell (if hung on D-Bus) and Sunshine
fix-sunshine:
    #!/usr/bin/env bash
    set -euo pipefail
    source "$HOME/.config/just/lib/common.sh"

    if [[ "$(uname -s)" == "Darwin" ]]; then
        echo "⚠️ fix-sunshine is only applicable on Linux (KDE/Sunshine)."
        exit 0
    fi

    echo "==> Restarting plasma-plasmashell.service (clears hung org.freedesktop.Notifications)..."
    host_exec systemctl --user restart plasma-plasmashell.service

    echo "==> Waiting for org.freedesktop.Notifications on D-Bus..."
    for _ in {1..15}; do
        if host_exec busctl --user call org.freedesktop.Notifications /org/freedesktop/Notifications org.freedesktop.DBus.Peer Ping >/dev/null 2>&1; then
            break
        fi
        sleep 0.5
    done

    echo "==> Restarting Sunshine user service..."
    host_exec systemctl --user restart app-dev.lizardbyte.app.Sunshine.service

    echo "==> Status:"
    host_exec systemctl --user status plasma-plasmashell.service app-dev.lizardbyte.app.Sunshine.service --no-pager | grep -E "●|Active:|Main PID:" || true
    echo "✅ Sunshine recovery complete!"

# Applies GPU flicker-prevention flags to Electron & Chromium apps (optional [app] filter)
fix-flicker target="":
    #!/usr/bin/env bash
    exec python3 "$HOME/.config/just/lib/fix-flicker.py" "{{target}}"

# Captures active Omarchy plugins (from shell.json), seeds, patches, and /etc tweaks into $DOTS (pass --push to commit & push)
sync-omarchy *args:
    #!/usr/bin/env bash
    set -euo pipefail
    source "$HOME/.config/just/lib/common.sh"

    if ! command -v omarchy-update >/dev/null 2>&1 && [ ! -f "$HOME/.config/omarchy/shell.json" ]; then
        echo "⚠️  sync-omarchy is only applicable on Omarchy hosts." >&2
        exit 1
    fi

    DO_PUSH=0
    for arg in {{args}}; do
        case "$arg" in
            --push|-p) DO_PUSH=1 ;;
            *)
                echo "Usage: just sync-omarchy [--push|-p]" >&2
                exit 1
                ;;
        esac
    done

    DOTS="$(resolve_dots_dir)"
    "$DOTS/omarchy-system/install.sh" --capture

    echo ""
    echo "==> Changes in $DOTS:"
    git -C "$DOTS" status -sb omarchy-system/ omarchy-desktop/
    git -C "$DOTS" diff --stat omarchy-system/ omarchy-desktop/

    if [ "$DO_PUSH" -eq 1 ]; then
        git -C "$DOTS" add omarchy-system/ omarchy-desktop/
        if git -C "$DOTS" diff --cached --quiet; then
            echo "✅ Nothing to commit — Omarchy state is already in sync."
            exit 0
        fi
        git -C "$DOTS" commit -m "omarchy: sync active plugins and seeds"
        git -C "$DOTS" pull --rebase --autostash -X ours && git -C "$DOTS" push origin main
        echo "✅ Omarchy state synced and pushed."
    else
        echo "💡 Review above, then run 'just sync-omarchy --push' (or 'dotup') to publish."
    fi

# Disables Omacast's unused superwhisper-frame.py helper (pass --update to cleanly upgrade omacast and re-apply)
patch-omacast *args:
    #!/usr/bin/env bash
    set -euo pipefail
    source "$HOME/.config/just/lib/common.sh"

    DO_UPDATE=0
    UPDATE_ARGS=()
    for arg in {{args}}; do
        case "$arg" in
            --update|-u) DO_UPDATE=1 ;;
            --yes|-y)    UPDATE_ARGS+=("--yes") ;;
            *)
                echo "Usage: just patch-omacast [--update|-u] [--yes|-y]" >&2
                exit 1
                ;;
        esac
    done

    OMACAST_DIR="$HOME/.config/omarchy/plugins/typecraft.omacast"
    TARGET="$OMACAST_DIR/ui/LauncherWindow.qml"
    DOTS="$(resolve_dots_dir)"
    PATCH_FILE="$DOTS/omarchy-system/patches/omacast-no-superwhisper.patch"

    if [ ! -f "$TARGET" ]; then
        echo "⚠️  Omacast LauncherWindow.qml not found at $TARGET" >&2
        exit 1
    fi

    apply_patch() {
        if grep -qF "if (superwhisperFrame.running)" "$TARGET"; then
            echo "✅ superwhisper-frame.py is already disabled in Omacast."
            return 0
        fi

        if [ -f "$PATCH_FILE" ] && git -C "$OMACAST_DIR" apply --check "$PATCH_FILE" 2>/dev/null; then
            git -C "$OMACAST_DIR" apply "$PATCH_FILE"
            echo "🩹 Applied saved patch ($PATCH_FILE)."
        else
            python3 - "$TARGET" <<'PYEOF'
    import re, sys

    path = sys.argv[1]
    with open(path, encoding="utf-8") as f:
        src = f.read()

    if "superwhisperFrame" not in src:
        print("ℹ️  No superwhisperFrame block found in LauncherWindow.qml — nothing to patch.")
        sys.exit(0)

    out = re.sub(
        r'onOverlayFrameChanged:\s*superwhisperFrame\.write\(',
        'onOverlayFrameChanged: if (superwhisperFrame.running) superwhisperFrame.write(',
        src,
        count=1,
    )
    out, n = re.subn(
        r'(Process\s*\{\s*\n\s*id:\s*superwhisperFrame\b[\s\S]*?\n\s*running:\s*)true\b',
        r'\1false',
        out,
        count=1,
    )
    if n == 0:
        print("⚠️  Found superwhisperFrame but could not toggle 'running: true' — inspect LauncherWindow.qml.", file=sys.stderr)
        sys.exit(1)

    with open(path, "w", encoding="utf-8") as f:
        f.write(out)
    print("🩹 Patched LauncherWindow.qml via fallback matcher.")
    PYEOF
            if [ -d "$OMACAST_DIR/.git" ] && [ -d "$(dirname "$PATCH_FILE")" ]; then
                git -C "$OMACAST_DIR" -c diff.mnemonicPrefix=false diff -- ui/LauncherWindow.qml > "$PATCH_FILE"
                echo "💾 Updated $PATCH_FILE to match upstream."
            fi
        fi
    }

    if [ "$DO_UPDATE" -eq 1 ]; then
        echo "==> Reverting local LauncherWindow.qml patch for fast-forward update..."
        git -C "$OMACAST_DIR" checkout -- ui/LauncherWindow.qml
        trap 'apply_patch' EXIT
        omarchy plugin update typecraft.omacast "${UPDATE_ARGS[@]}" || true
        trap - EXIT
    fi

    apply_patch

    if command -v omarchy >/dev/null 2>&1; then
        echo "==> Restarting Omarchy shell (clears QML sub-module cache)..."
        omarchy restart shell >/dev/null 2>&1 || true
        sleep 2
    fi
    pkill -f "typecraft\.omacast/services/superwhisper-frame\.py" 2>/dev/null || true

    if pgrep -f "superwhisper-frame\.py" >/dev/null 2>&1; then
        echo "⚠️  superwhisper-frame.py is still running!" >&2
        exit 1
    fi
    echo "✅ superwhisper-frame.py disabled and not running."
