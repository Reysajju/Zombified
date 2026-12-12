# PAPOSH ZOMBIE --- AI AGENT SWARM DEVELOPMENT SKILL

**Project:** Paposh Zombie: Karachi Edition\
**Development method:** AI Agent Swarm (agents write and maintain the
complete codebase)\
**Target:** Android first, iOS later\
**Game genre:** 2D side-scrolling zombie action/platformer\
**Recommended technology:** Flutter + Dart + Flame\
**Document role:** Master instructions for all AI coding,
art-integration, QA, and build agents.

------------------------------------------------------------------------

# 1. Core instruction

Build a complete 2D mobile zombie action game named **Paposh Zombie:
Karachi Edition**.

The game must be developed through AI coding agents. Agents are
responsible for: - Creating the project and all source code. - Designing
and implementing the architecture. - Creating or integrating art,
animation, sound, UI, and level content. - Building the Android
application. - Running tests and fixing bugs. - Preparing the codebase
for a later iOS build.

**Do not use Unity or Godot. Do not require a visual game editor.** The
project must be code-first and manageable through source files, terminal
commands, and automated build tools.

Use Flutter with Dart and the Flame 2D game framework. Flame is a
lightweight Dart framework for 2D games, not a requirement to use Unity
or Godot. Flutter handles application screens and platform integration;
Flame handles the real-time 2D game scene.

Do not build a fake prototype made only of static images or buttons. The
game must have real movement, collision, combat, enemy AI, objectives,
level progression, and save data.

# 2. Product vision

The player survives a zombie outbreak across Karachi. Each campaign
level is inspired by a different Karachi area and has a different
gameplay style, objective, environment, hazards, enemies, and boss
encounter.

**The most important design rule:** every level must feel meaningfully
different. Changing only the background and enemy count is not enough.

The main hero remains the same across the campaign. Weapons, abilities,
upgrades, enemy types, and level mechanics evolve as the player
progresses.

## Art direction

-   2D side-view action/platformer.
-   Choose one consistent visual style: pixel art or hand-painted
    cartoon art. Do not mix styles randomly.
-   Gritty Karachi atmosphere with readable, colorful gameplay elements.
-   Use fictional characters, fictional shop names, and fictional
    organizations.
-   Include local visual details respectfully: Urdu/English shop signs,
    rickshaws, buses, markets, rooftops, utility poles, residential
    streets, factories, coastal views, docks, and local architecture.
-   Stylized action; avoid graphic gore.
-   Keep player, enemies, hazards, pickups, and projectiles easy to
    identify on a small phone screen.

# 3. Technology architecture

## Required technology

  -----------------------------------------------------------------------
  Layer                               Technology
  ----------------------------------- -----------------------------------
  App and platform shell              Flutter

  Programming language                Dart

  2D game framework                   Flame

  Flutter/game integration            `GameWidget`

  UI and menus                        Flutter widgets

  Game loop, components, sprites      Flame

  Collision                           Flame collision system

  State management                    Flutter `ChangeNotifier`/Provider
                                      or a small agreed state solution

  Local save                          SharedPreferences for small
                                      settings; SQLite or versioned JSON
                                      for campaign data

  Asset formats                       PNG/WebP, OGG/WAV, JSON

  Source control                      Git

  Android build                       Flutter CLI + Android SDK

  Future iOS build                    Flutter CLI + macOS + Xcode
  -----------------------------------------------------------------------

Pin compatible Flutter, Dart, and package versions. Record exact
versions in the README and dependency lockfile. Do not upgrade packages
or Flutter versions without testing the whole project.

## Important distinction

-   AI agents write and maintain all project code.
-   Flutter is the cross-platform application framework.
-   Flame is the 2D game framework used inside the Flutter app.
-   Do not use Unity, Godot, or a visual game editor.
-   Do not use a web page inside a WebView as the actual game.
-   Do not create the game as a collection of screenshots or
    pre-rendered animations.

