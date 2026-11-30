hl.window_rule({
	name = "suppress-maximize",
	match = { class = ".*" },
	suppress_event = "maximize",
})

hl.window_rule({
	name = "fix-xwayland-drags",
	match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
	no_focus = true,
})

hl.window_rule({ name = "steam-tiled", match = { class = "^(steam|steamwebhelper)$" }, tile = true })

-- the super ctrl a b w t tuis open centred and floating
hl.window_rule({ name = "floating-tools", match = { class = "^(tui-float)$" }, float = true, center = true })
hl.window_rule({ name = "tui-size", match = { class = "^(tui-float)$" }, size = { 960, 620 } })

-- superfile floats in the middle sized to the screen
hl.window_rule({
	name = "superfile-float",
	match = { class = "^(superfile)$" },
	float = true,
	center = true,
	size = "monitor_w*0.7 monitor_h*0.75",
})

-- the quickshell calculator floats in the middle too
hl.window_rule({
	name = "calculator",
	match = { class = "^(org.quickshell)$", title = "^(Calculator)$" },
	float = true,
	center = true,
	size = { 460, 640 },
})
