-- nvim-zh/colorful-winsep.nvim — highlight the active window border, tmux-style.
-- https://github.com/nvim-zh/colorful-winsep.nvim
require("colorful-winsep").setup({
  border = "bold",
  animate = { enabled = "shift" },
  indicator_for_2wins = { position = "center" },
})
