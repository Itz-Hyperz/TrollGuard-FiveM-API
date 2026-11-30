# BossFirewall-TrollGuard for FiveM

FiveM port of the original BossFirewall plugin.  
Uses the **TrollGuard** API to block players whose Discord ID is marked as `active = true`.

## How it works

1. Player connects → resource grabs their Discord identifier (`discord:XXXXXXXXXXXXXXXX`).
2. Calls `https://trollguard.boss.software/api/checkuser/USER_ID`.
3. If the API returns `"active": true` → connection is rejected with a kick message.
4. If `"active": false` (or API fails) → player is allowed in.

## Requirements

- FiveM server (cerulean / artifact that supports `PerformHttpRequest` and `playerConnecting` deferrals).
- Players **must** have Discord linked in their FiveM account (otherwise they are rejected).
- Optional: [Badger_Discord_API](https://github.com/JaredScar/Badger_Discord_API) – not strictly required (we read the identifier ourselves), but listed as a dependency for servers that already use it.

## Installation

1. Drop the `BossFirewall-FiveM` folder into your `resources` directory.
2. Add to `server.cfg`:
   ```cfg
   ensure BossFirewall-FiveM
   ```
   (Place it after any Discord-related resources if you use them.)
3. Edit `config.lua` if you want a custom kick message, webhook, or debug mode.
4. Restart the server or `ensure BossFirewall-FiveM`.

## Config options (`config.lua`)

| Option | Description |
|--------|-------------|
| `Config.API_URL` | Base URL of the PTD check endpoint |
| `Config.KickMessage` | Message shown when a player is blocked |
| `Config.Debug` | Extra console prints |
| `Config.Webhook` | Optional Discord webhook when someone is blocked |

## Notes

- Fail-open on API errors (player is allowed if the TrollGuard API is down). Change the logic in `server.lua` if you prefer fail-closed.
- No database / permanent ban list is written – it only checks live against the PTD API every connect.
- Compatible with most ban systems; this simply prevents the connection before the player fully joins.

## Credits

Original plugin by ThatGuyHyperz / Boss Software.  
FiveM rewrite for use with Discord identifiers + Badger_Discord_API ecosystem.
