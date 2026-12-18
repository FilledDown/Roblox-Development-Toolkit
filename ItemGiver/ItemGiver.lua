local Players = game:GetService("Players")
local ServerStorage = game:GetService("ServerStorage")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AUTHORIZED = {
	[8599316688] = true, -- put your UserId here
}

local GiveCommand = ReplicatedStorage:WaitForChild("GiveCommandEvent")
local GiveResponse = ReplicatedStorage:WaitForChild("GiveResponseEvent")

local function findPlayer(name)
	name = name:lower()
	for _, p in Players:GetPlayers() do
		if p.Name:lower():sub(1, #name) == name or p.DisplayName:lower():sub(1, #name) == name then
			return p
		end
	end
end

local function findTool(name)
	name = name:lower()
	for _, obj in ServerStorage:GetChildren() do
		if obj:IsA("Tool") and obj.Name:lower() == name then
			return obj
		end
	end
end

-- the client only sends text. who's allowed and what exists is decided here, never there
GiveCommand.OnServerEvent:Connect(function(sender, targetName, itemName)
	if not AUTHORIZED[sender.UserId] then
		GiveResponse:FireClient(sender, "You can't use /give.")
		return
	end
	if type(targetName) ~= "string" or type(itemName) ~= "string" or #targetName > 40 or #itemName > 60 then
		GiveResponse:FireClient(sender, "Usage: /give <player> <item>")
		return
	end

	local target = findPlayer(targetName)
	if not target then
		GiveResponse:FireClient(sender, "No player called " .. targetName)
		return
	end
	local tool = findTool(itemName)
	if not tool then
		GiveResponse:FireClient(sender, "No tool called " .. itemName .. " in ServerStorage")
		return
	end

	tool:Clone().Parent = target.Backpack
	GiveResponse:FireClient(sender, "Gave " .. tool.Name .. " to " .. target.Name)
end)
