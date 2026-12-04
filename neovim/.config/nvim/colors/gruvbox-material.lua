-- Gruvbox-material colourscheme for Neovim.
--
-- The *arrangement* is gruvbox-material (functions green, operators orange,
-- strings aqua, constants/numbers purple, types yellow, ...). The base palette
-- is read from the active Omarchy theme's colors.toml, so the editor follows
-- `omarchy theme set` instead of a hard-coded palette. With Omarchy on its
-- Gruvbox theme this is gruvbox-material dark.
--
-- Reloaded on theme change by lua/config/autocmds.lua (which re-runs
-- `:colorscheme gruvbox-material` when theme.generation changes), so this file
-- re-reads colors.toml every time it is sourced.
vim.cmd("highlight clear")
if vim.fn.exists("syntax_on") == 1 then
  vim.cmd("syntax reset")
end

vim.g.colors_name = "gruvbox-material"
vim.o.termguicolors = true

-- Palette from the active Omarchy theme. Fallbacks are gruvbox-material dark so
-- the scheme still works if colors.toml is missing a key (or missing entirely).
local fallback = {
  background = "#282828",
  dark_background = "#1e1e1e",
  darker_background = "#161616",
  lighter_background = "#3c3836",
  foreground = "#d4be98",
  dark_foreground = "#7c6f64",
  light_foreground = "#bdae93",
  bright_foreground = "#d4be98",
  muted = "#665c54",
  selection = "#504945",
  accent = "#7daea3",
  red = "#ea6962",
  orange = "#e1875c",
  yellow = "#d8a657",
  green = "#a9b665",
  cyan = "#89b482",
  blue = "#7daea3",
  magenta = "#d3869b",
  brown = "#70432e",
}

-- The terminal's colours come from hyprchroma's captured palette. Read that
-- first so the editor and the terminal share one palette, then fall back to the
-- active Omarchy theme's colors.toml.
local palette = {}
do
  local sources = {
    vim.fn.expand("~/.config/hyprchroma/palette.toml"),
    vim.fn.expand("~/.local/state/omarchy/current/theme/colors.toml"),
  }
  for _, path in ipairs(sources) do
    local ok, lines = pcall(vim.fn.readfile, path)
    if ok and type(lines) == "table" then
      for _, line in ipairs(lines) do
        local key, value = line:match('^%s*([%w_]+)%s*=%s*"#(%x%x%x%x%x%x)"')
        if key and not palette[key] then
          palette[key] = "#" .. value:lower()
        end
      end
    end
  end
end

local function p(key)
  return palette[key] or fallback[key]
end

local function blend(a, b, t)
  local ra, ga, ba = tonumber(a:sub(2, 3), 16), tonumber(a:sub(4, 5), 16), tonumber(a:sub(6, 7), 16)
  local rb, gb, bb = tonumber(b:sub(2, 3), 16), tonumber(b:sub(4, 5), 16), tonumber(b:sub(6, 7), 16)
  local function mix(x, y)
    return math.floor(x + (y - x) * t)
  end
  return string.format("#%02x%02x%02x", mix(ra, rb), mix(ga, gb), mix(ba, bb))
end

local ok_b16, b16 = pcall(require, "base16-colorscheme")
if ok_b16 then
  b16.setup({
    base00 = p("background"),
    base01 = p("lighter_background"),
    base02 = p("selection"),
    base03 = p("dark_foreground"),
    base04 = p("light_foreground"),
    base05 = p("foreground"),
    base06 = p("foreground"),
    base07 = p("bright_foreground"),
    base08 = p("red"),
    base09 = p("cyan"),
    base0A = p("orange"),
    base0B = p("green"),
    base0C = p("blue"),
    base0D = p("blue"),
    base0E = p("magenta"),
    base0F = p("yellow"),
  })
end

local hl = function(group, opts)
  vim.api.nvim_set_hl(0, group, opts)
end

