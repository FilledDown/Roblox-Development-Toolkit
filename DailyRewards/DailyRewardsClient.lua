-- LocalScript. Tries to claim on join and tells the player what happened.
-- Swap the chat messages out for your own UI if you want a popup.
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TextChatService = game:GetService("TextChatService")

local claim = ReplicatedStorage:WaitForChild("ClaimDaily")
local system = TextChatService:WaitForChild("TextChannels"):WaitForChild("RBXSystem")

local function hours(seconds)
	local h = math.floor(seconds / 3600)
	local m = math.floor(seconds % 3600 / 60)
	return h > 0 and (h .. "h " .. m .. "m") or (m .. "m")
end

task.wait(3)
local ok, res = pcall(claim.InvokeServer, claim)
if not ok or not res then return end

if res.ok then
	system:DisplaySystemMessage(string.format("Day %d streak! You got %d coins.", res.streak, res.amount))
elseif res.reason == "wait" then
	system:DisplaySystemMessage(string.format("Next daily reward in %s. Streak: %d days.", hours(res.seconds), res.streak))
end
