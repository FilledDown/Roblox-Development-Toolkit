local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local CONFIG = {
	BarWidth = 300,
	BarHeight = 22,
	HealthyColor = Color3.fromRGB(80, 200, 100),
	LowColor = Color3.fromRGB(220, 60, 60),
}

local player = Players.LocalPlayer

local gui = Instance.new("ScreenGui")
gui.Name = "HealthBar"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local back = Instance.new("Frame")
back.Size = UDim2.fromOffset(CONFIG.BarWidth, CONFIG.BarHeight)
back.Position = UDim2.new(0.5, -CONFIG.BarWidth / 2, 1, -55)
back.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
back.BorderSizePixel = 0
back.Parent = gui
Instance.new("UICorner", back).CornerRadius = UDim.new(0, 6)

local fill = Instance.new("Frame")
fill.Size = UDim2.fromScale(1, 1)
fill.BackgroundColor3 = CONFIG.HealthyColor
fill.BorderSizePixel = 0
fill.Parent = back
Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 6)

local label = Instance.new("TextLabel")
label.Size = UDim2.fromScale(1, 1)
label.BackgroundTransparency = 1
label.TextColor3 = Color3.new(1, 1, 1)
label.TextSize = 13
label.Font = Enum.Font.GothamBold
label.ZIndex = 2
label.Parent = back

local function show(health, max)
	local pct = math.clamp(health / max, 0, 1)
	TweenService:Create(fill, TweenInfo.new(0.15), {
		Size = UDim2.fromScale(pct, 1),
		BackgroundColor3 = CONFIG.LowColor:Lerp(CONFIG.HealthyColor, pct),
	}):Play()
	label.Text = math.floor(health) .. " / " .. math.floor(max)
end

local function track(character)
	local humanoid = character:WaitForChild("Humanoid")
	show(humanoid.Health, humanoid.MaxHealth)
	humanoid.HealthChanged:Connect(function(health)
		show(health, humanoid.MaxHealth)
	end)
end

player.CharacterAdded:Connect(track)
if player.Character then
	track(player.Character)
end
