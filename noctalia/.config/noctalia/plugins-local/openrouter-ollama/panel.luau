--!nonstrict
-- Details panel: OpenRouter totals and the resident Ollama model.
-- Children are built with table.insert (a nil hole breaks the positional walk).

local ORANGE, GRAY = "#fe8019", "#a89984"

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

local CARD = { gap = 6, padding = 8, radius = 9, fill = "surface_container/0.34", border = "outline_variant/0.08", borderWidth = 1 }

local function money(v)
	return string.format("$%.2f", v)
end

local function fmtBytes(n)
	if n >= 1073741824 then
		return string.format("%.2f GB", n / 1073741824)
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

local function line(label, value, color)
	return ui.row({ align = "center", gap = 8 }, {
		ui.label({ text = label, fontSize = 12, color = "on_surface_variant" }),
		ui.spacer({ flexGrow = 1 }),
		ui.label({ text = value, fontSize = 13, fontWeight = "semibold", color = color or "on_surface", maxLines = 1 }),
	})
end

local function title(glyph, text, tint)
	return ui.row({ align = "center", gap = 6 }, {
		ui.glyph({ name = glyph, size = 14, color = tint }),
		ui.label({ text = text, fontSize = 13, fontWeight = "bold", color = "on_surface" }),
	})
end

local function openrouterCard()
	local c = { title("coin", noctalia.tr("panel.openrouter"), ORANGE) }
	if type(orState) == "table" and orState.ok then
		local tint = balanceColor(orState.remaining)
		table.insert(c, line(noctalia.tr("panel.total"), money(orState.total)))
		table.insert(c, line(noctalia.tr("panel.used"), money(orState.used)))
		table.insert(c, line(noctalia.tr("panel.remaining"), money(orState.remaining), tint))
		local frac = orState.total > 0 and math.min(1, math.max(0, orState.used / orState.total)) or 0
		table.insert(c, ui.progress({ progress = frac, fill = tint, track = "on_surface/0.10", height = 5, radius = 2 }))
	else
		local msg = type(orState) == "table" and orState.message or noctalia.tr("panel.waiting")
		table.insert(c, ui.label({ text = msg, fontSize = 12, color = cfgColor("color_low", "#fb4934") }))
	end
	return ui.column(CARD, c)
end

local function ollamaCard()
	local c = { title("cpu", noctalia.tr("panel.ollama"), cfgColor("color_ollama", "#8ec07c")) }
	if type(ollama) ~= "table" then
		table.insert(c, ui.label({ text = noctalia.tr("panel.waiting"), fontSize = 12, color = "on_surface_variant" }))
	elseif not ollama.running then
		table.insert(c, ui.label({ text = noctalia.tr("panel.ollama_offline"), fontSize = 12, color = GRAY }))
	elseif not ollama.loaded then
		table.insert(c, ui.label({ text = noctalia.tr("panel.ollama_idle"), fontSize = 12, color = "on_surface_variant" }))
	else
		table.insert(c, line(ollama.model, fmtBytes(ollama.size), cfgColor("color_ollama", "#8ec07c")))
		if ollama.size > 0 then
			table.insert(c, ui.progress({
				progress = math.min(1, ollama.vram / ollama.size),
				fill = cfgColor("color_ollama", "#8ec07c"), track = "on_surface/0.10", height = 5, radius = 2,
			}))
			table.insert(c, ui.label({
				text = noctalia.tr("panel.gpu", { vram = fmtBytes(ollama.vram) }),
				fontSize = 11, color = "on_surface_variant",
			}))
		end
	end
	return ui.column(CARD, c)
end

local function render()
	local header = ui.row({ align = "center", gap = 8, paddingH = 4, paddingV = 2 }, {
		ui.label({ text = noctalia.tr("panel.title"), fontSize = 16, fontWeight = "bold", color = "on_surface" }),
		ui.spacer({ flexGrow = 1 }),
		ui.button({
			glyph = "refresh", variant = "ghost", controlSize = "sm", width = 24, height = 24,
			glyphSize = 13, tooltip = noctalia.tr("panel.refresh"), onClick = "onRefresh",
		}),
	})
	panel.render(ui.column({ gap = 6, flexGrow = 1, align = "stretch" }, {
		header,
		openrouterCard(),
		ollamaCard(),
		ui.spacer({ flexGrow = 1 }),
	}))
end

function onRefresh()
	noctalia.state.set("poll.cmd", (noctalia.state.get("poll.cmd") or 0) + 1)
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

function onOpen(_context)
	render()
end

render()
