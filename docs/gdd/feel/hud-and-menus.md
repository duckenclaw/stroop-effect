---
id: hud-and-menus
name: HUD & Menus
type: feel
tags: [gdd/feel]
aliases: [UI, HUD, Menu]
category: ui
params:
  badge_1: "#8C8C99"
  badge_2: "#FFE040"
  badge_3: "#FF9E26"
  badge_4: "#FF80BF"
  badge_5: "#D999FF"
  touch_scale: 1.6
  min_scale: 0.7
  min_layout: 440
  compact_size: 890
  narrow_width: 800
  word_cycle: 3
  safe_area_gap: 8
source:
  badge_1: src/ui/hud.gd#MODIFIER_COLORS.0
  badge_2: src/ui/hud.gd#MODIFIER_COLORS.1
  badge_3: src/ui/hud.gd#MODIFIER_COLORS.2
  badge_4: src/ui/hud.gd#MODIFIER_COLORS.3
  badge_5: src/ui/hud.gd#MODIFIER_COLORS.4
  touch_scale: src/ui/ui.gd#TOUCH_UI_SCALE
  min_scale: src/ui/ui.gd#MIN_UI_SCALE
  min_layout: src/ui/ui.gd#MIN_LAYOUT_SIZE
  compact_size: src/ui/ui.gd#COMPACT_SIZE
  narrow_width: src/ui/hud.gd#NARROW_WIDTH
  word_cycle: src/ui/hud.gd#WORD_CYCLE_TIME
  safe_area_gap: src/ui/ui.gd#SAFE_AREA_GAP
code: [src/ui/ui.gd, src/ui/hud.gd, src/ui/start_ui.gd]
status: prototype
updated: 2026-12-26
---

# HUD & Menus

Stark black and white in a pixel font, the opposite of the world behind it. The only colors are the word's and the multiplier's.

## HUD

| Place | What |
|---|---|
| Top center | **The color word**: names the [true color](../mechanics/true-and-false-color.md), written in the false one, or in a rainbow with [easier colors](../mechanics/true-and-false-color.md#easier-colors) |
| Top left | Score with the multiplier badge, bar with the time left to keep it, stage and distance, bar with progress through the stage |
| Right | A chip for each running power-up, with a countdown |
| Bottom right | A new [achievement](../mechanics/achievements.md#showing-them), for a moment |
| Top right | Pause button, only on touchscreens |

The badge pops when the multiplier grows and gets a new color at each step. None of them is an obstacle color:

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `badge_1` | #8C8C99 | Badge at ×1 | [hud.gd](../../../src/ui/hud.gd) `MODIFIER_COLORS.0` |
| `badge_2` | #FFE040 | Badge at ×2 | [hud.gd](../../../src/ui/hud.gd) `MODIFIER_COLORS.1` |
| `badge_3` | #FF9E26 | Badge at ×3 | [hud.gd](../../../src/ui/hud.gd) `MODIFIER_COLORS.2` |
| `badge_4` | #FF80BF | Badge at ×4 | [hud.gd](../../../src/ui/hud.gd) `MODIFIER_COLORS.3` |
| `badge_5` | #D999FF | Badge at ×5 | [hud.gd](../../../src/ui/hud.gd) `MODIFIER_COLORS.4` |

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `word_cycle` | 3 | The word's trip through the rainbow with easier colors (s) | [hud.gd](../../../src/ui/hud.gd) `WORD_CYCLE_TIME` |

## Menus

| Screen | Content |
|---|---|
| Start | The animated [logo](#logo), `?` How to play, Start Game, `¤` Options, Shop, the player's name (opens Profiles), Achievements with how many are unlocked |
| Shop | Points, skins, shapes, trails and [destruction effects](destruction.md), with the cube trying them beside it. See [Skins, shapes & trails](cosmetics.md#shop). |
| Achievements | All ten, the unlocked ones in yellow. See [Achievements](../mechanics/achievements.md). |
| Profiles | Four slots with name, points and best score; rename, delete. See [Profiles & points](../mechanics/profiles-and-points.md). |
| How to play | Controls and five rules; easier colors leave out the fifth, "Only the word counts!". Power-ups aren't explained ([Q5](../decisions.md)). |
| Options | Master, Music and SFX volume, [easier colors](../mechanics/true-and-false-color.md#easier-colors) on or off |
| Pause | Resume, Restart, Menu |
| Results | Score, best score (or "New best!"), distance, points to spend, Restart, Menu |

See [Run flow](../mechanics/run-flow.md) for how they connect.

## Logo
Bold warped letters that say one thing while waves of blue, green and red pull the eye elsewhere: the same argument between word and color as the game. In the menu the waves spread outward without end and the letters sway. It shrinks to fit above the buttons.

The letters are drawn by `store/logo/make_logo.py`, which also makes the still versions for stores. The game's icon is the S in the same waves, drawn by `store/logo/make_icon.py`.

## Any screen
Designed for 1600 × 900, or 900 × 1600 upright. It scales with the window and is larger on touchscreens. On an upright phone the word moves below the score. When space is tight, margins and chips shrink. On phones the interface also stays clear of notches and system bars.

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `touch_scale` | 1.6 | Size on touchscreens | [ui.gd](../../../src/ui/ui.gd) `TOUCH_UI_SCALE` |
| `min_scale` | 0.7 | Never smaller than this per point of screen | [ui.gd](../../../src/ui/ui.gd) `MIN_UI_SCALE` |
| `min_layout` | 440 | Never so large that less than this fits | [ui.gd](../../../src/ui/ui.gd) `MIN_LAYOUT_SIZE` |
| `compact_size` | 890 | Shorter side below this: small margins | [ui.gd](../../../src/ui/ui.gd) `COMPACT_SIZE` |
| `narrow_width` | 800 | Narrower than this and upright: the word moves down | [hud.gd](../../../src/ui/hud.gd) `NARROW_WIDTH` |
| `safe_area_gap` | 8 | Room kept beside a notch or system bar | [ui.gd](../../../src/ui/ui.gd) `SAFE_AREA_GAP` |
