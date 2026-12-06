-- treesj - split and join Tree-sitter code structures.
-- https://github.com/Wansmer/treesj
vim.defer_fn(function()
local lang_utils = require("treesj.langs.utils")

require("treesj").setup({
  use_default_keymaps = false,
  -- Allow formatting valid nodes in buffers that temporarily contain an
  -- unrelated/incomplete syntax error (common while actively editing).
  check_syntax_error = false,
  max_join_length = 160,
  cursor_behavior = "hold",
  notify = true,
  langs = {
    lua = {
      table_constructor = lang_utils.set_preset_for_dict({
        split = { recursive = true },
      }),
    },
  },
})
end, 100)

local function split_join_toggle()
  require("treesj").toggle({ split = { recursive = true } })
end
local function split_structure()
  require("treesj").split({ split = { recursive = true } })
end
vim.keymap.set("n", "sj", split_join_toggle, { desc = "Toggle split/join structure" })
vim.keymap.set("n", "<leader>ts", split_structure, { desc = "Split code structure" })
vim.keymap.set("n", "<leader>tj", function()
  require("treesj").join()
end, { desc = "Join code structure" })
