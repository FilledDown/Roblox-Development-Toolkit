# RenderDistanceManager

Hides parts that are far away from the player, on that player's screen only.

---

## Overview

Tag the parts or models you want managed with `Cullable`. Every half second the script checks how far each tagged part is from your character and hides it if it's past the render distance. It uses `LocalTransparencyModifier`, so the part's real `Transparency` is never touched and nobody else's screen changes.

For streaming a whole map, turn on `Workspace.StreamingEnabled` instead. This script is for extra things you want gone sooner, like decorations, foliage and props.

---

## Setup

1. Put `RenderDistanceManager.lua` in `StarterPlayerScripts` as a `LocalScript`.
2. Tag your parts or models with `Cullable` (Tag Editor in the Model tab works).
3. Change the settings if you want:

```lua
local CONFIG = {
	Distance = 300, -- studs
	Every = 0.5, -- seconds between checks
	Tag = "Cullable",
}
```

---

## Examples

Tag a whole model and everything inside it gets managed:

```lua
game:GetService("CollectionService"):AddTag(workspace.Trees, "Cullable")
```

---

## Troubleshooting

**Nothing disappears**
Make sure the part or one of its ancestors has the `Cullable` tag.

**Parts flicker at the edge**
You're standing right on the line. Raise `Distance` a little.

---

## Notes

- Only tagged parts are checked, so it stays cheap even on big maps.
- Parts added later with the tag are picked up automatically.
