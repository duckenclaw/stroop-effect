---
id: architecture
name: Architecture
type: tech
tags: [gdd/tech]
aliases: [Code structure, Folder layout]
category: code
status: prototype
updated: 2026-12-27
---

# Architecture

How the design maps onto the Godot project. Read this before adding an obstacle, pickup or stage.

## Design → code map

```mermaid
flowchart LR
  UI["UI<br/>ui.gd"] -- game_started --> P["Player<br/>player.gd"]
  UI -- game_started --> CAM["Camera"]
  UI -- game_started --> MUS["MusicController"]
  P -- "start_game · lose · pause" --> T["TerrainController"]
  P -- "match_color · color_clear" --> T
  T -- points_awarded --> P
  T -- stage_changed --> MUS
  P -- "points · color · tint · effects · lose" --> UI
  P -- "points_changed" --> T
  P -- tint_changed --> WT["WorldTint"]
  P -- "contact · slam_ended" --> CAM
```

Signals are connected in `src/world.tscn`.

| GDD page | Numbers | Behavior |
|---|---|---|
| [Mechanics](../mechanics/README.md) | Constants at the top of each script; stage, difficulty and speed values on `TerrainController` in `world.tscn` | `src/player/`, `src/controllers/` |
| [Obstacles](../obstacles/README.md) | Shapes and animations in each scene | `src/terrain/obstacles/obstacle.gd`, `ramp.gd` |
| [Pickups](../pickups/README.md) | Durations in `player.gd`, ranges on `TerrainController`, chances on each spawner | `src/player/player.gd`, `src/terrain/collectible/` |
| [Stages](../stages/README.md) | Lengths and difficulty on `TerrainController`, block weights in `src/terrain/terrain_pool.tres` | `src/controllers/terrain_controller.gd` |
| [Look & feel](../feel/README.md) | Constants, materials, shader uniforms | `src/player/`, `src/ui/`, `assets/resources/` |

**Where a number lives:** every page lists it under `source:`. The game is right, the GDD follows; `tools/gdd_check.gd` compares the two.

**Watch out:** a value set in `world.tscn` wins over the default in the script. The speed increase is set there.

## Folders

| Path | Contents |
|---|---|
| `src/world.tscn` | The one main scene |
| `src/globals/` | `Game`, `Settings`, `Profiles` and `Achievements` autoloads, `PlayerProfile`, `ColorUtil` |
| `src/player/` | Player and its parts: sensor, score, skin, sounds, trail, puffs, burst, ramp rider |
| `src/cosmetics/` | `Cosmetics`: the list of everything in the shop. `Destruction`: plays the effect on a block |
| `src/controllers/` | Terrain, camera, music, world tint, warm-up |
| `src/terrain/terrains/` | Blocks by stage, plus `special/` |
| `src/terrain/obstacles/`, `collectible/`, `scenery/` | What blocks are made of |
| `src/ui/` | HUD, menus, touch controls |
| `assets/` | Models, sounds, materials, shaders, font |
| `store/` | Logo source and store page material (ignored by Godot) |
| `docs/`, `tools/` | This GDD, its tools and [dev mode](dev-mode.md) (ignored by Godot) |
| `override.cfg` | Loads dev mode when the game runs from this folder |

## Autoloads
`Game` finds the player, terrain, UI and camera for everyone else. It holds no game state: the score belongs to the player, the stage to the terrain.

`Settings` holds the choices every profile shares and saves them to `user://settings.cfg`.

`Profiles` knows who is playing and saves what they earned. See [Profiles & points](../mechanics/profiles-and-points.md).

`Achievements` hears about scores, stages and purchases and unlocks what they earn. See [Achievements](../mechanics/achievements.md).

## Groups
`color-change`, `color-match`, `color-clear`, `double-jump`, `flight` and `shield` mark pickups; the player looks up what to do by group. `ramp` marks ramps. Obstacles also carry an `obstacle` group, which no script uses.

## Warm-up
A shader is built the first time it is drawn, which freezes web builds for a moment. `warmup.gd` draws every effect once, too small to see, while the menu loads. **Anything with a new shader or particles that first appears during a run belongs in its `scenes` list in `world.tscn`.** Skins and destruction effects are picked up from `Cosmetics`.

## Recipes
**New pickup:** make a scene in `src/terrain/collectible/` with an `Area3D` in a new global group. Add a line to `_pickup_handlers` in `player.gd` and a handler. For a timed one use `TimedEffect.attach()`; the HUD chip comes for free. Put it in spawners and in the warm-up list. Then a page from the pickup template.

**New obstacle:** copy one from `src/terrain/obstacles/`, keep the `Mesh`, `Collider` and `Hitbox/Collider` names, change the sizes. Place it in blocks. Then a page from the obstacle template.

**New skin:** write a shader with a `base_color` uniform that only changes its brightness, and add a line to `ITEMS` in `cosmetics.gd`. The outline, the shop and the warm-up come for free. **New shape:** model it in Blender inside a 0.98 m cube with smooth normals, or the outline splits. Add it to `player_shapes.blend`, export with `export_glb.py`, and add a line to `ITEMS` with the object's name as id. **New trail:** a `Shape` in `trail.gd` and a line in `ITEMS`. Then add it to [Skins, shapes & trails](../feel/cosmetics.md).

**New destruction effect:** a `.gdshaderinc` in `assets/resources/shaders/destruction/` with `move()`, `remains()` and `paint()`, which turn `progress` into a picture; `block.gdshaderinc` explains them. Add two short shaders that include it, one for the block and one for its outline, copied from `burn`. Then a line in `ITEMS` with `shader`, `outline` and `time`. With `halves` the block is drawn twice; with `debris` it is also filled with cubes. Then add it to [Destruction effects](../feel/destruction.md).

**New achievement:** a line in `LIST` in `achievements.gd` with a `kind`, `stage` or `score`. The announcement and the menu come for free. Another sort of goal needs a rule in the same file and something that reports it. Then add it to [Achievements](../mechanics/achievements.md).

**New color:** add an outline and a toon material with the same file name, add the name and tint to `ColorUtil`, and the material to `obstacle_materials` in `terrain_controller.tscn`.

**New block:** see [Stages](../stages/README.md#add-a-block).

## Commands

```bash
godot --path .                                                      # play
godot --headless --path . --script tools/gdd_check.gd               # GDD vs game
godot --headless --path . --script tools/gdd_check.gd -- --write    # update the GDD's numbers and tables
```
