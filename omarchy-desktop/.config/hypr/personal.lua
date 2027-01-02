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

-- Copilot key is remapped to Right Super in /etc/keyd/default.conf.
hl.unbind("SUPER + SHIFT + code:201")

-- Force screensaver
o.bind("SUPER + CTRL + ALT + L", "Screensaver", "omarchy-launch-screensaver force")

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
o.rebind("SUPER + CTRL + A", "Sound (OmaControl)", "omarchy-shell omacontrol showPage audio")
o.rebind("SUPER + CTRL + B", "Bluetooth (OmaControl)", "omarchy-shell omacontrol showPage bluetooth")
o.rebind("SUPER + CTRL + D", "Displays (OmaControl)", "omarchy-shell omacontrol showPage displays")
o.rebind("SUPER + CTRL + N", "Network (OmaControl)", "omarchy-shell omacontrol showPage network")
o.rebind("SUPER + CTRL + P", "Power (OmaControl)", "omarchy-shell omacontrol showPage power")
o.rebind("SUPER + CTRL + K", "Keybindings (OmaControl)", "omarchy-shell omacontrol showPage bindings")
o.bind("SUPER + SHIFT + ESCAPE", "OmaControl", "omarchy-shell omacontrol toggle")
o.bind("SUPER + CTRL + U", "Plugins (OmaControl)", "omarchy-shell omacontrol showPage plugins")
o.rebind("SUPER + CTRL + M", "Cliamp", { tui = "cliamp", focus = true })
o.rebind("SUPER + ALT + W", "Linecast", "omarchy-launch-tui --app-id=TUI.float --title=Linecast linecast weather")
o.rebind("SUPER + SHIFT + CTRL + L", "Lock explorer", "omarchy-shell lock explore")
o.rebind("SUPER + SHIFT + E", "Telegram", "omarchy-launch-or-focus telegram 'uwsm-app -- Telegram'")
-- Replace SUPER+CTRL+ALT+W (was: Toggle weather) with Next Wallhaven wallpaper
o.rebind("SUPER + CTRL + ALT + W", "Next Wallhaven wallpaper", "omarchy-wallhaven-next --notify")
o.bind("SUPER + SHIFT + CTRL + W", "Save current wallpaper", "omarchy-wallhaven-save --notify")
o.rebind("SUPER + SHIFT + G", "Google Hub", "omarchy-shell shell toggle omarchy-google-hub")

