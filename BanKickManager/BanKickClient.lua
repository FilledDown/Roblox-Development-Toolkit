local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
local CommandEvent = ReplicatedStorage:WaitForChild("CommandEvent")
local ResponseEvent = ReplicatedStorage:WaitForChild("ResponseEvent")
local channels = TextChatService:WaitForChild("TextChannels")

local COMMANDS = { kick = true, ban = true, unban = true }

-- /kick <player> <reason>, /ban <player> <time> <reason>, /unban <userId>
channels:WaitForChild("RBXGeneral").OnIncomingMessage = function(message)
	local props = Instance.new("TextChatMessageProperties")
	if not message.TextSource or message.TextSource.UserId ~= player.UserId then
		return props
	end

	local command, rest = message.Text:match("^/(%a+)%s*(.*)$")
	command = command and command:lower()
	if command and COMMANDS[command] then
		local args = {}
		for word in rest:gmatch("%S+") do
			table.insert(args, word)
		end
		CommandEvent:FireServer(command, args)
		props.Text = ""
	end
	return props
end

ResponseEvent.OnClientEvent:Connect(function(text)
	channels:WaitForChild("RBXSystem"):DisplaySystemMessage(text)
end)
