# Game notes

## Current state: step 7 (abilities) done
- `src/server/Map.server.luau` builds the arena (step 1, unchanged).
- `src/server/Teams.server.luau` splits players into Attackers/Defenders (step 2, unchanged).
- `src/server/Gun.server.luau` + `src/client/Gun.client.luau` server-authoritative rifle (step 3, unchanged).
- `src/server/Rounds.server.luau` buy phase, round timer, elimination + Core wins, score to 7, side swap (step 4, unchanged).
- `src/server/Core.server.luau` + `src/client/Core.client.luau` plant/defuse/fuse (step 5, unchanged).
- `src/server/Buy.server.luau` + `src/client/Buy.client.luau` credits, shop, armor (step 6, unchanged).
- `src/shared/Abilities.server.luau` (new): server-authoritative ability cooldowns and activation.
  - Ability 1: **SmokeGrenade** — cooldown 20s, duration 5s. Blocks line-of-sight with a smoke cloud.
  - Ability 2: **Dash** — cooldown 15s, duration 1s. Quick dash forward; invulnerable for the duration.
  - Each player tracks per-ability cooldowns and active state on the server.
  - Client fires `Ability1` / `Ability2` remotes; server enforces cooldowns, sets active state, and broadcasts timing to the client.
  - Abilities reset on player respawn.
- `src/client/Abilities.client.luau` (new): touch button + E key for ability activation. Local cooldown bars display remaining time. Ability icons ("Smoke", "Dash") appear bottom-left; fade when on cooldown.
- `src/shared/Config.luau` gained an `Abilities` table: Ability1 (SmokeGrenade, 20s cooldown / 5s duration) and Ability2 (Dash, 15s cooldown / 1s duration). Plus `Buy`, `Shop`, `Gun`, `Rounds`, `Core` tables from earlier steps.
- `src/shared/Remotes.luau` added `"Ability1"` and `"Ability2"` to NAMES and returns the two RemoteEvents.

## How to test in Studio
1. Rojo connected, press **Play**.
2. Players spawn on their team's pad. A round starts: buy phase (20s, no shooting) → round (100s, shooting enabled).
3. During the round, press **E** (or tap the on-screen ability button) to activate an ability.
4. **SmokeGrenade**: a smoke cloud appears; line-of-sight is blocked for 5s. Cooldown 20s.
5. **Dash**: player dashes forward briefly; becomes invulnerable for 1s. Cooldown 15s.
6. Ability buttons fade when on cooldown and re-enable when ready.
7. First team to 7 round wins the match; sides swap after round 6.

## Unfinished
- Full HUD (step 8) not built yet. Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.