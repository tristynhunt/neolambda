-- example host file, copy it to hosts/<your hostname>.lua and change what you need
-- host.lua loads it based on /etc/hostname, run hyprctl monitors to see your outputs and modes

-- nvidia needs these
-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("NVD_BACKEND", "direct")

-- two monitors side by side, positions are in scaled pixels
-- hl.monitor({ output = "DP-1", mode = "1920x1080@165", position = "0x0", scale = 1.25 })
-- hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@75", position = "1536x0", scale = 1.25 })

-- pin workspaces to a monitor
-- hl.workspace_rule({ workspace = "1", monitor = "DP-1" })

-- touchpad tweaks for laptops
-- hl.config({ input = { touchpad = { natural_scroll = true, clickfinger_behavior = true } } })

-- desktop widgets size and which screen they go on
-- hl.env("NEO_WIDGET_SCALE", "0.9")
-- hl.env("NEO_WIDGET_SCREEN", "DP-1")

-- apps to open on this machine only
-- hl.on("hyprland.start", function()
-- 	hl.exec_cmd("spotify")
-- end)

-- anything else gets its preferred mode
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
