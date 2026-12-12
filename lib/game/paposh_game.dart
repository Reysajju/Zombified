import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flame/image_composition.dart';
import 'package:flutter/services.dart' show KeyEvent, LogicalKeyboardKey;
import 'package:flutter/widgets.dart' show KeyEventResult;

import '../core/audio/audio_service.dart';
import '../core/config/game_config.dart';
import '../core/input/input_hub.dart';
import '../core/services/monetization_service.dart';
import '../core/services/settings_service.dart';
import 'components/effects/effects.dart';
import 'components/enemies/boss_component.dart';
import 'components/enemies/zombie_component.dart';
import 'components/pickups/pickup_component.dart';
import 'components/player/player_component.dart';
import 'components/projectiles/bullet_component.dart';
import 'components/weapons/weapon_system.dart';
import 'components/world/rain_background.dart';
import 'components/world/tile_world.dart';
import 'data/models.dart';
import 'game_session.dart';
import 'systems/objective_checkpoint.dart';

/// Root Flame game for Level 1 (Paposh Nagar vertical slice).
///
/// Owns: level construction from JSON, the player, enemy spawn pacing,
/// objectives/checkpoints, camera + rain + parallax, and the Flutter-facing
/// [session] bridge. All gameplay logic stays in Dart/Flame (portable to
/// iOS later - no Android-only code here).
class PaposhGame extends FlameGame with KeyboardEvents {
  PaposhGame({
    required this.level,
    required this.settings,
    required this.audio,
    this.monetization,
    this.onLevelCompleted,
    this.onQuitRequested,
    this.onRestartRequested,
  })  : session = GameSession(level: level) {
    physics = PhysicsWorld();
    input = InputHub();
    world = World();
    camera = CameraComponent.withFixedResolution(
      world: world,
      width: GameConfig.cameraW,
      height: GameConfig.cameraH,
    );
  }

  final LevelDef level;
  final SettingsService settings;
  final AudioService audio;
  final MonetizationService? monetization;
  final GameSession session;
  final void Function(int stars)? onLevelCompleted;
  final void Function()? onQuitRequested;
  final void Function()? onRestartRequested;

  late final PhysicsWorld physics;
  late final InputHub input;

  late PlayerComponent player;
  late WeaponSystem weapon;
  BossComponent? boss;

  late ObjectiveSystem objectives;
  late CheckpointSystem checkpoints;
  late List<EnemyDef> _enemyDefs;

  final List<ZombieComponent> zombies = [];
  List<SpawnMarker> _pendingSpawns = [];

  final List<TileStrip> _gateBlocks = [];
  final List<Rect> _gateRects = [];

  double _shakeAmount = 0;
  int tickCounter = 0;

  bool _levelEnded = false;
  bool _paused = false;
  bool get isPaused => _paused;

  // ------------------------------------------------------------------ load
  @override
  Future<void> onLoad() async {
    _enemyDefs = await LevelDef.loadEnemies();
    final weaponDef = (await LevelDef.loadWeapons()).first;

    await images.loadAll([
      'images/tiles/tile_ground.png',
      'images/tiles/tile_roof.png',
      'images/tiles/tile_brick.png',
      'images/tiles/tile_platform.png',
      'images/tiles/crate.png',
      'images/effects/muzzle.png',
      'images/effects/puff_0.png',
      'images/effects/poof_0.png',
      'images/effects/hitflash.png',
      'images/effects/shock.png',
      'images/coin_0.png',
      'images/ammo.png',
      'images/medkit.png',
      'images/bullet.png',
    ]);

    await _buildBackground();
    _buildLevelGeometry();
    _buildEntities(weaponDef);
    _pendingSpawns = List.of(level.spawns);

    camera.follow(player, maxSpeed: GameConfig.cameraMaxSpeed);

    session
      ..maxHealth = player.stats.maxHealth
      ..health = player.stats.health
      ..coinTotal = level.coinTotal
      ..objectiveText = objectives.currentText;
    _syncAmmoToSession();

    // HUD and touch controls are always-on Flutter overlays.
    overlays.add('hud');
    overlays.add('controls');
  }

