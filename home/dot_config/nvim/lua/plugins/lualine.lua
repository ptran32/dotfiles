-- Lua-native statusline: mode, branch + repository status, file, location.

local git_status_cache = {}

local function update_git_status(root)
  local cached = git_status_cache[root]
  if cached and (cached.running or vim.uv.now() - cached.updated < 2000) then
    return
  end

  git_status_cache[root] = { value = cached and cached.value or "", updated = cached and cached.updated or 0, running = true }
  vim.system({
    "git", "-C", root, "--no-optional-locks", "status", "--porcelain=v1",
    "--branch", "--ignore-submodules=dirty",
  }, { text = true }, function(result)
    local value = ""
    if result.code == 0 then
      local ahead, behind, staged, unstaged, untracked = 0, 0, 0, 0, 0
      for _, line in ipairs(vim.split(result.stdout or "", "\n", { plain = true, trimempty = true })) do
        if vim.startswith(line, "##") then
          ahead = tonumber(line:match("ahead (%d+)")) or 0
          behind = tonumber(line:match("behind (%d+)")) or 0
        elseif #line >= 2 then
          local x, y = line:sub(1, 1), line:sub(2, 2)
          if x == "?" and y == "?" then
            untracked = untracked + 1
          elseif x ~= " " and x ~= "?" then
            staged = staged + 1
            if y ~= " " and y ~= "?" then unstaged = unstaged + 1 end
          elseif y ~= " " and y ~= "?" then
            unstaged = unstaged + 1
          end
        end
      end

      local parts = {}
      if ahead > 0 then table.insert(parts, "↑" .. ahead) end
      if behind > 0 then table.insert(parts, "↓" .. behind) end
      if staged > 0 then table.insert(parts, "+" .. staged) end
      if unstaged > 0 then table.insert(parts, "~" .. unstaged) end
      if untracked > 0 then table.insert(parts, "?" .. untracked) end
      value = table.concat(parts, " ")
    end

    vim.schedule(function()
      git_status_cache[root] = { value = value, updated = vim.uv.now(), running = false }
      vim.cmd.redrawstatus()
    end)
  end)
end

local function git_status()
  local root = vim.fn.exists("*FugitiveWorkTree") == 1 and vim.fn.FugitiveWorkTree() or vim.fn.getcwd()
  if root == "" then
    return ""
  end

  update_git_status(root)
  return git_status_cache[root] and git_status_cache[root].value or ""
end

require("lualine").setup({
  options = { theme = "auto", globalstatus = true, component_separators = { left = "", right = "" }, section_separators = { left = "", right = "" }, disabled_filetypes = { statusline = { "snacks_dashboard" } } },
  sections = {
    lualine_a = { "mode" }, lualine_b = { "branch", { git_status, color = { gui = "bold" } } },
    lualine_c = { "filename" }, lualine_x = { "diagnostics", "filetype" }, lualine_y = {}, lualine_z = { "%l/%L:%v" },
  },
})
