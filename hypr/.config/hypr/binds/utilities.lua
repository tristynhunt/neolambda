local h = require("binds.helpers")
local bind, notify = h.bind, h.notify
local look = require("looknfeel")

local function run(cmd)
    return hl.dsp.exec_cmd(cmd)
end

-- drops gaps and shadows for a dense layout, again brings them back
local gaps_off = false
local function toggle_gaps()
    gaps_off = not gaps_off
    hl.config({
        general = {
            gaps_in = gaps_off and 0 or look.gaps_in,
            gaps_out = gaps_off and 0 or look.gaps_out,
        },
        decoration = { shadow = { enabled = not gaps_off } },
    })
end

-- keeps a lone window square instead of stretching it across the screen
local square = false
local function toggle_aspect()
    square = not square
    hl.config({ layout = { single_window_aspect_ratio = square and { 1, 1 } or { 0, 0 } } })
    notify(square and "Single window: square" or "Single window: full width")
end

local function zoom(factor)
    return function()
        local current = tonumber(hl.get_config("cursor.zoom_factor")) or 1
        hl.config({ cursor = { zoom_factor = factor or current + 1 } })
    end
end

-- quickshell menus
bind("SUPER + SPACE", run("qs ipc call launcher toggle"), "Launch apps")
bind("SUPER + K", run("qs ipc call launcher keys"), "Show key bindings")
bind("SUPER + ESCAPE", run("qs ipc call power toggle"), "Power menu")
-- on laptops logind leaves the power key to hyprland, install.sh sets that up
bind("XF86PowerOff", run("qs ipc call power modes"), "Power mode picker")
bind("XF86Calculator", run("qs ipc call calc toggle"), "Calculator")
bind("SUPER + ALT + SPACE", run("qs ipc call panel toggle"), "Control panel")
bind("SUPER + CTRL + SPACE", run("qs ipc call widgets toggle"), "Toggle desktop widgets")
bind("SUPER + CTRL + E", run("qs ipc call launcher emoji"), "Emoji picker")

-- look
bind("SUPER + SHIFT + SPACE", run("qs ipc call bar toggle"), "Toggle top bar")
bind("SUPER + SHIFT + BACKSPACE", toggle_gaps, "Toggle window gaps")
bind("SUPER + CTRL + BACKSPACE", toggle_aspect, "Toggle single-window square aspect")

-- notifications
bind("SUPER + COMMA", run("qs ipc call notifs dismiss"), "Dismiss last notification")
bind("SUPER + SHIFT + COMMA", run("qs ipc call notifs dismissAll"), "Dismiss all notifications")
bind("SUPER + CTRL + COMMA", run("qs ipc call notifs dnd"), "Toggle do not disturb")
bind("SUPER + ALT + COMMA", run("qs ipc call notifs invoke"), "Invoke last notification")
bind("SUPER + SHIFT + ALT + COMMA", run("qs ipc call notifs restore"), "Restore last notification")

-- toggles
bind("SUPER + CTRL + I", run("toggle-idle"), "Toggle screensaver and idle")
bind("SUPER + CTRL + N", run("toggle-nightlight"), "Toggle nightlight")
bind("SUPER + CTRL + S", run("toggle-screens"), "Toggle monitors on/off")
bind("SUPER + CTRL + L", run("pidof hyprlock || hyprlock"), "Lock system")

-- screenshots and recording, super + ` since not every keyboard has print
bind("SUPER + GRAVE", run("screenshot region"), "Screenshot of region")
bind("SUPER + SHIFT + GRAVE", run("screenshot window"), "Screenshot of window")
bind("SUPER + CTRL + GRAVE", run("screenshot output"), "Screenshot of display")
bind("SUPER + ALT + GRAVE", run("screenrecord region"), "Screen record a region")
bind("SUPER + CTRL + ALT + GRAVE", run("screenrecord output"), "Screen record display")
bind("SUPER + CTRL + SHIFT + GRAVE", run("ocr"), "Copy text from screen")
bind("SUPER + SHIFT + X", run("pkill hyprpicker || hyprpicker -a"), "Color picker")

-- little control panels as floating tuis
bind("SUPER + CTRL + A", run("kitty --class tui-float -e wiremix"), "Audio controls")
bind("SUPER + CTRL + B", run("kitty --class tui-float -e bluetui"), "Bluetooth controls")
bind("SUPER + CTRL + W", run("kitty --class tui-float -e wifi-tui"), "Wifi controls")
bind("SUPER + CTRL + T", run("kitty --class tui-float -e btop"), "Activity")

-- zoom
bind("SUPER + CTRL + Z", zoom(), "Zoom in")
bind("SUPER + CTRL + ALT + Z", zoom(1), "Reset zoom")
