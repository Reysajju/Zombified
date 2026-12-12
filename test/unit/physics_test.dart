import 'dart:ui';

import 'package:flame/game.dart' show Vector2;
import 'package:flutter_test/flutter_test.dart';
import 'package:zombified/game/components/world/tile_world.dart';

void main() {
  // A floor at y=300 spanning x 0..320, a wall at x=400, and a one-way
  // platform at y=200 spanning x 0..160.
  final world = PhysicsWorld()
    ..addSolid(const Rect.fromLTWH(0, 300, 320, 20))
    ..addSolid(const Rect.fromLTWH(400, 200, 20, 120))
    ..addPlatform(const Rect.fromLTWH(0, 200, 160, 12));
  const dt = 1 / 60;

  test('body falls and lands on the floor', () {
    final pos = Vector2(240, 0); // x is past the platform (0..160)
    final vel = Vector2(0, 0);
    for (var i = 0; i < 300; i++) {
      vel.y += 1900 * dt;
      Physics.move(pos, vel, Vector2(28, 44), dt, world);
    }
    expect(pos.y + 44, closeTo(300, 1), reason: 'feet rest on the floor top');
    expect(vel.y, 0);
  });

  test('walking into a wall stops horizontal movement without tunneling', () {
    final pos = Vector2(360, 256); // 256+44 = 300, standing on floor
    final vel = Vector2(120, 0);
    for (var i = 0; i < 60; i++) {
      Physics.move(pos, vel, Vector2(28, 44), dt, world);
    }
    expect(pos.x + 28, lessThanOrEqualTo(400));
    expect(pos.x + 28, greaterThanOrEqualTo(380),
        reason: 'stopped at the wall, did not tunnel through');
  });

  test('one-way platform catches falling bodies only', () {
    // Falling from above the platform lands on its top.
    final falling = Vector2(20, 140);
    final vel = Vector2(0, 0);
    var landed = false;
    for (var i = 0; i < 120 && !landed; i++) {
      vel.y += 1200 * dt;
      final res = Physics.move(falling, vel, Vector2(28, 44), dt, world);
      landed = res.onGround;
    }
    expect(landed, isTrue, reason: 'should land on the one-way platform');
    expect(falling.y + 44, 200.0, reason: 'feet rest on the platform top');
    expect(vel.y, 0);

    // Rising from below the platform must pass through.
    final rising = Vector2(20, 240);
    final velUp = Vector2(0, -300);
    Physics.move(rising, velUp, Vector2(28, 44), dt, world);
    expect(rising.y, lessThan(240.0),
        reason: 'jumped upward through the one-way platform');
  });
}
