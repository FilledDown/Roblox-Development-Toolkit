local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local GiveCommand = ReplicatedStorage:WaitForChild("GiveCommandEvent")
local GiveResponse = ReplicatedStorage:WaitForChild("GiveResponseEvent")
local channels = TextChatService:WaitForChild("TextChannels")

-- /give <player> <item>
channels:WaitForChild("RBXGeneral").OnIncomingMessage = function(message)
	local props = Instance.new("TextChatMessageProperties")
	if not message.TextSource or message.TextSource.UserId ~= player.UserId then
		return props
	end

	local target, item = message.Text:match("^/give%s+(%S+)%s+(.+)$")
	if target then
		GiveCommand:FireServer(target, item)
		props.Text = ""
	end
	return props
end

GiveResponse.OnClientEvent:Connect(function(text)
	channels:WaitForChild("RBXSystem"):DisplaySystemMessage(text)
end)
