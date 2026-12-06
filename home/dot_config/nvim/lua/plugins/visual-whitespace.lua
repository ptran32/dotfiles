-- visual-whitespace.nvim — show whitespace glyphs while selecting.
-- https://github.com/mcauley-penney/visual-whitespace.nvim
require("visual-whitespace").setup({
  highlight = { link = "Visual", default = true },
})

vim.keymap.set({ "n", "v" }, "<leader>tw", function()
  require("visual-whitespace").toggle()
end, { desc = "Toggle visual whitespace" })
