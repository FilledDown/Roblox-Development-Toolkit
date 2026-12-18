-- Server Script. Daily login rewards with a streak.
-- Claim once every 24 hours. Miss 48 hours and the streak starts over.
-- Gives Coins through leaderstats if there's a Coins stat, and fires the DailyReward
-- BindableEvent in ServerStorage so your own scripts can hand out anything else.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local DAY = 24 * 60 * 60

-- reward for each day of the streak, it loops after the last one
local REWARDS = { 50, 75, 100, 150, 200, 300, 500 }

local store = DataStoreService:GetDataStore("DailyRewards_v1")

local claim = Instance.new("RemoteFunction")
claim.Name = "ClaimDaily"
claim.Parent = ReplicatedStorage

local granted = ServerStorage:FindFirstChild("DailyReward") or Instance.new("BindableEvent")
granted.Name = "DailyReward"
granted.Parent = ServerStorage

local busy = {}

claim.OnServerInvoke = function(player)
	if busy[player] then return { ok = false, reason = "busy" } end
	busy[player] = true

	local now = os.time()
	local result

	-- UpdateAsync, not Get then Set: two servers can't both see "not claimed yet" and pay out twice
	local ok, err = pcall(store.UpdateAsync, store, "Player_" .. player.UserId, function(old)
		old = old or { last = 0, streak = 0 }
		local since = now - old.last
		if since < DAY then
			result = { ok = false, reason = "wait", seconds = DAY - since, streak = old.streak }
			return nil
		end
		local streak = if since < DAY * 2 then old.streak + 1 else 1
		result = { ok = true, streak = streak, amount = REWARDS[(streak - 1) % #REWARDS + 1] }
		return { last = now, streak = streak }
	end)

	busy[player] = nil
	if not ok then
		warn("daily reward failed for " .. player.Name .. ": " .. tostring(err))
		return { ok = false, reason = "error" }
	end

	if result.ok then
		local coins = player:FindFirstChild("leaderstats") and player.leaderstats:FindFirstChild("Coins")
		if coins then
			coins.Value += result.amount
		end
		granted:Fire(player, result.amount, result.streak)
	end
	return result
end

Players.PlayerRemoving:Connect(function(player)
	busy[player] = nil
end)
