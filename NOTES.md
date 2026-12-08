# Game notes

## Current state: step 5 (the Core) done
- `src/server/Map.server.luau` builds the arena (step 1, unchanged).
- `src/server/Teams.server.luau` splits players into Attackers/Defenders (step 2, unchanged).
- `src/server/Gun.server.luau` + `src/client/Gun.client.luau` server-authoritative rifle (step 3, unchanged).
- `src/server/Rounds.server.luau` buy phase, round timer, elimination wins, score to 7, side swap (step 4, unchanged).
- `src/shared/Config.luau` gained a `Core` table: PlantSeconds = 4, DefuseSeconds = 7, FuseSeconds = 40. Plus `Gun` and `Rounds` tables from earlier steps.
- `src/shared/Remotes.luau` added `"PlantCore"`, `"DefuseCore"`, `"CoreState"` to NAMES and returns the three RemoteEvents.
- `src/server/Core.server.luau` (new): server-authoritative Core mechanics.
  - At the start of each round, picks a random living Attacker to carry the Core (visible gold ball floating above them).
  - Carrier holds E (or touch button) for 4s inside a CoreSite (A or B) to plant. Server validates: carrier, phase = Round, inside site, alive. Moving away, dying, or releasing early cancels.
  - After plant: 40s fuse. If it expires, Attackers win the round.
  - Defenders hold E for 7s at the planted site to defuse. Defuse = Defenders win the round immediately.
  - Win results signaled via workspace attributes (`CoreForcedWinner`, `CorePlanted`, `CoreFuseEnd`) so Core.server and Rounds.server stay decoupled.
  - If carrier dies, a new random living Attacker becomes carrier.
- `src/client/Core.client.luau` (new): "PLANT"/"DEFUSE" touch button (Scale sizes, mobile-friendly) + E key via ContextActionService. Local progress bar while holding; fuse countdown when planted.
- `Rounds.server.luau` `roundWinner()` now checks Core conditions (forced winner, fuse expiry -> Attackers) before elimination.
- `Config.CoinCount = 0`: coin spawning removed from the arena for now; coin and saving code kept intact.

## How to test in Studio
1. Rojo connected, press **Play**.
2. Teams service has "Attackers" (orange) and "Defenders" (teal); players spawn on their team's pad.
3. A round starts: buy phase (20s, no shooting) -> round (100s, shooting enabled).
4. One random Attacker gets a gold Core ball above them. That player (carrier) sees a green "PLANT" button when near site A or B.
5. Carrier holds PLANT for 4s inside a site -> Core planted, gold ball moves to the site, 40s fuse starts. Defenders see a red "DEFUSE" button.
6. Fuse expires -> Attackers win the round. Or a Defender holds DEFUSE for 7s -> Defenders win immediately.
7. Round scores update; first to 7 round wins ends the match. Sides swap after round 6.
8. Elimination still works: last team standing wins the round if no Core action decides it first.

## Unfinished
- Buy menu (step 6), abilities (step 7), full HUD (step 8) not built yet.
- Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.