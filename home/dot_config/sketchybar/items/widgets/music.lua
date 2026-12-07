local colors = require("colors")
local icons = require("icons")
local settings = require("settings")

local music_next_button = sbar.add("item", "widgets.music.next", {
	position = "right",
	width = 18,
	icon = {
		string = icons.media.forward,
		align = "center",
		color = colors.grey,
		font = {
			family = settings.font.icons,
			style = settings.font.style_map["Bold"],
			size = 10.0,
		},
		padding_left = 0,
		padding_right = 0,
	},
	padding_left = 1,
	padding_right = 1,
	background = {
		color = colors.with_alpha(colors.bg1, 0.55),
		border_color = colors.bg2,
		border_width = 1,
		height = 18,
	},
	drawing = false,
})

local music_button = sbar.add("item", "widgets.music.button", {
	position = "right",
	width = 20,
	icon = {
		string = icons.media.play,
		align = "center",
		color = colors.sora.purple,
		font = {
			family = settings.font.icons,
			style = settings.font.style_map["Bold"],
			size = 11.0,
		},
		padding_left = 0,
		padding_right = 0,
	},
	padding_left = 1,
	padding_right = 3,
	background = {
		color = colors.with_alpha(colors.bg1, 0.55),
		border_color = colors.bg2,
		border_width = 1,
		height = 18,
	},
	drawing = false,
})

local music_previous_button = sbar.add("item", "widgets.music.previous", {
	position = "right",
	width = 18,
	icon = {
		string = icons.media.back,
		align = "center",
		color = colors.grey,
		font = {
			family = settings.font.icons,
			style = settings.font.style_map["Bold"],
			size = 10.0,
		},
		padding_left = 0,
		padding_right = 0,
	},
	padding_left = 1,
	padding_right = 1,
	background = {
		color = colors.with_alpha(colors.bg1, 0.55),
		border_color = colors.bg2,
		border_width = 1,
		height = 18,
	},
	drawing = false,
})

local music = sbar.add("item", "widgets.music", {
	position = "right",
	icon = { drawing = false },
	label = {
		string = "",
		color = colors.sora.steel,
		font = {
			family = settings.font.text,
			style = settings.font.style_map["Semibold"],
			size = 12.0,
		},
		max_chars = 34,
		scroll_duration = 360,
		padding_left = 6,
		padding_right = 5,
	},
	scroll_texts = true,
	padding_left = 0,
	padding_right = 0,
	drawing = false,
})

sbar.add("bracket", "widgets.music.bracket", {
	music_next_button.name,
	music_button.name,
	music_previous_button.name,
	music.name,
}, {
	background = {
		color = colors.bar.bg,
		border_width = 1,
	},
})

sbar.add("item", "widgets.music.padding", {
	position = "right",
	width = settings.group_paddings + 4,
})

local poller = sbar.add("item", {
	drawing = false,
	update_freq = 3,
	updates = true,
})

local browser_fallback_app = nil
local spotify_fallback = false
local current_title = nil
local current_is_playing = nil

local function set_music_state(is_playing, title)
	current_title = title
	current_is_playing = is_playing
	music:set({
		drawing = true,
		label = { string = title },
	})
	music_button:set({
		drawing = true,
		icon = {
			string = is_playing and icons.media.pause or icons.media.play,
			color = is_playing and colors.sora.purple or colors.grey,
		},
	})
	music_previous_button:set({ drawing = true })
	music_next_button:set({ drawing = true })
end

local function hide_music()
	browser_fallback_app = nil
	spotify_fallback = false
	music:set({ drawing = false })
	music_button:set({ drawing = false })
	music_previous_button:set({ drawing = false })
	music_next_button:set({ drawing = false })
end

local function update_from_browser_title(title, app_name)
	local normalized = title:gsub("%s*%- Brave Browser$", "")
		:gsub("%s*%- Google Chrome$", "")
		:gsub("%s*%- Google Chrome Canary$", "")
		:gsub("^%s*%(%d+%)%s*", "")

	local patterns = {
		"YouTube",
		"YouTube Music",
		"Spotify",
		"SoundCloud",
		"Bandcamp",
		"Apple Music",
		"Music",
	}

	for _, pattern in ipairs(patterns) do
		if normalized:find(pattern, 1, true) then
			browser_fallback_app = app_name
			spotify_fallback = false
			set_music_state(true, normalized)
			return true
		end
	end

	return false
end

