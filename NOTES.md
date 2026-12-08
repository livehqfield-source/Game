# Game notes

## Current state: step 3 (gun) done
- `src/server/Map.server.luau` builds the arena when the server starts (step 1, unchanged).
- `src/server/Teams.server.luau` splits players into Attackers/Defenders and spawns them on their team's pad (step 2, unchanged).
- `src/shared/Config.luau` gained a `Gun` table: Damage = 25, FireRate = 0.15 s, Range = 200, AmmoPerMag = 30, ReloadSeconds = 2.
- `src/shared/Remotes.luau` added `"Shoot"` to NAMES and returns the `Shoot` RemoteEvent.
- `src/server/Gun.server.luau` (new): server-authoritative rifle. On `Shoot` request it checks fire-rate cooldown and ammo, raycasts from the player's HumanoidRootPart in the direction they face (server-authoritative aim — the client sends no aim/damage/ammo numbers), and applies `Damage` to the hit Humanoid. Auto-reloads when empty.
- `src/client/Gun.client.luau` (new): touch-friendly "SHOOT" button (Scale sizes, works on mouse and tap) that fires the `Shoot` remote with a client-side debounce. Server is authoritative.
- `Config.CoinCount = 0`: coin spawning removed from the arena for now; coin and saving code kept intact.

## How to test in Studio
1. Rojo connected, press **Play**.
2. Teams service has "Attackers" (orange) and "Defenders" (teal); players spawn on their team's pad.
3. A "SHOOT" button appears bottom-right (Scale sizes, tap works on phones).
4. Aim your character at another player and press SHOOT. The target's health drops by 25 (4 shots = 100 health = defeat).
5. Fire 30 shots quickly: the weapon stops, waits 2 s, then reloads to 30.
6. Spam-click: the server ignores shots faster than FireRate (0.15 s).
7. Default Baseplate and default SpawnLocation are gone.

## Unfinished
- Rounds (step 4): buy phase, round timer, win conditions, "respawn only between rounds" — for now players respawn with default Roblox behaviour and refill ammo on respawn.
- The Core (step 5), buy menu (step 6), abilities (step 7), full HUD (step 8) not built yet.
- Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.
