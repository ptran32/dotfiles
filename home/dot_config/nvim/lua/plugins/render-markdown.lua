-- https://github.com/meanderingprogrammer/render-markdown.nvim
-- Renders Markdown inside the buffer. Your markdown-literal-punctuation autocmd
-- sets conceallevel = 0; use <leader>mt to toggle back to the raw view.
require("render-markdown").setup({})

vim.keymap.set("n", "<leader>mt", "<cmd>RenderMarkdown toggle<cr>", { desc = "Markdown: Toggle rendered view" })