local function query_spotify_fallback(callback)
	sbar.exec(
		[[osascript -e 'try' -e 'tell application "Spotify" to if it is running then return artist of current track & linefeed & name of current track & linefeed & (player state as string)' -e 'end try']],
		function(result)
			local lines = {}
			for line in result:gmatch("[^\r\n]+") do
				table.insert(lines, line)
			end

			local artist = lines[1] or ""
			local title = lines[2] or ""
			local state = lines[3] or ""

			if title ~= "" and state ~= "" and state ~= "stopped" then
				browser_fallback_app = nil
				spotify_fallback = true

				local display_title = title
				if artist ~= "" then
					display_title = artist .. " - " .. title
				end

				set_music_state(state == "playing", display_title)
				callback(true)
				return
			end

			callback(false)
		end
	)
end

local function query_browser_fallback(callback)
	sbar.exec(
		[[osascript -e 'try' -e 'tell application "Brave Browser" to if it is running then return title of active tab of front window' -e 'end try']],
		function(brave_title)
			local title = brave_title:gsub("%s+$", "")
			if title ~= "" and title ~= "missing value" and update_from_browser_title(title, "Brave Browser") then
				callback(true)
				return
			end

			sbar.exec(
				[[osascript -e 'try' -e 'tell application "Google Chrome" to if it is running then return title of active tab of front window' -e 'end try']],
				function(chrome_title)
					local chrome = chrome_title:gsub("%s+$", "")
					if chrome ~= "" and chrome ~= "missing value" and update_from_browser_title(chrome, "Google Chrome") then
						callback(true)
						return
					end

					callback(false)
				end
			)
		end
	)
end

poller:subscribe({ "routine", "forced" }, function(_)
	sbar.exec("nowplaying-cli get title artist playbackRate", function(result)
		local lines = {}
		for line in result:gmatch("[^\r\n]+") do
			table.insert(lines, line)
		end

		local title = lines[1] or "null"
		local artist = lines[2] or "null"
		local rate = lines[3] or "0"

		if title ~= "null" and (rate == "1" or rate == "0") then
			browser_fallback_app = nil
			spotify_fallback = false
			local is_playing = (rate == "1")
			local display_title = title
			if artist ~= "null" and artist ~= "" then
				display_title = artist .. " - " .. title
			end

			set_music_state(is_playing, display_title)
		else
			query_spotify_fallback(function(found_spotify)
				if found_spotify then
					return
				end

				query_browser_fallback(function(found)
					if not found then
						hide_music()
					end
				end)
			end)
		end
	end)
end)

local function toggle_browser_playback()
	if browser_fallback_app == nil then
		return
	end

	sbar.exec(
		'/usr/bin/osascript -e \'try\' -e \'tell application "' .. browser_fallback_app .. '" to activate\' -e \'delay 0.1\' -e \'tell application "System Events" to key code 49\' -e \'end try\'',
		function(_)
		end
	)
end

local function toggle_spotify_playback()
	sbar.exec([[osascript -e 'try' -e 'tell application "Spotify" to playpause' -e 'end try']], function(_)
	end)
end

local function previous_track()
	if spotify_fallback then
		sbar.exec([[osascript -e 'try' -e 'tell application "Spotify" to previous track' -e 'end try']], function(_)
		end)
		return
	end

	sbar.exec("nowplaying-cli previous")
end

local function next_track()
	if spotify_fallback then
		sbar.exec([[osascript -e 'try' -e 'tell application "Spotify" to next track' -e 'end try']], function(_)
		end)
		return
	end

	sbar.exec("nowplaying-cli next")
end

local function toggle_music_state()
	if current_title == nil or current_is_playing == nil then
		return
	end

	set_music_state(not current_is_playing, current_title)
end

music_button:subscribe("mouse.clicked", function(_)
	if browser_fallback_app ~= nil then
		toggle_browser_playback()
		toggle_music_state()
		return
	end

	if spotify_fallback then
		toggle_spotify_playback()
		toggle_music_state()
		return
	end

	sbar.exec("nowplaying-cli togglePlayPause")
	toggle_music_state()
end)

music_previous_button:subscribe("mouse.clicked", function(_)
	previous_track()
end)

music_next_button:subscribe("mouse.clicked", function(_)
	next_track()
end)

music:subscribe("mouse.clicked", function(_)
	if browser_fallback_app ~= nil then
		toggle_browser_playback()
		toggle_music_state()
		return
	end

	if spotify_fallback then
		toggle_spotify_playback()
		toggle_music_state()
		return
	end

	sbar.exec("nowplaying-cli togglePlayPause")
	toggle_music_state()
end)
