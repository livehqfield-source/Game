// Template game: tap the falling dots before they reach the bottom.
// Copy this folder to start a new game. Keep the three scenes: Title -> Play -> Over.
const W = 720, H = 1280;
const BEST_KEY = "template-best"; // change per game
const COLORS = { bg: 0x0E0B14, acc: 0x7C3AED, green: 0x4ADE80, text: "#FFFFFF", mute: "#A1A1AA" };
const best = () => Number(localStorage.getItem(BEST_KEY) || 0);

class Title extends Phaser.Scene {
  constructor() { super("Title"); }
  create() {
    this.add.text(W / 2, H * 0.38, "TEMPLATE", { fontFamily: "Arial", fontSize: "96px", fontStyle: "bold", color: COLORS.text }).setOrigin(0.5);
    this.add.text(W / 2, H * 0.46, "Tap the dots before they land", { fontFamily: "Arial", fontSize: "34px", color: COLORS.mute }).setOrigin(0.5);
    const play = this.add.text(W / 2, H * 0.62, "Tap to play", { fontFamily: "Arial", fontSize: "48px", color: COLORS.text }).setOrigin(0.5);
    this.tweens.add({ targets: play, alpha: 0.3, duration: 700, yoyo: true, repeat: -1 });
    this.add.text(W / 2, H * 0.7, `Best: ${best()}`, { fontFamily: "Arial", fontSize: "32px", color: COLORS.mute }).setOrigin(0.5);
    this.input.once("pointerdown", () => this.scene.start("Play"));
    this.input.keyboard.once("keydown-SPACE", () => this.scene.start("Play"));
  }
}

class Play extends Phaser.Scene {
  constructor() { super("Play"); }
  create() {
    this.score = 0; this.lives = 3; this.speed = 300;
    this.scoreText = this.add.text(30, 30, "Score: 0", { fontFamily: "Arial", fontSize: "40px", color: COLORS.text });
    this.livesText = this.add.text(W - 30, 30, "Lives: 3", { fontFamily: "Arial", fontSize: "40px", color: COLORS.text }).setOrigin(1, 0);
    this.dots = this.add.group();
    this.time.addEvent({ delay: 800, loop: true, callback: () => this.spawn() });
  }
  spawn() {
    const d = this.add.circle(Phaser.Math.Between(80, W - 80), -50, 50, Phaser.Math.RND.pick([COLORS.acc, COLORS.green]));
    d.setInteractive(new Phaser.Geom.Circle(50, 50, 70), Phaser.Geom.Circle.Contains); // bigger tap area for fingers
    d.on("pointerdown", () => { this.score++; this.scoreText.setText(`Score: ${this.score}`); this.speed += 8; d.destroy(); });
    this.dots.add(d);
  }
  update(_, dt) {
    for (const d of this.dots.getChildren().slice()) {
      d.y += (this.speed * dt) / 1000;
      if (d.y > H + 50) {
        d.destroy(); this.lives--; this.livesText.setText(`Lives: ${this.lives}`);
        if (this.lives <= 0) {
          if (this.score > best()) localStorage.setItem(BEST_KEY, String(this.score));
          return this.scene.start("Over", { score: this.score });
        }
      }
    }
  }
}

class Over extends Phaser.Scene {
  constructor() { super("Over"); }
  create({ score }) {
    this.add.text(W / 2, H * 0.38, "GAME OVER", { fontFamily: "Arial", fontSize: "88px", fontStyle: "bold", color: COLORS.text }).setOrigin(0.5);
    this.add.text(W / 2, H * 0.48, `Score: ${score}   Best: ${best()}`, { fontFamily: "Arial", fontSize: "40px", color: COLORS.mute }).setOrigin(0.5);
    this.add.text(W / 2, H * 0.62, "Tap to play again", { fontFamily: "Arial", fontSize: "48px", color: COLORS.text }).setOrigin(0.5);
    this.time.delayedCall(400, () => { // short delay so a stray tap doesn't restart instantly
      this.input.once("pointerdown", () => this.scene.start("Play"));
      this.input.keyboard.once("keydown-SPACE", () => this.scene.start("Play"));
    });
  }
}

new Phaser.Game({
  type: Phaser.AUTO, parent: "game", backgroundColor: COLORS.bg,
  scale: { mode: Phaser.Scale.FIT, autoCenter: Phaser.Scale.CENTER_BOTH, width: W, height: H },
  scene: [Title, Play, Over],
});
