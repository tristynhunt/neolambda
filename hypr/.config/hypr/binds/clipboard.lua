local bind = require("binds.helpers").bind

-- copy and paste that works in terminals too
bind("SUPER + C", hl.dsp.send_shortcut({ mods = "CTRL", key = "Insert" }), "Universal copy")
bind("SUPER + V", hl.dsp.send_shortcut({ mods = "SHIFT", key = "Insert" }), "Universal paste")
bind("SUPER + X", hl.dsp.send_shortcut({ mods = "CTRL", key = "X" }), "Universal cut")
bind("SUPER + CTRL + V", hl.dsp.exec_cmd("qs ipc call launcher clipboard"), "Clipboard history")
