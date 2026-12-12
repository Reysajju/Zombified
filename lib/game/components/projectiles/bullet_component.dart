import 'package:flame/components.dart';
import 'package:flame/image_composition.dart';

import '../../paposh_game.dart';
import '../enemies/boss_component.dart';
import '../enemies/zombie_component.dart';

/// Pistol tracer. Moves fast, checks solids + enemies each frame, despawns
/// on impact or after travelling its effective range.
class BulletComponent extends SpriteComponent with HasGameReference<PaposhGame> {
  BulletComponent({
    required Vector2 start,
    required this.dirX,
    required this.damage,
    required this.speed,
    required this.range,
    required Image image,
  })  : _travelled = 0,
        super(
          position: start,
          size: Vector2(12, 4),
          sprite: Sprite(image, srcPosition: Vector2.zero(), srcSize: Vector2(8, 4)),
        );

  final double dirX;
  final double damage;
  final double speed;
  final double range;

  double _travelled;

  @override
  void update(double dt) {
    super.update(dt);
    final step = speed * dt;
    position.x += dirX * step;
    _travelled += step;

    final rect = Rect.fromLTWH(position.x, position.y, size.x, size.y);

    // World collision.
    for (final solid in game.physics.solidsNear(rect)) {
      if (rect.overlaps(solid)) {
        game.spawnPuff(Offset(rect.right, rect.top));
        removeFromParent();
        return;
      }
    }

    // Boss takes priority (it stands in front of minions).
    final boss = game.boss;
    if (boss != null && boss.phase != BossPhase.dead) {
      if (rect.overlaps(boss.hitbox)) {
        boss.takeDamage(damage, fromDirection: dirX > 0 ? 1 : -1);
        removeFromParent();
        return;
      }
    }
    for (final z in game.zombies) {
      if (z.state == ZombieState.dead) continue;
      if (rect.overlaps(z.hitbox)) {
        z.takeDamage(damage, fromDirection: dirX > 0 ? 1 : -1);
        removeFromParent();
        return;
      }
    }

    if (_travelled > range) {
      removeFromParent();
    }
  }
}