## Cross-platform rules

1.  Keep gameplay logic in Dart and avoid Android-only code in game
    systems.
2.  Use Flutter/Flame APIs for input, rendering, audio, storage, and
    lifecycle wherever possible.
3.  Keep platform-specific features behind small interfaces.
4.  Avoid native plugins unless there is a clear need and verified
    Android/iOS support.
5.  Check every dependency for current Flutter compatibility and iOS
    support before adding it.
6.  Use responsive layouts, safe areas, and adaptive scaling.
7.  Do not hard-code one phone resolution.
8.  The same gameplay code must be used on Android and iOS.
9.  iOS compilation, signing, and release still require a Mac with
    Xcode. A Windows machine cannot produce the final signed iOS app.

Official references: - Flutter: https://docs.flutter.dev/ - Flutter
Android deployment: https://docs.flutter.dev/deployment/android -
Flutter iOS deployment: https://docs.flutter.dev/deployment/ios - Flame
documentation: https://docs.flame-engine.org/

# 4. Repository and project structure

Create a clean code-first Flutter project.

Suggested structure:

``` text
paposh_zombie/
  README.md
  SKILL.md
  CHANGELOG.md
  ASSET_CREDITS.md
  pubspec.yaml
  pubspec.lock
  analysis_options.yaml

  android/
  ios/

  assets/
    images/
      hero/
      enemies/
      bosses/
      backgrounds/
      tiles/
      props/
      ui/
      effects/
    audio/
      music/
      sfx/
    data/
      levels/
      weapons/
      enemies/
      upgrades/
      localization/
    fonts/

  lib/
    main.dart
    app/
      paposh_app.dart
      app_routes.dart
      app_theme.dart
    core/
      config/
      constants/
      utils/
      services/
      save/
      audio/
      input/
    game/
      paposh_game.dart
      camera/
      components/
        player/
        enemies/
        bosses/
        weapons/
        projectiles/
        pickups/
        hazards/
        interactables/
        effects/
      systems/
        combat/
        spawning/
        objectives/
        progression/
        checkpoints/
      levels/
        level_01_paposh/
        level_02_saddar/
        level_03_lyari/
        level_04_clifton/
        level_05_korangi/
        level_06_nazimabad/
        level_07_defence/
        level_08_port/
      data/
      overlays/
    features/
      home/
      level_map/
      level_briefing/
      level_results/
      upgrades/
      settings/
      credits/
    platform/
      platform_services.dart

  test/
    unit/
    widget/
    game/
    integration_test/
```

Agents may improve this structure, but must document the reason and keep
clear boundaries between app UI, game systems, level content, and
platform services.

# 5. Main application flow

1.  Splash screen.
2.  Main menu.
3.  Continue / New Game.
4.  Karachi level map.
5.  Level briefing.
6.  Gameplay.
7.  Level success or failure.
8.  Rewards and upgrades.
9.  Next unlocked level or return to map.

## Main menu

-   Play / Continue
-   New Game
-   Level Map
-   Weapons and Upgrades
-   Settings
-   Credits

## Level map

Create a stylized fictional Karachi campaign map. It is a game selection
screen, not a real navigation map.

Each level tile must show: - Area name. - Level number. -
Locked/unlocked state. - Completion status. - Best star rating. - A
unique thumbnail or illustration.

# 6. Campaign: eight Karachi-inspired levels

