-- ModuleScript in ServerScriptService. require() it from your other server scripts.
local DataStoreService = game:GetService("DataStoreService")
local Players = game:GetService("Players")

local store = DataStoreService:GetDataStore("PlayerData_v1") -- bump to v2 to start everyone fresh

local DEFAULT_DATA = {
	Coins = 0,
	Level = 1,
	XP = 0,
}

local cache = {}
-- players whose load failed. we never save them, or the defaults would overwrite their real data
local broken = {}

local function key(player)
	return tostring(player.UserId)
end

local function load(player)
	local saved
	for attempt = 1, 3 do
		local ok, result = pcall(store.GetAsync, store, key(player))
		if ok then
			saved = result or {}
			break
		end
		warn("load failed for " .. player.Name .. " (try " .. attempt .. "): " .. tostring(result))
		task.wait(attempt * 2)
	end

	if not saved then
		broken[player] = true
		player:Kick("Couldn't load your save, rejoin in a minute. Your data is safe.")
		return
	end

	local data = {}
	for k, default in DEFAULT_DATA do
		data[k] = if saved[k] ~= nil then saved[k] else default
	end
	cache[player] = data
end

local function save(player)
	local data = cache[player]
	if not data or broken[player] then return end

	local ok, err = pcall(store.UpdateAsync, store, key(player), function()
		return data
	end)
	if not ok then
		warn("save failed for " .. player.Name .. ": " .. tostring(err))
	end
end

local DataStore = {}

function DataStore.Get(player, k)
	local data = cache[player]
	return data and data[k]
end

function DataStore.Set(player, k, value)
	local data = cache[player]
	if data then data[k] = value end
end

function DataStore.Increment(player, k, amount)
	local v = DataStore.Get(player, k)
	if type(v) == "number" then
		DataStore.Set(player, k, v + (amount or 1))
	end
end

DataStore.Save = save

Players.PlayerAdded:Connect(load)
for _, p in Players:GetPlayers() do
	task.spawn(load, p)
end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	cache[player] = nil
	broken[player] = nil
end)

-- the server gets about 30 seconds on shutdown, so save everyone at once instead of one by one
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

-- autosave so a crash only loses a few minutes
task.spawn(function()
	while true do
		task.wait(180)
		for _, p in Players:GetPlayers() do
			task.spawn(save, p)
		end
	end
end)

return DataStore
