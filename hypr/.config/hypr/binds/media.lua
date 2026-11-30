local bind = require("binds.helpers").bind

local held = { locked = true, repeating = true }   -- works on the lock screen and repeats while held
local locked = { locked = true }

bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), "Volume up", held)
bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), "Volume down", held)
bind("ALT + XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 1%+"), "Volume up 1%", held)
bind("ALT + XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-"), "Volume down 1%", held)
bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+ && qs ipc call osd brightness"), "Brightness up", held)
bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%- && qs ipc call osd brightness"), "Brightness down", held)
bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), "Mute", locked)
bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"), "Mute microphone", locked)
bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), "Play/pause", locked)
bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), "Play/pause", locked)
bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), "Next track", locked)
bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), "Previous track", locked)
bind("SUPER + XF86AudioMute", hl.dsp.exec_cmd("audio-output-switch"), "Switch audio output", locked)