These are fictional game settings inspired by Karachi locations. Do not
present fictional outbreak events or fictional layouts as real-world
facts.

  ----------------------------------------------------------------------------
  \#             Level name     Visual         Unique gameplay  Objective
                                identity       style            
  -------------- -------------- -------------- ---------------- --------------
  1              Paposh Nagar   Residential    Side-scrolling   Escape the
                 --- The        streets,       shooting and     first outbreak
                 Beginning      rooftops,      platforming      
                                small shops    tutorial         

  2              Saddar ---     Crowded        Survivor rescue, Rescue
                 Market Chaos   market,        escort,          survivors and
                                stalls, narrow stealth/noise    reach
                                lanes          system           extraction

  3              Lyari --- The  Tight lanes,   Melee-focused    Clear the
                 Toughest Hood  courtyards,    beat-'em-up      route and
                                street arenas  combat           defeat the
                                                                area boss

  4              Clifton ---    Apartments,    Rooftop          Cross rooftops
                 The High       rooftops,      platforming and  and disable
                 Ground         coastal        precision        ranged threats
                                skyline        shooting         

  5              Korangi ---    Factory        Environmental    Restore power
                 Industrial     floors,        puzzles,         and open the
                 Threat         containers,    switches, traps, exit
                                machinery      timed machinery  

  6              Nazimabad ---  Residential    Base defense and Protect
                 Hold the Line  block,         timed zombie     survivors and
                                barricades     waves            hold the
                                                                barricade

  7              Defence ---    Large          Tactical route   Reach
                 Night Siege    buildings,     choices,         extraction and
                                parking areas, flashlight,      secure
                                dark streets   elite enemies    supplies

  8              Karachi Port   Docks, cranes, Traversal set    Defeat the
                 --- Final      containers,    piece and        source of the
                 Battle         shipyard       multi-phase      outbreak
                                               final boss       
  ----------------------------------------------------------------------------

Every level must have: - A unique environment and color palette. - A
different mission objective. - A signature gameplay mechanic. - A
level-specific hazard or interactive object. - A distinct enemy
combination. - A fair checkpoint/restart. - A completion screen and
reward. - Controls that remain practical on a touchscreen.

# 7. Controls and mobile experience

Use landscape orientation by default.

## Touch controls

-   Left side: virtual joystick or left/right buttons.
-   Right side: fire, jump, reload, melee, and interact buttons as
    needed.
-   Pause button in a top corner.
-   Health, ammo, objective, and boss health must remain readable.
-   Buttons must have comfortable touch areas and spacing.
-   Respect device safe areas and notches.
-   Add control size and opacity options if practical.
-   Avoid requiring precise multi-finger gestures for essential actions.

## Input abstraction

Create one input layer that works with: - Touch controls. - Keyboard for
development/testing. - Gamepad if feasible.

Use the same gameplay actions regardless of input device: - Move
left/right. - Jump. - Fire. - Reload. - Melee. - Interact. - Special
ability. - Pause.

Touch buttons must call the same player/game action methods as keyboard
or gamepad input. Do not create a separate touch-only version of
gameplay logic.

# 8. Player and movement

The hero remains the same through all eight levels.

Required player states: - Idle - Run - Jump - Fall - Shoot - Reload -
Melee - Hurt - Interact - Death - Victory

Implement a clear state machine or equivalent structured state handling.
Avoid one giant player class containing all game logic.

Movement requirements: - Responsive horizontal movement. - Jump and
fall. - Stable platform collision. - Tunable gravity, speed,
acceleration, jump strength, and air control. - Jump buffering and
coyote time recommended. - Clear landing feedback. - Prevent falling
outside the playable world. - Add crouch or dodge only where it improves
a level.

# 9. Combat and weapons

Initial weapons: 1. Pistol --- starter weapon, reliable, moderate
damage. 2. Shotgun --- close range, high damage. 3. SMG --- fast fire
rate. 4. Rifle --- accurate medium/long range. 5. Heavy weapon --- rare
ammunition, high impact.

Weapon data must be configurable and separate from player code.

Each weapon definition should include: - Unique ID and display name. -
Damage. - Fire rate. - Magazine capacity. - Reload duration. -
Projectile type. - Spread. - Range. - Ammo type. - Unlock condition. -
Audio and visual effect references.

Combat feedback: - Muzzle flash. - Projectile or hit effect. - Enemy hit
reaction. - Clear player damage feedback. - Reload feedback. - Weapon
sounds. - Optional subtle screen shake, with a setting to disable it. -
Short player invulnerability period after damage.

