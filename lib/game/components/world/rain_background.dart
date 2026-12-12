import 'dart:math';

import 'dart:ui';

import 'package:flame/components.dart';
import 'package:flame/image_composition.dart';

import '../../../core/config/game_config.dart';

/// Rain rendered as a single component drawing many short streaks - cheap on
/// mobile (one component, one paint, ~110 line segments per frame).
/// Matches the reference mood: persistent night drizzle over Karachi.
class RainComponent extends Component {
  RainComponent({this.dropCount = 110}) {
    _drops = List.generate(dropCount, (i) {
      final r = Random(i * 7919);
      return _Drop(
        x: r.nextDouble() * GameConfig.cameraW,
        y: r.nextDouble() * GameConfig.cameraH,
        speed: 420 + r.nextDouble() * 260,
        length: 10 + r.nextDouble() * 10,
        drift: -60 - r.nextDouble() * 40,
      );
    });
  }

  final int dropCount;
  late List<_Drop> _drops;
  final Paint _paint = Paint()
    ..color = const Color(0x596fa3c8)
    ..strokeWidth = 1.6
    ..strokeCap = StrokeCap.round;

  @override
  void update(double dt) {
    for (final d in _drops) {
      d.y += d.speed * dt;
      d.x += d.drift * dt;
      if (d.y > GameConfig.cameraH) {
        d.y = -12;
        d.x = Random().nextDouble() * (GameConfig.cameraW + 40);
      }
      if (d.x < -20) {
        d.x += GameConfig.cameraW + 40;
      }
    }
  }

  @override
  void render(Canvas canvas) {
    for (final d in _drops) {
      canvas.drawLine(
        Offset(d.x, d.y),
        Offset(d.x - d.length * 0.22, d.y - d.length),
        _paint,
      );
    }
  }
}

class _Drop {
  _Drop({required this.x, required this.y, required this.speed, required this.length, required this.drift});
  double x;
  double y;
  final double speed;
  final double length;
  final double drift;
}

/// Three-layer parallax city skyline drawn behind the world. Lives on the
/// camera's backdrop (screen space) and offsets each layer by the camera's
/// world x position, so towers scroll slower than gameplay.
class ParallaxBackground extends Component {
  ParallaxBackground({required this.far, required this.mid, required this.near});

  final Image far;
  final Image mid;
  final Image near;

  final Paint _paint = Paint()..filterQuality = FilterQuality.none;

  @override
  void render(Canvas canvas) {
    final viewfinderX = _cameraX();
    _drawLayer(canvas, far, viewfinderX * 0.10);
    _drawLayer(canvas, mid, viewfinderX * 0.30);
    _drawLayer(canvas, near, viewfinderX * 0.55);
  }

  double _cameraX() {
    final cam = findParent<CameraComponent>();
    return cam?.viewfinder.position.x ?? 0;
  }

  void _drawLayer(Canvas canvas, Image img, double offset) {
    final w = img.width.toDouble();
    final h = img.height.toDouble();
    // Screen height fixed at cameraH; strips are authored 480x540.
    final destH = GameConfig.cameraH;
    final scale = destH / h;
    final destW = w * scale;
    final startX = -(offset % destW) - destW;
    final src = Rect.fromLTWH(0, 0, w, h);
    for (var x = startX; x < GameConfig.cameraW; x += destW) {
      canvas.drawImageRect(
        img,
        src,
        Rect.fromLTWH(x, 0, destW, destH),
        _paint,
      );
    }
  }
}
