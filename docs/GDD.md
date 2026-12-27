---
class: gdd
genre:
  - platform
  - arcade
game-themes:
  - psychedelic
platforms:
  - Web
game-engine: Godot
game-modes: Singleplayer
graphics: 3D
player-perspective: 3rd person
---

# Stroop Effect — Game Design Document

*Working draft · v0.3 · 2026-12-26*

This file is the hub. Details live in [`docs/gdd/`](gdd/): one file per [mechanic](gdd/mechanics/README.md), [obstacle](gdd/obstacles/README.md), [pickup](gdd/pickups/README.md) and [stage](gdd/stages/README.md), plus [look & feel](gdd/feel/README.md) and [technical](gdd/tech/README.md) pages. Each has YAML frontmatter with its numbers and where in the game they come from. Best viewed in Obsidian (open the repo root as a vault); see [Working on this GDD](gdd/_meta/README.md).

It describes the game **as it is built**. The hub has no tuning numbers, so they can't go stale here.

---

## 1. Pitch

**Stroop Effect** is a 3D endless runner about not believing your eyes. The player is a cube on a three-lane track. Obstacles of the player's color can be smashed for points; the wrong color ends the run. But the cube lies about its color. The only truth is a word at the top of the screen, and that word is printed in the wrong color too.

The name comes from the psychological effect: naming the ink of a word is hard when the word says a different color. Here the player does it at speed, with a wall coming at them.

**Genre:** Endless runner / arcade score attack
**Engine:** Godot 4.8 (GL Compatibility)
**Platforms:** Web now, Steam next, phones later ([Q10](gdd/decisions.md))
**Audience:** TBD
**References:** TBD
**Pillars** *(read from the current design; to be confirmed, [Q12](gdd/decisions.md))*
1. **The word is the truth.** Everything else about the player's color misleads, on purpose.
2. **Smash, don't just dodge.** Only smashing and collecting score, so greed pulls the player into danger.
3. **Fair hits.** The right color is easy to take, the wrong one kills only head-on.

---

## 2. Theme

No story, no characters. A dreamlike dusk with loud comic-book blocks in front. The world itself takes on the false color, as if everything were in on the trick.

---

## 3. Core Loop

1. **Read** the word: that is the true color.
2. **Scan** the obstacles ahead for that color.
3. **Smash** the matching ones; dodge, jump or slam past the rest.
4. **Grab** a Color Change to raise the multiplier. Now everything is different: back to 1.
5. The track gets faster until one head-on mistake ends the run. Restart is instant.

---

## 4. Controls

| Action | Keyboard | Gamepad | Touch |
|---|---|---|---|
| Move one lane left / right | A / D or ← / → | D-pad or left stick | Swipe left / right |
| Jump | Space, W or ↑ | A or D-pad up | Swipe up or tap |
| Slam (in the air) | S or ↓ | X, D-pad or stick down | Swipe down |
| Pause | Esc | Start | Pause button |
| Restart after a crash | R, Enter or Space | A | Restart button |

Details: [Touch controls](gdd/mechanics/touch-controls.md), [Input map](gdd/tech/input-map.md).

---

## 5. Color

| Topic | Summary | File |
|---|---|---|
| True and false color | The word names the true color; the cube and the word's ink wear a false one | [true-and-false-color.md](gdd/mechanics/true-and-false-color.md) |
| Contact | Right color: smashed. Wrong color: blocked from the side, deadly head-on | [obstacle-contact.md](gdd/mechanics/obstacle-contact.md) |

