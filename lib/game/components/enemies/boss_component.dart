import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/image_composition.dart';

import '../../../core/config/game_config.dart';
import '../../data/models.dart';
import '../../paposh_game.dart';
import '../world/tile_world.dart';

/// Mini-boss of Level 1: the Outbreak Brute.
///
/// Two readable attack patterns, each with a clear telegraph:
///  1. CHARGE - raises both fists (frames 2/5), roars, then dashes at the
///     player; jump over it or climb a platform to dodge.
///  2. SLAM   - crouches, leaps toward the player, slams down and emits a
///     ground shockwave; jump when it lands to avoid the wave.
/// Phase 2 at 50% health: rage tint (frames 4/5), faster, shorter cooldowns.
class BossComponent extends PositionComponent with HasGameReference<PaposhGame> {
  BossComponent({
    required this.def,
    required Vector2 start,
  }) : super(position: start.clone(), size: def.worldSize);

  final EnemyDef def;

  double health = 0;
  int facing = -1;
  Vector2 velocity = Vector2.zero();

  BossPhase _phase = BossPhase.idle;
  BossPhase get phase => _phase;

  double _phaseTimer = 0;
  double _cooldown = 0;
  bool _rage = false;
  bool _grounded = false;
  double _deathTimer = 0;
  bool _notifiedDied = false;
  bool _introDone = false;

  SpriteAnimationComponent? _sprite;

  @override
  Future<void> onLoad() async {
    anchor = Anchor.topLeft;
    health = def.health;
    _loadSprites();
  }

  Future<void> _loadSprites() async {
    // Frame layout of boss.png: [0] idle, [1] walk, [2] raise, [3] rage walk,
    // [4] rage walk 2, [5] rage raise.
    idle = await _frameAnim(0, stepTime: 0.5);
    walk = await _frameAnim(1, stepTime: def.stepTime);
    raise = await _frameAnim(2, stepTime: 0.18);
    rageWalk = await _frameAnim(4, stepTime: def.stepTime * 0.8);
    rageRaise = await _frameAnim(5, stepTime: 0.18);

    _sprite = SpriteAnimationComponent(
      animation: idle,
      size: size,
      anchor: Anchor.topCenter,
      position: Vector2(size.x / 2, 0),
    );
    add(_sprite!);
  }

  late SpriteAnimation idle;
  late SpriteAnimation walk;
  late SpriteAnimation raise;
  late SpriteAnimation rageWalk;
  late SpriteAnimation rageRaise;