  Future<void> _buildBackground() async {
    final bg = ParallaxBackground(
      far: await images.load('images/backgrounds/bg_far.png'),
      mid: await images.load('images/backgrounds/bg_mid.png'),
      near: await images.load('images/backgrounds/bg_near.png'),
    );
    camera.backdrop = bg;
    camera.viewport.add(RainComponent());
  }

  // ------------------------------------------------------------ geometry
  void _buildLevelGeometry() {
    final ground = images.fromCache('images/tiles/tile_ground.png');
    final roof = images.fromCache('images/tiles/tile_roof.png');
    final brick = images.fromCache('images/tiles/tile_brick.png');
    final platform = images.fromCache('images/tiles/tile_platform.png');
    final crate = images.fromCache('images/tiles/crate.png');

    final rows = level.grid;
    final height = rows.length;

    // ---- solids: merge horizontal runs of '#' / 'B' / 'o'
    for (var r = 0; r < height; r++) {
      var c = 0;
      while (c < rows[r].length) {
        final ch = rows[r][c];
        if (ch == '#' || ch == 'B' || ch == 'o') {
          var runEnd = c;
          while (runEnd < rows[r].length && rows[r][runEnd] == ch) {
            runEnd++;
          }
          final rect = Rect.fromLTWH(
            c * GameConfig.tile,
            r * GameConfig.tile,
            (runEnd - c) * GameConfig.tile,
            GameConfig.tile,
          );
          // Gate blocks at the boss-gate column are removable later.
          final isGate = level.bossGateCol > 0 &&
              ch == 'B' &&
              c >= level.bossGateCol &&
              c < level.bossGateCol + 1;
          physics.addSolid(rect);
          Image img;
          if (ch == 'B') {
            img = brick;
          } else if (ch == 'o') {
            img = crate;
          } else {
            img = r >= 14 ? ground : roof;
          }
          final strip = TileStrip(image: img, rect: rect, priority: 5);
          world.add(strip);
          if (isGate) {
            _gateBlocks.add(strip);
            _gateRects.add(rect);
          }
          c = runEnd;
        } else {
          c++;
        }
      }
    }

    // ---- one-way platforms '='
    for (var r = 0; r < height; r++) {
      var c = 0;
      while (c < rows[r].length) {
        if (rows[r][c] == '=') {
          var runEnd = c;
          while (runEnd < rows[r].length && rows[r][runEnd] == '=') {
            runEnd++;
          }
          final rect = Rect.fromLTWH(
            c * GameConfig.tile,
            r * GameConfig.tile,
            (runEnd - c) * GameConfig.tile,
            12,
          );
          physics.addPlatform(rect);
          world.add(TileStrip(
            image: platform,
            rect: rect,
            tileH: 12,
            priority: 5,
          ));
          c = runEnd;
        } else {
          c++;
        }
      }
    }

    // ---- decor
    for (final d in level.decos) {
      final img = images.fromCache('images/${d.asset}');
      final size = Vector2(img.width.toDouble(), img.height.toDouble());
      final pos = Vector2(d.col * GameConfig.tile, d.row * GameConfig.tile);
      world.add(DecoComponent(
        image: img,
        position: pos,
        size: size,
        priority: d.behind ? 1 : 6,
      ));
    }
  }