local bg1 = p("lighter_background")
local bg2 = p("selection")
local fg0 = p("foreground")
local fg_dim = p("dark_foreground")
local green = p("green")
local orange = p("orange")
local red = p("red")
local blue = p("blue")
local aqua = p("cyan")
local yellow = p("yellow")
local purple = p("magenta")
local cursorline = blend(p("background"), bg1, 0.5)

-- Core Neovim UI: transparent backgrounds to preserve Ghostty opacity & blur
hl("Normal", { fg = fg0, bg = "NONE" })
hl("NormalNC", { fg = fg0, bg = "NONE" })
hl("SignColumn", { fg = fg_dim, bg = "NONE" })
hl("FoldColumn", { fg = fg_dim, bg = "NONE" })
hl("LineNr", { fg = fg_dim, bg = "NONE" })
hl("CursorLineNr", { fg = yellow, bg = "NONE", bold = true })
hl("EndOfBuffer", { fg = "NONE", bg = "NONE" })
hl("CursorLine", { bg = cursorline })
hl("Visual", { bg = bg2 })
hl("NormalFloat", { fg = fg0, bg = "NONE" })
hl("FloatBorder", { fg = fg_dim, bg = "NONE" })
hl("WinSeparator", { fg = bg2, bg = "NONE" })

-- Neo-Tree transparent
hl("NeoTreeNormal", { fg = fg0, bg = "NONE" })
hl("NeoTreeNormalNC", { fg = fg0, bg = "NONE" })
hl("NeoTreeEndOfBuffer", { fg = "NONE", bg = "NONE" })
hl("NeoTreeWinSeparator", { fg = bg2, bg = "NONE" })
hl("NeoTreeDirectoryName", { fg = blue, bold = true })
hl("NeoTreeDirectoryIcon", { fg = blue })
hl("NeoTreeFileName", { fg = fg0 })
hl("NeoTreeFileNameOpened", { fg = green, bold = true })
hl("NeoTreeRootName", { fg = orange, bold = true })
hl("NeoTreeGitAdded", { fg = green })
hl("NeoTreeGitModified", { fg = yellow })
hl("NeoTreeGitDeleted", { fg = red })
hl("NeoTreeGitUntracked", { fg = aqua, italic = true })
hl("NeoTreeIndentMarker", { fg = bg2 })

-- Bufferline transparent
hl("BufferLineFill", { bg = "NONE" })
hl("BufferLineBackground", { fg = fg_dim, bg = "NONE" })
hl("BufferLineBufferSelected", { fg = fg0, bg = bg1, bold = true })
hl("BufferLineBufferVisible", { fg = fg0, bg = "NONE" })
hl("BufferLineSeparator", { fg = bg2, bg = "NONE" })
hl("BufferLineSeparatorSelected", { fg = bg2, bg = bg1 })
hl("BufferLineIndicatorSelected", { fg = green, bg = bg1 })

-- Diagnostics
hl("DiagnosticError", { fg = red })
hl("DiagnosticWarn", { fg = yellow })
hl("DiagnosticInfo", { fg = blue })
hl("DiagnosticHint", { fg = aqua })

-- Minimap
hl("NeominimapCurrentLine", { bg = bg2 })
hl("NeominimapBorder", { fg = fg_dim })

-- Tab / status / win bars: near-black so they match the terminal background
-- rather than the lighter greys base16 uses for base01/base02.
local bar_bg = p("background")
local bar_bg_active = blend(p("background"), p("lighter_background"), 0.35)
hl("TabLine", { fg = fg_dim, bg = bar_bg })
hl("TabLineFill", { fg = fg_dim, bg = bar_bg })
hl("TabLineSel", { fg = fg0, bg = bar_bg_active, bold = true })
hl("StatusLine", { fg = fg0, bg = bar_bg_active })
hl("StatusLineNC", { fg = fg_dim, bg = bar_bg })
hl("WinBar", { fg = fg0, bg = bar_bg })
hl("WinBarNC", { fg = fg_dim, bg = bar_bg })

-- ============================================================================
-- Syntax & Treesitter highlighting (gruvbox-material arrangement)
-- ============================================================================

