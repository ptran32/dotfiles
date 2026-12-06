-- ThemeForge.nvim — visual theme workbench.
-- https://github.com/j4flmao/themeforge_nvim
require("themeforge").setup({
  default_theme = "kanagawa-wave",
  -- Restore below after forcing transparency. ThemeForge's built-in restore
  -- loads the cache after setup and can overwrite ui.transparency=false.
  restore_on_start = false,
  -- Generate transparent editor highlights while the theme is applied. The
  -- post-ColorScheme cleanup is still useful for plugins, but is too late to
  -- prevent a startup flash because ThemeForge restores on vim.schedule().
  ui = {
    transparency = true,
    cursorline = true,
  },
})

-- Keep the persisted theme, but make sure its first render is transparent.
vim.schedule(function()
  local state = require("themeforge.state")
  local apply = require("themeforge.apply")
  local restored = state.load_cache()
  state.current.ui_options.transparency = true
  -- The editor config enables cursorline; do not let an older ThemeForge
  -- cache (for example one created while experimenting with Zen) disable it.
  state.current.ui_options.cursorline = true
  if restored and state.current.active_theme then
    apply.apply()
  else
    apply.apply("kanagawa-wave")
  end
end)
