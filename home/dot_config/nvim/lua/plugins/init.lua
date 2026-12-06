-- vim.pack plugin manifest.
--
-- Keep dependencies before their dependents: vim.pack has no dependency
-- resolution. Plugins are added first, then their config modules run in the
-- same order.

local function gh(repo)
  return "https://github.com/" .. repo
end

local function config(file)
  return function()
    require("plugins." .. file)
  end
end

local plugins = {
  -- Keep snacks first: it owns the dashboard, picker, and statuscolumn.
  {
    src = gh("folke/snacks.nvim"),
    config = function()
      require("config.snacks-setup")
      require("plugins.snacks-keymaps")
    end,
  },
  { src = gh("echasnovski/mini.icons"), config = config("icons") },
  { src = gh("rebelot/kanagawa.nvim"), config = config("themes") },
  { src = gh("j4flmao/themeforge_nvim"), config = config("themeforge") },

  { src = gh("nvim-lua/plenary.nvim") },
  { src = gh("folke/which-key.nvim"), config = config("which-key") },
  { src = gh("lewis6991/gitsigns.nvim"), config = config("gitsigns") },
  { src = gh("tpope/vim-fugitive") },
  { src = gh("nvim-lualine/lualine.nvim"), config = config("lualine") },
  { src = gh("numToStr/Comment.nvim"), config = config("comment") },

  -- blink.cmp needs friendly-snippets, and lsp.lua calls blink at setup time.
  { src = gh("rafamadriz/friendly-snippets") },
  {
    src = gh("Saghen/blink.cmp"),
    version = vim.version.range("^1"),
    config = config("blink-cmp"),
  },
  { src = gh("windwp/nvim-autopairs"), config = config("nvim-autopairs") },

  -- tabout uses Tree-sitter, so add nvim-treesitter before it.
  { src = gh("nvim-treesitter/nvim-treesitter"), config = config("treesitter") },
  { src = gh("abecodes/tabout.nvim"), config = config("tabout") },

  { src = gh("echasnovski/mini.surround"), config = config("mini-surround") },
  { src = gh("echasnovski/mini.nvim"), name = "mini.cmdline", config = config("mini-cmdline") },
  { src = gh("rachartier/tiny-cmdline.nvim"), config = config("tiny-cmdline") },
  { src = gh("b0o/incline.nvim"), config = config("incline") },
  { src = gh("folke/flash.nvim"), config = config("flash") },
  { src = gh("folke/twilight.nvim"), config = config("twilight") },
  { src = gh("neovim/nvim-lspconfig"), config = config("lsp") },
  { src = gh("stevearc/conform.nvim"), config = config("conform") },
  { src = gh("chrisgrieser/nvim-puppeteer") },

  -- mdkite needs kitehost.
  { src = gh("selimacerbas/kitehost.nvim") },
  { src = gh("selimacerbas/mdkite.nvim"), config = config("markdown-preview") },

  { src = gh("lukas-reineke/indent-blankline.nvim"), config = config("indent-blankline") },
  { src = gh("mcauley-penney/visual-whitespace.nvim"), config = config("visual-whitespace") },
  { src = gh("qvalentin/helm-ls.nvim"), config = config("helm-ls") },
  { src = gh("MagicDuck/grug-far.nvim"), config = config("grug-far") },
  { src = gh("Wansmer/treesj"), config = config("treesj") },
  { src = gh("kevinhwang91/nvim-hlslens"), config = config("hlslens") },
  { src = gh("mawkler/modicator.nvim"), config = config("modicator") },
  { src = gh("nvim-zh/colorful-winsep.nvim"), config = config("colorful-winsep") },

  { src = gh("CRAG666/code_runner.nvim"), config = config("code_runner") },

  -- neogit needs plenary (above) and codediff.
  { src = gh("esmuellert/codediff.nvim"), config = config("codediff") },
  { src = gh("CoreyKaylor/diffbandit.nvim"), config = config("diffbandit") },
  { src = gh("NeogitOrg/neogit"), config = config("neogit") },

  { src = gh("xiyaowong/transparent.nvim"), config = config("transparent") },
  { src = gh("HiPhish/rainbow-delimiters.nvim"), config = config("rainbow-delimiters") },
  { src = gh("meanderingprogrammer/render-markdown.nvim"), config = config("render-markdown") },
  { src = gh("carlos-algms/agentic.nvim"), config = config("agentic") },

  -- videre needs its data parsers.
  { src = gh("Owen-Dechow/graph_view_yaml_parser") },
  { src = gh("Owen-Dechow/graph_view_toml_parser") },
  { src = gh("Owen-Dechow/videre.nvim"), config = config("videre") },
}

local specs = {}
for _, plugin in ipairs(plugins) do
  specs[#specs + 1] = {
    src = plugin.src,
    name = plugin.name,
    version = plugin.version,
  }
end

-- Fresh installs build parsers from the chezmoi bootstrap script and the
-- VimEnter hook in plugins/treesitter.lua. Rebuild them on plugin updates.
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(event)
    if event.data.spec.name == "nvim-treesitter" and event.data.kind == "update" then
      if require("config.treesitter-parsers").can_build() then
        vim.cmd("TSUpdate")
      end
    end
  end,
})

-- Dotfiles are trusted; don't prompt for the initial install in headless
-- bootstrap runs.
vim.pack.add(specs, { confirm = false })

for _, plugin in ipairs(plugins) do
  if plugin.config then
    plugin.config()
  end
end