  Future<SpriteAnimation> _frameAnim(int frame, {required double stepTime}) {
    return SpriteAnimation.load(
      'images/${def.sprite}',
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: stepTime,
        textureSize: Vector2(88, 96),
        texturePosition: Vector2(88.0 * frame, 0),
      ),
    );
  }

  @override
  void update(double dt) {
    super.update(dt);

    if (_phase == BossPhase.dead) {
      _deathTimer += dt;
      if (_deathTimer > 0.6) {
        removeFromParent();
      }
      return;
    }

    if (!_introDone) {
      // Boss intro: roar + HUD bar appears once seen.
      if (game.player.position.x > position.x - 620) {
        _introDone = true;
        game.audio.playSfx('sfx/boss_roar.wav');
        game.session.onBossEngaged(def.health);
        game.shakeCamera(GameConfig.cameraShakeBig);
        _phase = BossPhase.approach;
      } else {
        return; // dormant until the hero is near
      }
    }

    final player = game.player;
    final dx = player.center.x - center.x;
    _cooldown = (_cooldown - dt).clamp(0.0, 10);
    _phaseTimer -= dt;

    switch (_phase) {
      case BossPhase.idle:
      case BossPhase.approach:
        facing = dx > 0 ? 1 : -1;
        velocity.x = facing * def.speed * (_rage ? 1.6 : 1);
        _gravityStep(dt);
        if ((dx.abs() < 380 && _cooldown <= 0) ||
            (_phase == BossPhase.idle && dx.abs() < 420 && _cooldown <= 0)) {
          _startTelegraph();
        }
      case BossPhase.telegraphCharge:
        velocity.x = 0;
        _gravityStep(dt);
        if (_phaseTimer <= 0) {
          _phase = BossPhase.charging;
          _phaseTimer = 0.62;
          velocity.x = facing * (def.dashSpeed ?? 260) * (_rage ? 1.15 : 1);
          game.audio.playSfx('sfx/boss_roar.wav', volume: 0.7);
        }
      case BossPhase.charging:
        _gravityStep(dt);
        // Contact damage while dashing.
        if (player.stats.isAlive && hitbox.overlaps(player.hitbox)) {
          player.takeDamage(def.dashDamage ?? 34, fromDirection: facing);
        }
        if (_phaseTimer <= 0 || velocity.x == 0) {
          _phase = BossPhase.recover;
          _phaseTimer = _rage ? 0.7 : 1.0;
          velocity.x = 0;
          game.shakeCamera(GameConfig.cameraShakeSmall);
        }
      case BossPhase.telegraphSlam:
        velocity.x = 0;
        _gravityStep(dt);
        if (_phaseTimer <= 0) {
          _phase = BossPhase.airborne;
          velocity.y = -560;
          velocity.x = facing * 150;
        }
      case BossPhase.airborne:
        velocity.x = facing * 150;
        _gravityStep(dt);
        if (_grounded && velocity.y >= 0) {
          _slam();
        }
      case BossPhase.recover:
        velocity.x = 0;
        _gravityStep(dt);
        if (_phaseTimer <= 0) {
          _phase = BossPhase.approach;
        }
      case BossPhase.dead:
        break;
    }

    _syncVisual();
    if (position.y > GameConfig.killFloorY) {
      die();
    }
  }

  void _slam() {
    _phase = BossPhase.recover;
    _phaseTimer = _rage ? 0.8 : 1.1;
    velocity.setZero();
    game.audio.playSfx('sfx/boss_slam.wav');
    game.shakeCamera(GameConfig.cameraShakeBig);
    game.spawnShockwave(center, waveDamage: def.slamDamage ?? 40);
    // Direct hit under the boss.
    final player = game.player;
    if (player.stats.isAlive &&
        player.center.distanceTo(center) < 130 &&
        player.position.y + player.size.y > center.y - 40) {
      player.takeDamage(def.slamDamage ?? 40, fromDirection: facing);
    }
  }

  void _startTelegraph() {
    final useSlam = _grounded && game.player.position.y < position.y - 80;
    _phase = useSlam ? BossPhase.telegraphSlam : BossPhase.telegraphCharge;
    _phaseTimer = _rage ? 0.55 : 0.75;
    velocity.x = 0;
    game.audio.playSfx('sfx/boss_roar.wav', volume: 0.5);
  }

  void _gravityStep(double dt) {
    velocity.y = (velocity.y + GameConfig.gravity * dt)
        .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
    final res =
        Physics.move(position, velocity, size, dt, game.physics);
    _grounded = res.onGround;
    if (res.hitWall) {
      velocity.x = 0;
    }
  }

  void _syncVisual() {
    final s = _sprite;
    if (s == null) return;
    s.scale.x = facing.toDouble();
    SpriteAnimation next;
    switch (_phase) {
      case BossPhase.telegraphCharge:
      case BossPhase.telegraphSlam:
      case BossPhase.airborne:
        next = _rage ? rageRaise : raise;
      case BossPhase.charging:
      case BossPhase.approach:
      case BossPhase.idle:
      case BossPhase.recover:
      case BossPhase.dead:
        next = _rage ? rageWalk : (_phase == BossPhase.approach || _phase == BossPhase.charging ? walk : idle);
    }
    if (s.animation != next) {
      s.animation = next;
    }
  }

  bool takeDamage(double amount, {int fromDirection = 0}) {
    if (_phase == BossPhase.dead) return false;
    health -= amount;
    game.session.onBossHealthChanged(health);
    game.spawnHitFlash(Rect.fromCenter(center: Offset(center.x, center.y - 20), width: size.x, height: 40));
    if (health <= 0) {
      die();
    } else if (!_rage && def.phase2At != null && health <= def.health * def.phase2At!) {
      // Phase transition: rage mode.
      _rage = true;
      game.audio.playSfx('sfx/boss_roar.wav');
      game.shakeCamera(GameConfig.cameraShakeBig);
      game.session.onBossPhase2();
    }
    return true;
  }

  void die() {
    if (_phase == BossPhase.dead) return;
    _phase = BossPhase.dead;
    velocity.setZero();
    if (!_notifiedDied) {
      _notifiedDied = true;
      game.audio.playSfx('sfx/boss_roar.wav');
      game.spawnPoof(center, big: true);
      game.onBossDefeated();
    }
    _sprite?.opacity = 0.5;
  }

  Rect get hitbox => Rect.fromLTWH(position.x, position.y, size.x, size.y);
}

enum BossPhase { idle, approach, telegraphCharge, charging, telegraphSlam, airborne, recover, dead }
