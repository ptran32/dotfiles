local colors = require("colors")

-- Equivalent to the --bar domain
sbar.bar({
	topmost = "window",
	height = 36,
	color = colors.bar.bg,
	padding_right = 10,
	padding_left = 6,
	corner_radius = 12,
	margin = 12,
	y_offset = 8,
	shadow = true,
	blur_radius = 0,
	-- border_width = 3,
	-- border_color = colors.gruv.cream,
})
