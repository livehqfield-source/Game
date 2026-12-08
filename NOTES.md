# Game notes

## Current state: step 6 (buy menu) done
- `src/server/Map.server.luau` builds the arena (step 1, unchanged).
- `src/server/Teams.server.luau` splits players into Attackers/Defenders (step 2, unchanged).
- `src/server/Gun.server.luau` + `src/client/Gun.client.luau` server-authoritative rifle (step 3, unchanged).
- `src/server/Rounds.server.luau` buy phase, round timer, elimination + Core wins, score to 7, side swap (step 4, unchanged).
- `src/server/Core.server.luau` + `src/client/Core.client.luau` plant/defuse/fuse (step 5, unchanged).
- `src/shared/Buy.luau` (new): pure shared logic for credits, shop items, armor, purchase validation, and kill reporting.
- `src/server/Buy.server.luau` (new): wires the shared Buy module to remotes, player lifecycle, and round-start credit awarding.
- `src/client/Buy.client.luau` (new): touch-friendly buy menu GUI (Scale sizes, desktop+mobile) showing credits, 4 purchasable guns (Rifle free, SMG 500, Shotgun 700, Sniper 1100) and light armor (400). Server validates all purchases; client sends desired item name, server deducts credits and equips.
- `src/shared/Config.luau` gained a `Buy` table (BaseCredits = 800, Win/Loss/Kill bonuses) and a `Shop` table (Guns prices + Armor). Plus `Gun`, `Rounds`, `Core` tables from earlier steps.
- `src/shared/Remotes.luau` added `"BuyItem"` and `"CreditUpdate"` to NAMES.

## How to test in Studio
1. Rojo connected, press **Play**.
2. Players spawn on their team's pad. A round starts automatically: buy phase (20s, shooting disabled).
3. A "BUY MENU" appears bottom-center. Credits balance updates after each round.
4. In the buy menu: Rifle is FREE; SMG costs 500 cr, Shotgun 700, Sniper 1100, Armor 400 (grants +25 max HP).
5. Click BUY → server deducts credits and equips the item; the selection persists through the round.
6. After the buy phase, the round (100s) starts. Players spawn with their chosen gun and armor.
7. Kill feeds update; credits award (win/loss/kill bonuses) appear at the start of the next buy phase.
8. First team to 7 round wins the match; sides swap after round 6.

## Unfinished
- Full HUD (step 8) not built yet. Buy menu fully functional; Core win conditions work alongside elimination; coins disabled.
- Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.