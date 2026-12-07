--!nonstrict
-- Headless service: polls OpenRouter credits and local Ollama, publishes two
-- state keys ("or" and "ollama") that the bar and panel render. The panel's
-- refresh button bumps "poll.cmd".

local CREDITS_URL = "https://openrouter.ai/api/v1/credits"
local OLLAMA_URL = "http://localhost:11434/api/ps"
local AUTH_PATH = "~/.pi/agent/auth.json"

-- Secret is read at runtime only; never logged, never put in state.
local function readKey()
	local text = noctalia.readFile(noctalia.expandPath(AUTH_PATH))
	if text then
		local data = noctalia.json.decode(text)
		local key = type(data) == "table" and type(data.openrouter) == "table" and data.openrouter.key
		if type(key) == "string" and key ~= "" then
			return key
		end
	end
	local env = noctalia.getenv("OPENROUTER_API_KEY")
	if type(env) == "string" and env ~= "" then
		return env
	end
	return nil
end

local function orFail(code, message)
	noctalia.state.set("or", { ok = false, code = code, message = message })
end

local orBusy, ollamaBusy = false, false

local function fetchCredits()
	if orBusy then
		return
	end
	local key = readKey()
	if not key then
		orFail("no_key", noctalia.tr("status.no_key"))
		return
	end
	orBusy = true
	local accepted = noctalia.http({
		url = CREDITS_URL,
		headers = { "Authorization: Bearer " .. key, "Accept: application/json" },
	}, function(res)
		orBusy = false
		if not res.ok then
			orFail("network", noctalia.tr("status.network"))
		elseif res.status ~= 200 then
			orFail("http", noctalia.tr("status.http_error", { status = res.status }))
		else
			local data = noctalia.json.decode(res.body)
			local d = type(data) == "table" and data.data
			local total, used = type(d) == "table" and tonumber(d.total_credits), type(d) == "table" and tonumber(d.total_usage)
			if not total or not used then
				orFail("bad_json", noctalia.tr("status.bad_json"))
				return
			end
			noctalia.state.set("or", {
				ok = true,
				total = total,
				used = used,
				remaining = total - used,
				at = os.time(),
			})
		end
	end)
	if not accepted then
		orBusy = false
		orFail("refused", noctalia.tr("status.refused"))
	end
end

local function fetchOllama()
	if ollamaBusy then
		return
	end
	ollamaBusy = true
	local accepted = noctalia.http({ url = OLLAMA_URL, headers = { "Accept: application/json" } }, function(res)
		ollamaBusy = false
		-- Connection refused (Ollama stopped) arrives as ok=false: report offline.
		if not res.ok or res.status ~= 200 then
			noctalia.state.set("ollama", { running = false })
			return
		end
		local data = noctalia.json.decode(res.body)
		local models = type(data) == "table" and data.models
		local m = type(models) == "table" and models[1]
		if type(m) == "table" then
			noctalia.state.set("ollama", {
				running = true,
				loaded = true,
				model = m.name or m.model or "?",
				size = tonumber(m.size) or 0,
				vram = tonumber(m.size_vram) or 0,
				count = #models,
			})
		else
			noctalia.state.set("ollama", { running = true, loaded = false })
		end
	end)
	if not accepted then
		ollamaBusy = false
		noctalia.state.set("ollama", { running = false })
	end
end

local function pollAll()
	fetchCredits()
	fetchOllama()
end

noctalia.state.watch("poll.cmd", pollAll)

noctalia.setUpdateInterval(math.max(15, tonumber(noctalia.getConfig("refresh_interval_sec")) or 60) * 1000)

function update()
	pollAll()
end

orFail("loading", noctalia.tr("status.loading"))
pollAll()

-- Settings changed: re-apply the poll rate and tell the bar/panel to re-render so
-- colour and threshold changes show immediately.
function onConfigChanged()
	noctalia.setUpdateInterval(math.max(15, tonumber(noctalia.getConfig("refresh_interval_sec")) or 60) * 1000)
	noctalia.state.set("cfg.rev", (noctalia.state.get("cfg.rev") or 0) + 1)
end
