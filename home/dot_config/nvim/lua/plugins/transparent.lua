require("transparent").setup({
  -- Keep floating panels readable; the main editor and split panes remain
  -- transparent so Rex's background shows through.
  exclude_groups = {
    "NormalFloat",
    "FloatBorder",
    "SnacksNormal",
    "SnacksNormalNC",
    "SnacksExplorerNormal",
    "SnacksPickerNormal",
    "SnacksPickerNormalFloat",
    "SnacksPickerBoxNormalFloat",
    "SnacksPickerInputNormalFloat",
    "SnacksPickerListNormalFloat",
    "SnacksPickerPreviewNormalFloat",
  },
})
