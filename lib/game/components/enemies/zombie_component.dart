import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/image_composition.dart';

import '../../../core/config/game_config.dart';
import '../../data/models.dart';
import '../../paposh_game.dart';
import '../world/tile_world.dart';

enum ZombieState { idle, alert, chase, attack, hurt, dead }

/// Shared enemy body for walker / runner / brute. Lightweight state-driven
/// AI (patrol -> alert -> chase -> attack) with manual AABB physics - no
/// per-frame pathfinding, per the performance rules.
class ZombieComponent extends PositionComponent with HasGameReference<PaposhGame> {
  ZombieComponent({
    required this.def,
    required Vector2 start,
    this.isBossMinion = false,
  }) : super(position: start.clone(), size: def.worldSize);

  final EnemyDef def;
  final bool isBossMinion;

  double health = 0;
  int facing = -1;
  Vector2 velocity = Vector2.zero();

  ZombieState _state = ZombieState.idle;
  ZombieState get state => _state;

  double _stateTimer = 0;
  double _attackCooldown = 0;
  double _alertTimer = 0;
  final double _gravity = GameConfig.gravity;
  double _patrolDir = -1;
  double _patrolLeft = 0;
  double _patrolRight = 0;
  double _deathTimer = 0;
  bool _dropDone = false;

  SpriteAnimationComponent? _sprite;
  late final Vector2 _spawnPos;

  @override
  Future<void> onLoad() async {
    anchor = Anchor.topLeft;
    health = def.health;
    _spawnPos = position.clone();
    final anim = await SpriteAnimation.load(
      'images/${def.sprite}',
      SpriteAnimationData.sequenced(
        amount: def.frames,
        stepTime: def.stepTime,
        textureSize: _spriteFrameSize(),
      ),
    );
    _sprite = SpriteAnimationComponent(
      animation: anim,
      size: size,
      anchor: Anchor.topCenter,
      position: Vector2(size.x / 2, 0),
    );
    add(_sprite!);
    // Small patrol range around spawn.
    _patrolLeft = position.x - 40;
    _patrolRight = position.x + 40;
  }

  Vector2 _spriteFrameSize() {
    switch (def.id) {
      case 'brute':
        return Vector2(60, 64);
      case 'boss':
        return Vector2(88, 96);
      default:
        return Vector2(48, 48);
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    if (_state == ZombieState.dead) {
      _deathTimer += dt;
      if (_deathTimer > 0.42) {
        removeFromParent();
      }
      return;
    }

    final player = game.player;
    final dx = player.position.x - position.x;
    final dy = player.center.y - center.y;
    final dist = dx.abs();
    _attackCooldown = (_attackCooldown - dt).clamp(0.0, 10);
    _stateTimer -= dt;

    switch (_state) {
      case ZombieState.idle:
        // Slow shamble back and forth around the spawn point.
        velocity.x = _patrolDir * def.speed * 0.35;
        velocity.y = (velocity.y + _gravity * dt)
            .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
        _applyPhysics(dt);
        if (position.x < _patrolLeft) _patrolDir = 1;
        if (position.x > _patrolRight) _patrolDir = -1;
        if (dist < def.detectRange && player.stats.isAlive) {
          _enter(ZombieState.alert);
          _alertTimer = 0.45;
          velocity.x = 0;
        }
      case ZombieState.alert:
        velocity.y = (velocity.y + _gravity * dt)
            .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
        _applyPhysics(dt);
        _alertTimer -= dt;
        if (_alertTimer <= 0) {
          _enter(ZombieState.chase);
        }
      case ZombieState.chase:
        facing = dx > 0 ? 1 : -1;
        velocity.x = facing * def.speed;
        velocity.y = (velocity.y + _gravity * dt)
            .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
        _applyPhysics(dt);
        final inRange =
            dist < def.attackRange && dy.abs() < 70 && dx.sign == facing.sign;
        if (inRange && _attackCooldown <= 0) {
          _enter(ZombieState.attack);
          _stateTimer = 0.5; // wind-up
          velocity.x = 0;
        } else if (!player.stats.isAlive) {
          _enter(ZombieState.idle);
        }
      case ZombieState.attack:
        velocity.y = (velocity.y + _gravity * dt)
            .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
        _applyPhysics(dt);
        if (_stateTimer <= 0) {
          // Strike lands only if the hero is still inside the arc.
          final stillClose =
              (player.position.x - position.x).abs() < def.attackRange + 12 &&
                  (player.center.y - center.y).abs() < 80;
          if (stillClose && player.stats.isAlive) {
            player.takeDamage(def.damage, fromDirection: facing);
          }
          _attackCooldown = def.attackCooldown;
          game.audio.playSfx('sfx/zdeath.wav', volume: 0.4);
          _enter(ZombieState.chase);
        }
      case ZombieState.hurt:
        velocity.y = (velocity.y + _gravity * dt)
            .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
        velocity.x *= 0.86;
        _applyPhysics(dt);
        if (_stateTimer <= 0) {
          _enter(ZombieState.chase);
        }
      case ZombieState.dead:
        break; // handled above
    }

    _syncFacing();
    if (position.y > GameConfig.killFloorY) {
      die(silent: true);
    }
  }

  void _applyPhysics(double dt) {
    Physics.move(
      position,
      velocity,
      size,
      dt,
      game.physics,
      usePlatforms: def.id != 'brute',
    );
  }

  void _enter(ZombieState s) {
    _state = s;
    _stateTimer = switch (s) {
      ZombieState.hurt => 0.25,
      ZombieState.attack => 0.5,
      _ => 0,
    };
    if (s == ZombieState.hurt) {
      velocity.x = -facing * 120;
    }
  }

  void _syncFacing() {
    final s = _sprite;
    if (s != null) {
      s.scale.x = facing.toDouble();
      s.scale.y = 1.0;
    }
  }

  /// Damage entry point for bullets. Returns true when the hit lands.
  bool takeDamage(double amount, {int fromDirection = 0}) {
    if (_state == ZombieState.dead) return false;
    health -= amount;
    game.spawnHitFlash(Rect.fromLTWH(
      position.x,
      position.y + size.y * 0.25,
      size.x,
      size.y * 0.4,
    ));
    if (health <= 0) {
      die();
      return true;
    }
    if (_state != ZombieState.attack) {
      facing = -fromDirection.sign;
      _enter(ZombieState.hurt);
    }
    return true;
  }

  void die({bool silent = false}) {
    if (_state == ZombieState.dead) return;
    _enter(ZombieState.dead);
    velocity.setZero();
    if (!silent) {
      game.audio.playSfx('sfx/zdeath.wav');
      game.spawnPoof(center);
    }
    if (!_dropDone) {
      _dropDone = true;
      game.onEnemyDefeated(
        enemyId: def.id,
        xp: def.xp,
        coinDrop: def.coinDrop,
        chance: def.chanceCoinDrop,
        at: center,
      );
    }
    _sprite?.opacity = 0.4;
  }

  /// Full reset for a fair retry after the hero respawns nearby.
  void respawnFull() {
    position = _spawnPos.clone();
    velocity.setZero();
    health = def.health;
    _state = ZombieState.idle;
    _patrolLeft = position.x - 40;
    _patrolRight = position.x + 40;
    _sprite?.opacity = 1;
  }

  Rect get hitbox => Rect.fromLTWH(position.x, position.y, size.x, size.y);
}
