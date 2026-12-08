# Game notes

## Current state: step 4 (rounds) done
- `src/server/Map.server.luau` builds the arena (step 1, unchanged).
- `src/server/Teams.server.luau` splits players into Attackers/Defenders (step 2, unchanged).
- `src/server/Gun.server.luau` + `src/client/Gun.client.luau` server-authoritative rifle (step 3, unchanged).
- `src/shared/Config.luau` gained a `Rounds` table: BuyPhaseSeconds = 20, RoundSeconds = 100, RoundsToWin = 7, SwapAfterRound = 6. Plus the `Gun` table from step 3.
- `src/shared/Remotes.luau` added `"RoundState"` to NAMES and returns the `RoundState` RemoteEvent.
- `src/server/Rounds.server.luau` (new): server-authoritative round loop.
  - Buy phase (20s): everyone respawns on their team's pad, shooting disabled.
  - Round (100s): shooting enabled; last team standing wins the round.
  - Win conditions (elimination-based; Core plant/defuse added in step 5):
    * Attackers win the round by defeating all Defenders.
    * Defenders win the round by defeating all Attackers or by the timer running out.
  - Score tracked; first to 7 rounds wins the match (MatchEnd phase).
  - Sides swap after round 6 (before round 7).
  - No auto-respawn mid-round (Players.RespawnTime = 999); defeated players spectate until the next round.
  - Phase/time/score broadcast to clients via the `RoundState` remote and `workspace.RoundPhase` attribute (Gun.server reads it to block shooting in buy phase).
- `Config.CoinCount = 0`: coin spawning removed from the arena for now; coin and saving code kept intact.

## How to test in Studio
1. Rojo connected, press **Play**.
2. Teams service has "Attackers" (orange) and "Defenders" (teal); players spawn on their team's pad.
3. A round starts automatically: buy phase (20s, no shooting) → round (100s, shooting enabled).
4. Shoot enemy players (4 hits = 100 health = defeat). Defeated players stay out until the next round.
5. Round ends when one team is wiped or the timer runs out (defenders win on timer). Scores update; next round begins after a 5s round-end pause.
6. After round 6, sides swap (teams change ends).
7. First team to 7 round wins ends the match (MatchEnd phase).

## Unfinished
- The Core (step 5), buy menu (step 6), abilities (step 7), full HUD (step 8) not built yet. Round win conditions are elimination-based until the Core is added.
- Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.
