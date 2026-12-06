-- Rainbow delimiters — alternate colors by nesting depth.
vim.g.rainbow_delimiters = {
  strategy = {
    [""] = "rainbow-delimiters.strategy.global",
  },
  query = {
    [""] = "rainbow-delimiters",
  },
  highlight = {
    "RainbowDelimiterRed",
    "RainbowDelimiterOrange",
    "RainbowDelimiterYellow",
    "RainbowDelimiterGreen",
    "RainbowDelimiterBlue",
    "RainbowDelimiterViolet",
    "RainbowDelimiterCyan",
  },
}
