-- lualine theme matching colors/gruvbox-material.lua.
--
-- lualine's "auto" theme does `require("lualine.themes." .. vim.g.colors_name)`
-- when a colourscheme-specific theme exists, so this is loaded automatically
-- while the gruvbox-material colourscheme is active. Without it, auto derives
-- the bar from PmenuSel/StatusLine, which came out as the old mid-grey.
--
-- Backgrounds are the near-black Noctalia surface the rest of the editor uses;
-- the mode pill keeps the gruvbox-material accent per mode.
local bg = "#16130f"
local bg_active = "#1e1b17"
local fg = "#d4be98"
local muted = "#7c6f64"

local function mode(accent)
  return {
    a = { bg = bg_active, fg = accent, gui = "bold" },
    b = { bg = bg, fg = accent },
    c = { bg = bg, fg = fg },
  }
end

return {
  normal = mode("#7daea3"),
  insert = mode("#a9b665"),
  visual = mode("#d3869b"),
  replace = mode("#ea6962"),
  command = mode("#d8a657"),
  terminal = mode("#89b482"),
  inactive = {
    a = { bg = bg, fg = muted, gui = "bold" },
    b = { bg = bg, fg = muted },
    c = { bg = bg, fg = muted },
  },
}
