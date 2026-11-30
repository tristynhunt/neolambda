hl.config({
	input = {
		kb_layout = "us",
		repeat_rate = 40,
		repeat_delay = 600,
		numlock_by_default = true,
		follow_mouse = 1,
		-- focus only moves when the mouse crosses into another window
		-- so new windows keep focus even if the cursor was sitting over the old one
		mouse_refocus = false,
		scroll_factor = 0.4,
		touchpad = {
			scroll_factor = 0.4,
		},
	},
})

-- nicer scrolling in terminals
hl.window_rule({
	name = "terminal-scroll",
	match = { class = "(Alacritty|kitty|foot)" },
	scroll_touchpad = 1.5,
})
