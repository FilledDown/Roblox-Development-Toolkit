-- LocalScript. Hides tagged parts that are far from the player.
-- Tag anything you want managed with "Cullable" (Tag Editor, or CollectionService in a script).
-- For whole-map streaming, turn on Workspace.StreamingEnabled instead, this is for extra stuff
-- like decorations that you want gone sooner.
local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")

local CONFIG = {
	Distance = 300,
	Every = 0.5, -- seconds between checks
	Tag = "Cullable",
}

local player = Players.LocalPlayer
local parts = {}

local function add(inst)
	if inst:IsA("BasePart") then
		parts[inst] = true
	end
	for _, d in inst:GetDescendants() do
		if d:IsA("BasePart") then
			parts[d] = true
		end
	end
end

local function remove(inst)
	parts[inst] = nil
	for _, d in inst:GetDescendants() do
		parts[d] = nil
	end
end

for _, inst in CollectionService:GetTagged(CONFIG.Tag) do
	add(inst)
end
CollectionService:GetInstanceAddedSignal(CONFIG.Tag):Connect(add)
CollectionService:GetInstanceRemovedSignal(CONFIG.Tag):Connect(remove)

local maxSq = CONFIG.Distance * CONFIG.Distance

while true do
	task.wait(CONFIG.Every)
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if root then
		local here = root.Position
		for part in parts do
			if part.Parent then
				local d = part.Position - here
				-- LocalTransparencyModifier only changes what this player sees, the real Transparency is left alone
				part.LocalTransparencyModifier = (d.X * d.X + d.Y * d.Y + d.Z * d.Z) > maxSq and 1 or 0
			else
				parts[part] = nil
			end
		end
	end
end
