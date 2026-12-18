local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local CONFIG = {
	DoubleJumpPower = 50,
}

local player = Players.LocalPlayer
local humanoid
local used = false

local function setup(character)
	humanoid = character:WaitForChild("Humanoid")
	used = false
	humanoid.StateChanged:Connect(function(_, state)
		if state == Enum.HumanoidStateType.Landed then
			used = false
		end
	end)
end

-- JumpRequest covers keyboard, gamepad and the mobile jump button
UserInputService.JumpRequest:Connect(function()
	if not humanoid or used then return end
	if humanoid:GetState() ~= Enum.HumanoidStateType.Freefall then return end

	local root = humanoid.Parent:FindFirstChild("HumanoidRootPart")
	if not root then return end

	used = true
	root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, CONFIG.DoubleJumpPower, root.AssemblyLinearVelocity.Z)
end)

player.CharacterAdded:Connect(setup)
if player.Character then
	setup(player.Character)
end
