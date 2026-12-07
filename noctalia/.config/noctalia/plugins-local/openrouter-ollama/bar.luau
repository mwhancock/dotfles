--!nonstrict
-- Bar widget: remaining OpenRouter balance, plus a dot when an Ollama model is
-- resident. Colour follows the low-balance threshold from plugin settings.

local PLUGIN_ID = "mark/openrouter-ollama"

-- Gruvbox dark accents.
local GRAY = "#a89984"

-- User-configurable colours (Settings -> Plugins); Gruvbox defaults live in plugin.toml.
local function cfgColor(key, fallback)
	local v = noctalia.getConfig(key)
	if type(v) == "string" and v ~= "" then
		return v
	end
	return fallback
end

local orState = noctalia.state.get("or")
local ollama = noctalia.state.get("ollama")
local isVertical = false

local function money(v)
	return string.format("$%.2f", v)
end

local function fmtBytes(n)
	if n >= 1073741824 then
		return string.format("%.1f GB", n / 1073741824)
	end
	return string.format("%d MB", math.floor(n / 1048576 + 0.5))
end

local function balanceColor(remaining)
	local low = tonumber(noctalia.getConfig("low_balance_usd")) or 5.0
	if remaining <= low then
		return cfgColor("color_low", "#fb4934")
	elseif remaining <= low * 2 then
		return cfgColor("color_warn", "#fabd2f")
	end
	return cfgColor("color_ok", "#b8bb26")
end

local function render()
	local text, tint, tip = noctalia.tr("bar.empty"), GRAY, noctalia.tr("bar.title")
	if type(orState) == "table" and orState.ok then
		text = money(orState.remaining)
		tint = balanceColor(orState.remaining)
		tip = noctalia.tr("bar.tooltip", { remaining = money(orState.remaining), total = money(orState.total) })
	elseif type(orState) == "table" and orState.message then
		tip = noctalia.tr("bar.tooltip_error", { text = orState.message })
	end

	local children = {
		ui.glyph({ name = "coin", color = tint }),
		ui.label({ text = text, fontWeight = "semibold", color = tint }),
	}
	if type(ollama) == "table" and ollama.loaded then
		table.insert(children, ui.glyph({ name = "circle-filled", size = 8, color = cfgColor("color_ollama", "#8ec07c") }))
		tip = tip .. "\n" .. noctalia.tr("bar.tooltip_ollama", { model = ollama.model, size = fmtBytes(ollama.size) })
	end

	barWidget.setTooltip(tip)
	local container = isVertical and ui.column or ui.row
	barWidget.render(container({ gap = 5, align = "center" }, children))
end

noctalia.state.watch("or", function(v)
	orState = v
	render()
end)
noctalia.state.watch("cfg.rev", function()
	render()
end)

noctalia.state.watch("ollama", function(v)
	ollama = v
	render()
end)

function update()
	isVertical = barWidget.isVertical()
	render()
end

function onClick()
	noctalia.togglePanel(PLUGIN_ID .. ":panel")
end

render()