**Easier colors**, a switch in Options, is the first version of the game: the cube shows its true color. See [Easier colors](gdd/mechanics/true-and-false-color.md#easier-colors).

Blue, green and red ship today. More, and stranger, "colors" such as iron or cheese are an [idea](tasks/more-textures.md).

---

## 6. Movement

| Move | In short | File |
|---|---|---|
| Lanes | Three lanes, one press each, also in the air | [lane-movement.md](gdd/mechanics/lane-movement.md) |
| Jump | Clears low obstacles | [jump.md](gdd/mechanics/jump.md) |
| Slam | Dive; bounces high off the right color | [slam.md](gdd/mechanics/slam.md) |

---

## 7. Pickups

| Pickup | Effect |
|---|---|
| [Color Change](gdd/pickups/color-change.md) | New true and false color, multiplier up |
| [Color Match](gdd/pickups/color-match.md) | Obstacles just ahead take the player's color |
| [Color Clear](gdd/pickups/color-clear.md) | Breaks the player's color ahead, for points |
| [Double Jump](gdd/pickups/double-jump.md) | One extra jump in the air, for a while |
| [Flight](gdd/pickups/flight.md) | Jumping hovers, for a while |
| [Shield](gdd/pickups/shield.md) | Survives one crash, for a while |

---

## 8. Obstacles

| Kind | Obstacles |
|---|---|
| One lane | [Low](gdd/obstacles/low-obstacle.md), [High](gdd/obstacles/high-obstacle.md), [Long](gdd/obstacles/long-obstacle.md), [Long high](gdd/obstacles/long-high-obstacle.md) |
| Across lanes | [Wide](gdd/obstacles/wide-obstacle.md), [Wide high](gdd/obstacles/wide-high-obstacle.md), [Ultrawide](gdd/obstacles/ultrawide-obstacle.md) |
| Moving | [Strafing](gdd/obstacles/hmoving-obstacle.md), [Pounding](gdd/obstacles/vmoving-obstacle.md) |
| Helpful | [Ramp](gdd/obstacles/ramp.md) |

---

## 9. Progression

| Topic | Summary | File |
|---|---|---|
| Score | One point per smash or pickup, times a multiplier that runs out | [scoring-and-streak.md](gdd/mechanics/scoring-and-streak.md) |
| Speed | Grows with distance and with score, no limit | [speed-ramp.md](gdd/mechanics/speed-ramp.md) |
| Track | Endless belt of hand-made blocks in random order, harder ones more often as the run goes on | [terrain-belt.md](gdd/mechanics/terrain-belt.md) |
| Stages | No last one: a gate, new music for the first three, and a [harder mix](gdd/mechanics/difficulty.md) of blocks | [stages](gdd/stages/README.md) |
| Profiles | Who is playing, their best scores and points to spend | [profiles-and-points.md](gdd/mechanics/profiles-and-points.md) |
| Achievements | Ten, for the shop, the stages and the score | [achievements.md](gdd/mechanics/achievements.md) |
| A run | Menu → run → crash → instant restart | [run-flow.md](gdd/mechanics/run-flow.md) |

---

## 10. Look & Feel

| Topic | Summary | File |
|---|---|---|
| World | Muted dusk sky and haze, tinted by the false color | [world-look.md](gdd/feel/world-look.md) |
| Skins, shapes, trails, shop | Looks bought with points; they never change the hue | [cosmetics.md](gdd/feel/cosmetics.md) |
| Player effects | Trail, puffs, color burst | [player-effects.md](gdd/feel/player-effects.md) |
| Destruction effects | Smashed obstacles burn, fall into cubes or split in two; chosen in the shop | [destruction.md](gdd/feel/destruction.md) |
| Camera | Fixed behind the cube, trauma-based shake | [camera.md](gdd/feel/camera.md) |
| Audio | One track per stage, scores that rise in pitch | [audio.md](gdd/feel/audio.md) |
| Interface | Black and white pixel style | [hud-and-menus.md](gdd/feel/hud-and-menus.md) |

---

## 11. Current State

**Playable:** everything on this page, from menu to restart, on keyboard, gamepad and touch.

**Not there yet:** achievements on Steam, a tutorial for power-ups.

**Out of scope:** story, multiplayer.

---

## 12. Future

Tracked in [tasks](tasks.base):

- [Effects for the special pickups](tasks/special-pickup-vfx.md)
- [Splitting paths](tasks/splitting-paths.md)
- [More textures to turn into](tasks/more-textures.md)

---

## 13. Technical

How the design maps to the Godot project: [Technical overview](gdd/tech/README.md).

| Topic | File |
|---|---|
| Design → code map, folders, signals, recipes | [architecture.md](gdd/tech/architecture.md) |
| Input actions | [input-map.md](gdd/tech/input-map.md) |
| Bodies and areas | [physics.md](gdd/tech/physics.md) |
| Materials, shaders, color names | [materials-and-shaders.md](gdd/tech/materials-and-shaders.md) |
| `project.godot` choices | [project-settings.md](gdd/tech/project-settings.md) |
| Export targets | [export.md](gdd/tech/export.md) |

---

## 14. Reference

- [Glossary](gdd/glossary.md): true color, take, block, gate and the rest.
- [Decisions & open questions](gdd/decisions.md)
- [Working on this GDD](gdd/_meta/README.md): Obsidian setup, frontmatter, templates, drift check.
