local colors = require("colors")
local settings = require("settings")

sbar.add("event", "aerospace_workspace_change")

local workspaces = {}
local workspace_names = { "1", "2", "3", "4", "5" }
local aerospace_bin = (os.getenv("HOME") or "") .. "/.nix-profile/bin/aerospace"

local function set_workspace_state(name, focused)
	local workspace = workspaces[name]
	if workspace == nil then
		return
	end

	local state = {
		icon = {
			string = name,
			color = focused and colors.black or colors.with_alpha(colors.white, 0.72),
		},
		background = {
			color = focused and colors.sora.cyan or colors.transparent,
			border_color = focused and colors.with_alpha(colors.white, 0.62) or colors.transparent,
		},
	}

	sbar.animate("tanh", 12, function()
		workspace.item:set(state)
	end)
end

local function sync_workspaces(focused_workspace)
	for name, _ in pairs(workspaces) do
		set_workspace_state(name, name == focused_workspace)
	end
end

local function ensure_workspace(name)
	local item = sbar.add("item", "space." .. name, {
		position = "left",
		icon = {
			font = {
				family = settings.font.numbers,
				style = settings.font.style_map["Bold"],
				size = 10.0,
			},
			string = name,
			align = "center",
			padding_left = 0,
			padding_right = 0,
			width = 19,
			color = colors.with_alpha(colors.white, 0.72),
		},
		label = { drawing = false },
		padding_right = 0,
		padding_left = 0,
		background = {
			color = colors.transparent,
			drawing = true,
			corner_radius = 4,
			border_width = 1,
			height = 17,
			border_color = colors.transparent,
		},
		popup = { background = { border_width = 4, border_color = colors.black } },
		click_script = '"' .. aerospace_bin .. '" workspace "' .. name .. '"',
	})

	workspaces[name] = { item = item }
end

local function create_workspaces()
	local item_names = {}
	for _, name in ipairs(workspace_names) do
		ensure_workspace(name)
		table.insert(item_names, workspaces[name].item.name)
	end

	sbar.add("bracket", "spaces.group", item_names, {
		background = {
			color = colors.with_alpha(colors.bg2, 0.74),
			border_color = colors.with_alpha(colors.sora.steel, 0.5),
			border_width = 1,
			corner_radius = 6,
			height = 19,
		},
	})
end

local function sync_focused_workspace()
	sbar.exec('"' .. aerospace_bin .. '" list-workspaces --focused --format %{workspace}', function(result)
		sync_workspaces(result:gsub("%s+$", ""))
	end)
end

local workspace_observer = sbar.add("item", {
	drawing = false,
	updates = true,
})

workspace_observer:subscribe("aerospace_workspace_change", function(env)
	local focused_workspace = env and env.FOCUSED_WORKSPACE or ""
	if focused_workspace ~= "" then
		sync_workspaces(focused_workspace)
		return
	end

	sync_focused_workspace()
end)

create_workspaces()
sync_focused_workspace()
