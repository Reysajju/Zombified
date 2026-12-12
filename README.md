# Paposh Zombie: Karachi Edition

A 2D side-scrolling zombie action game for Android, built with **Flutter +
Flame** (no Unity, no Godot, no visual editor — code-first, per the project
SKILL.md).

This repository contains the **Phase 0 + Phase 1 vertical slice (MVP)**:
one fully playable level — *Paposh Nagar — The Beginning* — with real
movement, collision, combat, enemy AI, a mini-boss, objectives, checkpoints,
local save data, touch controls, music and SFX.

> All characters, shops, organizations and events are fictional. Karachi
> area names are used only as respectful, fictional game-locale inspiration.

---

## Play right now (Android)

`paposh_zombie_v0.1.0_arm64.apk` is a ready-to-install build (release,
debug-signed for sideloading, arm64-v8a):

1. Copy the APK to your phone and open it (allow "install from unknown
   sources" when asked).
2. Play in landscape. Touch: left joystick moves, JUMP / FIRE / RELOAD /
   INTERACT buttons on the right.
3. Keyboard (dev/testing): WASD/arrows + Space jump, J fire, R reload,
   E interact, P pause.

Requires Android 7.0+ (minSdk 24) and an arm64 device (virtually all phones
from ~2018 onward).

## What's in the slice

- Main menu with Karachi skyline art + menu music, briefing screen,
  in-game HUD, pause / death / victory overlays, results screen.
- Level 1: 200-tile street + shop-ledges + rooftop-climb level with
  one-way platforms, coins, medkits, ammo, a mid-level checkpoint, a wave
  arena, and a gated boss arena.
- Hero: state machine (idle/run/jump/fall/shoot/hurt/death/victory),
  coyote-time + jump-buffer platforming, invulnerability window, pistol
  with magazine + reserve ammo + reload.
- Enemies: Walker, Runner, Brute (patrol/alert/chase/attack/hurt/death
  AI) + the **Outbreak Brute** mini-boss: telegraphed charge attack,
  jump-slam with ground shockwave, phase-2 rage mode, boss health bar.
- Rain + 3-layer parallax city, coins with the "Z" mark, procedural
  chiptune + rain soundscape audio.
- Versioned save (campaign progress, star ratings, currency/XP),
  replay-safe reward granting; settings (music/SFX volume, screen shake,
  control size/opacity, left-handed layout) persisted via
  SharedPreferences.

## Pinned toolchain

| Piece | Version |
| --- | --- |
| Flutter | 3.50.3 (stable) |
| Dart | 3.14.3 |
| Flame | 1.38.2 |
| flame_audio | 2.12.2 |
| shared_preferences | 2.5.6 |
| Android Gradle Plugin | (from Flutter template, Gradle 9.5.0) |
| Android SDK | platform 36, build-tools 36.0.0 |
| Java | OpenJDK 21 (Temurin 21.0.5) |

Keep `pubspec.yaml` / `pubspec.lock` as-is (versions are pinned; do not
upgrade without a full re-test, per SKILL.md).

## Build it yourself

```bash
flutter doctor -v          # verify toolchain
flutter pub get
flutter analyze            # 0 errors (see note below)
flutter test               # 26 tests, all passing
flutter build apk --release --target-platform android-arm64
```

Debug build: `flutter build apk --debug --target-platform android-arm64`.

Notes:
- `flutter analyze` reports a handful of *info*-level lints (notably
  Flutter 3.50's deprecation notice on `package:flutter/material.dart`
  in favour of `package:material_ui`); there are **no errors or warnings**.
- The APK is ~180 MB because `.so` files are kept unstripped
  (`keepDebugSymbols`) — the sandbox used for this build had no NDK
  toolchain. On a normal dev machine with an NDK, remove that block from
  `android/app/build.gradle.kts` and the APK shrinks to ~60-70 MB.
- `dependency_overrides` pins `shared_preferences_android` 2.3.2 and
  `path_provider_android` 2.2.10: newer versions pull `package:jni`
  (native CMake/NDK builds) this pure-Dart game does not need. Revisit
  when adopting `material_ui`.

## Project layout

```
lib/
  main.dart                 app shell + service wiring (landscape lock)
  core/                     config, input hub, settings, save, audio
  game/
    paposh_game.dart        Flame root: level build, spawner, objectives
    game_session.dart      Flutter<->Flame bridge (ChangeNotifier)
    data/models.dart        JSON loaders (weapons/enemies/level) + validation
    components/             player, enemies, boss, bullets, pickups,
                            effects, world tiles/parallax/rain
    systems/                objective + checkpoint systems
    hud/hud_overlays.dart  HUD + touch controls + pause/death/win overlays
  features/                 menu, briefing, game host, results, settings
assets/
  images/ ...               all art (procedurally generated - see credits)
  audio/                     sfx + music (procedurally generated)
  data/                      level_01.json, weapons.json, enemies.json
tools/asset_gen/            Python generators for ALL art & audio
test/unit, test/widget       26 tests (physics, weapons, save, loaders, menu)
```

## Level data format

`assets/data/levels/level_01.json` holds the grid (one char per tile) plus
objectives, spawn markers and tuning; the legend is embedded in the JSON.
Enemies, weapons and the boss are tuned in `assets/data/enemies/enemies.json`
and `assets/data/weapons/weapons.json` — balance without touching engine
code (data-driven, per SKILL.md section 16).

## Roadmap (per SKILL.md)

- Phase 2: shared systems → weapon switching, more enemy variants, level
  map + unlocks, upgrades shop.
- Phase 3: the other seven Karachi levels with their unique mechanics
  (escort/stealth, melee, rooftop precision, industrial puzzles, base
  defense, night siege, port finale).
- Phase 4: art/audio polish, real app icon, difficulty balance.
- Phase 5: signed AAB + store listing.
- Phase 6: iOS (code is already platform-neutral; needs a Mac/Xcode).

## Verified in this session

- `flutter analyze` — no errors/warnings (info lints only).
- `flutter test` — 26/26 passing.
- `flutter build apk --release --target-platform android-arm64` —
  **succeeded**; APK verified with `aapt2 dump badging`
  (`com.paposhstudio.paposhzombie` v0.1.0, arm64-v8a, landscape) and
  `apksigner verify` (Android Debug cert).
- Known limitation: not yet run on a physical device from this environment
  (no Android hardware here) — do a quick device pass per SKILL.md
  section 22 before wider distribution.
