-- Uses Roblox's own ban API (Players:BanAsync), so bans work across every server in the game
-- and catch alt accounts too. No DataStore needed.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AUTHORIZED = {
	[8599316688] = true, -- put your UserId here
}

local CommandEvent = ReplicatedStorage:WaitForChild("CommandEvent")
local ResponseEvent = ReplicatedStorage:WaitForChild("ResponseEvent")

local UNITS = { m = 60, h = 3600, d = 86400 }

local function reply(player, text)
	ResponseEvent:FireClient(player, text)
end

local function findPlayer(name)
	name = name:lower()
	for _, p in Players:GetPlayers() do
		if p.Name:lower():sub(1, #name) == name or p.DisplayName:lower():sub(1, #name) == name then
			return p
		end
	end
end

-- "30m", "2h", "7d" or "perm". returns seconds, -1 for forever
local function parseTime(text)
	if text:lower() == "perm" then return -1 end
	local n, unit = text:lower():match("^(%d+)([mhd])$")
	return n and tonumber(n) * UNITS[unit]
end

local commands = {}

function commands.kick(sender, args)
	local target = args[1] and findPlayer(args[1])
	if not target then return reply(sender, "Usage: /kick <player> <reason>") end
	if target == sender then return reply(sender, "You can't kick yourself.") end

	local reason = table.concat(args, " ", 2)
	target:Kick(reason ~= "" and reason or "Kicked by a moderator")
	reply(sender, "Kicked " .. target.Name)
end

function commands.ban(sender, args)
	local target = args[1] and findPlayer(args[1])
	local duration = args[2] and parseTime(args[2])
	if not target or not duration then return reply(sender, "Usage: /ban <player> <30m|2h|7d|perm> <reason>") end
	if target == sender then return reply(sender, "You can't ban yourself.") end

	local reason = table.concat(args, " ", 3)
	if reason == "" then reason = "Banned by a moderator" end

	local ok, err = pcall(Players.BanAsync, Players, {
		UserIds = { target.UserId },
		ApplyToUniverse = true,
		Duration = duration,
		DisplayReason = reason,
		PrivateReason = "Banned by " .. sender.Name .. " (" .. sender.UserId .. ")",
		ExcludeAltAccounts = false,
	})
	reply(sender, ok and ("Banned " .. target.Name .. (duration < 0 and " for good" or " for " .. args[2])) or ("Ban failed: " .. tostring(err)))
end

function commands.unban(sender, args)
	local userId = tonumber(args[1])
	if not userId then return reply(sender, "Usage: /unban <userId>") end

	local ok, err = pcall(Players.UnbanAsync, Players, { UserIds = { userId }, ApplyToUniverse = true })
	reply(sender, ok and ("Unbanned " .. userId) or ("Unban failed: " .. tostring(err)))
end

-- anything can come through a RemoteEvent, so check every argument before touching it
CommandEvent.OnServerEvent:Connect(function(sender, command, args)
	if not AUTHORIZED[sender.UserId] then
		return reply(sender, "You can't use that command.")
	end
	if type(command) ~= "string" or not commands[command] or type(args) ~= "table" or #args > 50 then
		return
	end
	for _, a in args do
		if type(a) ~= "string" or #a > 200 then return end
	end
	commands[command](sender, args)
end)
