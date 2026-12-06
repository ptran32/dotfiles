require("nvim-treesitter").setup()

local ts_parsers = require("config.treesitter-parsers")

-- Build parsers after startup in interactive Neovim. Bootstrap uses the same
-- helper with a timeout so the process does not exit before downloads finish.
vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    -- Do not compete with the first file/explorer interaction during startup.
    vim.defer_fn(ts_parsers.install, 1000)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  pattern = {
    "bash",
    "dockerfile",
    "gitconfig",
    "gitrebase",
    "go",
    "helm",
    "hcl",
    "json",
    "jsonc",
    "lua",
    "make",
    "nix",
    "nginx",
    "python",
    "query",
    "sql",
    "sshconfig",
    "toml",
    "terraform",
    "typescript",
    "typescriptreact",
    "javascript",
    "javascriptreact",
    "yaml",
    "vim",
  },
  callback = function()
    pcall(vim.treesitter.start)
  end,
})