  // ---------------------------------------------------------- entities
  void _buildEntities(WeaponDef weaponDef) {
    objectives = ObjectiveSystem(level);
    checkpoints = CheckpointSystem(level);

    weapon = WeaponSystem(
      def: weaponDef,
      onFire: () => player.onWeaponFired(),
      onEmpty: () => player.onWeaponEmpty(),
      onReloadStart: () => _syncAmmoToSession(),
      onReloadEnd: () => _syncAmmoToSession(),
      onStateChanged: () => _syncAmmoToSession(),
    );
    weapon.setup(weaponDef.magazine, weaponDef.reserveStart);

    player = PlayerComponent(
      start: level.playerStart + Vector2(0, -8),
      weapon: weapon,
    );
    world.add(player);

    final coinAnim = SpriteAnimation.fromFrameData(
      images.fromCache('images/coin_0.png'),
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: 0.18,
        textureSize: Vector2(16, 16),
      ),
    );
    for (final (kind, col, row) in level.pickups) {
      final pos = Vector2(col * GameConfig.tile + 6, row * GameConfig.tile + 6);
      switch (kind) {
        case PickupKind.coin:
          world.add(PickupComponent.coin(pos, coinAnim));
        case PickupKind.medkit:
          world.add(PickupComponent.item(
            kind: kind,
            start: pos,
            image: images.fromCache('images/medkit.png'),
          ));
        case PickupKind.ammo:
          world.add(PickupComponent.item(
            kind: kind,
            start: pos,
            image: images.fromCache('images/ammo.png'),
          ));
      }
    }
  }

  // ---------------------------------------------------------- spawning
  void _updateSpawner() {
    if (zombies.length >= level.maxActiveEnemies) return;
    final camRight = camera.viewfinder.position.x + GameConfig.cameraW / 2;
    for (var i = 0; i < _pendingSpawns.length; i++) {
      final s = _pendingSpawns[i];
      final spawnX = s.col * GameConfig.tile;
      final aheadBy = spawnX - camRight;
      if (aheadBy < level.spawnAheadDistance && aheadBy > -GameConfig.cameraW) {
        _pendingSpawns.removeAt(i);
        _spawnEnemy(s);
        i--;
        if (zombies.length >= level.maxActiveEnemies) return;
      }
    }
  }

  void _spawnEnemy(SpawnMarker s) {
    final def = _enemyDefs.firstWhere((d) => d.id == s.enemyId);
    final start = Vector2(
      s.col * GameConfig.tile + 4,
      (s.row - 1) * GameConfig.tile,
    );
    if (s.enemyId == 'boss') {
      boss = BossComponent(def: def, start: start - Vector2(4, 8));
      world.add(boss!);
    } else {
      final z = ZombieComponent(def: def, start: start);
      zombies.add(z);
      world.add(z);
    }
  }

  // ------------------------------------------------------------- update
  @override
  void update(double dt) {
    super.update(dt);
    if (_paused || _levelEnded) return;
    tickCounter++;
    session.tick(dt);

    _updateSpawner();
    _updateObjectives();

    if (_shakeAmount > 0) {
      _shakeAmount = (_shakeAmount - 30 * dt).clamp(0, 999);
      // Jitter the viewfinder position; the follow behavior smoothly pulls
      // it back to the hero, decaying the shake naturally.
      camera.viewfinder.position += Vector2(
        (tickCounter % 2 == 0 ? 1 : -1) * _shakeAmount,
        (tickCounter % 3 == 0 ? 0.6 : -0.5) * _shakeAmount,
      );
    }
  }

  void _updateObjectives() {
    if (objectives.allDone) return;
    final obj = objectives.current;
    if (obj.type == 'distance' &&
        (obj.targetCol ?? 0) * GameConfig.tile <= player.position.x) {
      objectives.complete(obj.id);
      session.setObjective(objectives.currentText);
      audio.playSfx('sfx/checkpoint.wav');
    }
    // killBoss completes in onBossDefeated, extraction in tryInteract.
  }

  // ------------------------------------------------------------ events
  void onEnemyDefeated({
    required String enemyId,
    required double xp,
    required double coinDrop,
    required double chance,
    required Vector2 at,
  }) {
    session.addKill();
    final coins = coinDrop.round();
    for (var i = 0; i < coins; i++) {
      session.addCoin();
    }
  }

  void onCoinCollected() {
    session.addCoin();
    audio.playSfx('sfx/coin.wav');
  }

  void onBossDefeated() {
    session.onBossDefeated();
    objectives.complete('kill_boss');
    session.setObjective(objectives.currentText);
    audio.playSfx('sfx/win.wav');
    _openBossGate();
  }

  void _openBossGate() {
    for (final b in _gateBlocks) {
      b.removeFromParent();
    }
    physics.removeSolids(_gateRects);
    audio.playSfx('sfx/checkpoint.wav');
  }

  void onPlayerDied() {
    if (_levelEnded || session.isDead) return;
    session.deaths++;
    session.markDead();
    pauseEngine();
    overlays.add('gameover');
  }

  void retryFromCheckpoint() {
    overlays.remove('gameover');
    session.markPlaying();
    player.respawnAtCheckpoint();
    // Re-arm the nearest enemies for a fair fight.
    for (final z in zombies) {
      if ((z.position.x - player.position.x).abs() < 400) {
        z.respawnFull();
      }
    }
    resumeEngine();
  }

  // ------------------------------------------------------- interaction
  void tryInteract() {
    if (_levelEnded || !player.stats.isAlive) return;
    if (objectives.allDone) return;
    if (objectives.current.type != 'extraction') return;
    final doorX = level.extractionCol * GameConfig.tile + 16;
    if ((player.center.x - doorX).abs() < 70) {
      _completeLevel();
    }
  }

  void _completeLevel() {
    if (_levelEnded) return;
    _levelEnded = true;
    player.startVictory();
    pauseEngine();
    audio.playSfx('sfx/win.wav');
    final stars = session.computeStars();
    onLevelCompleted?.call(stars);
    overlays.add('levelcomplete');
  }

  // ------------------------------------------------------------ helpers
  void spawnBullet({
    required double fromX,
    required double fromY,
    required double dirX,
    required double damage,
    required double speed,
    required double range,
  }) {
    world.add(BulletComponent(
      start: Vector2(fromX, fromY),
      dirX: dirX,
      damage: damage,
      speed: speed,
      range: range,
      image: images.fromCache('images/bullet.png'),
    ));
    // Muzzle flash at the barrel.
    world.add(MuzzleFlashComponent(
      Vector2(fromX + dirX * 10, fromY - 4),
      images.fromCache('images/effects/muzzle.png'),
    ));
  }

  void spawnPuff(Offset at) {
    world.add(PuffComponent(
      Vector2(at.dx, at.dy),
      images.fromCache('images/effects/puff_0.png'),
    ));
  }

  void spawnPoof(Vector2 at, {bool big = false}) {
    world.add(PoofComponent(
      at.clone(),
      images.fromCache('images/effects/poof_0.png'),
      big: big,
    ));
  }

  void spawnHitFlash(Rect area) {
    world.add(HitFlashComponent(area, images.fromCache('images/effects/hitflash.png')));
  }

  void spawnShockwave(Vector2 at, {required double waveDamage}) {
    world.add(ShockwaveComponent(
      origin: at.clone(),
      damage: waveDamage,
      ringImage: images.fromCache('images/effects/shock.png'),
    ));
  }

  void shakeCamera(double amount) {
    if (!settings.screenShake) return;
    _shakeAmount = amount > _shakeAmount ? amount : _shakeAmount;
  }

  void _syncAmmoToSession() {
    session.setAmmo(
      weapon.magazine,
      weapon.reserve,
      reloadProgress: weapon.reloadProgress,
      reloading: weapon.isReloading,
    );
  }

  // ------------------------------------------------------------- music
  Future<void> startMusic() => audio.playBgm('audio/${level.music}');

  Future<void> stopMusic() => audio.stopBgm();

  // ------------------------------------------------------------- input
  @override
  KeyEventResult onKeyEvent(
    KeyEvent event,
    Set<LogicalKeyboardKey> keysPressed,
  ) {
    input.onKey(event, keysPressed);
    if (input.consumePauseQueued()) {
      togglePause();
    }
    return KeyEventResult.handled;
  }

  void togglePause() {
    if (_levelEnded || session.isDead) return;
    if (_paused) {
      _paused = false;
      overlays.remove('pause');
      resumeEngine();
    } else {
      _paused = true;
      overlays.add('pause');
      pauseEngine();
    }
  }

  void resumeFromPause() {
    _paused = false;
    overlays.remove('pause');
    resumeEngine();
  }

  void quitToMenu() {
    pauseEngine();
    onQuitRequested?.call();
  }
}
