import 'dart:math' as math;

import 'package:flame/components.dart';
import 'package:flame/image_composition.dart';

import '../../data/models.dart';
import '../../paposh_game.dart';

/// Collectible: coin (Z), medkit, ammo box. Bobs gently, collected by the
/// hero's touch.
class PickupComponent extends SpriteAnimationComponent with HasGameReference<PaposhGame> {
  PickupComponent.coin(Vector2 start, SpriteAnimation anim)
      : kind = PickupKind.coin,
        _startY = start.y,
        super(position: start, size: Vector2(20, 20)) {
    animation = anim;
  }

  PickupComponent.item({
    required this.kind,
    required Vector2 start,
    required Image image,
  })  : _startY = start.y,
        super(position: start, size: Vector2(22, 18)) {
    // Static item: a single-frame animation built from the item image.
    animation = SpriteAnimation.fromFrameData(
      image,
      SpriteAnimationData.sequenced(
        amount: 1,
        stepTime: 1,
        textureSize: Vector2(image.width.toDouble(), image.height.toDouble()),
      ),
    );
  }

  final PickupKind kind;
  final double _startY;
  double _bob = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _bob += dt * 3;
    position.y = _startY + 8 * (0.5 + 0.5 * math.sin(_bob));

    final hero = game.player;
    if (hero.stats.isAlive &&
        Rect.fromLTWH(position.x - 4, position.y - 4, size.x + 8, size.y + 8)
            .overlaps(hero.hitbox)) {
      _collect();
      removeFromParent();
    }
  }

  void _collect() {
    switch (kind) {
      case PickupKind.coin:
        game.onCoinCollected();
      case PickupKind.medkit:
        final hpBefore = game.player.stats.health;
        game.player.heal(40);
        if (game.player.stats.health != hpBefore) {
          game.audio.playSfx('sfx/medkit.wav');
        } else {
          game.audio.playSfx('sfx/medkit.wav', volume: 0.4);
        }
        game.session.onPlayerHealthChanged();
      case PickupKind.ammo:
        game.player.weapon.addReserve(game.player.weapon.def.ammoPickup);
        game.audio.playSfx('sfx/ammo.wav');
        game.session.onAmmoChanged();
    }
  }

  Rect get hitbox => Rect.fromLTWH(position.x, position.y, size.x, size.y);
}
