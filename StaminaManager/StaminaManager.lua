local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local CONFIG = {
	WalkSpeed = 16,
	SprintSpeed = 28,
	MaxStamina = 100,
	DrainRate = 20, -- per second while sprinting
	RegenRate = 10, -- per second while not
	RegenDelay = 1, -- seconds after you stop before it starts coming back
}

local player = Players.LocalPlayer
local stamina = CONFIG.MaxStamina
local rested = 0
local tired = false

-- stamina lives in an attribute so any UI script can show it:
-- player:GetAttributeChangedSignal("Stamina"):Connect(...)
player:SetAttribute("Stamina", stamina)
player:SetAttribute("MaxStamina", CONFIG.MaxStamina)

RunService.Heartbeat:Connect(function(dt)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then return end

	local shift = UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) or UserInputService:IsKeyDown(Enum.KeyCode.RightShift)
	local moving = humanoid.MoveDirection.Magnitude > 0

	-- once you run dry you have to let go of shift before sprinting again, otherwise it stutters at 0
	if not shift then tired = false end

	if shift and moving and stamina > 0 and not tired then
		humanoid.WalkSpeed = CONFIG.SprintSpeed
		stamina = math.max(0, stamina - CONFIG.DrainRate * dt)
		rested = 0
		if stamina == 0 then tired = true end
	else
		humanoid.WalkSpeed = CONFIG.WalkSpeed
		rested += dt
		if rested >= CONFIG.RegenDelay then
			stamina = math.min(CONFIG.MaxStamina, stamina + CONFIG.RegenRate * dt)
		end
	end

	player:SetAttribute("Stamina", math.floor(stamina))
end)

player.CharacterAdded:Connect(function()
	stamina = CONFIG.MaxStamina
	tired = false
end)
