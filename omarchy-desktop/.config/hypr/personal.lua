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
