-- Shared Tree-sitter parser list for interactive Neovim and bootstrap.
local M = {}

M.parsers = {
  "bash",
  "dockerfile",
  "git_config",
  "git_rebase",
  "go",
  "helm",
  "hcl",
  "json",
  "lua",
  "make",
  "markdown",
  "markdown_inline",
  "nginx",
  "nix",
  "python",
  "query",
  "sql",
  "ssh_config",
  "toml",
  "terraform",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

function M.can_build()
  return vim.fn.executable("tree-sitter") == 1
    and (
      vim.fn.executable("cc") == 1
      or vim.fn.executable("gcc") == 1
      or vim.fn.executable("clang") == 1
    )
end

-- Install parsers when the Tree-sitter CLI and a C compiler are available.
-- Pass a timeout in headless/bootstrap contexts to wait for completion.
function M.install(timeout)
  if not M.can_build() then
    return false
  end
  local job = require("nvim-treesitter").install(M.parsers)
  if timeout then
    job:wait(timeout)
  end
  return true
end

return M
