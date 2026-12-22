local theme = require("config.theme")

hl.config({
	general = {
		gaps_in = 6,
		gaps_out = 12,

		border_size = 1,

		col = {
			active_border = "rgba(" .. theme.accent .. "ff)",
			inactive_border = "rgba(" .. theme.border .. "99)",
		},
	},

	animations = {
		enabled = true,
	},

	decoration = {
		inactive_opacity = 0.9,

		rounding = 10,

		shadow = {
			enabled = true,
			range = 16,
			render_power = 3,
			color = "rgba(" .. theme.shadow .. "88)",
		},

		blur = {
			enabled = true,
			size = 3,
			passes = 2,
		},
	},

	xwayland = {
		force_zero_scaling = true,
	},

	misc = {
		disable_hyprland_logo = true,

		-- any key or mouse movement brings a switched-off screen back
		key_press_enables_dpms = true,
		mouse_move_enables_dpms = true,

		force_default_wallpaper = false,
	},

	ecosystem = {
		no_update_news = true,
		no_donation_nag = true,
	},
})

hl.layer_rule({
	name = "blur-menu",
	match = { namespace = "^menu$" },
	blur = true,
	ignore_alpha = 0.3,
})
