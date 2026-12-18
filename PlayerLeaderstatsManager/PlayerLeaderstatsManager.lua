-- ModuleScript in ServerScriptService. Shows stats on the player list and saves them.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")

local store = DataStoreService:GetDataStore("LeaderstatsData_v1")

local STATS = {
	Coins = 0,
	Kills = 0,
	Deaths = 0,
}

local loaded = {}

local function key(player)
	return tostring(player.UserId)
end

local function setup(player)
	local ok, saved = pcall(store.GetAsync, store, key(player))
	if not ok then
		-- don't hand out empty stats that would then get saved over the real ones
		player:Kick("Couldn't load your stats, rejoin in a minute.")
		return
	end
	saved = saved or {}

	local folder = Instance.new("Folder")
	folder.Name = "leaderstats"
	for name, default in STATS do
		local v = Instance.new("IntValue")
		v.Name = name
		v.Value = saved[name] or default
		v.Parent = folder
	end
	folder.Parent = player
	loaded[player] = true
end

local function save(player)
	if not loaded[player] then return end
	local folder = player:FindFirstChild("leaderstats")
	if not folder then return end

	local data = {}
	for name in STATS do
		local v = folder:FindFirstChild(name)
		if v then data[name] = v.Value end
	end
	local ok, err = pcall(store.UpdateAsync, store, key(player), function()
		return data
	end)
	if not ok then
		warn("couldn't save stats for " .. player.Name .. ": " .. tostring(err))
	end
end

local Leaderstats = {}

function Leaderstats.Get(player, name)
	local v = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild(name)
	return v and v.Value
end

function Leaderstats.Set(player, name, value)
	local v = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild(name)
	if v then v.Value = value end
end

function Leaderstats.Increment(player, name, amount)
	local v = Leaderstats.Get(player, name)
	if v then Leaderstats.Set(player, name, v + (amount or 1)) end
end

Leaderstats.Save = save

Players.PlayerAdded:Connect(setup)
for _, p in Players:GetPlayers() do
	task.spawn(setup, p)
end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	loaded[player] = nil
end)

game:BindToClose(function()
	local left = #Players:GetPlayers()
	for _, p in Players:GetPlayers() do
		task.spawn(function()
			save(p)
			left -= 1
		end)
	end
	while left > 0 do
		task.wait()
	end
end)

return Leaderstats
