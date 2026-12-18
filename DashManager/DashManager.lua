local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local CONFIG = {
	DashPower = 80,
	Cooldown = 1,
	DashKey = Enum.KeyCode.Q,
}

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera
local lastDash = 0

local function dash()
	if os.clock() - lastDash < CONFIG.Cooldown then return end

	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then return end

	-- dash where you're walking, or where the camera faces if you're standing still
	local dir = humanoid.MoveDirection
	if dir.Magnitude < 0.1 then
		dir = camera.CFrame.LookVector
	end
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude < 0.01 then return end
	dir = dir.Unit

	lastDash = os.clock()
	root.AssemblyLinearVelocity = Vector3.new(dir.X * CONFIG.DashPower, root.AssemblyLinearVelocity.Y, dir.Z * CONFIG.DashPower)
end

UserInputService.InputBegan:Connect(function(input, typing)
	if not typing and input.KeyCode == CONFIG.DashKey then
		dash()
	end
end)
