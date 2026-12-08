# HQ Live Roblox Game

A free AI (Cline + OpenRouter) writes the game code in VS Code. Rojo copies it into Roblox Studio live. Claude reviews and fixes the code on GitHub.

- **Code** (rules, coins, shops, saving, screens) lives here in `src/` and is written in VS Code.
- **The 3D world** (map, buildings, items) is built in Roblox Studio and saved to Roblox when you publish.

## One-time setup on your PC

### 1. Install the programs
1. **Roblox Studio**: https://create.roblox.com → **Start Creating** → download and log in with your Roblox account.
2. **VS Code**: https://code.visualstudio.com
3. **Git**: https://git-scm.com/downloads (click Next through the installer)

### 2. Add the extensions in VS Code
Click **Extensions** (the 4 squares on the left) and install:
1. **Cline** (the AI)
2. **Rojo** (by evaera): connects VS Code to Studio
3. **Luau Language Server** (by JohnnyMorganz): underlines mistakes in the code

### 3. Connect the free AI
1. Make a free account at **https://openrouter.ai** → **Keys** → **Create key** → copy it.
   (Optional but worth it: add $10 credit once. Free models then allow ~1 000 requests a day instead of ~50.)
2. In VS Code click the **Cline** icon → **API Provider: OpenRouter** → paste the key (it stays on your PC; never paste it in a chat).
3. **Model:** search `free` and pick **qwen/qwen3-coder:free** (or a DeepSeek `:free` model).

### 4. Get this repo
VS Code → **Clone Git Repository** → paste `https://github.com/livehqfield-source/Game` → choose a folder → **Open**.

### 5. Connect VS Code to Roblox Studio (Rojo)
1. In VS Code press **Ctrl+Shift+P** → type **Rojo: Open menu** → Enter.
   - If it offers to **install Rojo**, click yes.
   - Click **Install Roblox Studio plugin**.
2. In the Rojo menu click **default.project.json** to start it. It shows "Serving on port 34872".
3. Open **Roblox Studio** → **New** → **Baseplate**.
4. Studio: **Plugins** tab → **Rojo** → **Connect**.
5. In Studio's **Explorer**, you'll see `ServerScriptService → Server` with the scripts. Press **Play**: yellow coins appear, walk into them.
6. **File → Publish to Roblox** once, so your map is saved online.

Every time you work: open the place in Studio, start Rojo in VS Code, click **Connect** in Studio.

## Making changes with Cline
Type for example:
> Read AGENTS.md and NOTES.md. Add a shop: a part called ShopPad in the workspace; when a player stands on it a shop screen opens where they can buy a speed boost for 25 coins. The server checks they have enough coins. Update NOTES.md, then commit and push.

Keep each request small: one feature at a time. When it's done, tell Claude: **"Review the Game repo"**.

**Rule:** change scripts in VS Code only, never inside Studio. Rojo overwrites Studio's copy of the scripts with the files here.
