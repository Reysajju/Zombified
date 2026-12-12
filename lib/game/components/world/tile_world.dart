import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/game.dart';
import 'package:flame/image_composition.dart';

import '../../../core/config/game_config.dart';

/// Static collision world: axis-aligned solid rects and one-way platform
/// rects, bucketed by tile column for cheap broad-phase queries.
class PhysicsWorld {
  PhysicsWorld()
      : solids = [],
        platforms = [],
        _solidsByCol = {},
        _platformsByCol = {};

  final List<Rect> solids;
  final List<Rect> platforms;
  final Map<int, List<Rect>> _solidsByCol;
  final Map<int, List<Rect>> _platformsByCol;

  void addSolid(Rect r) {
    solids.add(r);
    _bucket(_solidsByCol, r);
  }

  void addPlatform(Rect r) {
    platforms.add(r);
    _bucket(_platformsByCol, r);
  }

  /// Removes the boss-gate rects once the gate opens.
  void removeSolids(List<Rect> rects) {
    solids.removeWhere(rects.contains);
    _solidsByCol.clear();
    for (final r in solids) {
      _bucket(_solidsByCol, r);
    }
  }

  void _bucket(Map<int, List<Rect>> map, Rect r) {
    final c0 = (r.left / GameConfig.tile).floor() - 1;
    final c1 = (r.right / GameConfig.tile).ceil() + 1;
    for (var c = c0; c <= c1; c++) {
      map.putIfAbsent(c, () => []).add(r);
    }
  }

  List<Rect> solidsNear(Rect query) => _near(_solidsByCol, query);
  List<Rect> platformsNear(Rect query) => _near(_platformsByCol, query);

  List<Rect> _near(Map<int, List<Rect>> map, Rect query) {
    final c0 = (query.left / GameConfig.tile).floor() - 1;
    final c1 = (query.right / GameConfig.tile).ceil() + 1;
    final out = <Rect>{};
    for (var c = c0; c <= c1; c++) {
      out.addAll(map[c] ?? const []);
    }
    return out.toList(growable: false);
  }
}

/// Result of one axis-separated collision step.
class MoveResult {
  MoveResult({this.onGround = false, this.hitCeiling = false, this.hitWall = false});
  bool onGround;
  bool hitCeiling;
  bool hitWall;
}

/// Classic side-scroller collision resolution: move X then Y, resolving
/// overlaps against solids; one-way platforms only collide when falling
/// from above. Pure function of positions - unit-testable without Flame.
class Physics {
  /// Moves [pos] by [velocity] * [dt] resolving collisions.
  /// [size] is the moving body's width/height.
  static MoveResult move(
    Vector2 pos,
    Vector2 velocity,
    Vector2 size,
    double dt,
    PhysicsWorld world, {
    bool usePlatforms = true,
  }) {
    final result = MoveResult();
    // ---------------- X axis
    var dx = velocity.x * dt;
    if (dx != 0) {
      pos.x += dx;
      final test = Rect.fromLTWH(pos.x, pos.y, size.x, size.y);
      for (final r in world.solidsNear(test)) {
        if (!test.overlaps(r)) continue;
        if (dx > 0 && test.right > r.left && test.left < r.left) {
          pos.x = r.left - size.x;
        } else if (dx < 0 && test.left < r.right && test.right > r.right) {
          pos.x = r.right;
        }
        result.hitWall = true;
        break;
      }
    }

    // ---------------- Y axis
    final dy = velocity.y * dt;
    if (dy != 0) {
      final prevBottom = pos.y + size.y;
      pos.y += dy;
      final test = Rect.fromLTWH(pos.x, pos.y, size.x, size.y);
      if (dy > 0) {
        for (final r in world.solidsNear(test)) {
          if (!test.overlaps(r)) continue;
          pos.y = r.top - size.y;
          velocity.y = 0;
          result.onGround = true;
          break;
        }
        if (!result.onGround && usePlatforms) {
          for (final r in world.platformsNear(test)) {
            // Land only if we were above the platform before this step and
            // are actually overlapping it horizontally.
            if (test.overlaps(r) && prevBottom <= r.top + 2 && test.bottom >= r.top) {
              pos.y = r.top - size.y;
              velocity.y = 0;
              result.onGround = true;
              result.hitCeiling = false;
              break;
            }
          }
        }
      } else {
        for (final r in world.solidsNear(test)) {
          if (!test.overlaps(r)) continue;
          pos.y = r.bottom;
          velocity.y = 0;
          result.hitCeiling = true;
          break;
        }
      }
    } else {
      // Standing check (0 dy): keep onGround accurate for callers.
      final probe = Rect.fromLTWH(pos.x, pos.y + 1, size.x, size.y);
      for (final r in world.solidsNear(probe)) {
        if (probe.overlaps(r) && probe.bottom >= r.top && probe.top < r.top) {
          result.onGround = true;
          break;
        }
      }
      if (!result.onGround && usePlatforms) {
        for (final r in world.platformsNear(probe)) {
          if (probe.bottom >= r.top && probe.top < r.top && probe.top + size.y > r.top) {
            if (probe.overlaps(r)) {
              result.onGround = true;
              break;
            }
          }
        }
      }
    }
    return result;
  }
}

/// A horizontal run of identical solid tiles rendered by repeating the tile
/// image - one component per run instead of one per tile.
class TileStrip extends PositionComponent {
  TileStrip({
    required this.image,
    required Rect rect,
    this.tileW = GameConfig.tile,
    this.tileH = GameConfig.tile,
    this.behindEntities = false,
    super.priority,
  }) : super(position: Vector2(rect.left, rect.top), size: Vector2(rect.width, rect.height));

  final Image image;
  final double tileW;
  final double tileH;
  final bool behindEntities;

  @override
  void render(Canvas canvas) {
    final src = Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble());
    for (var x = 0.0; x < width; x += tileW) {
      for (var y = 0.0; y < height; y += tileH) {
        canvas.drawImageRect(
          image,
          src,
          Rect.fromLTWH(x, y, tileW, tileH),
          Paint(),
        );
      }
    }
  }
}

/// Non-colliding scenery (signs, vines, poles, rickshaws).
class DecoComponent extends SpriteComponent {
  DecoComponent({
    required Image image,
    required Vector2 position,
    required Vector2 size,
    super.priority,
  }) : super(position: position, size: size, sprite: Sprite(image));
}
