---
id: project-settings
name: Project Settings
type: tech
tags: [gdd/tech]
aliases: [project.godot]
category: engine
params:
  viewport_width: 1600
  viewport_height: 900
  default_gravity: 12
  web_audio_latency: 120
source:
  viewport_width: project.godot#display/window/size/viewport_width
  viewport_height: project.godot#display/window/size/viewport_height
  default_gravity: project.godot#physics/3d/default_gravity
  web_audio_latency: project.godot#audio/driver/output_latency.web
status: prototype
updated: 2026-12-26
---

# Project Settings

What's set in `project.godot` and why.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `viewport_width` | 1600 | Width the interface is designed for | [project.godot](../../../project.godot) `display/window/size/viewport_width` |
| `viewport_height` | 900 | Height the interface is designed for | [project.godot](../../../project.godot) `display/window/size/viewport_height` |
| `default_gravity` | 12 | Snappy jumps (m/s²) | [project.godot](../../../project.godot) `physics/3d/default_gravity` |
| `web_audio_latency` | 120 | Larger sound buffer on web (ms) | [project.godot](../../../project.godot) `audio/driver/output_latency.web` |

| Setting | Value | Why |
|---|---|---|
| `run/main_scene` | `src/world.tscn` | The only scene |
| `window/stretch/mode`, `aspect` | `canvas_items`, `expand` | Sharp interface at any size; `ui.gd` does the rest |
| `window/handheld/orientation` | Sensor | Phones play upright or sideways |
| `quit_on_go_back` | off | `ui.gd` decides what Android's back button does |
| `rendering_method` | `gl_compatibility`, also on mobile | Needed for web |
| `import_etc2_astc` | on | Textures for phones |
| `[global_group]` | Five pickup groups | See [Architecture](architecture.md#groups) |
| `[input]` | Five game actions, plus `ui_accept` and `ui_cancel` with gamepad buttons | See [Input map](input-map.md) |

The project uses Godot 4.8 stable.
