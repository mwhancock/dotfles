return {
  {
    "akinsho/bufferline.nvim",
    event = "VeryLazy",
    opts = {
      options = {
        mode = "buffers",
        always_show_bufferline = true,
        show_buffer_close_icons = true,
        show_close_icon = false,
        diagnostics = "nvim_lsp",
        separator_style = "slant",
        offsets = {
          {
            filetype = "neo-tree",
            text = "File Explorer",
            highlight = "Directory",
            text_align = "left",
          },
        },
      },
      -- Bufferline derives its defaults from Normal's background, which this
      -- colourscheme makes transparent, so it fell back to the old mid-grey.
      -- Pin the tab strip to the same near-black as the status bar.
      highlights = {
        fill = { bg = "#16130f" },
        background = { bg = "#16130f" },
        tab = { bg = "#16130f" },
        tab_selected = { fg = "#d4be98", bg = "#1e1b17", bold = true },
        buffer = { bg = "#16130f" },
        buffer_visible = { fg = "#d4be98", bg = "#16130f" },
        buffer_selected = { fg = "#d4be98", bg = "#1e1b17", bold = true },
        close_button = { bg = "#16130f" },
        close_button_visible = { bg = "#16130f" },
        close_button_selected = { bg = "#1e1b17" },
        numbers = { bg = "#16130f" },
        numbers_visible = { bg = "#16130f" },
        numbers_selected = { bg = "#1e1b17" },
        separator = { fg = "#29251f", bg = "#16130f" },
        separator_visible = { fg = "#29251f", bg = "#16130f" },
        separator_selected = { fg = "#29251f", bg = "#1e1b17" },
        indicator_selected = { fg = "#a9b665", bg = "#1e1b17" },
      },
    },
  },
}
