vim.diagnostic.config({
  virtual_text = true,
})

vim.keymap.set("n", "]d", function()
  vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })

vim.keymap.set("n", "[d", function()
  vim.diagnostic.jump({ count = -1, float = true })
end, { desc = "Previous diagnostic" })

local function require_lsp(action, fn)
  if #vim.lsp.get_clients({ bufnr = 0 }) == 0 then
    vim.notify(("No language server attached for %s"):format(action), vim.log.levels.WARN)
    return
  end
  fn()
end

-- Keep the <leader>l group available even when no language server attaches.
vim.keymap.set("n", "<leader>l", "<Nop>", { desc = "+LSP" })
vim.keymap.set("n", "<leader>ld", function()
  vim.diagnostic.open_float()
end, { desc = "Line diagnostics" })
vim.keymap.set("n", "<leader>la", function()
  require_lsp("code actions", vim.lsp.buf.code_action)
end, { desc = "LSP Code Action" })
vim.keymap.set("n", "<leader>lr", function()
  require_lsp("rename", vim.lsp.buf.rename)
end, { desc = "LSP Rename" })
-- <leader>lf (format) is provided by conform.nvim in plugins/conform.lua.

vim.lsp.on_type_formatting.enable()

vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities(),
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
  callback = function(event)
    vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = event.buf, desc = "Hover" })
  end,
})

vim.lsp.config("lua_ls", {
  on_init = function(client)
    if client.workspace_folders then
      local path = client.workspace_folders[1].name
      if
        path ~= vim.fn.stdpath("config")
        and (vim.uv.fs_stat(path .. "/.luarc.json") or vim.uv.fs_stat(path .. "/.luarc.jsonc"))
      then
        return
      end
    end

    client.config.settings.Lua = vim.tbl_deep_extend("force", client.config.settings.Lua, {
      runtime = {
        version = "LuaJIT",
        path = {
          "lua/?.lua",
          "lua/?/init.lua",
        },
      },
      workspace = {
        checkThirdParty = false,
        library = {
          vim.env.VIMRUNTIME,
        },
      },
    })
  end,
})

vim.lsp.config("yamlls", {
  settings = {
    yaml = {
      format = {
        enable = true,
      },
    },
    ["[yaml]"] = {
      editor = {
        tabSize = 2,
        formatOnType = true,
      },
    },
  },
})

vim.lsp.config("jsonls", {
  settings = {
    json = {
      format = {
        enable = true,
      },
    },
  },
})

vim.lsp.config("helm_ls", {
  settings = {
    ["helm-ls"] = {
      yamlls = {
        path = "yaml-language-server",
        config = {
          ["[yaml]"] = {
            editor = {
              tabSize = 2,
              formatOnType = true,
            },
          },
        },
      },
    },
  },
})

-- Only enable servers whose executable is present. Work machines may not have
-- npm installed, so JavaScript-based servers can be absent by design.
local servers = {
  { name = "bashls", executable = "bash-language-server" },
  { name = "dockerls", executable = "docker-langserver" },
  { name = "helm_ls", executable = "helm-ls" },
  { name = "jsonls", executable = "vscode-json-language-server" },
  { name = "lua_ls", executable = "lua-language-server" },
  { name = "pyright", executable = "pyright" },
  { name = "ruff", executable = "ruff" },
  { name = "terraformls", executable = "terraform-ls" },
  { name = "ts_ls", executable = "typescript-language-server" },
  { name = "yamlls", executable = "yaml-language-server" },
}

for _, server in ipairs(servers) do
  if vim.fn.executable(server.executable) == 1 then
    vim.lsp.enable(server.name)
  end
end
