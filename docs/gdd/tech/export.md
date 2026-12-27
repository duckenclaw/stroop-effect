---
id: export
name: Export
type: tech
tags: [gdd/tech]
category: release
status: prototype
updated: 2026-12-27
---

# Export

| Preset | Output | State |
|---|---|---|
| **Web** | `build/web/index.html` | Main target |
| macOS | `build/macOS/stroop-effect.dmg` | Preset ready |
| Windows | `build/windows/stroop-effect.exe` | Preset ready |
| Linux | `build/linux/stroop-effect.x86_64` | Preset ready |
| iOS | `build/ios/stroop-effect.ipa` | Preset ready; needs Xcode and a team ID. Not built yet |
| Android | `build/android/stroop-effect.apk` | For testing on a phone. Builds (90 MB); not run on a phone yet |
| Android Play Store | `build/android/stroop-effect.aab` | For Google Play. Not built yet |

## Web
- Threads are off, so any static host works without special headers.
- Shaders are [warmed up](architecture.md#warm-up) in the menu.
- Music plays as a stream, because decoding a whole track froze the game. Sound effects are prepared while loading.

## Phones
- The app ID is `com.duckenclaw.stroopeffect` on both stores. It can't change after the first release. The macOS preset still has the older `com.duckenclaw.stroop-effect`; Android allows no hyphens.
- Both Android presets are for 64-bit ARM and API level 36. The test one uses Godot's prebuilt app. The Play Store one builds with Gradle, which the store format needs; its unpacked template, `android/`, is not committed.
- Android backs up saved data, so best scores move to a new phone.
- Raise `version/code` (Android) and `application/version` (iOS) for every upload.
- **Never commit signing keys or passwords.** Godot keeps them in `.godot/export_credentials.cfg`, which git ignores.

## What isn't exported
`docs/`, `tools/` and `build/` have a `.gdignore`; `.obsidian/` is hidden from Godot. `override.cfg` stays out by itself. Together these keep [dev mode](dev-mode.md) out of every build.

Commands are in the [README](../../../README.md#building).
