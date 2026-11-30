-- 2px ink borders, hard offset shadows, no blur and no transparency
-- returns the gap sizes so utilities.lua can put them back after toggling gaps off
local look = { gaps_in = 6, gaps_out = 14 }

hl.config({
	general = {
		gaps_in = look.gaps_in,
		gaps_out = look.gaps_out,
		border_size = 2,
		col = {
			active_border = "rgb(1b1a19)",
			inactive_border = "rgba(1b1a1980)",
		},
		layout = "dwindle",
		resize_on_border = false,
		allow_tearing = false,
	},

	decoration = {
		rounding = 10,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		blur = {
			enabled = false,
		},
		-- sharp plus offset draws a solid block behind each window instead of a soft glow
		shadow = {
			enabled = true,
			sharp = true,
			range = 0,
			offset = { 6, 6 },
			color = "rgb(1b1a19)",
			color_inactive = "rgba(1b1a1966)",
		},
	},

	group = {
		col = {
			border_active = "rgb(1b1a19)",
			border_inactive = "rgba(1b1a1980)",
		},
		groupbar = {
			font_family = "Maple Mono NF",
			font_size = 11,
			height = 20,
			indicator_height = 0,
			gradients = true,
			rounding = 6,
			gradient_rounding = 6,
			text_color = "rgb(1b1a19)",
			col = {
				active = "rgb(d6b8ee)",
				inactive = "rgb(e6dacb)",
			},
		},
	},

	misc = {
		-- keybind resizes and moves glide instead of jumping
		animate_manual_resizes = true,
	},

	animations = {
		enabled = true,
	},
})

hl.curve("snap", { type = "bezier", points = { { 0.2, 1.15 }, { 0.3, 1 } } }) -- slight overshoot so new windows pop in
hl.curve("glide", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } }) -- fast start and soft landing with no bounce

hl.animation({ leaf = "windows", enabled = true, speed = 3, bezier = "snap", style = "popin 90%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "glide" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "default" })
hl.animation({ leaf = "layers", enabled = true, speed = 2, bezier = "default", style = "fade" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 7.5, bezier = "snap", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 5, bezier = "snap", style = "slidevert" })

return look
