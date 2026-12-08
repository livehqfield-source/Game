# Game notes

## Current state: step 2 (teams) done
- `src/server/Map.server.luau` builds the arena when the server starts (see step 1 notes above).
- `src/server/Teams.server.luau` (new) handles team assignment and initial spawn:
  - Creates two Team objects in the Teams service: "Attackers" (Bright orange) and "Defenders" (Teal).
  - On PlayerAdded, assigns each player to the team with fewer players (even split; ties go to Attackers).
  - Links each SpawnLocation in workspace.Map to its team by name (`Attacker*` -> Attackers, `Defender*` -> Defenders), so Roblox auto-spawns players on their team's pad.
- `Config.CoinCount = 0`: coin spawning removed from the arena for now; coin and saving code kept intact.

## How to test in Studio
1. Rojo connected (see README), then press **Play**.
2. Teams service should contain "Attackers" (orange) and "Defenders" (teal).
3. Join as two players: one should be Attackers, the other Defenders (even split).
4. Join as a third player: they go to whichever team has fewer members.
5. Each player spawns on their team's coloured pad (attackers at Z=+45 orange end, defenders at Z=-45 teal end).
6. Default Baseplate and default SpawnLocation should be gone.

## Unfinished
- Guns (step 3), rounds (step 4), the Core (step 5), buy menu (step 6), abilities (step 7), HUD (step 8) not built yet.
- Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.
