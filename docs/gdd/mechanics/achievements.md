---
id: achievements
name: Achievements
type: mechanic
tags: [gdd/mechanic]
aliases: [Trophies]
category: progression
params:
  first_score: 100
  second_score: 500
  third_score: 1000
  show_time: 3
source:
  first_score: src/globals/achievements.gd#LIST.score_100.score
  second_score: src/globals/achievements.gd#LIST.score_500.score
  third_score: src/globals/achievements.gd#LIST.score_1000.score
  show_time: src/ui/achievement_toast.gd#SHOW_TIME
code: [src/globals/achievements.gd, src/ui/achievement_toast.gd, src/ui/achievements_panel.gd]
status: prototype
updated: 2026-12-26
---

# Achievements

Ten goals that point at everything the game has: the [shop](../feel/cosmetics.md#shop), the [stages](../stages/README.md) and the [score](scoring-and-streak.md).

| Name | For | Id |
|---|---|---|
| Fresh Paint | First skin bought | `first_skin` |
| In Good Shape | First shape bought | `first_shape` |
| Leave a Mark | First trail bought | `first_trail` |
| Clean Break | First [destruction effect](../feel/destruction.md) bought | `first_destruction` |
| Warmed Up | Reaching the end of stage 1 | `stage_1` |
| Eyes Open | Reaching the end of stage 2 | `stage_2` |
| Beyond Belief | Reaching the end of stage 3 | `stage_3` |
| Triple Digits | 100 points in one run | `score_100` |
| Seeing Clearly | 500 points in one run | `score_500` |
| Word Is Truth | 1000 points in one run | `score_1000` |

## Rules
- What everybody has from the start doesn't count as bought.
- A stage ends at the gate to the next one. Stage 4 never ends, so it has no achievement.
- They unlock the moment it happens, also in a run that is lost or given up later.
- [Easier colors](true-and-false-color.md#easier-colors) count too ([Q15](../decisions.md)).
- They belong to a [profile](profiles-and-points.md) and are never taken back.
- Items and best scores from before achievements existed count. Stages don't, because profiles never recorded them.

## Showing them
A yellow box names each new one with a sound, one after another. During a run it is in the bottom corner, away from the color word. Everywhere else it is in the top corner, away from the buttons. The [menu](../feel/hud-and-menus.md#menus) lists all ten and counts the unlocked ones.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `first_score` | 100 | Points in one run | [achievements.gd](../../../src/globals/achievements.gd) `LIST.score_100.score` |
| `second_score` | 500 | Points in one run | [achievements.gd](../../../src/globals/achievements.gd) `LIST.score_500.score` |
| `third_score` | 1000 | Points in one run | [achievements.gd](../../../src/globals/achievements.gd) `LIST.score_1000.score` |
| `show_time` | 3 | How long each one is announced (s) | [achievement_toast.gd](../../../src/ui/achievement_toast.gd) `SHOW_TIME` |

## Steam
Not connected yet: that needs the game's Steam app ID. The ids are meant to be the names on Steam too, so they must not change. Steam has one set per account, while the game has one per profile.
