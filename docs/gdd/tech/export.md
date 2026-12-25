---
id: export
name: Export
type: tech
tags: [gdd/tech]
category: release
status: prototype
updated: 2026-12-25
---

# Export

| Preset | Output | State |
|---|---|---|
| **Web** | `build/web/index.html` | Main target |
| macOS | `build/macOS/stroop-effect.dmg` | Preset ready |
| Windows, Linux | `builds/…` | Preset ready |
| iOS | — | Preset exists, no output path |

## Web
- Threads are off, so any static host works without special headers.
- Shaders are [warmed up](architecture.md#warm-up) in the menu.
- Music plays as a stream, because decoding a whole track froze the game. Sound effects are prepared while loading.

## What isn't exported
`docs/`, `tools/` and `build/` have a `.gdignore`; `.obsidian/` is hidden from Godot.

Commands are in the [README](../../../README.md#building).
