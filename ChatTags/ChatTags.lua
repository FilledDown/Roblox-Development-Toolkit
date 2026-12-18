-- LocalScript. Uses TextChatService since legacy chat is gone.
local TextChatService = game:GetService("TextChatService")

local ROLES = {
	-- [UserId] = tag name from STYLE
	[8599316688] = "Owner",
}

local STYLE = {
	Owner = { Text = "[Owner]", Color = Color3.fromRGB(255, 50, 50) },
	Admin = { Text = "[Admin]", Color = Color3.fromRGB(255, 165, 0) },
	Mod = { Text = "[Mod]", Color = Color3.fromRGB(50, 200, 100) },
}

TextChatService.OnIncomingMessage = function(message)
	local props = Instance.new("TextChatMessageProperties")
	local source = message.TextSource
	local tag = source and STYLE[ROLES[source.UserId]]
	if not tag then
		return props
	end

	props.PrefixText = string.format('<font color="#%s"><b>%s</b></font> %s', tag.Color:ToHex(), tag.Text, message.PrefixText)
	return props
end
