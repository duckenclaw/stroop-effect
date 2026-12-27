---
id: dev-mode
name: Dev Mode
type: tech
tags: [gdd/tech]
aliases: [Debug keys, Cheats]
category: tools
code: [override.cfg, tools/dev_mode/dev_mode.gd, tools/dev_mode/dev_sensor.gd]
status: prototype
updated: 2026-12-27
---

# Dev Mode

Tools for working on the game. They are there whenever the game runs from the project folder, and show nothing until a key is pressed.

| Key | What it does |
|---|---|
| F1 | Lists the keys and what is on |
| F2 | Speed: the total, the part that grows with the score and the part that grows with the blocks |
| F3 | True and false color |
| F4 | Distance to the next stage, exact once the gate is on the track, and the current [difficulty](../mechanics/difficulty.md) |
| F5 | The last pickup spawns, with the chance of everything each spot could hold. Also printed to the output. `EMPTY SLOT` is a pickup that was never chosen in the editor |
| Shift+F5 | A box for a terrain's number. The run starts over with only that block, color change blocks included; stage gates still come. Empty brings all blocks back |
| F6 | 1000 points for the active profile |
| F7 | Destroys every color, whether run into, touched from the side or slammed |
| F12 | Noclip: passes through obstacles, with [Flight](../pickups/flight.md) always on. Slam lands, jump flies again |

- What is on stays on after a restart, until the game is closed.
- A run with F7 or F12 pays out no points and sets no best score. It can still unlock achievements.
- When noclip ends, obstacles closer than 8 m stay harmless.
- On a Mac, hold fn if the F keys control the brightness and sound.
- F8 to F11 are not used: the editor stops, pauses and steps the game with the first three, and macOS shows the desktop with the last.

## Never in a build
Godot reads `override.cfg` when the game runs from its folder. The editor ignores that file and exports leave it out, and `tools/` is hidden from Godot by its `.gdignore`. So a build has neither the code nor anything that asks for it.

To keep it so: the game's own code never mentions dev mode, and scripts in `tools/dev_mode/` have no `class_name`.
