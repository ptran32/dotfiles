require("videre").setup({
  box_style = "rounded",
})

vim.keymap.set("n", "<leader>jv", "<cmd>Videre<cr>", { desc = "Videre data visualizer (JSON/YAML/TOML)" })
