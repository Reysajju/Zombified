import 'package:flame/components.dart';
import 'package:flame/image_composition.dart';

import '../../paposh_game.dart';

/// Muzzle flash at the gun barrel.
class MuzzleFlashComponent extends SpriteComponent {
  MuzzleFlashComponent(Vector2 at, Image image)
      : super(
          position: at,
          size: Vector2(26, 18),
          sprite: Sprite(image),
        );

  double _life = 0.06;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }
}

/// Small grey impact puff (no gore).
class PuffComponent extends SpriteAnimationComponent {
  PuffComponent(Vector2 at, Image image)
      : super(
          position: at,
          size: Vector2(18, 18),
          removeOnFinish: true,
        ) {
    animation = SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.variable(
        amount: 2,
        textureSize: Vector2(16, 16),
        stepTimes: [0.07, 0.09],
        loop: false,
      ),
    );
  }
}

/// Enemy death poof.
class PoofComponent extends SpriteAnimationComponent {
  PoofComponent(Vector2 at, Image image, {bool big = false})
      : super(
          position: big ? at - Vector2(28, 28) : at - Vector2(12, 12),
          size: big ? Vector2(64, 64) : Vector2(24, 24),
          removeOnFinish: true,
        ) {
    animation = SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.variable(
        amount: 3,
        textureSize: Vector2(48, 48),
        stepTimes: [0.08, 0.09, 0.1],
        loop: false,
      ),
    );
  }
}

/// Yellow hit feedback blink over a damaged enemy (replaces blood).
class HitFlashComponent extends SpriteAnimationComponent {
  HitFlashComponent(Rect area, Image image)
      : super(
          position: Vector2(area.left, area.top + area.height / 2 - 8),
          size: Vector2(area.width.clamp(12, 40), 14),
          removeOnFinish: true,
        ) {
    animation = SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: 0.08,
        textureSize: Vector2(12, 12),
        loop: false,
      ),
    );
    _life = 0.09;
  }

  late double _life;

  @override
  void update(double dt) {
    super.update(dt);
    _life -= dt;
    if (_life <= 0) {
      removeFromParent();
    }
  }
}

/// Expanding ground shockwave from the boss slam; damages grounded heroes
/// it passes through, then fades.
class ShockwaveComponent extends PositionComponent with HasGameReference<PaposhGame> {
  ShockwaveComponent({
    required Vector2 origin,
    required this.damage,
    required Image ringImage,
  })  : _origin = origin.clone(),
        super(size: Vector2(64, 24)) {
    _sprite = SpriteComponent(
      sprite: Sprite(ringImage, srcSize: Vector2(64, 32)),
      size: Vector2(64, 24),
      anchor: Anchor.center,
      position: Vector2(0, 0),
    );
    position = origin;
    anchor = Anchor.topCenter;
    _sprite!.position = Vector2(0, -8);
    add(_sprite!);
  }

  final Vector2 _origin;
  final double damage;

  SpriteComponent? _sprite;
  double _age = 0;
  bool _hitHero = false;
  static const _lifeTime = 0.55;
  static const _waveSpeed = 380;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    final reach = _waveSpeed * _age;
    scale.x = 1 + reach / 64;
    _sprite?.opacity = (1 - _age / _lifeTime).clamp(0.0, 1.0);

    final hero = game.player;
    if (hero.stats.isAlive && !_hitHero) {
      final feetY = hero.position.y + hero.size.y;
      final waveY = _origin.y;
      final groundedWave = (feetY - waveY).abs() < 34;
      final horizontal = (hero.center.x - _origin.x).abs() < reach + 16;
      if (groundedWave && horizontal) {
        _hitHero = true;
        hero.takeDamage(damage, fromDirection: hero.center.x < _origin.x ? -1 : 1);
      }
    }

    if (_age > _lifeTime) {
      removeFromParent();
    }
  }
}
