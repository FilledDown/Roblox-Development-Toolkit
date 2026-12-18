# DailyRewards

Daily login rewards with a streak. Claim once a day, and the reward grows each day you come back. Miss two days and the streak starts over.

---

## Overview

The server keeps the last claim time and the streak per player. A claim goes through `UpdateAsync`, so even if the same player is in two servers at once they can't get paid twice. The reward goes into a `Coins` leaderstat if there is one, and a `DailyReward` BindableEvent fires so you can give anything else.

---

## Setup

1. Put `DailyRewards.lua` in `ServerScriptService` as a `Script`.
2. Put `DailyRewardsClient.lua` in `StarterPlayerScripts` as a `LocalScript`.
3. Edit the reward list:

```lua
-- one entry per day of the streak, loops after the last one
local REWARDS = { 50, 75, 100, 150, 200, 300, 500 }
```

The `ClaimDaily` RemoteFunction and `DailyReward` BindableEvent are created by the script.

---

## Examples

Give something other than coins:

```lua
game.ServerStorage:WaitForChild("DailyReward").Event:Connect(function(player, amount, streak)
	if streak == 7 then
		game.ServerStorage.Sword:Clone().Parent = player.Backpack
	end
end)
```

---

## Troubleshooting

**Nothing happens on join**
The client waits 3 seconds before claiming so leaderstats exist first. Check the output for "daily reward failed".

---

## Notes

- Uses `os.time()` on the server, so changing your computer clock doesn't do anything.
- The client only asks. The server decides if you get paid.
