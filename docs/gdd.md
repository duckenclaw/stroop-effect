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

# Overview

---

**Stroop Effect** is a 3D endless runner built in Godot 4.6 for the web. The player is a cube that runs forward down a three-lane track while the world scrolls past it. The player always *has* a color; so does every obstacle. Matching colors destroy each other. Mismatched colors kill.

The twist the game is named for lives in the HUD: the player's current color is shown as a **word** at the top of the screen, rendered in a false color that the player's cube wears too, and that is never the color the word names. Reading "RED" printed in blue above a blue cube while a green wall closes in is the cognitive load the whole design is built around.

> This document describes the game **as it is currently built**. Values are taken from the source, not from intent.

## Gameplay

The player runs forward automatically. There is no speed control and no way to stop. Three inputs matter: switch lane, jump, and slam.

Obstacles arrive in a continuous stream. Each one is blue, green, or red. So is the player.

- **Obstacle color matches the player's** — running into it destroys it in a neon dissolve and scores a point.
- **Obstacle color does not match** — running into it head-on ends the run immediately. Moving sideways into it only sends the player back to the free track.
- **Changing track toward a matching obstacle** takes it even on the slightest touch.
- **Slamming down onto a matching obstacle** from the air destroys it *and* bounces the player upward at 1.5× normal jump velocity, which is the only way to reach the higher pickups.
- **Slamming down onto a mismatched obstacle** is harmless — the player simply plays a jump animation and does not die. Only the front hitbox is lethal.

The player's color changes only by collecting a Color Change pickup, which also raises the score multiplier. Everything else in the run is about surviving long enough for that multiplier to matter.

The run ends on a single head-on mismatched collision. There are no lives and no checkpoints.

## Story and setting

There is none. The game has no narrative, no characters, and no text beyond the HUD, the menu, and the tutorial panel. It is a pure arcade score-attack.

## Art theme

Psychedelic, and almost entirely procedural — there are very few authored textures in the project.

The background is a dusky dreamscape that stays darker and duller than anything the player has to react to. Saturated blue, green and red are reserved for gameplay.

**Sky.** `assets/resources/world.gdshader` is a `shader_type sky` shader: a fixed vertical gradient (indigo, plum, a dusty-rose horizon, dark teal below) with slow, ink-like bands drifting through it. The bands come from warped 3D noise sampled on `EYEDIR`, and fade out at the horizon so the vanishing point, where obstacles appear, stays clean. Band strength and speed are uniforms; the colors are set in `environment.tres`.

**Light and haze.** `environment.tres` uses a fixed ambient color rather than light from the sky, so object colors never shift. Depth fog in the horizon color runs from 45 to 130 units; nothing nearer is tinted. Its color follows the sky's `horizon_color`.

**World tint.** `src/controllers/world_tint.gd` fades the sky, haze, track and scenery into the player's false color over 1.2 s whenever it changes. Only the hue moves: each color keeps its own lightness and stays at 60% saturation or less, so the obstacles still stand out. The colors in the material files are the untinted palette. A new color uniform there has to be set in the file and listed in the script to be tinted.

**Ground.** `assets/resources/materials/terrain.tres` uses `shaders/track.gdshader`: dark, matte and unshaded, with lines between the lanes, glowing edges, and cross-stripes that make speed readable. Stripes repeat every 2.5 units from each block's center, so 15 and 20 unit blocks join without a seam.

**Scenery.** `src/terrain/scenery/` keeps a fixed pool of 30 shapes (stacked slabs, pebble trails, rings) floating beside the track. They move with `Game.scroll_speed()`, slower the further out they are, and wrap to the far end. Like pickups they are round, so they stay large, muted and at least 8 units from the track's center.

**Objects.** Every colored object uses `outline.gdshader`, an inverted-hull outline: `render_mode cull_front`, `VERTEX += NORMAL * outline_thickness` in the vertex stage, flat `outline_color` in the fragment stage. The outline color is black on all materials. The *visible* color comes from `next_pass`, which points at a `toon_cel.gdshader` material in `toon-materials/`: hard light bands, halftone dots at the shadow edge, a stepped highlight and a rim, all driven by one `base_color`. This gives everything a hard black cel outline against the chaos behind it.