Use object pooling for bullets, particles, and repeated effects if
profiling shows it is needed.

# 10. Enemies and bosses

Initial enemy types: - Walker: slow basic melee enemy. - Runner: fast,
low-health enemy. - Brute: slow, high-health enemy. - Spitter: ranged
attack that creates a visible hazard. - Crawler: low-profile enemy. -
Armored: resists basic shots. - Boss: unique multi-pattern encounter.

Each enemy must support: - Idle/patrol. - Detect/alert. - Chase or
approach. - Attack. - Hurt. - Death.

Keep AI lightweight. Avoid costly pathfinding every frame for ordinary
enemies.

## Boss requirements

-   Clear introduction.
-   Boss health bar.
-   At least two attack patterns.
-   Visible warning before dangerous attacks.
-   Fair dodge window.
-   At least one phase transition.
-   Defeat animation and reward.
-   Must be beatable using touch controls; no frame-perfect input
    requirements.

# 11. Level mechanics

Implement level mechanics as reusable Dart components/systems. Do not
duplicate the entire game engine for each level.

## Level 1 --- Paposh Nagar

Teach movement, jump, shooting, reload, pickups, and basic enemies.
Include a short rooftop section and a mini-boss or escape sequence. Keep
it short and polished.

## Level 2 --- Saddar

-   Escort survivors.
-   Survivors follow the player and recover if stuck.
-   Firing or triggering objects can attract nearby hordes.
-   Offer stealth and combat routes.
-   Do not let escort AI become permanently stuck.

## Level 3 --- Lyari

-   Melee combos.
-   Dodge or block.
-   Close-range enemy groups.
-   Breakable obstacles.
-   Arena fights.
-   Limited but fair ammunition.
-   Boss with clear wind-up animations and attack zones.

## Level 4 --- Clifton

-   Rooftop traversal.
-   Gaps, ladders, elevators, safe landing areas.
-   Ranged enemies with visible aim warnings.
-   Precision shooting and positioning.
-   Avoid tiny, frustrating touch-only platforms.

## Level 5 --- Korangi

-   Switches and generators.
-   Movable objects.
-   Pressure hazards.
-   Conveyor belts and timed machinery.
-   Visual and audio puzzle feedback.
-   Checkpoints before long puzzle sequences.

## Level 6 --- Nazimabad

-   Defend a safe zone.
-   Zombie waves from marked entrances.
-   Repair barricades.
-   Collect supplies.
-   Prioritize dangerous enemies.
-   Show wave number and barricade health.

## Level 7 --- Defence

-   Tactical routes.
-   Limited visibility.
-   Flashlight or light sources.
-   Elite enemies.
-   Optional supply rooms.
-   Never make darkness hide essential hazards on phone displays.

## Level 8 --- Karachi Port

-   Containers, cranes, ship decks, and dock machinery.
-   Traversal and enemy waves.
-   Multi-phase final boss.
-   Readable attack warnings.
-   Campaign ending and credits.

# 12. Progression and rewards

Between levels: - XP and in-game currency. - Rewards for mission
completion. - Bonus rewards for survivors and optional objectives. -
Unlock weapons and upgrades. - No pay-to-win requirement.

Upgrade categories: - Maximum health. - Weapon damage. - Reload speed. -
Fire rate. - Movement speed. - Melee damage. - Armor. - Medkit
effectiveness. - Special ability cooldown.

Use upgrade caps and balance testing. Story progression must not require
perfect scores.

Optional 1--3 star rating can use: - Mission completion. - Survivors
rescued. - Optional objectives. - Damage taken or deaths.

# 13. Story and localization

Premise: A mysterious zombie outbreak spreads through Karachi. The hero
begins in Paposh Nagar and travels through different areas to rescue
people, find supplies, and discover the outbreak's source.

