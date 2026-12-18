# Checkpoints

Obby style checkpoints that save. Players respawn on the furthest stage they've reached, even after leaving and coming back.

---

## Overview

Every checkpoint part has a `Checkpoint` tag and a `Stage` number. Touching the next stage unlocks it, shows it on the leaderboard, and moves your respawn point there. The stage is saved to a DataStore when you leave.

---

## Setup

1. Put `Checkpoints.lua` in `ServerScriptService` as a `Script`.
2. For each checkpoint part:
   - add the tag `Checkpoint`
   - add a number attribute named `Stage` (1, 2, 3...)
3. Turn on API access to DataStores in Game Settings > Security if you want saving in Studio.

```lua
local CONFIG = {
	NoSkipping = true, -- only the next stage counts, no jumping ahead
	StoreName = "Checkpoints_v1",
}
```

---

## Examples

Set up checkpoints from a script instead of by hand:

```lua
local CollectionService = game:GetService("CollectionService")
for i, part in workspace.Stages:GetChildren() do
	part:SetAttribute("Stage", tonumber(part.Name))
	CollectionService:AddTag(part, "Checkpoint")
end
```

---

## Troubleshooting

**Touching a checkpoint does nothing**
Check the `Stage` attribute is a number, not a string. The output warns about tagged parts without one.

**Stage resets when I rejoin in Studio**
DataStores need API access turned on in Studio, or test in a live server.

---

## Notes

- Works next to `PlayerLeaderstatsManager`. It adds `Stage` to the same leaderstats folder.
- Dead players can't unlock stages, so you can't fall onto one.
