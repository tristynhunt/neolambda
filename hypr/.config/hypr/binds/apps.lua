local bind = require("binds.helpers").bind

-- focus a window whose class or title matches the pattern, otherwise run cmd
-- cmd falls back to the pattern itself
local function launch_or_focus(pattern, cmd)
    return function()
        local p = pattern:lower()
        for _, w in ipairs(hl.get_windows()) do
            if (w.class or ""):lower():find(p) or (w.title or ""):lower():find(p) then
                hl.dispatch(hl.dsp.focus({ window = w }))
                return
            end
        end
        hl.dispatch(hl.dsp.exec_cmd(cmd or pattern))
    end
end

bind("SUPER + RETURN", hl.dsp.exec_cmd('kitty -d "$(term-cwd)"'), "Terminal")
bind("SUPER + ALT + RETURN", hl.dsp.exec_cmd('kitty -d "$(term-cwd)" tmux new -A -s main'), "Tmux")
bind("SUPER + SHIFT + RETURN", hl.dsp.exec_cmd("launch-browser"), "Browser")
bind("SUPER + SHIFT + B", hl.dsp.exec_cmd("launch-browser"), "Browser")
bind("SUPER + SHIFT + ALT + B", hl.dsp.exec_cmd("launch-browser --private"), "Browser (private)")
bind("SUPER + SHIFT + F", hl.dsp.exec_cmd("kitty --class superfile -e spf"), "File manager")
bind("SUPER + CTRL + F", hl.dsp.exec_cmd('kitty --class superfile -e spf "$(term-cwd)"'), "File manager (cwd)")
bind("SUPER + SHIFT + M", launch_or_focus("spotify"), "Music")
bind("SUPER + SHIFT + N", hl.dsp.exec_cmd("kitty -e nvim"), "Editor")
bind("SUPER + SHIFT + O", launch_or_focus("^obsidian$", "obsidian"), "Obsidian")

-- web apps, opened in chromium if you have it or a normal tab if not
bind("SUPER + SHIFT + Y", hl.dsp.exec_cmd("launch-webapp https://youtube.com/"), "YouTube")