Keep the first release story compact: - Short opening scene. - Brief
level intro cards. - Small dialogue moments at safe points. - Boss
reveals. - Final resolution.

Use fictional characters and fictional organizations. Local details must
be respectful and avoid stereotypes.

Initial UI language: English, with optional Urdu phrases and
environmental signs. Keep all UI text in localization files. If adding a
full Urdu interface, use a font and text-rendering approach that
correctly supports Urdu shaping and right-to-left layout.

# 14. Art and audio

## Required art

-   Hero sprite sheets and animation states.
-   Enemy sprite sheets.
-   Boss sprite sheets.
-   Eight area tile/background sets.
-   Foreground and parallax layers.
-   Platforms, ladders, doors, crates, barricades, traps, switches,
    vehicles, signs, pickups.
-   UI icons, buttons, bars, map thumbnails, menus.
-   Muzzle flash, projectiles, impacts, explosions, smoke, damage,
    pickup effects.
-   App icon, launch assets, store screenshots, promotional art.

## Asset rules

-   Choose one consistent art style and scale.
-   Maintain an art style guide.
-   Use original, commissioned, or properly licensed assets.
-   Record each third-party asset's source and license in
    `ASSET_CREDITS.md`.
-   Never assume an image found online is free for commercial use.
-   Keep sprite sheet frame dimensions and animation names consistent.
-   Use compressed, appropriately sized assets for mobile.

## Audio

-   Player movement, jump, landing, shooting, reload, hurt, death.
-   Enemy alert, attack, hurt, death.
-   Boss warnings and attacks.
-   UI clicks, pickups, mission complete/fail.
-   Area ambience and music.
-   Separate Music and SFX volume controls.
-   Use original or properly licensed sounds and music.

# 15. App and game architecture

Flutter handles: - Main menu and navigation. - Settings and upgrade
screens. - Level map and briefing screens. - Results and pause
overlays. - Platform lifecycle and app shell.

Flame handles: - Real-time game loop. - Game world and camera. - Player
and enemy components. - Sprites and animations. - Collision and
movement. - Projectiles and effects. - Level gameplay and spawning.

Keep UI state and game-world state separate. Use a small, documented
bridge between Flutter screens and the Flame game.

Recommended systems: - `PaposhGame`: root Flame game. - `GameSession`:
current run state. - `LevelController`: level rules and objective
lifecycle. - `PlayerComponent`: player movement and state. -
`WeaponSystem`: firing, ammo, reload. - `EnemyDirector`: enemy spawning
and pacing. - `ObjectiveSystem`: mission objectives. -
`CheckpointSystem`: checkpoint and restart. - `ProgressionService`: XP,
currency, unlocks. - `SaveService`: versioned local save. -
`AudioService`: music and sound. - `SettingsService`: user
preferences. - `PlatformServices`: optional platform-specific
capabilities.

Do not turn every class into a global singleton. Use dependency
injection or explicit references where practical.

Use events/signals/callbacks for: - Health changed. - Ammo changed. -
Enemy defeated. - Objective updated. - Player died. - Checkpoint
reached. - Level completed. - Reward granted.

# 16. Data-driven content

Keep weapon, enemy, upgrade, and level tuning in JSON or typed Dart data
models.

A level definition should include: - ID and display name. - Area name. -
Scene/level factory reference. - Mission type. - Objective
definitions. - Spawn groups. - Enemy types. - Hazards and
interactables. - Reward and unlock rules. - Music and environment
settings.

Make it possible to adjust enemy health, damage, speed, wave count,
rewards, and mission settings without rewriting core systems.

Validate JSON and provide useful errors for missing or invalid fields.
Avoid scattering level-specific constants across unrelated files.

# 17. Save system and offline play

The first release must work offline and must not require login.

Save: - Schema version. - Unlocked/completed levels. - Best level
ratings. - Currency and XP. - Unlocked weapons. - Upgrade levels. -
Settings and control preferences. - Safe checkpoint data only if
reliable.