-- fathom: begin. Alt+Tab is Fathom's when enabled; pure-Lua MRU switcher is the fallback.
do
  pcall(function()
    if hl.get_current_submap() == "mru-alttab" then
      hl.dispatch(hl.dsp.submap("reset"))
    end
  end)

  local fathom = (os.getenv("HOME") or "") .. "/.config/omarchy/plugins/io.github.mtolhuys.fathom/hypr/fathom.lua"
  local ok, holds = false, false
  local f = io.open(fathom, "r")
  if f then
    f:close()
    ok, holds = pcall(dofile, fathom)
  end

  if not (ok and holds) and not rawget(_G, "__mru_alttab") then
    -- Pure-Lua MRU Alt+Tab window switcher (Windows/macOS back-and-forth stack; 0 MiB RAM).
    -- Quick tap ping-pongs the last 2 windows across workspaces; holding Alt and tapping
    -- Tab / Shift+Tab walks deeper in MRU order without polluting the stack with skipped
    -- windows. Escape cancels back to the starting window. Leaves Super+Tab untouched.
    local ALT_KEYS = { [64] = true, [108] = true } -- XKB Left Alt, Right Alt
    local st = {
      mru = {},       -- ordered list of window addresses, most-recent first
      holding = false,
      down = {},      -- held Alt keycodes
      stack = {},     -- snapshotted addresses for current Alt+Tab session
      idx = 1,
      has_submap = false,
    }
    _G.__mru_alttab = st

    local function promote(addr)
      if not addr or addr == "" then return end
      for i = #st.mru, 1, -1 do
        if st.mru[i] == addr then
          table.remove(st.mru, i)
        end
      end
      table.insert(st.mru, 1, addr)
    end

    local function remove_addr(addr)
      if not addr then return end
      for i = #st.mru, 1, -1 do
        if st.mru[i] == addr then
          table.remove(st.mru, i)
        end
      end
    end

    local function is_eligible(w)
      if not w or not w.address or not w.mapped or w.hidden then return false end
      if w.workspace and w.workspace.special then return false end
      return true
    end

    -- Seed MRU from Hyprland's native focus_history_id on config load/reload.
    local function seed_mru()
      local wins = hl.get_windows({ mapped = true }) or {}
      local list = {}
      for _, w in ipairs(wins) do
        if is_eligible(w) then
          list[#list + 1] = w
        end
      end
      table.sort(list, function(a, b)
        return (a.focus_history_id or 999999) < (b.focus_history_id or 999999)
      end)
      st.mru = {}
      for _, w in ipairs(list) do
        st.mru[#st.mru + 1] = w.address
      end
    end
    seed_mru()

    local function snapshot_stack()
      local wins = hl.get_windows({ mapped = true }) or {}
      local live = {}
      local extras = {}
      for _, w in ipairs(wins) do
        if is_eligible(w) then
          live[w.address] = w
        end
      end
      local active = hl.get_active_window()
      if active and is_eligible(active) then
        promote(active.address)
      end

      local out = {}
      local added = {}
      for _, addr in ipairs(st.mru) do
        if live[addr] and not added[addr] then
          out[#out + 1] = addr
          added[addr] = true
        end
      end
      for addr, w in pairs(live) do
        if not added[addr] then
          extras[#extras + 1] = w
        end
      end
      table.sort(extras, function(a, b)
        return (a.focus_history_id or 999999) < (b.focus_history_id or 999999)
      end)
      for _, w in ipairs(extras) do
        out[#out + 1] = w.address
      end
      return out
    end

    local function focus_addr(addr)
      if not addr then return end
      hl.dispatch(hl.dsp.focus({ window = "address:" .. addr }))
      hl.dispatch(hl.dsp.window.bring_to_top())
    end

    local function finish(commit)
      if not st.holding then return end
      local target = commit and st.stack[st.idx] or st.stack[1]
      st.holding = false
      st.down = {}
      if st.has_submap and hl.get_current_submap() == "mru-alttab" then
        hl.dispatch(hl.dsp.submap("reset"))
      end
      if not commit and target then
        focus_addr(target)
      end
      if target then
        promote(target)
      end
      st.stack = {}
      st.idx = 1
    end

    local function alt_still_down()
      for _ in pairs(st.down) do return true end
      local ok_l, dl = pcall(hl.is_key_down, 64)
      local ok_r, dr = pcall(hl.is_key_down, 108)
      return (ok_l and dl) or (ok_r and dr)
    end

    local function step(delta)
      if not st.holding then
        local stack = snapshot_stack()
        if #stack < 2 then return end
        st.stack = stack
        st.idx = 1
        st.holding = true
        if st.has_submap and hl.get_current_submap() ~= "mru-alttab" then
          hl.dispatch(hl.dsp.submap("mru-alttab"))
        end
      end
      local n = #st.stack
      if n < 2 then
        finish(true)
        return
      end
      st.idx = ((st.idx - 1 + delta) % n) + 1
      focus_addr(st.stack[st.idx])
      if not alt_still_down() then
        finish(true)
      end
    end

    hl.on("window.active", function(w)
      if not st.holding and w and is_eligible(w) then
        promote(w.address)
      end
    end)

    hl.on("window.close", function(w)
      if w and w.address then remove_addr(w.address) end
    end)

    hl.on("input.keyboard.key", function(keycode, _, keystate)
      if ALT_KEYS[keycode] then
        st.down[keycode] = keystate ~= 0 or nil
        if keystate == 0 and st.holding and not alt_still_down() then
          finish(true)
        end
      end
    end)

    -- Unbind Omarchy's default Alt+Tab bindings first (must happen before defining
    -- the submap, because hl.unbind clears matching keys across submaps).
    hl.unbind("ALT + TAB")
    hl.unbind("ALT + SHIFT + TAB")
    o.bind("ALT + TAB", "Switch to recent window (MRU)", function() step(1) end)
    o.bind("ALT + SHIFT + TAB", "Switch to previous recent window (MRU)", function() step(-1) end)

    local function bind_submap_keys()
      hl.bind("ALT + TAB", function() step(1) end, { repeating = true, description = "MRU Alt+Tab: next recent window" })
      hl.bind("ALT + SHIFT + TAB", function() step(-1) end, { repeating = true, description = "MRU Alt+Tab: previous recent window" })
      hl.bind("ALT + ESCAPE", function() finish(false) end, { description = "MRU Alt+Tab: cancel" })
      hl.bind("ESCAPE", function() finish(false) end, { description = "MRU Alt+Tab: cancel" })
    end

    st.has_submap = pcall(hl.define_submap, "mru-alttab", bind_submap_keys)
  end
end
-- fathom: end.

-- When OmaControl is installed, let it own display rules without fighting the
-- built-in monitor panel.
do
  local oc = (os.getenv("HOME") or "") .. "/.config/omarchy/plugins/io.github.twiking.omacontrol/manifest.json"
  local f = io.open(oc, "r")
  if f then
    f:close()
    omarchy_monitor_panel_settings = false
  end
end
