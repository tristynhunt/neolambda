-- neolambda hyprland, lua config so it needs 0.56 or newer
-- each part lives in its own module, require("binds.apps") loads binds/apps.lua

require("envs")
require("host")
require("input")
require("looknfeel")
require("rules")
require("autostart")
require("binds.tiling")
require("binds.clipboard")
require("binds.apps")
require("binds.utilities")
require("binds.media")

hl.config({
    misc = {
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        focus_on_activate = true,
        key_press_enables_dpms = true,
        mouse_move_enables_dpms = true,
    },
    dwindle = {
        preserve_split = true,
        force_split = 2,
    },
    cursor = {
        hide_on_key_press = true,
    },
    binds = {
        hide_special_on_workspace_change = true,
    },
    xwayland = {
        force_zero_scaling = true,
    },
    ecosystem = {
        no_update_news = true,
    },
})