**Pickups.** Obstacles are boxy, pickups are round: apart from the Color Change cube, which echoes the player, every pickup is built from spheres, capsules and tori. Power-ups are yellow or white (`materials/pickup-materials/`); blue, green and red appear only on pickups that act on those colors, and in passing on the Color Change cube. Each looping animation acts out the pickup's effect.

**Destruction.** `dissolve.gdshader` cuts a growing sphere out of the mesh. It computes world position via `INV_VIEW_MATRIX`, measures distance to `sphere_position`, perturbs that radius with noise, and `discard`s everything inside. Within `burn_threshold` of the cut edge it runs a three-layer power-ramp stack into `EMISSION`, producing a neon burn rim that reads as bright even in `gl_compatibility`. Back faces get an extra neon pass at 1.5× intensity, so you see the object glowing from the inside as it opens up.

**Stage gates.** `shaders/electric_field.gdshader` — additive, unshaded, four-octave fractal noise. One noise layer is a general shimmer; a second is stretched vertically and scrolled to read as lightning bolts. A fresnel term brightens the edges and a `sin(TIME * flicker_speed)` term makes it flicker. Applied to a 7×7 quad inside the gate arch that marks each stage transition.

**UI.** Deliberately opposed to all of the above: stark 1-bit chrome. `PixeloidMono.ttf` throughout, pure black panels with 4px pure white borders and hard drop shadows (`main-theme.tres`). The only color in the UI is the false color of the Stroop word, and the multiplier badge with its bar, which avoid the obstacle colors. Bars are drawn as square blocks (`pixel_bar.gd`) and icons are characters of the font: `?` for How to Play, `¤` for Options.

## Sound design

Minimal, and incomplete.

**Buses:** Master, Music, SFX (`assets/sound/default_bus_layout.tres`), all at 0 dB with no effects.

**There is no background music.** The node that would play it has `autoplay = true` with no stream, so autoplay does nothing. The Music bus carries exactly one sound: `wika-wika.mp3`, a death sting played on `lose`. `electric-spiral.mp3` is committed to the repo and referenced by nothing.

**SFX:** two clips total — `score.mp3` (obstacle destroyed) and `color_change.mp3` (any of the five pickups). Both play through a single `AudioStreamPlayer3D` on the player at `-5 dB`, whose `stream` is reassigned before each play. Because it is one voice, overlapping pickups cut each other off.

There are no jump, landing, lane-switch, or UI sounds.

The Options menu exposes Master / Music / SFX sliders that map `value / 100.0` through `linear_to_db()` onto bus indices 0/1/2. Two of the three control buses that are nearly empty.

---

# Mechanics

---

## Player

`src/player/player.gd`, a `CharacterBody3D`.

### Movement

| Property | Value | Notes |
|---|---|---|
| Lane positions | `[-2.0, 0.0, 2.0]` | X axis; starts in the center (index 1) |
| Lane lerp speed | `MOVE_SPEED = 7.5` | Exponential lerp toward the target X each physics frame |
| Jump velocity | `JUMP_VELOCITY = 5.5` | |
| Gravity | `12.0` | Project setting, well above Earth's 9.8 for a snappier arc |
| Slam impulse | `SLAM_IMPULSE = 20.0` | One-off downward kick on slam press |
| Slam bounce | `JUMP_VELOCITY * SLAM_BOUNCE_MULTIPLIER (1.5)` = `8.25` | Only on a color-matched slam |
| Flight hover height | `FLIGHT_HEIGHT = 2.0` | |

The player's Z position is smoothed back to `0.0` every frame — it never actually travels forward. The terrain moves instead.

Lane, Z and levitation smoothing all use `1 - exp(-rate * delta)` so the feel is identical at any frame rate.

Slam requires being airborne and not already slamming. On landing, everything under the whole bottom of the cube, plus `SLAM_REACH = 0.2` around it, counts as hit. A matching obstacle touched from the side during a slam bounces the player too.

**Touching obstacles** is decided in `src/player/obstacle_sensor.gd`. An `Area3D` finds what is nearby, then the player's box is compared with `Obstacle.bounds()` each physics frame:

