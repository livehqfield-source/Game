# HQ Live Games

Small browser games. A free AI (Cline + OpenRouter) builds the first version, then Claude reviews, tests and polishes it.

## One-time setup on your PC
1. Install **VS Code**: https://code.visualstudio.com
2. Install **Git**: https://git-scm.com/downloads (click Next through the installer)
3. In VS Code: **Extensions** (the 4 squares on the left) → search **Cline** → **Install**.
4. Make a free account at **https://openrouter.ai** → **Keys** → **Create key** → copy it.
   (Optional but worth it: add $10 credit once. Free models then allow ~1 000 requests a day instead of ~50.)
5. In VS Code click the **Cline** icon → **API Provider: OpenRouter** → paste your key (it stays on your PC; never paste it in a chat).
   **Model:** search `free` and pick **qwen/qwen3-coder:free** (or a DeepSeek `:free` model).
6. Get this repo: VS Code → **Clone Git Repository** → paste `https://github.com/livehqfield-source/Game` → choose a folder → **Open**.

## Making a game
In Cline, type for example:
> Read AGENTS.md. Make a new game in games/sky-hopper by copying games/_template. It's an endless runner: a small robot runs right, tap to jump over gaps and spikes, speed increases over time. Add it to index.html. Fill in NOTES.md, then commit and push.

Keep each request small and clear. When it's done, tell Claude: **"Review sky-hopper"**.

## Playing a game on your PC
Cline can run `npx serve .` in the terminal, then open http://localhost:3000/games/<game-name>/
