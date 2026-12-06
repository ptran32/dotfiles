-- Single source for the leader keys: set before any plugin or config loads, so
-- every keymap below resolves <leader> correctly.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

if vim.fn.has("nvim-0.12") == 0 then
  vim.api.nvim_err_writeln("dotfiles: Neovim 0.12+ is required for vim.pack")
  return
end

require("plugins")

require("config.neovim")
vim.keymap.set("x", ">", ">gv", { desc = "Indent and keep selection" })
vim.keymap.set("x", "<", "<gv", { desc = "Outdent and keep selection" })
require("config.yaml-indent")
require("config.agent-copy")
