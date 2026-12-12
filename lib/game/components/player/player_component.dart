import 'package:flame/components.dart';
import 'package:flame/image_composition.dart';

import '../../../core/config/game_config.dart';
import '../../../core/input/input_hub.dart';
import '../../paposh_game.dart';
import '../weapons/weapon_system.dart';
import '../world/tile_world.dart';
import 'player_stats.dart';

/// Hero states (per SKILL: idle, run, jump, fall, shoot, hurt, death, victory).
enum HeroState { idle, run, jump, fall, shoot, hurt, death, victory }

/// The player: movement (coyote time + jump buffering), manual AABB physics,
/// pistol combat, invulnerability after damage, checkpoint respawn.
///
/// Movement/combat logic only reacts to [InputHub] - the same actions come
/// from touch, keyboard or any future gamepad.
class PlayerComponent extends PositionComponent with HasGameReference<PaposhGame> {
  PlayerComponent({
    required Vector2 start,
    required this.weapon,
  })  : stats = PlayerStats.full(100),
        super(position: start.clone(), size: Vector2(28, 44)) {
    _animations = {};
    facing = 1;
    velocity = Vector2.zero();
  }

  final PlayerStats stats;
  final WeaponSystem weapon;

  late final Map<HeroState, SpriteAnimation> _animations;
  late SpriteAnimationComponent _sprite;

  Vector2 velocity = Vector2.zero();
  int facing = 1;

  HeroState _state = HeroState.idle;
  HeroState get state => _state;

  bool _onGround = false;
  double _coyote = 0;
  double _jumpBufferTimer = 0;
  double _hurtTimer = 0;
  double _shootOverlay = 0;
  double _deathTimer = 0;
  bool _deathNotified = false;

  /// Spawn point of the active checkpoint.
  Vector2 respawnPoint = Vector2.zero();

  @override
  Future<void> onLoad() async {
    anchor = Anchor.topLeft;
    _animations[HeroState.idle] =
        await SpriteAnimation.load('images/hero/hero_idle.png', _seq(2, 0.9));
    _animations[HeroState.run] =
        await SpriteAnimation.load('images/hero/hero_run.png', _seq(4, 0.09));
    _animations[HeroState.jump] =
        await SpriteAnimation.load('images/hero/hero_jump.png', _seq(1, 1));
    _animations[HeroState.fall] =
        await SpriteAnimation.load('images/hero/hero_fall.png', _seq(1, 1));
    _animations[HeroState.shoot] =
        await SpriteAnimation.load('images/hero/hero_shoot.png', _seq(2, 0.05));
    _animations[HeroState.hurt] =
        await SpriteAnimation.load('images/hero/hero_hurt.png', _seq(1, 1));
    _animations[HeroState.death] =
        await SpriteAnimation.load('images/hero/hero_death.png', _seq(3, 0.22));
    _animations[HeroState.victory] =
        await SpriteAnimation.load('images/hero/hero_idle.png', _seq(2, 0.6));

    respawnPoint = position.clone();

    _sprite = SpriteAnimationComponent(
      animation: _animations[HeroState.idle],
      position: Vector2(-7, -2),
      size: Vector2(42, 46),
      anchor: Anchor.topLeft,
    );
    add(_sprite);
  }

  SpriteAnimationData _seq(int amount, double stepTime) =>
      SpriteAnimationData.sequenced(
        amount: amount,
        stepTime: stepTime,
        textureSize: Vector2(48, 48),
      );

  @override
  void update(double dt) {
    super.update(dt);
    stats.update(dt);

    if (_state == HeroState.death) {
      _deathTimer += dt;
      velocity.x = 0;
      velocity.y = (velocity.y + GameConfig.gravity * dt)
          .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
      _applyPhysics(dt);
      if (_deathTimer > 1.4 && !_deathNotified) {
        _deathNotified = true;
        game.onPlayerDied();
      }
      return;
    }
    if (_state == HeroState.victory) {
      velocity.x = 0;
      velocity.y = (velocity.y + GameConfig.gravity * dt)
          .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);
      _applyPhysics(dt);
      return;
    }

    final input = game.input;

    // ---- horizontal movement
    final target = input.axis * GameConfig.runSpeed * (_onGround ? 1 : GameConfig.airControl);
    final accel = _onGround ? GameConfig.runAccel : GameConfig.airAccel;
    if (input.axis.abs() > 0.05) {
      facing = input.axis > 0 ? 1 : -1;
      velocity.x += (target - velocity.x).clamp(-accel * dt, accel * dt);
    } else {
      final fric = (_onGround ? GameConfig.groundFriction : GameConfig.airFriction) * dt;
      final dir = velocity.x >= 0 ? 1.0 : -1.0;
      velocity.x = velocity.x.abs() < fric ? 0 : velocity.x - dir * fric;
    }

