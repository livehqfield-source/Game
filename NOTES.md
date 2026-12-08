# Game notes

## Current state: step 8 (HUD) done
- `src/server/Map.server.luau` builds the arena (step 1, unchanged).
- `src/server/Teams.server.luau` splits players into Attackers/Defenders (step 2, unchanged).
- `src/server/Gun.server.luau` + `src/client/Gun.client.luau` server-authoritative rifle (step 3, unchanged).
- `src/server/Rounds.server.luau` buy phase, round timer, elimination + Core wins, score to 7, side swap (step 4, unchanged).
- `src/server/Core.server.luau` + `src/client/Core.client.luau` plant/defuse/fuse (step 5, unchanged).
- `src/server/Buy.server.luau` + `src/client/Buy.client.luau` credits, shop, armor (step 6, unchanged).
- `src/server/Abilities.server.luau` + `src/client/Abilities.client.luau` SmokeGrenade + Dash (step 7, unchanged).
- `src/client/HUD.client.luau` (new): HUD displaying health, ammo, round timer, score, kill feed, and "Core planted" alert. All UI uses Scale sizes for phone compatibility.
- `src/shared/Config.luau` gained a `HUD` table (HealthBarWidth, AmmoBarWidth, KillFeedDuration) plus `Abilities`, `Buy`, `Shop`, `Gun`, `Rounds`, `Core` tables from earlier steps.
- `src/shared/Remotes.luau` added `"HUDState"` to NAMES and returns the HUDState RemoteEvent.

## How to test in Studio
1. Rojo connected, press **Play**.
2. Players spawn on their team's pad. A round starts: buy phase (20s, no shooting) → round (100s, shooting enabled).
3. HUD appears: health bar (top-left, green→red as health drops), ammo bar (top-right), scoreboard (top-center), round timer (center-top, counts down from 100s), kill feed (center-bottom, fades after 3s).
4. Take damage → health bar updates color and width.
5. Fire weapon → ammo bar decreases; reload refills.
6. Kill another player → kill feed entry appears and fades after 3s.
7. Core planted → "Core planted" alert (implementation detail in Core scripts).
8. Round ends → scores update, sides swap after round 6. First to 7 round wins the match.

## Unfinished
- No further steps beyond HUD per GAME_IDEA.md. Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.