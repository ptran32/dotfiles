if vim.loader then
  vim.loader.enable()
end

-- Use Neovim's compact command line; UI2 shows it only while entering `:`, `/`, or `?`.
vim.o.cmdheight = 0

-- Do not persist Neovim's diagnostic log locally. Notifications and command
-- errors still appear normally; only the file logger is discarded.
vim.env.NVIM_LOG_FILE = "/dev/null"

-- Paint the editor transparent before plugins and ThemeForge load. This avoids
-- a dark frame while the terminal background is already visible.
vim.opt.termguicolors = true
local function keep_terminal_background()
  -- ThemeForge (and most colorschemes) repaints these groups during startup.
  -- Clear the complete editor surface in the same ColorScheme event so the
  -- terminal never gets a chance to show the colorscheme's opaque frame.
  for _, group in ipairs({
    "Normal",
    "NormalNC",
    "SignColumn",
    "EndOfBuffer",
    "LineNr",
    "CursorLineNr",
    "FoldColumn",
    "Folded",
    "WinSeparator",
  }) do
    vim.api.nvim_set_hl(0, group, { bg = "NONE", ctermbg = "NONE" })
  end
end
keep_terminal_background()
vim.api.nvim_create_autocmd("ColorScheme", {
  callback = keep_terminal_background,
  desc = "Keep terminal background visible",
})

-- snacks.nvim setup. The vim.pack manifest loads this first because other
-- modules rely on snacks; init.lua has already set the leader by now.
-- https://github.com/folke/snacks.nvim
local Snacks = require("snacks")

Snacks.setup({
  bigfile = { enabled = true },
  dashboard = {
    enabled = true,
    preset = {
      header = table.concat({
        "ドン！",
        "╭─ NVIM // READY",
        "│  welcome back, Patson",
        "╰────────────────────────────",
      }, "\n"),
      keys = {
        { icon = "󰱼 ", key = "f", desc = "Find files", action = function() Snacks.picker.files() end },
        { icon = "󰺮 ", key = "g", desc = "Grep project", action = function() Snacks.picker.grep() end },
        { icon = "󰉋 ", key = "p", desc = "Open project", action = function() Snacks.picker.projects() end },
        { icon = "󰋚 ", key = "r", desc = "Recent files", action = function() Snacks.picker.recent() end },
        { icon = "󰙅 ", key = "e", desc = "File explorer", action = function() Snacks.explorer() end },
        { icon = "󰦛 ", key = "q", desc = "Quit", action = function() vim.cmd("qa") end },
      },
    },
    sections = {
      { section = "header", padding = { 2, 0 } },
      { section = "keys", gap = 1, padding = { 1, 0 } },
    },
  },
  explorer = { enabled = true },
  indent = { enabled = true },
  input = { enabled = true },
  notifier = {
    enabled = true,
    timeout = 3000,
  },
  picker = {
    enabled = true,
    sources = {
      explorer = {
        hidden = true,
        auto_close = true,
      },
      projects = {
        dev = { "~/git" },
        recent = true,
        confirm = { "tcd", "picker_explorer" },
      },
    },
  },
  quickfile = { enabled = true },
  scope = { enabled = true },
  -- Keep navigation immediate; the default smooth-scroll animation adds
  -- noticeable input latency while moving through files.
  scroll = { enabled = false },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  gh = { enabled = true },
  zen = {
    -- Keep all text at its normal brightness instead of highlighting only the current scope.
    toggles = {
      dim = false,
      git_signs = false,
      mini_diff_signs = false,
    },
    -- The 120-column window is technically centered, but the line-number gutter
    -- makes the editing column feel left-heavy on a wide terminal. Nudge it a
    -- few columns right while keeping the layout responsive to terminal resizes.
    win = {
      style = "zen",
      col = function()
        return math.floor((vim.o.columns - 120) / 2) + 8
      end,
      wo = {
        cursorline = true,
        list = false,
        -- Preserve absolute/relative navigation and diagnostic signs.
        number = true,
        relativenumber = true,
        signcolumn = "yes:1",
      },
    },
  },
  styles = {
    notification = {
      -- wo = { wrap = true },
    },
  },
})
