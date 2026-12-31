--- @since 26.8.15
-- Move files between the two Macs from inside yazi.
--   plugin snd send   send the selected (or hovered) files with bin/snd
--   plugin snd drop   open a box to drag files onto; bin/rcv fetches them into the current folder
--
-- Terminals turn a drag into pasted text (the escaped path on the Mac that shows the
-- terminal), and yazi ignores pastes unless an input is open. Hence the box.

local M = {}

local targets = ya.sync(function()
	local paths = {}
	for _, f in pairs(cx.active.selected) do
		paths[#paths + 1] = tostring(f.url)
	end
	if #paths == 0 and cx.active.current.hovered then
		paths[1] = tostring(cx.active.current.hovered.url)
	end
	return paths
end)

local cwd = ya.sync(function() return tostring(cx.active.current.cwd) end)

local function notify(level, content, timeout)
	ya.notify { title = "snd", content = content, level = level, timeout = timeout }
end

-- Returns stdout, or nil after showing what went wrong.
local function run(program, args)
	local output, err = Command(program):arg(args):stdin(Command.NULL):output()
	if not output then
		notify("error", string.format("Can't run %s: %s", program, err), 10)
	elseif not output.status.success then
		local lines = {}
		for line in output.stderr:gmatch("[^\r\n]+") do
			lines[#lines + 1] = line
		end
		notify("error", table.concat(lines, "\n", math.max(1, #lines - 4)), 15)
	else
		return output.stdout
	end
end

local function send()
	local paths = targets()
	if #paths == 0 then
		return notify("warn", "Nothing to send", 3)
	end

	local what = #paths == 1 and paths[1]:match("[^/]+$") or #paths .. " items"
	notify("info", "Sending " .. what .. "…", 3)

	local out = run("snd", paths)
	if out then
		notify("info", what .. ": " .. (out:match("snd: (sent to [^\r\n]+)") or "sent"), 5)
	end
end

-- The dropped text, or nil if cancelled.
local function ask()
	local input = ya.input {
		title = "Drag files here (Esc to cancel):",
		pos = { "center", w = 70 },
		realtime = true,
		debounce = 0.3,
	}

	local before = 0
	while true do
		local value, event = input:recv()
		if event == 1 then
			return value
		elseif event ~= 3 then
			return nil
		end

		-- A path that shows up all at once was dropped, not typed: don't wait for Enter.
		if #value - before >= 10 and value:find("^%s*['\"]?/") then
			ya.emit("input:close", {})
			return value
		end
		before = #value
	end
end

local function drop()
	local dir = cwd() -- before the transfer: the user may browse elsewhere meanwhile
	local text = ask()
	if not text or not text:find("%S") then
		return
	end

	notify("info", "Fetching…", 3)
	local out = run("rcv", { "--dropped", dir, text })
	if not out then
		return
	end

	local first, count = nil, 0
	for path in out:gmatch("[^\r\n]+") do
		first, count = first or path, count + 1
	end
	if first and cwd() == dir then
		ya.emit("reveal", { first })
	end
	notify("info", count == 1 and "Got " .. first:match("[^/]+$") or "Got " .. count .. " items", 5)
end

function M:entry(job)
	if job.args[1] == "send" then
		send()
	elseif job.args[1] == "drop" then
		drop()
	else
		notify("error", "Usage: plugin snd send|drop", 5)
	end
end

return M