- Matching color: taken. While changing track the player reaches `0.3` further sideways and `0.35` ahead and behind.
- Other color, with less than half the cube in front of it while moving in: back to the free track beside it.
- Other color, clipped by less than `0.25` of the cube while moving out of its way: ignored.
- Other color, otherwise: the run ends.

A strafing obstacle that reaches a waiting player from the side pushes them one track over, or slides past at the edge of the road.

### Color

Three colors ship: **blue**, **green**, **red**. These are discovered at runtime by scanning `assets/resources/materials/outline-materials/` for `ShaderMaterial` resources and taking their filenames. That directory contains exactly those three.

(`player.gd`'s `COLOR_VALUES` dictionary lists six — blue, green, red, orange, yellow, purple — and outline materials for orange, purple, and yellow do exist, but one directory higher, outside the scanned folder. They are unreachable. `terrain_controller.tscn` likewise assigns only the three.)

The color is picked at random in `_ready()` and changes only via the Color Change pickup. Changing color:

1. Sets the mesh's `material_override` to the matching outline material.
2. Recomputes a "vivid" tint — the stored toon base colors are normalized by their peak channel to full brightness — and applies it to the wind puffs and the speed trail.
3. Pushes the new color name to the HUD.
4. When it comes from a pickup, sets off the color burst (`src/player/color_burst.tscn`): a glow flash with rays, a ghost of the cube blowing outwards, sparks, a wave of the new color down the track and a glow at the screen edges. It is over in 0.8 s and leaves the obstacles ahead visible.

### True and false color

`current_color` is the true color: the one the player can smash, and the one the word names. `src/player/player_skin.gd` picks a false color with every change, never the true one. The cube, the word's own color, the trail, puffs, color burst, Color Match, Color Clear and the world around the track all show the false color, so only reading the word tells the truth.

### Avoiding freezes

A shader is built the first time something uses it, which stalls web builds. `src/controllers/warmup.gd`, under the camera in `world.tscn`, draws every effect once, far below pixel size, while the menu loads. **A new shader, particle effect or pickup that first appears mid-run belongs in its `scenes` list.** Music streams instead of being decoded whole, and the player's sounds are prepared at load.

**Color comparison is done by name.** Obstacles carry a `color_name` string, assigned when the terrain controller colors them, and the player compares against that directly.

### Scoring

```
points += amount * point_modifier
```

Every scoring event awards a base `amount` of **1.0**: passing through a matched obstacle, slam-destroying one, clearing one with Color Clear, and picking up any collectible.

The multiplier starts at `1.0` and rises by `modifier_multipier` (default `1.0`) each time a Color Change is collected, toward a ceiling of `5.0`. It resets to `1.0` after `STREAK_DECAY = 3.5` seconds without a scoring event. The HUD shows it as `x1` to `x5` on a badge that changes color with each step, above a bar that drains with the time left to keep it.

### VFX

**Wind puffs** — a single `CPUParticles3D` serves every event, reconfigured from one of five presets immediately before `restart()`: `lane_left`, `lane_right`, `jump`, `slam_start`, `slam_land`. Each preset defines direction, emission height, particle count, spread, lifetime, velocity range, gravity, scale range, and emission radius. Presets flagged `drift` have their gravity's Z component overwritten with the current scroll speed, so the puff travels backward with the ground instead of hanging in world space. Additive blend, tinted with the player's vivid color.

**Speed trail** — a camera-facing ribbon built every physics frame into an `ImmediateMesh`. It stores the last 28 world-space positions (~0.45 s at 60 Hz) and pushes each stored point backward at the scroll speed, which is what turns a nearly-stationary player into a visible streak. The ribbon tapers from `TRAIL_WIDTH = 0.22` at the head to zero at the tail and fades out along its length. The `Trail` node is `top_level`, so it does not inherit the player's transform.

## Obstacles

`src/terrain/obstacle.gd`, on a `StaticBody3D`. Nine scenes in `src/terrain/obstacle-scenes/`:

| Scene | Hitbox extents | Behavior |
|---|---|---|
| `low_obstacle` | 1 × 0.8 × 1 | Jump or destroy |
| `high_obstacle` | 1 × 1.8 × 1 | Too tall to clear casually |
| `long_obstacle` | 1 × 0.8 × 3 | Extended along Z |
| `long_high_obstacle` | 1 × 1.8 × 3 | Tall and long |
| `wide_obstacle` | 4 × 0.8 × 1 | Covers roughly two lanes |
| `ultrawide_obstacle` | 7 × 0.8 × 1 | Covers all three lanes — must be destroyed or jumped |
| `hmoving_obstacle` | 1 × 0.8 × 1 | Strafes X from 0 → 4 → 0 on a 5 s loop |
| `vmoving_obstacle` | 1 × 0.8 × 1 | Rises and falls Y 0.6 → 3.6 → 0.6 on a 3 s loop |
| `ramp` | `ramp.gd` | Knows the height of its slope |

Each scripted obstacle carries **two** colliders with different jobs:

- `Collider` — a thin slab on the top face, part of the `StaticBody3D`. This is what the player lands and slams on.
- `Hitbox/Collider` — a full-body `Area3D` trigger. Together with the height of the top face it forms `bounds()`, which the player's obstacle sensor checks.

**`ramp` is the exception to everything.** It is no `Obstacle` and has no `obstacle` group, no hitbox, and uses its own muted `ramp.tres` rather than a color material. It is never recolored and cannot be destroyed. It exists purely to bring the player up. `src/player/ramp_rider.gd` lifts the player along the slope at any speed and tilts the cube to match; the collision box stays upright.

Obstacles never choose their own color. Color is pushed in from `TerrainController` at spawn, and can be overwritten later by Color Match.

### Dissolve

`start_dissolve(collision_point)` frees both colliders, points the dissolve shader's `sphere_position` at the contact point, swaps the mesh material, and starts growing `sphere_radius` from `0.001` at `6.5` units/second. Past `10.0` the node frees itself.

## Collectibles

Spawned by `collectible.gd`, a weighted random spawner placed inside terrain blocks. It takes parallel arrays of scenes and weights plus a `nothing_weight`, so a spawn point can roll empty. The selected scene is instantiated as a child of the spawner.

Detection is by global group on an `Area3D`. All five award 1 point and play the pickup sound.

| Pickup | Group | Effect |
|---|---|---|
| **Color Change** | `color-change` | Gives the player a random new color, true and false, and raises the score multiplier one step toward 5.0. This is the only way to change color. |
| **Color Match** | `color-match` | Recolors every obstacle in the next 30 m (`color_match_range`) to the player's current color, making them all destructible. Strong, so it is rare: spawners give it 6–15%. |
| **Color Clear** | `color-clear` | Immediately dissolves every obstacle of the player's true color in the next 60 m (`color_clear_range`), scoring a point for each. |
| **Double Jump** | `double-jump` | For **5.0 seconds**, grants one extra mid-air jump per airborne stretch, refreshed each time the player lands. |
| **Flight** | `flight` | For **10.0 seconds**, jumping makes the player levitate at `FLIGHT_HEIGHT = 2.0` instead of arcing — effectively a fourth, vertical lane. Slamming drops back to the ground and cancels levitation. |

Both timed pickups surface a radial countdown widget in the top-right of the HUD.

How each one looks:

| Pickup | Look | Animation |
|---|---|---|
| **Color Change** | Small rounded cube running through the rainbow (`color_cycle.gd`), since the new color is a surprise, with a white orbiting ring | Cube changes color all the time and tumbles, ring wobbles around it |
| **Color Match** | Blue, green and red balls in a triangle | One by one the balls turn into the player's current color |
| **Color Clear** | Ball in the player's current color inside a white ring | Ball bursts into droplets while the ring expands, then re-forms |
| **Double Jump** | Two stacked yellow chevrons | They hop one after the other |
| **Flight** | White orb with feathered wings | Flaps and hovers |

Color Match and Color Clear follow the player's apparent color live through a `PlayerTint` node (`player_tint.gd`), which listens to the `PlayerSkin`.

Color Change is the pickup the run revolves around: it is the only source of multiplier growth and the only way to make a differently-colored wall survivable. Color Clear is placed in exactly one terrain scene, so it is effectively unshipped content.

---

# Gameplay Loop

---

## Terrain belt

`src/controllers/terrain_controller.gd`. The world is an infinite scrolling belt of **10** terrain blocks.

Every physics frame, all 10 blocks translate along +Z at:

```
scroll_speed = terrain_velocity + terrains_count / 100.0
```

`terrain_velocity` starts at `5.5` and grows by `player.points * terrain_velocity_increase` each time a block is appended. Because it scales with the score, and the score scales with the multiplier, a good run accelerates superlinearly. The `terrains_count / 100.0` term adds a slower floor that rises with distance regardless of skill.

When the front block passes the deletion threshold it is freed and a new one is appended at the far edge. The choice of what to append is a strict priority:

1. **Stage change gate** — if appending this block would cross a stage distance threshold, and the game is not already at stage 4.
2. **Color change block** — every 7th block (`terrains_count % color_change_frequency == 0`).
3. **A random block from the current stage's pool.**

Note that priority 1 preempts priority 2 — the color-change cadence is silently skipped on any block a stage gate consumes.

## Stages

Three block pools of increasing difficulty, cumulative:

| Stage | Pool size | Contents |
|---|---|---|
| 1 | 11 blocks | all of `stage1/` |
| 2 | 16 blocks | 8 from `stage1/` + all 8 of `stage2/` |
| 3 | 21 blocks | 8 from `stage1/` + 8 from `stage2/` + all 5 of `stage3/` |

Stage 4 reuses the stage 3 pool — reaching it changes nothing except that no further gates spawn. Three stage-1 blocks (`terrain_18`, `terrain_19`, `terrain_20`) appear only in the stage 1 pool and vanish permanently once stage 2 begins.

### Flight terrains

One block per stage is built around Flight. Each starts with a guaranteed Flight pickup in every lane, followed by brick walls that can't be passed on the ground or jumped over. Matching colors can still be destroyed as usual.

| Block | Stage | Length | Route |
|---|---|---|---|
| `terrain_21` | 1 | 30 | Fly over a field of staggered bricks, then dodge the single high obstacle at the end |
| `terrain_22` | 2 | 40 | Fly over bricks through the one open lane, slam under a ceiling and avoid a pillar, then fly again over bricks and dodge one obstacle |
| `terrain_23` | 3 | 50 | As above with one open lane on the ground too, then fly past a strafing obstacle, then a final gate: stay in the air on the left, or slam and run on the right |

Heights that make this work:

- **Brick walls** are two wide obstacles stacked at y 0 and 0.8, so they end at 1.8: above a jump (1.26), just under flight (2.0). A single layer could be jumped onto. Rows alternate between x -1 and 1, 1.5 apart, so the gaps lead nowhere.
- **Ceilings** sit at y 2.0. They block flight and leave the ground free.
- **Obstacles on top of bricks** end at about 3.0. The camera is at 4.0, and anything taller hides the track as it passes.

**Thresholds as actually configured** in `world.tscn`, which overrides the script defaults of 500 / 1000 / 1500:

| Stage | Distance |
|---|---|
| 2 | 50 |
| 3 | 500 |
| 4 | 750 |

Distance is `(blocks_spawned - num_terrain_blocks) * terrain_length` with `terrain_length = 10.0`; the ten blocks of the starting belt are already on screen and do not count. The stage gate uses the same formula, so the thresholds above are the numbers the HUD actually shows.

Note this is a block count scaled by a nominal length, not a measurement — the terrain meshes are 15 units long (20 for the special blocks), so distance is reported at about two-thirds of true world distance. Reconciling that would rescale every threshold, so it is left as a tuning decision.

Crossing a threshold spawns the gate block: an arch mesh with the electric field quad stretched across it. Running through it is purely cosmetic.

## Run structure

1. Boot into `world.tscn`. The start menu, which only shows on launch, is a layer inside the UI, not a separate scene. Its buttons sit at the bottom center, and the camera sits at a three-quarter angle looking at the idle player.
2. Press Start. The menu hides, the HUD appears, player physics enables, terrain begins scrolling, and the camera tweens over 0.8 s from `(-2, 2, -2)` to the gameplay position `(0, 4, 4)`. There is no scene load, so the transition is seamless.
3. Run. Dodge, destroy, collect, chase the multiplier while the world speeds up.
4. Touch one mismatched obstacle. Player physics halts, terrain progression stops, the death sting plays, and the results screen shows final score and distance.
5. Restart reloads the scene and starts the next run at once, without the menu or the camera flight.

Pressing `Esc` mid-run pauses the scene tree and shows a dedicated pause screen with Resume and Restart. Everything freezes together: physics, in-flight dissolves, camera shake, power-up timers and the HUD countdowns. The UI itself runs with `PROCESS_MODE_ALWAYS` so its buttons stay live, and it owns the pause toggle — a paused player would not receive the input to unpause itself.

The camera shakes on a trauma model — `0.45` trauma added on any obstacle collision, `0.35` on a slam landing, decaying at `1.5`/second, driving up to `0.3` units of offset and 3° of rotation.

---

# Controls

---

| Action | Keys | Touch |
|---|---|---|
| Jump / levitate | `Space`, `W`, `↑` | Swipe up or tap |
| Move left | `A`, `←` | Swipe left |
| Move right | `D`, `→` | Swipe right |
| Slam | `S`, `↓` | Swipe down |
| Pause | `Esc` | Pause button (top right, touchscreens only) |
| Restart (after death) | `R`, `Enter`, `Space` | Restart button |

**Touch** is handled by `src/ui/touch_controls.gd`, which turns gestures into the same input actions the keys drive. A swipe fires as soon as it covers 6% of the screen's shorter side, and each finger makes one gesture of its own, so quick swipes can overlap. The touch index is only used to tell fingers apart: on the web it is the browser's touch identifier, and iOS Safari does not start it at 0.

In portrait the camera widens so that all three lanes stay visible.

**Interface size** is set in `src/ui/ui.gd` for any resolution, shape and pixel density. The interface is designed for 1600×900 (900×1600 upright) and scales with the window, 1.6 times larger on touchscreens. It never drops below 0.7 of its designed size per point of screen, so text stays readable in a small window, and never grows past what fits on the shorter side. With little room, margins shrink, the power-up chips get smaller, and in portrait the color word moves below the score.

Lane switching is clamped at both ends — there is no wraparound. Jump, slam, and lane switching are all read as `just_pressed`, so holding a key does nothing.

The tutorial panel on the start menu is opened by a button, not by a key binding.

`R` is read as a physical keycode, so it stays on the same physical key regardless of keyboard layout.

---

# Technical Reference

---

## Scene graph

`src/world.tscn` is the main scene and the only scene ever loaded.

```
World (Node3D)
├── CanvasLayer
│   └── UI                    ui.gd  →  HUD / LoseUI / StartUI / PauseUI
├── TerrainController         terrain_controller.gd
├── Scenery                   scenery.gd
├── WorldEnvironment          sky = world.gdshader
├── DirectionalLight3D        energy 2.5, indirect 3.0
├── Camera                    camera_controller.gd, far = 150
├── Player                    player.gd
├── AudioListener3D
└── AudioStreamPlayer3D       music_controller.gd, Music bus
```

One autoload, `Game` (`src/globals/game.gd`), holds handles to the player, terrain controller, UI and camera. It resolves lazily against `current_scene` — an autoload readies before there is a scene — and validity-checks its cache, so it heals across `reload_current_scene()`. It holds no game state: the score lives on the player, the stage on the terrain controller.

`Game` exists because every system used to find every other by hardcoded relative path (`get_parent().get_parent().get_node("Player")` and friends), which meant renaming a node in `world.tscn` broke several files at once. That coupling is now in one file rather than five.

## Signal wiring

The player is the event source for almost everything. Its signals: `lose`, `start_game`, `pause`, `unpause`, `match_color`, `color_clear`, `effect_started(name, duration)`, `effect_ended(name)`, `collision_with_obstacle`, `slam_ended`, `points_changed(total, modifier)`, `color_changed(name)`.

Timed power-ups go through `TimedEffect` (`src/player/timed_effect.gd`), a `Timer` subclass that carries its own display name and emits `activated`/`expired`. The player re-emits those as the two `effect_*` signals, so the HUD binds `_add_modifier_status`/`_remove_modifier_status` once each rather than needing a handler per power-up.

Wiring is split across two places, which is worth knowing when tracing behavior:

- **In `world.tscn`** — only `lose`, connected to three receivers (UI, TerrainController, music player).
- **In code** — everything else, across two `_ready()` bodies. `terrain_controller.gd` connects five player signals; `ui.gd` connects the rest, including two that forward player events straight to the camera's shake handlers.

One inversion of ownership remains: `ui.gd` emits `player.start_game` on the player's behalf and calls `player.set_physics_process(true)` directly, rather than the player owning its own start.

## Shaders

| Shader | Type | Key uniforms |
|---|---|---|
| `outline.gdshader` | spatial, `cull_front` | `outline_color`, `outline_thickness` (0.03–0.05) |
| `shaders/toon_cel.gdshader` | spatial | `base_color`, `shadow_color`, `shadow_threshold`, `halftone_*`, `highlight_strength`, `highlight_size`, `rim_*`; per instance: `highlight_roundness` (1 on the spinning color-change cube and `hmoving_obstacle` prism, so their faces do not flash white) |
| `dissolve.gdshader` | spatial, `cull_disabled` | `sphere_position`, `sphere_radius`, `burn_threshold`, `noise_texture`, `noise_strength`, `noise_scale`, `neon_base_color`, `albedo_color`, `inner_face_neon_intensity` |
| `world.gdshader` | sky | `zenith_color`, `upper_color`, `horizon_color`, `lower_color`, `abyss_color`, `band_light`, `band_dark`, `band_strength`, `band_scale`, `band_count`, `drift_speed` |
| `shaders/track.gdshader` | spatial, unshaded | `base_color`, `stripe_color`, `lane_color`, `edge_color`, `sheen_color`, `stripe_spacing`, `lane_offset`, `half_width` |
| `shaders/electric_field.gdshader` | spatial, `blend_add`, unshaded | `field_color`, `animation_speed`, `field_intensity`, `edge_brightness`, `noise_scale`, `flicker_speed` |

## Color convention

Color identity is a **string equal to the material's filename**. `blue.tres` is the color "blue".

`ColorUtil` (`src/terrain/color_util.gd`) is the single source of truth:

| | |
|---|---|
| `ColorUtil.NAMES` | the colors that ship — `["blue", "green", "red"]` |
| `ColorUtil.material_for(name)` | cached outline material lookup |
| `ColorUtil.name_of(material)` | reverse lookup, for nodes with a material but no script |
| `ColorUtil.random_name()` | |
| `ColorUtil.vivid(name)` | the hue at full brightness, for VFX tinting |

`TerrainController` colors an obstacle through `Obstacle.set_color()`, which stores the name in `color_name` and applies the material. Everything downstream — the player's collision and slam checks, Color Clear's matching — compares that string. Color Change pickups carry no color of their own.

The outline materials themselves carry a black `outline_color`; the visible color comes from `next_pass` → `toon-materials/<color>.tres`, in its `base_color`. `ColorUtil` keeps a copy of those values in its `TINTS` table for the puffs and trail; change both together.

## Groups

Global groups declared in `project.godot`: `double-jump`, `color-clear`, `color-change`, `color-match`, `flight`.

`obstacle` is used pervasively but is not declared globally. It is applied to **both** the obstacle's `StaticBody3D` root and its `Area3D` hitbox, so `is_in_group("obstacle")` means different things depending on which node the caller is holding. The player's obstacle sensor finds the `Area3D` and reaches the obstacle via `get_parent()`.

Code that needs the obstacle itself prefers `node is Obstacle` over the group, which sidesteps the ambiguity entirely.

## Rendering and export

`gl_compatibility` on both desktop and mobile, chosen for web export. Viewport 1600×900, scaled to the window (`canvas_items`, `expand`). No post-processing of any kind — the environment sets a sky, a fixed ambient color and depth fog. Export presets exist for macOS, Windows, Linux/X11, iOS, and Web; the web build targets `build/web/index.html` with threads disabled.