    // ---- jumping (buffer + coyote)
    if (input.consumeJumpQueued()) {
      _jumpBufferTimer = GameConfig.jumpBuffer;
    }
    _jumpBufferTimer = (_jumpBufferTimer - dt).clamp(0, 1);
    _coyote = (_coyote - dt).clamp(0, 1);
    if (_jumpBufferTimer > 0 && (_onGround || _coyote > 0)) {
      velocity.y = -GameConfig.jumpStrength;
      _onGround = false;
      _coyote = 0;
      _jumpBufferTimer = 0;
      game.audio.playSfx('sfx/jump.wav');
    }

    // ---- gravity
    velocity.y = (velocity.y + GameConfig.gravity * dt)
        .clamp(-GameConfig.maxFallSpeed, GameConfig.maxFallSpeed);

    final wasGround = _onGround;
    final move = _applyPhysics(dt);
    _onGround = move.onGround;
    if (_onGround && !wasGround && velocity.y == 0) {
      // Landing feedback via tiny camera dip is overkill; sound only if fell far.
    }
    _coyote = _onGround ? GameConfig.coyoteTime : _coyote;

    // ---- weapon
    weapon.update(dt, input.fireHeld && _state != HeroState.hurt);

    if (input.consumeReloadQueued()) {
      if (weapon.beginReload()) {
        game.audio.playSfx(weapon.def.sfxReload);
      }
    }

    // ---- state selection
    _hurtTimer = (_hurtTimer - dt).clamp(0, 1);
    _shootOverlay = (_shootOverlay - dt).clamp(0, 1);

    if (_hurtTimer > 0) {
      _setState(HeroState.hurt);
    } else if (!_onGround) {
      _setState(velocity.y < 0 ? HeroState.jump : HeroState.fall);
    } else if (velocity.x.abs() > 24) {
      _setState(_shootOverlay > 0 ? HeroState.shoot : HeroState.run);
    } else {
      _setState(_shootOverlay > 0 ? HeroState.shoot : HeroState.idle);
    }

    // Blink while invulnerable.
    _sprite.opacity = stats.isInvulnerable && _state != HeroState.death
        ? (game.tickCounter.round().isEven ? 0.35 : 1.0)
        : 1.0;

    // ---- world bounds & kill floor
    if (position.y > GameConfig.killFloorY) {
      stats.health = 0;
      _setState(HeroState.death);
      _deathNotified = true;
      game.onPlayerDied();
    }
  }

  MoveResult _applyPhysics(double dt) {
    final res = Physics.move(position, velocity, size, dt, game.physics);
    return res;
  }

  void _setState(HeroState s) {
    if (s == _state) return;
    _state = s;
    final anim = _animations[s]!;
    _sprite.animation = anim;
    if (s == HeroState.death) {
      anim.loop = false;
    }
  }

  void onWeaponFired() {
    _shootOverlay = 0.14;
    game.spawnBullet(
      fromX: position.x + size.x / 2 + facing * 20,
      fromY: position.y + 18,
      dirX: facing.toDouble(),
      damage: weapon.def.damage,
      speed: weapon.def.projectileSpeed,
      range: weapon.def.range,
    );
    game.audio.playSfx(weapon.def.sfxShoot);
    if (game.settings.screenShake) {
      game.shakeCamera(GameConfig.cameraShakeSmall * 0.5);
    }
  }

  void onWeaponEmpty() {
    game.audio.playSfx(weapon.def.sfxEmpty);
  }

  /// Damage from enemies/hazards.
  bool takeDamage(double damage, {int fromDirection = 0}) {
    if (_state == HeroState.death) return false;
    final applied = stats.takeDamage(damage, invulnWindow: GameConfig.hurtInvuln);
    if (!applied) return false;
    velocity.x = fromDirection * GameConfig.knockback;
    velocity.y = -160;
    _hurtTimer = 0.28;
    game.session.onPlayerHealthChanged();
    game.audio.playSfx('sfx/hurt.wav');
    if (game.settings.screenShake) {
      game.shakeCamera(GameConfig.cameraShakeSmall);
    }
    if (!stats.isAlive) {
      _setState(HeroState.death);
      game.audio.playSfx('sfx/lose.wav');
    }
    return true;
  }

  void heal(double amount) {
    final before = stats.health;
    stats.heal(amount);
    if (stats.health != before) {
      game.session.onPlayerHealthChanged();
    }
  }

  /// Respawn at checkpoint with full vitals, ready to fight again.
  void respawnAtCheckpoint() {
    position = respawnPoint.clone();
    velocity.setZero();
    stats.fullRespawn();
    weapon.setup(weapon.def.magazine, weapon.reserve);
    _hurtTimer = 0;
    _deathTimer = 0;
    _deathNotified = false;
    _setState(HeroState.idle);
    _sprite.animation = _animations[HeroState.idle]!;
    _sprite.opacity = 1;
  }

  void startVictory() {
    _setState(HeroState.victory);
    velocity.setZero();
  }

  Rect get hitbox => Rect.fromLTWH(position.x, position.y, size.x, size.y);
}
