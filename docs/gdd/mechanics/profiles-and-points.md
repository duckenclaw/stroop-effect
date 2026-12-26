---
id: profiles-and-points
name: Profiles & Points
type: mechanic
tags: [gdd/mechanic]
aliases: [Player profile, Save, Points to spend, Currency]
category: progression
params:
  slots: 4
  max_name: 12
source:
  slots: src/globals/profiles.gd#SLOTS
  max_name: src/globals/player_profile.gd#MAX_NAME
code: [src/globals/profiles.gd, src/globals/player_profile.gd, src/ui/profiles_panel.gd]
status: prototype
updated: 2026-12-26
---

# Profiles & Points

Everything a player earns belongs to a profile, so several people can share one computer.

## Points
- Every point scored in a run is also a point to spend. The [multiplier](scoring-and-streak.md) counts, so good play pays better.
- A run pays once, when it ends: after a crash, but also when it is left through Restart, Menu or by closing the window.
- Points are only earned by playing. They are not for sale.

## Profiles

| Belongs to the profile | Shared by everyone |
|---|---|
| Name, points to spend, best scores, [skins, shapes and trails](../feel/cosmetics.md), [destruction effects](../feel/destruction.md), [achievements](achievements.md) | The three volumes, [easier colors](true-and-false-color.md#easier-colors) |

- The first launch creates "Player 1", so nobody has to set anything up before playing.
- The button with the player's name in the menu opens the list. A free slot starts a new profile.
- Deleting takes two presses and can't be undone. Then another profile takes over, or a new one if it was the last.
- [Easier colors](true-and-false-color.md#easier-colors) have their own best score, since the scores don't compare. Points go to the same pile.

## Saving
Each profile is a file, `user://profiles/<slot>.cfg`. The previous save is kept as `.bak` and is used if the newest can't be read.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `slots` | 4 | Profiles on one computer | [profiles.gd](../../../src/globals/profiles.gd) `SLOTS` |
| `max_name` | 12 | Longest name (letters) | [player_profile.gd](../../../src/globals/player_profile.gd) `MAX_NAME` |