Requirements: - Handle missing or corrupted saves. - Validate loaded
values. - Use versioned migrations. - Avoid duplicate rewards if a level
is replayed or the app closes during a result screen. - Do not store
secrets or unnecessary personal data.

Use SharedPreferences for small settings. Use SQLite or versioned JSON
for structured campaign data. Choose one approach, document it, and test
it.

# 18. Performance and device support

Target stable 60 FPS on agreed mid-range Android devices, with a 30 FPS
fallback if needed.

-   Profile on physical devices.
-   Limit active enemies and particles.
-   Reuse repeated projectiles/effects when useful.
-   Avoid expensive work every frame.
-   Keep sprite sizes and audio memory reasonable.
-   Test long sessions for heat and battery use.
-   Handle pause/resume and app lifecycle.
-   Avoid memory leaks from subscriptions, timers, and components.

Test multiple: - Phone sizes and aspect ratios. - Small and large
displays. - Notches and safe areas. - Touch zones near screen edges. -
Android pause/resume and audio interruptions.

# 19. Accessibility and settings

Include: - Music volume. - SFX volume. - Vibration toggle. - Screen
shake toggle. - Control size and opacity if practical. - Left-handed
control layout if practical. - Readable objective text. - Visual
warnings as well as audio cues. - A reliable pause button.

# 20. Android build and release

Use Flutter CLI and Android SDK.

Required: - Unique permanent application ID, for example
`com.yourstudio.paposhzombie` (replace with a package name controlled by
the publisher). - App name, icon, version name, version code. -
Landscape orientation. - Debug APK for testing. - Signed release Android
App Bundle (AAB) for Google Play. - Keep signing keys and passwords
outside Git and source code. - Test installation, update, app restart,
save persistence, pause/resume, back button, audio focus, and offline
behavior. - Check current Google Play target API, content rating,
privacy, data safety, and store asset requirements before release.

Typical development commands (agents must verify paths and toolchain
availability before running):

``` bash
flutter doctor -v
flutter pub get
flutter analyze
flutter test
flutter run
flutter build apk --debug
flutter build appbundle --release
```

Do not claim a build succeeded unless the command actually completed
successfully. Report the exact command and result.

Do not add ads, analytics, login, cloud sync, or in-app purchases to the
first prototype. Consider them only after the core game is stable and
privacy requirements are understood.

# 21. iOS readiness

The project must remain iOS-portable from the beginning: - Use Flutter
and Dart for shared application and gameplay code. - Avoid Android-only
APIs in core gameplay. - Check every plugin for iOS support before
adding it. - Keep platform services behind interfaces. - Use responsive
UI and safe areas. - Use Flutter-supported storage and lifecycle APIs. -
Keep iOS icons, launch assets, permissions, and export configuration
separate.

Later iOS steps: 1. Use a Mac with a compatible Xcode version. 2.
Install Flutter iOS dependencies and configure Xcode. 3. Set the iOS
bundle identifier. 4. Configure signing and provisioning. 5. Build and
run on a physical iPhone/iPad. 6. Test touch controls, performance,
audio, lifecycle, and saves. 7. Complete current App Store privacy and
submission requirements.

Cross-platform code does not remove the need for Xcode, Apple signing,
physical-device testing, or App Store review.

# 22. Testing strategy

## Automated tests

Write tests for: - Player health and damage. - Weapon ammo and reload. -
Upgrade calculations. - Save/load and migration. - Level unlock rules. -
Objective completion. - Reward granting. - Enemy spawn limits. - Mission
success/failure transitions.

## Manual gameplay tests

