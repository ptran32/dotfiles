local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local battery = sbar.add("item", "widgets.battery", {
	position = "right",
	icon = {
		string = icons.battery._100,
		color = colors.sora.sage,
		padding_left = 6,
		font = {
			style = settings.font.style_map["Bold"],
			size = 13.0,
		},
	},
	label = {
		string = "??%",
		color = colors.white,
		padding_right = 6,
		font = {
			family = settings.font.numbers,
			style = settings.font.style_map["Bold"],
			size = 12.0,
		},
	},
	update_freq = 60,
	padding_left = 1,
	padding_right = 1,
	background = {
		color = colors.bar.bg,
		border_width = 1,
	},
})

sbar.add("bracket", "widgets.battery.bracket", { battery.name }, {
	background = {
		color = colors.transparent,
		height = 24,
		border_width = 1,
		border_color = colors.bg2,
	},
})

sbar.add("item", "widgets.battery.padding", {
	position = "right",
	width = settings.group_paddings,
})

local function battery_style(pct, charging)
	local icon = icons.battery._0
	if charging then
		icon = icons.battery.charging
	elseif pct >= 90 then
		icon = icons.battery._100
	elseif pct >= 60 then
		icon = icons.battery._75
	elseif pct >= 35 then
		icon = icons.battery._50
	elseif pct >= 15 then
		icon = icons.battery._25
	end

	local color = colors.sora.sage
	if pct < 20 then
		color = colors.red
	elseif pct < 40 then
		color = colors.sora.peach
	elseif pct < 60 then
		color = colors.sora.gold
	end

	if charging then
		color = colors.sora.cyan
	end

	return icon, color
end

local function update_battery()
	sbar.exec("pmset -g batt", function(result)
		local pct_str, status = result:match("(%d+)%%;%s*([%a]+)")
		local pct = tonumber(pct_str)
		if pct == nil then
			return
		end

		local charging = status == "charging" or status == "charged"
		local icon, color = battery_style(pct, charging)

		battery:set({
			icon = { string = icon, color = color },
			label = { string = string.format("%d%%", pct), color = color },
		})
	end)
end

battery:subscribe({ "forced", "routine", "system_woke" }, update_battery)
update_battery()
