-- Indent guides — colors from the active colorscheme (see lua/plugins/themes.lua).
-- ThemeForge can apply the colorscheme after ibl starts, so the usual
-- colorscheme-provided IblScope group is not always available yet.
local function ensure_ibl_highlights()
  local function fallback(name, source)
    if vim.tbl_isempty(vim.api.nvim_get_hl(0, { name = name })) then
      local highlight = vim.api.nvim_get_hl(0, { name = source })
      if vim.tbl_isempty(highlight) then
        highlight = { fg = "#6c7086" }
      end
      vim.api.nvim_set_hl(0, name, highlight)
    end
  end

  fallback("IblIndent", "Whitespace")
  fallback("IblWhitespace", "Whitespace")
  fallback("IblScope", "LineNr")
end

ensure_ibl_highlights()
require("ibl").setup({
  indent = {
    char = "┊",
    tab_char = "┊",
  },
  scope = {
    char = "▎",
    show_start = false,
    show_end = false,
  },
})