-   Player can move, jump, fire, reload, and interact.
-   Touch controls work reliably.
-   Player cannot pass through platforms or become stuck.
-   Enemies detect, approach, attack, take damage, and die.
-   Boss attacks are readable and avoidable.
-   Objectives update correctly.
-   Checkpoints work after retry.
-   Rewards are not granted repeatedly through exploits.
-   Save survives app restart.
-   Pause/resume works.
-   Audio settings persist.
-   Game works offline.
-   Every level can be completed.
-   No soft locks or impossible objectives.
-   Android build runs on multiple physical devices.

# 23. Production roadmap

Do not build all eight levels at once. Build a complete vertical slice
first.

## Phase 0 --- Repository and toolchain

-   Inspect the existing repository.
-   Check Flutter, Dart, Android SDK, Java, and connected device
    availability.
-   Create Flutter project if no suitable project exists.
-   Set up Flame.
-   Configure landscape orientation.
-   Create folder structure, Git, linting, and tests.
-   Run a blank Android build on a real device.

**Exit condition:** The empty Flutter/Flame app installs and launches on
Android.

## Phase 1 --- Paposh Nagar vertical slice

-   Player movement and touch controls.
-   Jumping and platform collision.
-   One pistol.
-   One basic zombie.
-   One short level.
-   Health, ammo, pickups.
-   Pause, win, lose, retry.
-   Basic audio and animations.
-   Save Level 1 completion.
-   Android debug build.

**Exit condition:** A player can start, play, complete, fail, retry, and
finish Level 1 on a physical Android phone.

## Phase 2 --- Shared systems

-   Weapon data and switching.
-   Enemy variants.
-   Boss framework.
-   Objectives and checkpoints.
-   Rewards and upgrades.
-   Level map and unlocks.
-   Data-driven level definitions.

**Exit condition:** A second level can be built using shared systems
without copying the whole game.

## Phase 3 --- Unique level mechanics

Implement and test: - Saddar escort/stealth. - Lyari melee combat. -
Clifton rooftop traversal. - Korangi puzzles and machinery. - Nazimabad
base defense. - Defence tactical/night combat. - Karachi Port final
boss.

**Exit condition:** Each level has its own playable and understandable
mechanic.

## Phase 4 --- Content and polish

-   Finish art and animation.
-   Finish audio and story.
-   Balance difficulty and rewards.
-   Add settings and accessibility.
-   Profile and optimize on real phones.

## Phase 5 --- Android release

-   Full regression testing.
-   Signed AAB.
-   Store listing and screenshots.
-   Privacy and content-rating review.
-   Closed testing and fixes.
-   Production release.

## Phase 6 --- iOS release

-   Build on macOS with Xcode.
-   Configure signing and iOS settings.
-   Test physical iPhone/iPad devices.
-   Fix platform issues.
-   Submit to App Store.

# 24. AI agent swarm roles

One lead agent owns architecture and integration. Other agents work on
isolated tasks and must not independently rewrite shared systems.

## Suggested roles

1.  **Lead Architect / Orchestrator**
    -   Reads this skill and owns architecture.
    -   Breaks work into tasks.
    -   Defines interfaces and shared data schemas.
    -   Reviews and integrates agent work.
    -   Maintains milestone status.
2.  **Flutter App Agent**
    -   Main menu, level map, settings, pause/results overlays.
    -   Responsive layouts and safe areas.
3.  **Flame Gameplay Agent**
    -   Game root, camera, player, movement, collision, game loop.
    -   Ensures stable touch gameplay.
4.  **Combat and AI Agent**
    -   Weapons, projectiles, enemy states, damage, bosses.
5.  **Level Design Agent**
    -   Level framework, objectives, hazards, checkpoints.
    -   Implements the unique mechanics for each area.
6.  **Art and Animation Agent**
    -   Creates or integrates original/licensed sprites, backgrounds,
        animations, VFX.
    -   Maintains style guide and asset credits.
7.  **Audio Agent**
    -   Integrates licensed/original audio and audio settings.
8.  **QA Agent**
    -   Automated tests, gameplay testing, device testing, bug reports.
