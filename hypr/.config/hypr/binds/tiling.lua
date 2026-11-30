-- window, workspace and group binds
local h = require("binds.helpers")
local bind, notify = h.bind, h.notify

local function close_all()
    for _, w in ipairs(hl.get_windows()) do
        hl.dispatch(hl.dsp.window.close({ window = w }))
    end
    hl.dispatch(hl.dsp.focus({ workspace = 1 }))
end

-- float, pin and centre the window at 70 by 75 percent of the monitor, again puts it back
local function pop_window()
    local w = hl.get_active_window()
    if not w then
        return
    end
    if w.pinned then
        hl.dispatch(hl.dsp.window.pin({ window = w, action = "off" }))
        hl.dispatch(hl.dsp.window.float({ window = w, action = "off" }))
        return
    end
    local m = w.monitor or hl.get_active_monitor()
    hl.dispatch(hl.dsp.window.float({ window = w, action = "on" }))
    hl.dispatch(hl.dsp.window.resize({
        window = w,
        x = math.floor(m.width / m.scale * 0.70),
        y = math.floor(m.height / m.scale * 0.75),
    }))
    hl.dispatch(hl.dsp.window.center({ window = w }))
    hl.dispatch(hl.dsp.window.pin({ window = w, action = "on" }))
    hl.dispatch(hl.dsp.window.alter_zorder({ window = w, mode = "top" }))
end

-- dwindle or scrolling for the current workspace
local function toggle_layout()
    local ws = hl.get_active_workspace()
    if not ws then
        return
    end
    local new = ws.tiled_layout == "dwindle" and "scrolling" or "dwindle"
    hl.workspace_rule({ workspace = tostring(ws.id), layout = new })
    notify("Layout: " .. new)
end

-- steps the focused monitor through common scales until the next reload
local scales = { 1, 1.25, 1.6, 2 }
local function cycle_scale(step)
    return function()
        local m = hl.get_active_monitor()
        if not m then
            return
        end
        local nearest, best = 1, math.huge
        for i, s in ipairs(scales) do
            if math.abs(s - m.scale) < best then
                nearest, best = i, math.abs(s - m.scale)
            end
        end
        local new = scales[(nearest - 1 + step) % #scales + 1]
        hl.monitor({
            output = m.name,
            mode = string.format("%dx%d@%.3f", m.width, m.height, m.refresh_rate),
            position = string.format("%dx%d", m.x, m.y),
            scale = new,
        })
        notify("Display scale " .. new .. "x")
    end
end

-- close windows
bind("SUPER + W", hl.dsp.window.close(), "Close window")
bind("CTRL + ALT + DELETE", close_all, "Close all windows")

-- tiling
bind("SUPER + J", hl.dsp.layout("togglesplit"), "Toggle window split")
bind("SUPER + P", hl.dsp.window.pseudo(), "Pseudo window")
bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }), "Toggle window floating/tiling")
bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }), "Full screen")
bind("SUPER + ALT + SHIFT + F", hl.dsp.window.fullscreen_state({ internal = 0, client = 2, action = "toggle" }), "Tiled full screen")
bind("SUPER + ALT + F", hl.dsp.window.fullscreen({ mode = "maximized" }), "Full width")
bind("SUPER + O", pop_window, "Pop window out (float & pin)")
bind("SUPER + L", toggle_layout, "Toggle workspace layout")

-- arrow keys focus, swap, move workspaces between monitors and move into groups
for _, d in ipairs({ { "LEFT", "left", "l" }, { "RIGHT", "right", "r" }, { "UP", "up", "u" }, { "DOWN", "down", "d" } }) do
    local key, dir, short = d[1], d[2], d[3]
    bind("SUPER + " .. key, hl.dsp.focus({ direction = dir }), "Focus on " .. dir .. " window")
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.swap({ direction = dir }), "Swap window " .. dir)
    bind("SUPER + SHIFT + ALT + " .. key, hl.dsp.workspace.move({ monitor = short }), "Move workspace to " .. dir .. " monitor")
    bind("SUPER + ALT + " .. key, hl.dsp.window.move({ into_group = dir }), "Move window to group " .. dir)
