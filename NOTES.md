# Game notes

## Current state: starter game
- Coins spawn around the map (`src/server/Coins.server.luau`). Touch one to collect it.
- Leaderboard shows "Coins" and saves between visits (`src/server/PlayerData.server.luau`).
- "+1" pop-up when you collect a coin (`src/client/CoinPopup.client.luau`).
- Settings in `src/shared/Config.luau`.

## How to test in Studio
1. Rojo connected (see README), then press **Play**.
2. Walk into the yellow coins. The leaderboard (top right) counts up.
3. Saving only works in Studio once: **Home → Game Settings → Security → Enable Studio Access to API Services**. The game must be published first (File → Publish to Roblox).

## Unfinished
- No map: coins spawn on the default baseplate.

## TODO for the human
- Game idea decided: see GAME_IDEA.md. Next: step 1 (map).
