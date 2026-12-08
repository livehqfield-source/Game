# Rules for any AI working in this repo

This repo is a **Roblox game** for HQ Live, written in **Luau** and synced into Roblox Studio with **Rojo**. A reviewer checks every change after you, so keep code simple and readable.
(The `web/` folder holds old browser-game experiments. Leave it alone unless asked.)
**Read `GAME_IDEA.md` first.** It describes the game and the build steps. Only build the step you are asked for.

## Where code goes (do not change the layout)
| Folder | Ends up in Roblox as | Use for |
|---|---|---|
| `src/server/` | ServerScriptService.Server | Game rules, money, saving, anything players must not cheat |
| `src/client/` | StarterPlayerScripts.Client | Screens, buttons, effects, camera, input |
| `src/shared/` | ReplicatedStorage.Shared | Settings (`Config.luau`), remotes, shared helpers |

File names decide the script type:
- `Name.server.luau` → Script (server)
- `Name.client.luau` → LocalScript (client)
- `Name.luau` → ModuleScript (use with `require`)

Do NOT edit `default.project.json` unless asked.

## Code rules
- Start every file with `--!strict`.
- Put numbers players might want tuned (prices, speeds, timers) in `src/shared/Config.luau`.
- **The server decides everything that matters.** Coins, damage, purchases, levels: change them only on the server. The client only asks (RemoteEvent) and the server checks the request is allowed (distance, cooldown, enough coins). Never trust a number sent from the client.
- Add new RemoteEvents to the `NAMES` list in `src/shared/Remotes.luau`.
- Wrap every DataStore call in `pcall`. Never save over data that failed to load.
- No `while true do` loop without a `task.wait()` inside. Use `task.wait/task.spawn/task.delay`, not `wait/spawn/delay`.
- Use one loop for many objects, not one script per object.
- Work on phones too: every action needs a touch button (ContextActionService or a GUI button), and GUIs use Scale sizes, not fixed pixels.

## Never
- Never copy another Roblox game or any existing game, film or brand: no names, characters, logos, maps or music. Original ideas only.
- Never use `require(<number>)` or insert free models that contain scripts (they often hide viruses/backdoors).
- Never use `loadstring`, HttpService calls, or anything that sends data out of Roblox.
- Never put API keys, passwords or webhooks in code.
- Nothing that breaks the Roblox Terms or community rules (no gambling for Robux, no real-money trading, keep it suitable for kids).

## Things you cannot do from code (say so in NOTES.md instead)
Detailed 3D models and terrain (simple maps built from parts by a server script are fine), uploading images or sounds, making Game Passes/Developer Products (you get their ID numbers from the Creator Dashboard), and publishing. Leave a clear TODO in NOTES.md for the human.

## When you finish
Update `NOTES.md`:
- What you added or changed (short)
- How to test it in Studio
- What's unfinished or buggy (be honest, it saves review time)
- TODOs for the human (map, IDs, assets)

Then commit with a clear message (`Add shop: first version`) and push.
