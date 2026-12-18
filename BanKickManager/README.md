# BanKickManager

Chat based ban and kick system. Authorized players type `/ban`, `/kick` or `/unban` in chat to moderate.

---

## Overview

Two scripts. The client one reads commands out of chat and sends them to the server with a `RemoteEvent`. The server one checks the sender is authorized, checks every argument, then does the work.

Bans use Roblox's built-in `Players:BanAsync`, so a ban applies to every server of your game right away, survives server restarts, and also catches alt accounts. No DataStore needed.

---

## Setup

1. In `ReplicatedStorage`, create two `RemoteEvent` objects named:
   - `CommandEvent`
   - `ResponseEvent`

2. Put `BanKickManager.lua` in `ServerScriptService` as a `Script`.

3. Put `BanKickClient.lua` in `StarterPlayerScripts` as a `LocalScript`.

4. Add your UserId to `AUTHORIZED` in the server script:

```lua
local AUTHORIZED = {
	[8599316688] = true, -- your UserId
}
```

5. Publish the game. `BanAsync` doesn't work in an unpublished place.

---

## Commands

| Command | Usage | Example |
|---|---|---|
| Kick | `/kick <user> <reason>` | `/kick Fourqua griefing` |
| Ban | `/ban <user> <time> <reason>` | `/ban Fourqua 1d cheating` |
| Unban | `/unban <userId>` | `/unban 8599316688` |

**Time formats for `/ban`:**
- `30m` 30 minutes
- `2h` 2 hours
- `7d` 7 days
- `perm` forever

Names match the start of a username or display name, so `/kick fourq` works.

---

## Troubleshooting

**"You can't use that command."**
Your UserId isn't in `AUTHORIZED` in `BanKickManager.lua`.

**Ban failed in Studio**
`BanAsync` needs a published game. Test kicks in Studio, test bans in a live server.

---

## Notes

- The server never trusts the client. Anything sent through a RemoteEvent is type checked before it's used.
- You can see and manage every ban in the Creator Dashboard too, under your experience's moderation settings.
- The ban reason is shown to the banned player. The private reason (who banned them) is only visible to you.
