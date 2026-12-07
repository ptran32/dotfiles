local colors = require("colors")
local settings = require("settings")

local front_app = sbar.add("item", "front_app", {
	display = "active",
	icon = { drawing = false },
	label = {
		font = {
			style = settings.font.style_map["Semibold"],
			size = 11.0,
		},
		color = colors.sora.steel,
		max_chars = 22,
		padding_left = 8,
		padding_right = 8,
	},
	background = {
		color = colors.with_alpha(colors.bg1, 0.55),
		border_color = colors.bg2,
		border_width = 1,
		corner_radius = 8,
	},
	padding_left = 2,
	padding_right = 8,
	updates = true,
})

front_app:subscribe("front_app_switched", function(env)
	front_app:set({ label = { string = env.INFO } })
end)

front_app:subscribe("mouse.clicked", function(env)
	sbar.trigger("swap_menus_and_spaces")
end)
