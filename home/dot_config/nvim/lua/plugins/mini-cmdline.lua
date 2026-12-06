vim.opt.wildmenu = true
vim.opt.wildmode = "noselect,full"
vim.opt.wildoptions = "pum,fuzzy"

require("mini.cmdline").setup({
  autocomplete = {
    map_arrows = true,
  },
})

vim.keymap.set("c", "<Down>", function()
  return vim.fn.pumvisible() == 1 and "<C-n>" or "<Down>"
end, { expr = true, silent = true })
vim.keymap.set("c", "<Up>", function()
  return vim.fn.pumvisible() == 1 and "<C-p>" or "<Up>"
end, { expr = true, silent = true })
