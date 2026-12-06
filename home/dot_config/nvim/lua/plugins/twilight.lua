-- twilight.nvim: dim inactive code and focus the current section.
require("twilight").setup()

vim.keymap.set("n", "<leader>tt", "<cmd>Twilight<cr>", {
  desc = "Toggle Twilight",
  silent = true,
})
