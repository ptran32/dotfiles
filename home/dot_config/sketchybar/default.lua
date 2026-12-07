local settings = require("settings")
local colors = require("colors")

local icon_font = {
	style = settings.font.style_map["Bold"],
	size = 14.0,
}

-- Leave the icon family unset by default so SF Symbols glyphs can resolve via
-- the system fallback chain. Nerd Font setups can opt in with settings.font.icons.
if settings.font.icons then
	icon_font.family = settings.font.icons
end

-- Equivalent to the --default domain
sbar.default({
	updates = "when_shown",
	icon = {
		font = icon_font,
		color = colors.white,
		padding_left = settings.paddings,
		padding_right = settings.paddings,
		background = { image = { corner_radius = 8 } },
	},
	label = {
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
		color = colors.sora.cyan,
		padding_left = settings.paddings,
		padding_right = settings.paddings,
	},
	background = {
		height = 24,
		corner_radius = 8,
		border_width = 1,
		border_color = colors.bg2,
		image = {
			corner_radius = 8,
		},
	},
	popup = {
		background = {
			border_width = 1,
			corner_radius = 9,
			border_color = colors.popup.border,
			color = colors.popup.bg,
			shadow = { drawing = true },
		},
		blur_radius = 50,
	},
	padding_left = 4,
	padding_right = 4,
	scroll_texts = true,
})