-- Comments
hl("Comment", { fg = fg_dim, italic = true })
hl("@comment", { link = "Comment" })
hl("@comment.documentation", { fg = fg_dim, italic = true })

-- Keywords & control flow
hl("Keyword", { fg = red })
hl("@keyword", { fg = red })
hl("@keyword.coroutine", { fg = red })
hl("@keyword.function", { fg = red })
hl("@keyword.operator", { fg = orange })
hl("@keyword.return", { fg = red })
hl("@keyword.conditional", { fg = red })
hl("@keyword.repeat", { fg = red })
hl("@keyword.exception", { fg = red })

-- Types & classes
hl("Type", { fg = yellow })
hl("@type", { fg = yellow })
hl("@type.builtin", { fg = yellow, italic = true })
hl("@type.definition", { fg = yellow })
hl("@type.qualifier", { fg = orange })
hl("@keyword.type", { fg = orange })
hl("@keyword.modifier", { fg = orange })
hl("StorageClass", { fg = orange })
hl("Structure", { fg = orange })
hl("Typedef", { fg = yellow })

-- Functions & methods
hl("Function", { fg = green })
hl("@function", { fg = green })
hl("@function.call", { fg = green })
hl("@function.method", { fg = green })
hl("@function.method.call", { fg = green })
hl("@function.builtin", { fg = green })
hl("@function.macro", { fg = purple })

-- Identifiers & variables
hl("Identifier", { fg = fg0 })
hl("@variable", { fg = fg0 })
hl("@variable.builtin", { fg = red })
hl("@variable.parameter", { fg = fg0 })
hl("@variable.member", { fg = fg0 })
hl("@property", { fg = fg0 })

-- Constants, numbers, booleans
hl("Constant", { fg = purple })
hl("@constant", { fg = purple })
hl("@constant.builtin", { fg = purple })
hl("@constant.macro", { fg = purple })
hl("Number", { fg = purple })
hl("@number", { fg = purple })
hl("@number.float", { fg = purple })
hl("Boolean", { fg = purple })
hl("@boolean", { fg = purple })

-- Strings & characters
hl("String", { fg = aqua })
hl("@string", { fg = aqua })
hl("@string.escape", { fg = orange })
hl("@string.regex", { fg = orange })
hl("Character", { fg = aqua })

-- Preprocessor directives (#include, #define, #ifdef, etc.)
hl("PreProc", { fg = purple })
hl("@keyword.import", { fg = purple })
hl("@keyword.directive", { fg = purple })
hl("@keyword.directive.define", { fg = purple })
hl("Include", { fg = purple })
hl("Define", { fg = purple })
hl("Macro", { fg = purple })

-- Operators & punctuation
hl("Operator", { fg = orange })
hl("@operator", { fg = orange })
hl("@punctuation.delimiter", { fg = fg_dim })
hl("@punctuation.bracket", { fg = fg0 })
hl("@punctuation.special", { fg = orange })

-- ============================================================================
-- LSP semantic token bindings
-- ============================================================================
hl("@lsp.type.class", { link = "@type" })
hl("@lsp.type.struct", { link = "@type" })
hl("@lsp.type.enum", { link = "@type" })
hl("@lsp.type.type", { link = "@type" })
hl("@lsp.type.typeParameter", { link = "@type" })
hl("@lsp.type.function", { link = "@function" })
hl("@lsp.type.method", { link = "@function.method" })
hl("@lsp.type.macro", { link = "@constant.macro" })
hl("@lsp.type.enumMember", { link = "@constant" })
hl("@lsp.type.property", { link = "@property" })
hl("@lsp.type.variable", { link = "@variable" })
hl("@lsp.type.parameter", { link = "@variable.parameter" })
hl("@lsp.type.namespace", { fg = blue })
hl("@lsp.type.modifier", { link = "@keyword.modifier" })

-- Clear LSP comment token so inactive #ifdef code doesn't get grayed out into
-- an unreadable monochrome blob
hl("@lsp.type.comment", {})
hl("@lsp.type.comment.c", {})
hl("@lsp.type.comment.cpp", {})
