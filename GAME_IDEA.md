# Game idea: HQ Strike (working title)

An original 5v5 tactical team shooter for Roblox. Attackers try to plant a **Core** at one of two sites, Defenders try to stop them or defuse it. One life per round. Original names, map, characters and look only: do not copy any existing game.

Keep it kid-friendly: no blood or gore. Defeated players fall over and fade out.

## Main loop
1. Players join and are split evenly into **Attackers** and **Defenders**.
2. **Buy phase** (20 s): players stand in their spawn and spend round credits on a gun.
3. **Round** (100 s): one life each. Attackers win by planting the Core and it exploding, or defeating all Defenders. Defenders win by defusing the Core, defeating all Attackers, or the timer running out before a plant.
4. Defeated players spectate a teammate until the round ends.
5. First team to **7 rounds** wins the match. Sides swap after round 6.
6. Winning players get Coins (the saved currency from the starter game).

## Build steps (do ONE at a time, test in Studio, then commit)
1. **Map**: a server script builds a small arena from parts: two team spawns at opposite ends, two Core sites labeled A and B, a middle area, and cover walls/crates. Original layout and colours.
2. **Teams**: Attackers (orange) and Defenders (teal). Even split when players join, spawn at the team's spawn.
3. **Gun**: one rifle. The client asks to shoot, the **server** does the raycast, checks fire rate and ammo, and applies damage. 100 health, respawn only between rounds.
4. **Rounds**: buy phase, round timer, win conditions, score, match end, side swap.
5. **The Core**: one random Attacker carries it. Hold E (or a touch button) for 4 s inside a site to plant. Defenders hold E for 7 s to defuse. 40 s fuse.
6. **Buy menu**: credits per round (win/loss/kill bonuses), 3–4 guns, light armor.
7. **Abilities**: 2 original abilities per player (for example a smoke cloud and a short dash), with cooldowns, checked on the server.
8. **HUD**: health, ammo, round timer, score, kill feed, "Core planted" alert. Must work on phones (Scale sizes, touch buttons).

## Settings
All tunable numbers (timers, damage, fire rate, prices, rounds to win) go in `src/shared/Config.luau`.
