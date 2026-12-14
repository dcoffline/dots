-- Personal Hyprland overrides tracked in $DOTS (omarchy-desktop).
-- Loaded before hypr.bindings so OmaControl's managed block can still override
-- individual keys per machine without dirtying the repo.

-- Vim-style window focus & swap (Super+HJKL / Super+Shift+HJKL) + relocated defaults
o.bind("SUPER + H", "Focus on left window", hl.dsp.focus({ direction = "l" }))
o.rebind("SUPER + J", "Focus on below window", hl.dsp.focus({ direction = "d" }))
o.rebind("SUPER + K", "Focus on above window", hl.dsp.focus({ direction = "u" }))
o.rebind("SUPER + L", "Focus on right window", hl.dsp.focus({ direction = "r" }))

o.bind("SUPER + SHIFT + H", "Swap window to the left", hl.dsp.window.swap({ direction = "l" }))
o.bind("SUPER + SHIFT + J", "Swap window down", hl.dsp.window.swap({ direction = "d" }))
o.bind("SUPER + SHIFT + K", "Swap window up", hl.dsp.window.swap({ direction = "u" }))
o.bind("SUPER + SHIFT + L", "Swap window to the right", hl.dsp.window.swap({ direction = "r" }))

-- Relocated defaults (formerly Super+J, Super+K, Super+L, and Super+Alt+K/L)
o.bind("SUPER + BACKSLASH", "Toggle window split", hl.dsp.layout("togglesplit"))
o.rebind("SUPER + ALT + K", "Keybindings", { menu = "learn.keybindings" })
o.bind("SUPER + SHIFT + ALT + K", "Tmux keybindings", "omarchy-menu-tmux-keybindings")
o.rebind("SUPER + ALT + L", "Cycle workspace layout", "omarchy-hyprland-workspace-layout-toggle")
o.bind("SUPER + SHIFT + ALT + L", "Cycle workspace layout back", "omarchy-hyprland-workspace-layout-toggle back")

-- Step one workspace slot left/right on the focused monitor (1-10, including empty).
do
  local slots = o.workspaces.slots or 10
  local focus_slot, move_slot = {}, {}
  for s = 1, slots do
    focus_slot[s] = o.workspaces.focus(s)
    move_slot[s] = o.workspaces.move_window(s)
  end

  local function adjacent_slot(delta)
    local ws = hl.get_active_workspace()
    if not ws or ws.special or ws.id <= 0 then
      return nil
    end
    local target = ((ws.id - 1) % slots) + 1 + delta
    if target < 1 or target > slots then
      return nil
    end
    return target
  end

  o.bind("SUPER + code:34", "Previous workspace", function()
    local target = adjacent_slot(-1)
    if target then focus_slot[target]() end
  end)
  o.bind("SUPER + code:35", "Next workspace", function()
    local target = adjacent_slot(1)
    if target then focus_slot[target]() end
  end)
  o.bind("SUPER + SHIFT + code:34", "Move window to previous workspace", function()
    local target = adjacent_slot(-1)
    if target then move_slot[target]() end
  end)
  o.bind("SUPER + SHIFT + code:35", "Move window to next workspace", function()
    local target = adjacent_slot(1)
    if target then move_slot[target]() end
  end)
end

-- Replace CTRL+ALT+DELETE (was: Close all windows) with session logout
o.rebind("CTRL + ALT + DELETE", "Log out", "omarchy-system logout")

-- Default agent launcher (supports user-space custom agents like athena)
o.rebind("SUPER + SHIFT + A", "Agent", "omarchy-agent-user --pick")

-- Seed Quake console with custom default agents (like athena) that packaged omarchy-agent doesn't know
hl.on("workspace.created", function(ws)
  if ws and ws.name == "special:qconsole" and ws.is_empty then
    local f = io.open((os.getenv("HOME") or "") .. "/.config/omarchy/defaults/agent", "r")
    local agent = f and (f:read("l") or ""):match("^%s*(.-)%s*$") or ""
    if f then f:close() end
    if agent == "athena" then
      hl.exec_cmd("omarchy-agent-user --pick", { workspace = "special:qconsole silent" })
    end
  end
end)

-- Keybinds ported from OmaControl's bindings.added so machines without
-- OmaControl state (e.g. fresh VMs) get the same keys. On machines where
-- OmaControl manages bindings, these match its bindings.added entries.
o.bind("SUPER + SHIFT + SLASH", "Passwords (Bitwarden)", "uwsm-app -- bitwarden-desktop")
o.bind("SUPER + SHIFT + ALT + A", "Antigravity", "omarchy-launch-tui --app-id=org.omarchy.agent /usr/bin/agy --dangerously-skip-permissions")
o.bind("SUPER + SHIFT + CTRL + A", "MiniMax Code", "omarchy-launch-tui --app-id=org.omarchy.agent $HOME/.local/bin/mcode")
o.bind("SUPER + CTRL + A", "Sound (OmaControl)", "omarchy-shell omacontrol showPage audio")
o.bind("SUPER + CTRL + B", "Bluetooth (OmaControl)", "omarchy-shell omacontrol showPage bluetooth")
o.bind("SUPER + CTRL + D", "Displays (OmaControl)", "omarchy-shell omacontrol showPage displays")
o.bind("SUPER + CTRL + N", "Network (OmaControl)", "omarchy-shell omacontrol showPage network")
o.bind("SUPER + CTRL + P", "Power (OmaControl)", "omarchy-shell omacontrol showPage power")
o.bind("SUPER + CTRL + U", "Plugin Manager", "omarchy-shell shell toggle io.github.juancasanueva.plugin-manager '{}'")
o.bind("SUPER + CTRL + K", "Keybindings (OmaControl)", "omarchy-shell omacontrol showPage bindings")
o.bind("SUPER + CTRL + ALT + W", "Weather (Linecast)", "omarchy-shell ashuttl.linecast toggle")
o.bind("SUPER + CTRL + I", "Immich Background", "omarchy-shell shell toggle io.github.depodra.omarchy-immich-background '{}'")
o.bind("SUPER + CTRL + G", "Toggle keybind guide", "$HOME/.config/omarchy/plugins/io.github.ctl0v0.keybinding-guide/bin/keybinding-guide-toggle toggle")