end

-- workspaces 1 to 10 on the number row, by keycode so any layout works
for i = 1, 10 do
    local key = "code:" .. (9 + i)
    bind("SUPER + " .. key, hl.dsp.focus({ workspace = i }), "Switch to workspace " .. i)
    bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = true }), "Move window to workspace " .. i)
    bind("SUPER + SHIFT + ALT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }), "Move window silently to workspace " .. i)
end

-- scratchpad
bind("SUPER + S", hl.dsp.workspace.toggle_special("scratchpad"), "Toggle scratchpad")
bind("SUPER + ALT + S", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }), "Move window to scratchpad")

-- tab between workspaces
bind("SUPER + TAB", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
bind("SUPER + SHIFT + TAB", hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
bind("SUPER + CTRL + TAB", hl.dsp.focus({ workspace = "previous" }), "Former workspace")

-- cycle windows on this workspace and raise each one
bind("ALT + TAB", function()
    hl.dispatch(hl.dsp.window.cycle_next())
    hl.dispatch(hl.dsp.window.bring_to_top())
end, "Focus on next window")
bind("ALT + SHIFT + TAB", function()
    hl.dispatch(hl.dsp.window.cycle_next({ next = false }))
    hl.dispatch(hl.dsp.window.bring_to_top())
end, "Focus on previous window")

-- cycle monitors
bind("CTRL + ALT + TAB", hl.dsp.focus({ monitor = "+1" }), "Focus on next monitor")
bind("CTRL + ALT + SHIFT + TAB", hl.dsp.focus({ monitor = "-1" }), "Focus on previous monitor")

-- resize with - and = (keycodes 20 and 21)
bind("SUPER + code:20", hl.dsp.window.resize({ x = -100, y = 0, relative = true }), "Expand window left")
bind("SUPER + code:21", hl.dsp.window.resize({ x = 100, y = 0, relative = true }), "Shrink window left")
bind("SUPER + SHIFT + code:20", hl.dsp.window.resize({ x = 0, y = -100, relative = true }), "Shrink window up")
bind("SUPER + SHIFT + code:21", hl.dsp.window.resize({ x = 0, y = 100, relative = true }), "Expand window down")

-- mouse scrolls workspaces, drag moves and right drag resizes
bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Scroll active workspace forward")
bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }), "Scroll active workspace backward")
bind("SUPER + mouse:272", hl.dsp.window.drag(), "Move window", { mouse = true })
bind("SUPER + mouse:273", hl.dsp.window.resize(), "Resize window", { mouse = true })

-- groups
bind("SUPER + G", hl.dsp.group.toggle(), "Toggle window grouping")
bind("SUPER + ALT + G", hl.dsp.window.move({ out_of_group = true }), "Move active window out of group")
bind("SUPER + ALT + TAB", hl.dsp.group.next(), "Next window in group")
bind("SUPER + ALT + SHIFT + TAB", hl.dsp.group.prev(), "Previous window in group")
bind("SUPER + CTRL + LEFT", hl.dsp.group.prev(), "Move grouped window focus left")
bind("SUPER + CTRL + RIGHT", hl.dsp.group.next(), "Move grouped window focus right")
bind("SUPER + ALT + mouse_down", hl.dsp.group.next(), "Next window in group")
bind("SUPER + ALT + mouse_up", hl.dsp.group.prev(), "Previous window in group")
for i = 1, 5 do
    bind("SUPER + ALT + code:" .. (9 + i), hl.dsp.group.active({ index = i }), "Switch to group window " .. i)
end

-- monitor scale with / (keycode 61)
bind("SUPER + code:61", cycle_scale(1), "Cycle monitor scaling")
bind("SUPER + ALT + code:61", cycle_scale(-1), "Cycle monitor scaling backwards")
