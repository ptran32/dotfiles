-- Kanagawa (wave) — warm ink-wash dark theme.
-- https://github.com/rebelot/kanagawa.nvim
require("kanagawa").setup({
  theme = "wave",
  transparent = false,
  dimInactive = false,
  overrides = function(colors)
    local bg = colors.theme.ui.bg

    -- snacks.nvim names its own highlight groups and hi clear drops them when
    -- the colorscheme loads. Give them kanagawa's surface so pickers, the
    -- explorer, and dashboard floats match the editor instead of defaulting.
    local surfaces = {
      "SnacksNormal",
      "SnacksNormalNC",
      "SnacksExplorerNormal",
      "SnacksPickerNormal",
      "SnacksPickerNormalFloat",
      "SnacksPickerBoxNormalFloat",
      "SnacksPickerInputNormalFloat",
      "SnacksPickerListNormalFloat",
      "SnacksPickerPreviewNormalFloat",
    }

    local highlights = {}
    for _, name in ipairs(surfaces) do
      highlights[name] = { bg = bg }
    end

    -- colorful-winsep.nvim: keep the active-window border in kanagawa's violet.
    highlights.ColorfulWinSep = { fg = colors.palette.oniViolet, bg = bg }

    return highlights
  end,
})

local function apply_theme()
  vim.o.background = "dark"
  vim.cmd.colorscheme("kanagawa-wave")
end

apply_theme()

vim.api.nvim_create_user_command("ThemeRefresh", apply_theme, {
  desc = "Re-apply colorscheme (after system appearance change)",
})
