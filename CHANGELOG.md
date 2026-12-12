# Changelog

## 0.1.0 - 2026-12-12 (Phase 0 + Phase 1 vertical slice)

### Added
- Flutter 3.50.3 / Flame 1.38.2 project shell, landscape-locked Android app.
- Level 1 "Paposh Nagar - The Beginning": full street/rooftop level from a
  data-driven grid (level_01.json) with one-way platforms, hazards-free
  traversal, pickups and checkpoint.
- Hero state machine, coyote-time/jump-buffer platforming, pistol combat
  (magazine/reserve/reload), damage invulnerability.
- Walker / Runner / Brute AI (patrol, alert, chase, attack, hurt, death).
- Outbreak Brute mini-boss: telegraphed charge + jump-slam shockwave,
  phase-2 rage, boss health bar, gated arena that opens on defeat.
- Touch controls (joystick + FIRE/JUMP/RELOAD/INTERACT), keyboard fallback,
  shared InputHub (single gameplay action path).
- HUD + pause / game-over / victory overlays, results screen with 1-3 star
  rating, replay-safe reward granting and versioned save.
- Procedural pixel-art asset pipeline + audio synthesis (tools/asset_gen).
- 26 automated tests (physics, weapon logic, save integrity, data loaders,
  menu widget).

### Known issues
- APK keeps .so unstripped (~180 MB) - sandbox had no NDK toolchain.
- flutter analyze: info-level lints only (material.dart deprecation notice
  in Flutter 3.50); zero errors/warnings.
- Device testing on physical phones still to be done (no hardware here).
