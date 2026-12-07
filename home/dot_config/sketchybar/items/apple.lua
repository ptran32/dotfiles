local colors = require("colors")
local icons = require("icons")

-- Padding item required because of bracket
sbar.add("item", { width = 3 })

local apple = sbar.add("item", {
	icon = {
		font = { size = 17.0 },
		string = icons.apple,
		padding_right = 10,
		padding_left = 6,
		color = colors.sora.cyan,
	},
	label = { drawing = false },
	padding_left = 1,
	padding_right = 1,
	click_script = "$CONFIG_DIR/helpers/menus/bin/menus -s 0",
})

sbar.add("bracket", { apple.name }, {
	background = {
		color = colors.with_alpha(colors.bg1, 0.55),
		height = 24,
		corner_radius = 8,
		border_width = 1,
		border_color = colors.bg2,
	},
})

-- Padding item required because of bracket
sbar.add("item", { width = 5 })
