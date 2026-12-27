---
id: audio
name: Audio
type: feel
tags: [gdd/feel]
aliases: [Music, Sound]
category: audio
params:
  crossfade: 1.5
  lose_fade: 0.3
  stage_tracks: 3
  voices: 6
  steps_per_octave: 6
  lane_pitch_spread: 2
  sfx_volume: -5
source:
  crossfade: src/world.tscn#MusicController:crossfade_time
  lose_fade: src/controllers/music_controller.gd#LOSE_FADE
  stage_tracks: src/world.tscn#MusicController:stage_tracks.size
  voices: src/player/sfx_player.gd#VOICES
  steps_per_octave: src/player/sfx_player.gd#STEPS_PER_OCTAVE
  lane_pitch_spread: src/player/sfx_player.gd#PITCH_SPREAD.lane_change
  sfx_volume: src/player/player.tscn#Sfx:base_volume_db
code: [src/controllers/music_controller.gd, src/player/sfx_player.gd]
status: prototype
updated: 2026-12-27
---

# Audio

## Music
One track for the menu and one for each of the first three [stages](../stages/README.md). They crossfade when the player runs through a gate.

| When | Track |
|---|---|
| Menu | `bgm-intro` |
| Stage 1 | `bgm01` |
| Stage 2 | `bgm02` |
| Stage 3 and on | `bgm03` |
| Crash | Music fades fast, `stop_scratch` plays |

A restart starts the stage 1 track at once, without a fade.

## Sound effects

| Sound | When |
|---|---|
| `change_lane` | Lane change, or being blocked. Slightly different pitch each time. |
| `jump` | Jump, double jump, takeoff |
| `slam` | Slam landing, a [shield](../pickups/shield.md) breaking |
| `slam_jump` | Bounce off a slammed obstacle |
| `score` | Obstacle smashed by the player |
| `color_change` | Any pickup |

What Color Clear breaks is silent apart from the pickup itself. Menus have no sounds.

## Rising streak
Above a ×1 [multiplier](../mechanics/scoring-and-streak.md) each score sounds a step higher. It is a Shepard tone: two voices an octave apart fade into each other, so it seems to climb forever without getting shrill.

## Tuning

| Number | Value | What it does | Where it lives |
|---|---|---|---|
| `crossfade` | 1.5 | Fade between tracks (s) | [world.tscn](../../../src/world.tscn) `MusicController:crossfade_time` |
| `lose_fade` | 0.3 | Fade when a run ends (s) | [music_controller.gd](../../../src/controllers/music_controller.gd) `LOSE_FADE` |
| `stage_tracks` | 3 | Tracks for stages; later stages reuse the last | [world.tscn](../../../src/world.tscn) `MusicController:stage_tracks.size` |
| `voices` | 6 | Sounds the player can make at once | [sfx_player.gd](../../../src/player/sfx_player.gd) `VOICES` |
| `steps_per_octave` | 6 | Scores until the rising tone comes full circle | [sfx_player.gd](../../../src/player/sfx_player.gd) `STEPS_PER_OCTAVE` |
| `lane_pitch_spread` | 2 | Random pitch of the lane sound, either way (semitones) | [sfx_player.gd](../../../src/player/sfx_player.gd) `PITCH_SPREAD.lane_change` |
| `sfx_volume` | -5 | Loudness of the player's sounds (dB) | [player.tscn](../../../src/player/player.tscn) `Sfx:base_volume_db` |

## Mixer
Master, with Music and SFX feeding into it. Options has a slider for each.
