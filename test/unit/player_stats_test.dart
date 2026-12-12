import 'package:flutter_test/flutter_test.dart';
import 'package:zombified/game/components/player/player_stats.dart';

void main() {
  test('health drains and death is detected once', () {
    final s = PlayerStats.full(100);
    expect(s.isAlive, isTrue);
    s.takeDamage(60, invulnWindow: 0);
    expect(s.health, 40);
    s.takeDamage(60, invulnWindow: 0);
    expect(s.isAlive, isFalse);
    expect(s.deaths, 1);
    // Damage on a dead hero is ignored.
    expect(s.takeDamage(10, invulnWindow: 0), isFalse);
  });

  test('invulnerability window blocks extra hits', () {
    final s = PlayerStats.full(100);
    expect(s.takeDamage(30, invulnWindow: 1.1), isTrue);
    expect(s.health, 70);
    expect(s.isInvulnerable, isTrue);
    expect(s.takeDamage(30, invulnWindow: 1.1), isFalse);
    expect(s.health, 70);
    s.update(1.2); // invuln window expires
    expect(s.isInvulnerable, isFalse);
    expect(s.takeDamage(30, invulnWindow: 1.1), isTrue);
    expect(s.health, 40);
  });

  test('heal clamps to max and does not revive the dead', () {
    final s = PlayerStats.full(100);
    s.takeDamage(80, invulnWindow: 0);
    s.heal(50);
    expect(s.health, 70);
    s.takeDamage(70, invulnWindow: 0);
    expect(s.isAlive, isFalse);
    s.heal(50);
    expect(s.isAlive, isFalse, reason: 'medkits do not revive');
  });

  test('fullRespawn restores everything for checkpoint retries', () {
    final s = PlayerStats.full(100);
    s.takeDamage(90, invulnWindow: 0);
    s.fullRespawn();
    expect(s.health, 100);
    expect(s.isInvulnerable, isFalse);
  });

  test('health fraction clamped for HUD bars', () {
    final s = PlayerStats.full(100);
    s.heal(50);
    expect(s.healthFraction, 1.0);
    s.takeDamage(150, invulnWindow: 0);
    expect(s.healthFraction, 0.0);
  });
}
