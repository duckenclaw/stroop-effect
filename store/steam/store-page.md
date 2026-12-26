# Steam store page

Texts to paste into Steamworks, under Store Presence > Edit Store Page. Valve's rules: no links, no prices or dates, no calls to action such as "wishlist now".

## Short description

Plain text, 300 characters at most.

```text
An endless runner that lies to your eyes. Smash the blocks of your color and dodge the rest. The catch: your cube never shows its true color. Only one word on the screen tells the truth, and even that is printed in the wrong color. How long can you trust the word?
```

## About this game

```text
[b]Read this word: RED. Now imagine it printed in blue, while a wall rushes at you.[/b]

Naming a color is hard when a word says something else. Psychologists call it the Stroop effect. This game turns it into a race.

You are a cube on a three-lane track. Blocks of your color can be smashed for points. The wrong color, head-on, ends the run. But the cube is lying about its color, and so is the whole world around it. The only truth is a word at the top of the screen.

[h2]Trust the word[/h2]
Your eyes say green. The word says BLUE. Smash blue. Just when your brain gets used to it, you pick up a new color and everything flips.

[h2]Smash, don't just dodge[/h2]
Playing safe scores nothing. Smash blocks and grab pickups to earn points, change color to raise your multiplier up to x5, and keep scoring before it runs out. The better you play, the faster it gets.

[h2]Bend the track[/h2]
[list]
[*]Slam down on a block of your color and bounce high into the air
[*]Paint the blocks ahead in your color, or destroy them for points
[*]Double jump, or fly over the chaos for a while
[/list]

[h2]Make it yours[/h2]
Points you score are the only currency. Spend them on skins, shapes, trails and ways to break a block: a magma ball that slices everything in two, if you like. Looks never make the game easier.

[h2]Also in the game[/h2]
[list]
[*]An endless track of hand-made blocks in random order, with new blocks and music as you get further
[*]Ten achievements
[*]Four player profiles, each with its own scores and shop items
[*]Easier Colors: a mode where your cube tells the truth
[*]Keyboard and gamepad, menus included
[/list]
```

## Basic info

| Field | Value |
|---|---|
| Name | Stroop Effect |
| Genre | Casual, Action, Indie |
| Developer, publisher | DuckenClaw |
| Price | Free ([decided](../../docs/gdd/decisions.md)) |
| Languages | English: interface only, there is no speech |
| Players | Single-player |
| Controllers | Tested with keyboard; try every menu with a gamepad before claiming full support |
| Steam Achievements | Only once they are connected |

## Tags

In this order; the first five describe the game to Steam. Pick the closest match where the Tag Wizard has no such tag.

Runner, Arcade, Score Attack, Psychedelic, 3D, Colorful, Fast-Paced, Difficult, Stylized, Abstract, Surreal, Psychological, Third Person, Replay Value, Casual, Free to Play, Controller, Action, Singleplayer, Indie

## Images

| File | Steam's name | Size |
|---|---|---|
| `store/header_capsule.png` | Header Capsule | 920 × 430 |
| `store/small_capsule.png` | Small Capsule | 462 × 174 |
| `store/main_capsule.png` | Main Capsule | 1232 × 706 |
| `store/vertical_capsule.png` | Vertical Capsule | 748 × 896 |
| `store/page_background.png` | Page Background (optional) | 1438 × 810 |
| `library/library_capsule.png` | Library Capsule | 600 × 900 |
| `library/library_header.png` | Library Header | 920 × 430 |
| `library/library_hero.png` | Library Hero | 3840 × 1240 |
| `library/library_logo.png` | Library Logo; place it bottom left | 1280 wide |
| `screenshots/` | Screenshots; all are suitable for all ages | 1920 × 1080 |

## Making them again

```bash
python3 store/logo/make_logo.py
HOME=<empty folder> godot --path . --script store/tools/key_art.gd -- <art folder>
python3 store/tools/compose.py <art folder>
HOME=<empty folder> godot --path . --fixed-fps 60 --disable-vsync --script store/tools/capture.gd -- <folder> <seed> <start distance> <points> [items to wear]
```

The empty `HOME` keeps your save files out of it. Screenshots are real play by a small bot that starts part of the way in; pick the best by hand.
