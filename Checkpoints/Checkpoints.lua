-- Server Script. Obby style checkpoints that save.
-- Tag every checkpoint part with "Checkpoint" and give it a number attribute called "Stage"
-- (1, 2, 3...). Players respawn on the highest stage they've reached, even after rejoining.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local DataStoreService = game:GetService("DataStoreService")

local CONFIG = {
	NoSkipping = true, -- if true you can only unlock the next stage, not jump ahead
	StoreName = "Checkpoints_v1",
}

local store = DataStoreService:GetDataStore(CONFIG.StoreName)
local spots = {}
local stageOf = {}
local loaded = {}

local function register(part)
	local stage = part:GetAttribute("Stage")
	if typeof(stage) ~= "number" then
		warn(part:GetFullName() .. " is tagged Checkpoint but has no Stage attribute")
		return
	end
	spots[stage] = part

	part.Touched:Connect(function(hit)
		local player = Players:GetPlayerFromCharacter(hit.Parent)
		if not player or not loaded[player] then return end
		local humanoid = hit.Parent:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then return end

		local current = stageOf[player]
		if stage <= current then return end
		if CONFIG.NoSkipping and stage ~= current + 1 then return end

		stageOf[player] = stage
		player.leaderstats.Stage.Value = stage
	end)
end

for _, part in CollectionService:GetTagged("Checkpoint") do
	register(part)
end
CollectionService:GetInstanceAddedSignal("Checkpoint"):Connect(register)

local function respawnAt(player, character)
	local spot = spots[stageOf[player]]
	if spot then
		-- wait a beat so the default spawn doesn't move them back
		task.defer(function()
			character:PivotTo(spot.CFrame + Vector3.new(0, 4, 0))
		end)
	end
end

Players.PlayerAdded:Connect(function(player)
	local ok, saved = pcall(store.GetAsync, store, "Player_" .. player.UserId)
	stageOf[player] = (ok and tonumber(saved)) or 1

	local stats = player:FindFirstChild("leaderstats") or Instance.new("Folder")
	stats.Name = "leaderstats"
	local stage = Instance.new("IntValue")
	stage.Name = "Stage"
	stage.Value = stageOf[player]
	stage.Parent = stats
	stats.Parent = player

	loaded[player] = ok
	player.CharacterAdded:Connect(function(character)
		respawnAt(player, character)
	end)
	if player.Character then
		respawnAt(player, player.Character)
	end
end)

local function save(player)
	if not loaded[player] then return end
	pcall(store.SetAsync, store, "Player_" .. player.UserId, stageOf[player])
end

Players.PlayerRemoving:Connect(function(player)
	save(player)
	stageOf[player] = nil
	loaded[player] = nil
end)

game:BindToClose(function()
	for _, p in Players:GetPlayers() do
		task.spawn(save, p)
	end
	task.wait(3)
end)
