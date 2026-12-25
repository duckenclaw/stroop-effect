---
type: index
category: meta
tags: [gdd/index]
aliases: [Working on this GDD, GDD guide]
updated: 2026-12-25
---

# Working on this GDD

## Open it
Open the **repo root** as an Obsidian vault (it already has `.obsidian/`). Start at [Home](home.md) (bookmarked). Code folders (`src/`, `assets/`, `tools/`…) are excluded from search, graph and quick switcher.

The GDD is plain Markdown with standard `[text](path.md)` links, so it reads the same on GitHub. Keep it that way: Obsidian is set to write Markdown links with relative paths and to fix them when files move.

## Layout

| Path | What |
|---|---|
| `docs/GDD.md` | Hub: pitch, pillars, controls, state; links everything |
| `docs/gdd/<category>/` | One page per mechanic / obstacle / pickup / stage / feel topic; `README.md` = category index (and folder note) |
| `docs/gdd/tech/` | How it's built in Godot |
| `docs/gdd/glossary.md`, `decisions.md` | Terms; decision log and open questions |
| `docs/gdd/_meta/` | This guide, [Home](home.md), `.base` views, `run-map.canvas` |
| `docs/gdd/_templates/` | Page templates |
| `docs/gdd/_attachments/` | Images and sketches pasted into pages |
| `docs/tasks/`, `tasks.base` | One page per task, and the board |

## Frontmatter schema

| Key | Type | Notes |
|---|---|---|
| `id` | text | kebab-case, same as the file name |
| `name` | text | Display name |
| `type` | text | `mechanic`, `obstacle`, `pickup`, `stage`, `feel`, `tech`, `reference`, `index`, `task` |
| `tags` | list | `gdd/<type>`; add free tags if useful |
| `aliases` | list | Other names, so search finds the page |
| `category` | text | Groups pages in the views |
| `params` / `stats` | group | The numbers: `params` for mechanics, feel and tech, `stats` for obstacles, pickups and stages |
| `source` | group | Where each number lives in the game, under the same name |
| `scene` / `code` | path | Repo-relative path of the matching `.tscn` / `.gd` |
| `status` | text | `idea` → `prototype` → `polished` → `final` |
| `updated` | date | `YYYY-MM-DD`; bump when the page changes |

## Numbers
**The game is right, the GDD follows.** Change a number in Godot, then refresh the pages:

```bash
godot --headless --path . --script tools/gdd_check.gd -- --write
```

Without `-- --write` it only reports differences, and exits with 1 if there are any. It covers the frontmatter, table rows that start with a `` `key` ``, and the tables between `<!-- gdd:… -->` markers, which are generated from the block scenes. Don't edit those by hand.

| Number lives in | Write the source as |
|---|---|
| A script constant | `src/player/player.gd#JUMP_VELOCITY` |
| An entry in a constant dictionary or array | `src/globals/color_util.gd#TINTS.blue` |
| A node in a scene | `src/world.tscn#TerrainController:stage_2_distance` |
| The length of an animation | `src/terrain/obstacles/hmoving_obstacle.tscn#anim:strafe` |
| A material or environment | `assets/resources/environment.tres#fog_depth_end` |
| The default of a shader uniform | `assets/resources/shaders/track.gdshader#stripe_spacing` |
| Project settings | `project.godot#physics/3d/default_gravity` |
| Only a literal in the code | `'src/…/file.gd#/regex with one (group)/'` |
| Nowhere: it follows from others on the page | `'= jump_velocity * 2.0'` |

A source written as a regex is fragile. If the number matters, give it a name in the script instead.

If a value is set in a scene, name the scene and not the script: the scene wins.

## Add a page
1. Create the file in the right folder, named `<id>.md`.
2. Templater inserts the folder's template automatically. To insert one by hand: command palette → **Templater: Open insert template modal**.
3. List the numbers with `0` as value and fill in `source`. Run the update command; it writes the real values.
4. Add a row to the category `README.md` table and, if it matters to the overview, to `docs/GDD.md`.

## Theme
**Pixeloid** (`.obsidian/themes/Pixeloid/`): dark `#2e2e2e`, accent `#009b4c`. Needs the *Pixeloid Mono* font installed; it is not committed.

## Plugins

Core plugins in use: **Bases**, **Properties**, **Templates**, **Canvas**, **Bookmarks**, **Outline**, **Backlinks**, **Page preview**, **Graph**.

Community plugins (listed in `.obsidian/community-plugins.json`; code isn't committed). Install them once with:
```bash
tools/obsidian/install_plugins.sh
```
or through Settings → Community plugins → Browse. Then restart Obsidian and turn on community plugins.

| Plugin | Use here | Suggested settings |
|---|---|---|
| **Advanced Tables** | Tab/Enter to navigate and auto-format the many tables | defaults |
| **Linter** | Tidy YAML and tables on save | YAML: *Format tags in YAML* (array), *YAML timestamp* → modified key `updated`, format `YYYY-MM-DD`; *Insert YAML attributes* off |
| **Folder notes** | Clicking a folder opens its `README.md` | Folder note name `README`; hide folder note in explorer |
| **Iconize** | Icons on folders and pages by path | Rules are committed in `data.json`: Lucide icons in the accent colour |
| **Meta Bind** | Inline sliders for frontmatter numbers while tuning, e.g. `` `INPUT[slider(minValue(0), maxValue(20)):params.move_speed]` `` | defaults |
| **Excalidraw** | Level sketches, block layouts and hitboxes in `_attachments/` | Folder `docs/gdd/_attachments` |
| **Kanban** | Optional task board | — |
| **Git** | Pull/commit from inside Obsidian | Auto-backup off (commit by hand); per-user settings aren't committed |

Mermaid diagrams (` ```mermaid `) and GDScript highlighting (` ```gdscript `) work without plugins.

## Godot ↔ Obsidian
- `docs/` has a `.gdignore`, so Godot never imports the GDD; the vault's `.obsidian/` is hidden from Godot because it starts with a dot.
- Link code from pages with repo-relative Markdown links, e.g. `[player.gd](../../../src/player/player.gd)`. Obsidian opens non-Markdown files in the default app.
