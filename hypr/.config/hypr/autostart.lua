-- runs once when hyprland starts, not on reload
-- apps only one machine should open can go in that machines hosts/<hostname>.lua instead
hl.on("hyprland.start", function()
	-- no uwsm here so hand the session env to portals and user services
	hl.exec_cmd("dbus-update-activation-environment --systemd --all")
	hl.exec_cmd("hyprlock") -- its made for autologin so lock first
	hl.exec_cmd("qs") -- quickshell does the bar, wallpaper, menus and notifications
	hl.exec_cmd("start-idle") -- hypridle with this machines config, laptops also lock and sleep
	hl.exec_cmd("hyprsunset")
	hl.exec_cmd("systemctl --user start hyprpolkitagent")
	hl.exec_cmd("wl-paste --watch cliphist store")
end)
