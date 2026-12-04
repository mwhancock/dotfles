return {
  -- The colourscheme itself (colors/gruvbox-material.lua) reads the active
  -- Omarchy theme's colors.toml and lays it out gruvbox-material style. base16
  -- gives it a base palette; the colourscheme overrides the groups it cares
  -- about. See lua/config/lazy.lua.
  {
    "RRethy/base16-nvim",
    lazy = false,
    priority = 1000,
    config = function()
      pcall(vim.cmd.colorscheme, "gruvbox-material")
    end,
  },

  -- Keep Ghostty's transparency throughout all Neovim UI elements
  {
    "xiyaowong/transparent.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      extra_groups = {
        "Normal",
        "NormalNC",
        "NormalFloat",
        "FloatBorder",
        "SignColumn",
        "LineNr",
        "EndOfBuffer",
        "NeoTreeNormal",
        "NeoTreeNormalNC",
        "NeoTreeEndOfBuffer",
        "NeoTreeWinSeparator",
        "BufferLineFill",
        "BufferLineBackground",
        "BufferLineBufferVisible",
        "BufferLineSeparator",
        "BufferLineSeparatorVisible",
        "WhichKeyFloat",
        "WhichKeyNormal",
        "SnacksDashboardNormal",
        "SnacksPickerNormal",
        "TelescopeNormal",
        "TelescopeBorder",
        "NoNeckPain",
        "NoNeckPainLeft",
        "NoNeckPainRight",
      },
    },
  },

  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "gruvbox-material",
      news = {
        lazyvim = false,
        neovim = false,
      },
    },
  },
}
