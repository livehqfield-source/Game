# Game notes

## Current state: step 1 (map) done
- `src/server/Map.server.luau` builds the arena when the server starts:
  - Everything lives in a Folder in workspace called "Map".
  - Flat floor 200 x 120 studs (size from `src/shared/Config.luau`: MapWidth, MapDepth, WallHeight). Default Baseplate removed.
  - Outer walls 20 studs high around the edge so players can't fall off.
  - Attacker spawn (orange pad) at one end with 5 SpawnLocations; Defender spawn (teal pad) at the other end with 5 SpawnLocations.
  - Core sites A and B on the defender half: coloured square floors with a floating BillboardGui letter above each. Site parts tagged "CoreSite" (CollectionService) with attribute SiteName = "A" or "B".
  - Middle area connecting both sides, with at least 3 routes from attacker spawn to the sites.
  - Cover: jumpable 4-stud-high wood crates and unjumpable 6-stud-high walls/crates around both sites and the middle.
  - All parts Anchored; simple colours/materials (Concrete, Wood, Metal). Original layout.
- `Config.CoinCount = 0`: coin spawning removed from the arena for now; coin and saving code kept intact.
- `Coins.server.luau` still exists but spawns nothing while CoinCount is 0.

## How to test in Studio
1. Rojo connected (see README), then press **Play**.
2. Workspace should contain a Folder "Map" with the floor, 4 outer walls, two coloured spawn pads, and sites A and B.
3. Default Baseplate and default SpawnLocation should be gone.
4. Sites A and B should have CollectionService tag "CoreSite" and attribute SiteName ("A"/"B"), plus a floating billboard letter above each floor.
5. 5 orange SpawnLocations on the attacker pad and 5 teal ones on the defender pad.
6. Walk the map: confirm 3 routes (left, center, right) from attacker spawn to each site, and that cover parts are Anchored.

## Unfinished
- Teams (step 2), guns (step 3), rounds (step 4) not built yet.
- Coins are disabled (CoinCount = 0); raise CoinCount in Config to bring coin spawning back.

## TODO for the human
- Game Passes/Developer Products cannot be made from code (IDs come from the Creator Dashboard).
- Detailed 3D models/terrain, images, sounds and publishing cannot be done from code.