9.  **Build and Release Agent**
    -   Flutter/Android toolchain, APK/AAB builds, signing setup,
        iOS-readiness audit.

For a small swarm, combine roles, but keep one lead responsible for
integration.

## Agent collaboration rules

-   Every agent must read this entire SKILL.md and README.md before
    working.
-   Inspect the repository before creating or replacing files.
-   Agree on interfaces, class names, event contracts, and data schemas
    before parallel work.
-   Work on separate branches or isolated folders.
-   Do not overwrite another agent's work.
-   Commit small, reviewable changes.
-   Run formatting, analysis, and relevant tests before reporting
    completion.
-   Do not add fake placeholder behavior and call it finished.
-   Do not claim tests or builds passed unless they were actually run.
-   Report changed files, commands run, test results, known issues, and
    next steps.
-   Update CHANGELOG.md for meaningful changes.

## Definition of done

A task is complete only when: - Acceptance criteria pass. -
`flutter analyze` has no new errors. - Relevant tests pass. - The app
runs in the relevant flow. - Touch input works if the task affects
mobile gameplay. - No new runtime errors are present. - Documentation is
updated. - Limitations are reported honestly.

# 25. MVP: first playable version

The first prototype must contain only: - Main menu. - One Paposh Nagar
level. - One hero. - One pistol. - Three enemy types: walker, runner,
brute. - One mini-boss. - Touch movement, jump, fire, reload, pause. -
Health, ammo, pickups. - One checkpoint. - Win/lose/retry flow. - Basic
music and sound. - Local save for Level 1 completion. - Android debug
build.

Do not add all eight levels, multiplayer, user accounts, cloud saves,
ads, or in-app purchases to the first prototype.

# 26. Complete-game acceptance criteria

The first full Android release is ready when: - All eight levels are
playable from start to finish. - Each level has a unique gameplay
mechanic and objective. - Level unlocks and progression work
correctly. - Weapons, enemies, bosses, upgrades, and rewards work. -
Save/load and settings persist. - Touch controls are comfortable across
tested screen sizes. - No known blocker, soft lock, or progression
exploit remains. - Performance is acceptable on agreed minimum Android
devices. - Signed AAB passes install/update testing. - Asset licenses
and release materials are documented.

The game is ready for iOS testing when: - No Android-only dependency
blocks iOS. - The app builds on macOS with Xcode. - It passes
physical-device testing. - Signing, privacy, permissions, and App Store
requirements are complete.

# 27. First task for the agent swarm

**Start with Phase 0 and Phase 1 only. Do not start all eight levels.**

First inspect the repository and report: - Operating system. - Flutter
and Dart versions. - Android SDK/JDK availability. - Connected Android
device or emulator availability. - Existing project files and current
Git status.

Then: 1. Create or prepare the Flutter project. 2. Add Flame and verify
dependency compatibility. 3. Configure landscape orientation. 4. Build a
basic Flutter menu and Flame game screen. 5. Implement player movement,
jump, collision, one weapon, and one enemy. 6. Create a small Paposh
Nagar test level. 7. Add touch controls, health, ammo, pause, win/lose,
and retry. 8. Run analysis and tests. 9. Build and install the Android
debug APK. 10. Report the actual test/build results and remaining
issues.

Do not move to Phase 2 until the Level 1 vertical slice is playable and
approved.

------------------------------------------------------------------------

# Final project decisions

-   **Game title:** Paposh Zombie: Karachi Edition
-   **Development method:** AI Agent Swarm
-   **No Unity:** Required
-   **No Godot:** Required
-   **No visual game editor:** Required
-   **App framework:** Flutter
-   **Language:** Dart
-   **2D framework:** Flame
-   **First platform:** Android
-   **Future platform:** iOS
-   **Campaign:** Eight Karachi-inspired areas
-   **First milestone:** Fully playable Paposh Nagar level
-   **Non-negotiable design rule:** Every level must offer a genuinely
    different gameplay experience.
