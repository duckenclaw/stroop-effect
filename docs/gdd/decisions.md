---
id: decisions
name: Decisions & Open Questions
type: reference
tags: [gdd/reference]
aliases: [Decision log, Open questions]
updated: 2026-12-27
---

# Decisions & Open Questions

Newest first. When a question is settled, move it to *Decisions* with the date and the reason.

## Open questions

| # | Question | Notes |
|---|---|---|
| Q2 | How common should Color Clear be? | It was in one block; `terrain_25` and `terrain_26` hold it too, with high chances. See [Color Clear](pickups/color-clear.md). |
| Q3 | Should speed have a limit? | It grows with score and never stops. See [Speed ramp](mechanics/speed-ramp.md). |
| Q5 | How do players learn the power-ups? | How to play doesn't mention Match, Clear, Double Jump, Flight or Shield. |
| Q6 | Should random colors be checked for fairness? | Each obstacle rolls on its own. |
| Q7 | Pounding obstacle: solid part and shape don't line up at the top | They are animated separately. See [Pounding obstacle](obstacles/vmoving-obstacle.md). |
| Q8 | What should Double Jump do while hovering? | From the code: the extra jump's upward speed is kept while hovering, so the cube would float too high until Flight ends. Not tried in the game. |
| Q9 | Is the thinner red outline on purpose? | See [Materials & shaders](tech/materials-and-shaders.md#tuning). |
| Q10 | Platforms besides web? | Decided: iPhone, Android and Steam. Presets for phones exist but nothing has been built or tested on one. See [Export](tech/export.md). |
| Q13 | Are the shop prices right? | First guesses; no real runs were measured. See [Skins, shapes & trails](feel/cosmetics.md). |
| Q14 | Is a round player fine, when round means pickup? | The Ball is always at the same spot, so it is unlikely to be mistaken for one. See [Shapes](feel/cosmetics.md#shapes). |
| Q15 | Should achievements count with easier colors? | They do now. Best scores are kept apart, so these could be too. See [Achievements](mechanics/achievements.md). |
| Q16 | How common should the Shield be? | First guess: one of several pickups in six blocks. `terrain_24` has three spots with 67% each. See [Shield](pickups/shield.md#where-it-appears). |
| Q17 | Is the difficulty curve right? | First guesses, not playtested: the weights 5, 3 and 1, how fast it rises, and hard blocks being possible from the start. See [Difficulty](mechanics/difficulty.md). |
| Q18 | Is Color Match too common in the new blocks? | It was made rare for being too strong, about 8% per spot in most blocks. `terrain_25` has 25% and `terrain_26` 33%. See [Color Match](pickups/color-match.md). |
| Q12 | Audience, references and pillars | The pillars in the [hub](../GDD.md#1-pitch) were read from the design, not chosen by the author. |

## Decisions

Older entries come from the commit history; the reasons are as given there.

| Date | Decision | Why |
|---|---|---|
| 2026-12-27 | Blocks have weights and stages never end (was Q1: what is new in stage 4) | The number of stages was limited by hand-made pools. Now the mix gets harder with distance and score. See [Difficulty](mechanics/difficulty.md) |
| 2026-12-27 | A Shield pickup survives one head-on crash with the wrong color within 10 seconds, and the obstacle scores | See [Shield](pickups/shield.md) |
| 2026-12-26 | Destruction effects are sold in the shop, and Color Clear uses them too. The first ones are Burn, Pixels and Slice | A new way to make the game your own. The old dissolve was slower than a fast track, so blocks hid the player. See [Destruction effects](feel/destruction.md) |
| 2026-12-26 | Steam work waits until the game is tested and there is footage and a scenario for the trailer | The page needs both |
| 2026-12-26 | Steam comes first; phones wait | No phones to test on and little room on the development computer |
| 2026-12-26 | Points scored in runs are the only currency, and are not for sale on Steam | Simple to understand: what you score is what you can spend. See [Profiles & points](mechanics/profiles-and-points.md) |
| 2026-12-26 | Shapes for the cube are sold in the shop; what the player touches stays the same | Looks must not make the game easier or harder. See [Shapes](feel/cosmetics.md#shapes) |
| 2026-12-26 | Achievements for the first skin, shape, trail and destruction effect, the end of each stage, and 100, 500 and 1000 points | See [Achievements](mechanics/achievements.md) |
| 2026-12-26 | New logo: warped letters in waves of the three colors, also animated in the menu | It should show the Stroop effect and be bold, abstract and trippy. See [Logo](feel/hud-and-menus.md#logo) |
| 2026-12-26 | Full gamepad support, menus included | Expected on Steam, needed on Steam Deck. See [Input map](tech/input-map.md) |
| 2026-12-26 | Skins and trails never change the hue | The cube has to show the false color. See [Skins, shapes & trails](feel/cosmetics.md) |
| 2026-12-26 | Profiles own points and best scores; volumes and easier colors are shared | See [Profiles & points](mechanics/profiles-and-points.md) |
| 2026-12-25 | Free release on the App Store, Google Play and Steam. Coins unlock skins and trails; phones also sell coin packs, Steam sells one supporter DLC. No ads | Cosmetics keep the game fair; Steam does not allow reward ads |
| 2026-12-25 | Best score and volumes are saved, with a separate best for easier colors (was Q4) | The two modes' scores don't compare |
| 2026-12-25 | The first version of the game is back as a mode in Options, off by default | See [Easier colors](mechanics/true-and-false-color.md#easier-colors) |
| 2026-12-25 | GDD split into one file per mechanic, obstacle, pickup and stage; every number names its source | Easier to edit and query; `tools/gdd_check.gd` catches drift |
| 2026-12-25 | Color Match reaches a set distance instead of a number of blocks, and is rarer | It was too strong. See [Color Match](pickups/color-match.md) |
| 2026-12-25 | The world fades to the false color; the Color Change pickup cycles through the rainbow | See [World look](feel/world-look.md) |
| 2026-12-25 | The cube wears a false color; only the word tells the true one | The Stroop effect becomes the core rule. See [True & false color](mechanics/true-and-false-color.md) |
| 2026-12-25 | Wrong color from the side sends the player back; only head-on ends the run | See [Obstacle contact](mechanics/obstacle-contact.md) |
| 2026-12-25 | Restart goes straight into a run; the menu shows only on launch | See [Run flow](mechanics/run-flow.md) |
| 2026-12-25 | Effects are drawn once during the menu | Freezes on first use. See [Warm-up](tech/architecture.md#warm-up) |
| 2026-12-25 | Touch controls press the keyboard's actions | See [Touch controls](mechanics/touch-controls.md) |
| 2026-12-24 | One flight block per stage | See [Flight blocks](stages/flight-blocks.md) |
| 2026-12-24 | Calm dusk background; round pickups that act out their effect | See [Look & feel](feel/README.md#shared-rules) |
| 2026-09-26 | One music track for the menu and each of three stages | See [Audio](feel/audio.md) |
| 2025-08-23 | Changing color raises a multiplier with a timer | See [Scoring & streak](mechanics/scoring-and-streak.md) |
