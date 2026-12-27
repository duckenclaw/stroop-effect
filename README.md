<!-- brand:top -->
![Stroop Effect: Don't trust the colour. Trust the word.](.github/banner.png)

![Godot 4.8](https://img.shields.io/badge/Godot-4.8-009b4c?labelColor=2e2e2e&logo=godotengine&logoColor=white) ![language GDScript](https://img.shields.io/badge/language-GDScript-009b4c?labelColor=2e2e2e) ![license MIT](https://img.shields.io/badge/license-MIT-009b4c?labelColor=2e2e2e)

**[Play in the browser](https://sen.duckenclaw.eu/portfolio/stroop-effect)**
<!-- /brand:top -->

# Stroop Effect

A 3D endless runner about not believing your eyes. You are a cube on a three-lane track. Smash the obstacles of your colour for points; hit the wrong colour head-on and the run ends. But the cube lies about its colour. The only truth is a word at the top of the screen, and that word is printed in the wrong colour too.

The name comes from the [Stroop effect](https://en.wikipedia.org/wiki/Stroop_effect): naming the ink of a word is hard when the word says something else. It started as my first ever game, made for Brackeys Game Jam in 2019, and this is the remaster.

## Highlights

- **Endless track** built from hand-made blocks, in stages without end that get harder with distance and score
- **Pickups** that change your colour, repaint or destroy what's ahead, and let you double jump, fly or survive a crash
- **Profiles, a shop, skins, shapes, trails and destruction effects**, paid for only with points scored in runs
- **Ten achievements** for the shop, the stages and the score
- **Keyboard, gamepad and touch** controls, menus included
- **Custom shaders** for outlines, comic shading, three ways to destroy a block and the tinted world

## Controls

| Action | Keys | Gamepad | Touch |
|---|---|---|---|
| Change lane | A / D or ← / → | D-pad, left stick | Swipe left / right |
| Jump | Space, W or ↑ | A | Swipe up, tap |
| Slam | S or ↓ | X | Swipe down |
| Pause | Esc | Start | Pause button |

## Run it

Needs Godot 4.8.

```bash
git clone https://github.com/duckenclaw/stroop-effect
godot --path stroop-effect
```

Run this way, F1 lists the keys of the [dev mode](docs/gdd/tech/dev-mode.md). Exported builds don't have it.

## Building

Install the export templates that match your editor, then import once and export by preset name:

```bash
godot --path . --headless --import
godot --path . --headless --export-release "Web"
```

Presets: `Web`, `macOS`, `Windows Desktop`, `Linux/X11`, `iOS`, `Android`, `Android Play Store`. Builds go to `build/`. A web build has to be served, not opened as a file:

```bash
python3 -m http.server 8000 --directory build/web
```

The [export page](docs/gdd/tech/export.md) has the details for each platform.

## Design and code

- [Game design document](docs/GDD.md): every mechanic, obstacle, pickup and stage, with its numbers. Best opened in Obsidian.
- [Architecture](docs/gdd/tech/architecture.md): how the design maps to scenes and scripts, and recipes for adding content.

The numbers in the design document are checked against the game with `tools/gdd_check.gd`.

## License

[MIT](LICENSE)

<!-- brand:end -->
---

<a href="https://sen.duckenclaw.eu"><img src=".github/duckclaw-icon.png" width="40" alt="DuckenClaw"></a>

Made by [DuckenClaw](https://sen.duckenclaw.eu), game developer and designer. More projects in my [portfolio](https://sen.duckenclaw.eu/portfolio).
<!-- /brand:end -->
