local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local CONFIG = {
	MinFallDistance = 60, -- landing slower than this (studs/sec) doesn't hurt
	MaxFallDistance = 140, -- landing this fast or faster kills
}

-- by the time Landed fires the character has already stopped, so the speed has to be
-- tracked on the way down
local function watch(character)
	local humanoid = character:WaitForChild("Humanoid")
	local root = character:WaitForChild("HumanoidRootPart")
	local fastest = 0

	local fall = RunService.Heartbeat:Connect(function()
		if humanoid:GetState() == Enum.HumanoidStateType.Freefall then
			fastest = math.max(fastest, -root.AssemblyLinearVelocity.Y)
		end
	end)

	humanoid.StateChanged:Connect(function(_, state)
		if state ~= Enum.HumanoidStateType.Landed then return end

		if fastest >= CONFIG.MaxFallDistance then
			humanoid.Health = 0
		elseif fastest > CONFIG.MinFallDistance then
			local t = (fastest - CONFIG.MinFallDistance) / (CONFIG.MaxFallDistance - CONFIG.MinFallDistance)
			humanoid:TakeDamage(t * humanoid.MaxHealth)
		end
		fastest = 0
	end)

	humanoid.Died:Connect(function()
		fall:Disconnect()
	end)
end

local function onPlayer(player)
	player.CharacterAdded:Connect(watch)
	if player.Character then
		watch(player.Character)
	end
end

Players.PlayerAdded:Connect(onPlayer)
for _, player in Players:GetPlayers() do
	onPlayer(player)
end
