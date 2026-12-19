# ItemGiver

Give tools from `ServerStorage` to any player's backpack using a chat command.

### overview
Authorized players type `/give <player> <item>` in chat. The client script detects the command and fires it to the server. The server identifies and validates the sender, finds the player, clones the tool from `ServerStorage`, and drops it into their `Backpack` / `Inventory`.

### setup
1. In `ReplicatedStorage`, create two `RemoteEvent` objects named:
   - `GiveCommandEvent`
   - `GiveResponseEvent`

2. Place `ItemGiver.lua` in the `ServerScriptService` as a `Script`

3. Place `ItemGiverClient.lua` in the `StarterPlayerScripts` as a `LocalScript`

4. Add your UserId to `AUTHORIZED` in the server script:

```lua
local AUTHORIZED = {
	[8599316688] = true,
}
```

5. Place your tools inside `ServerStorage`. The item name in the command must match the tool's name exactly.

### usage
```
/give PlayerName Sword
/give PlayerName Fireball
/give Fourqua Knife
```

### troubleshooting
**"Item not found in ServerStorage"** - 
Make sure the tool is a direct child of `ServerStorage`, not inside a folder.

**"Player not found"** - 
The script does a partial name match. Make sure you are spelling enough of the name to identify them.

**Command fires but nothing happens** - 
Check that both `RemoteEvent` objects exist in `ReplicatedStorage` named `GiveCommandEvent` and `GiveResponseEvent`.

**Unauthorized message even though it's me** - 
Double check your UserId in the `AUTHORIZED` table. `roblox.com/users/USERNAME/profile`.

### notes
- Tools are cloned from `ServerStorage`. Can be changed to something like the `ReplicatedStorage`.
- Authorization is checked on the server so that clients cannot fake the command.
- Item name matching is case insensitive so `/give Fourqua sword` and `/give Fourqua Sword` both work.