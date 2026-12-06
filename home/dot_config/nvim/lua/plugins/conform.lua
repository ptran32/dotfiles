-- conform.nvim: format the current buffer (or visual selection) with external
-- formatters, falling back to the attached LSP when no external formatter is
-- configured or available. https://github.com/stevearc/conform.nvim
local conform = require("conform")

conform.setup({
  formatters_by_ft = {
    lua = { "stylua" },
    python = { "ruff_format" },
    nix = { "nixfmt" },
    sh = { "shfmt" },
    bash = { "shfmt" },
    javascript = { "prettier" },
    javascriptreact = { "prettier" },
    typescript = { "prettier" },
    typescriptreact = { "prettier" },
    json = { "prettier" },
    jsonc = { "prettier" },
    markdown = { "prettier" },
    css = { "prettier" },
    scss = { "prettier" },
    html = { "prettier" },
    hcl = { "terraform_fmt" },
    terraform = { "terraform_fmt" },
    ["terraform-vars"] = { "terraform_fmt" },
  },
  default_format_opts = {
    lsp_format = "fallback",
    timeout_ms = 2000,
  },
  notify_on_error = true,
})

local function format_buffer()
  local bufnr = vim.api.nvim_get_current_buf()
  local formatters = conform.list_formatters(bufnr)

  local has_lsp = false
  for _, client in ipairs(vim.lsp.get_clients({ bufnr = bufnr })) do
    if client:supports_method("textDocument/formatting", bufnr) then
      has_lsp = true
      break
    end
  end

  if #formatters == 0 and not has_lsp then
    local ft = vim.bo[bufnr].filetype
    vim.notify(
      ("No formatter available for %s"):format(ft ~= "" and ft or "this buffer"),
      vim.log.levels.WARN
    )
    return
  end

  -- In visual mode conform formats only the selected range.
  conform.format({ bufnr = bufnr, async = true })
end

vim.keymap.set({ "n", "x" }, "<leader>lf", format_buffer, { desc = "Format buffer/selection" })
