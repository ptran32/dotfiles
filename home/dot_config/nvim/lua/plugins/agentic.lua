-- carlos-algms/agentic.nvim — Agentic Chat Interface via ACP providers
vim.defer_fn(function()
require("agentic").setup({
  -- Default provider (e.g. "claude-acp", "gemini-acp", "codex-acp", "opencode-acp", "cursor-acp")
  provider = "opencode-acp",
  windows = {
    position = "right",
    width = 35,
  },
})
end, 100)

vim.keymap.set("n", "<leader>ac", function()
  require("agentic").open()
end, { desc = "Open Agentic Chat" })

vim.keymap.set("n", "<leader>aC", function()
  require("agentic").open({ auto_add_to_context = false })
end, { desc = "Open Agentic Chat (Clean)" })

vim.keymap.set("v", "<leader>as", function()
  require("agentic").add_selection()
end, { desc = "Add selection to Agentic" })
