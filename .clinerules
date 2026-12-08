# Rules for any AI building games in this repo

You are building small browser games for HQ Live. A reviewer checks and polishes every game after you, so keep the code simple and readable.

## Tech (do not change)
- Plain HTML + JavaScript + **Phaser 3** from `../../vendor/phaser.min.js`. No npm, no build step, no frameworks, no CDNs.
- Every game lives in its own folder: `games/<game-name>/` (lowercase-with-dashes).
- Start every new game by **copying `games/_template/`**. Keep its file layout:
  - `index.html`: loads Phaser and `game.js` only
  - `game.js`: all game code
  - `assets/`: images and sounds you make yourself (or none: shapes drawn in code are fine)
  - `NOTES.md`: fill this in (see below)
- Game size 720×1280 (portrait), scaled with `Phaser.Scale.FIT`, so it works on phones and desktops.

## Must work on phones
- Every control needs a **touch** version (tap, swipe or on-screen buttons) as well as keyboard.
- No hover-only actions. Buttons at least 64px.

## Every game needs
1. A title screen with a "Tap to play" start.
2. Score shown during play; best score saved in `localStorage`.
3. A game-over screen with the score and "Tap to play again".
4. Sound on/off button (if the game has sound).
5. No errors in the browser console.

## Never
- Never copy an existing game: no names, characters, art, music or levels from other games or films. Make original ideas and art.
- Never download assets from the internet. Draw shapes in code or make simple original art.
- Never add tracking, ads, logins, or network calls.
- Never put API keys or passwords in the code.
- Don't touch other games' folders or `vendor/`.

## When you finish
Fill in `games/<game-name>/NOTES.md`:
- What the game is (2 lines)
- Controls
- What works
- What's unfinished or buggy (be honest, it saves review time)

Then commit with a message like `Add <game-name>: first version` and push.

## Testing
Run a local server from the repo root: `npx serve .` (or `python -m http.server`) and open `http://localhost:3000/games/<game-name>/`. Opening the file directly will not work.
