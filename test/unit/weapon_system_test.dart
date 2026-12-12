import 'package:flutter_test/flutter_test.dart';
import 'package:zombified/game/components/weapons/weapon_system.dart';
import 'package:zombified/game/data/models.dart';

WeaponDef _pistol() => const WeaponDef(
      id: 'pistol',
      name: 'Paposh Pistol',
      damage: 12,
      fireRate: 4,
      magazine: 8,
      reloadDuration: 0.5,
      projectileSpeed: 600,
      spread: 0,
      range: 800,
      autoFire: true,
      reserveStart: 64,
      ammoPickup: 24,
      sfxShoot: 'sfx/shoot.wav',
      sfxReload: 'sfx/reload.wav',
      sfxEmpty: 'sfx/empty.wav',
    );

void main() {
  test('magazine drains one round per shot and reports empty-click', () {
    var fired = 0;
    final w = WeaponSystem(def: _pistol(), onFire: () => fired++);
    w.setup(8, 64);
    // fireRate 4/s -> 0.25s between shots.
    for (var i = 0; i < 8; i++) {
      w.update(0.26, true);
    }
    expect(fired, 8);
    expect(w.magazine, 0);
  });

  test('empty magazine auto-starts reload and blocks firing', () {
    var fired = 0;
    final w = WeaponSystem(def: _pistol(), onFire: () => fired++);
    w.setup(1, 8);
    w.update(0.26, true);
    expect(fired, 1);
    expect(w.isReloading, isTrue, reason: 'auto reload after emptied mag');
    fired = 0;
    w.update(0.26, true);
    expect(fired, 0, reason: 'cannot fire while reloading');
  });

  test('reload refills magazine from reserve', () {
    final w = WeaponSystem(def: _pistol());
    w.setup(3, 10);
    final started = w.beginReload();
    expect(started, isTrue);
    w.update(0.51, false); // reloadDuration 0.5 -> completes
    expect(w.magazine, 8);
    expect(w.reserve, 5);
  });

  test('reload rejected when magazine is full or reserve is empty', () {
    final w = WeaponSystem(def: _pistol());
    w.setup(8, 10);
    expect(w.beginReload(), isFalse);
    w.setup(2, 0);
    expect(w.beginReload(), isFalse);
  });

  test('partial reserve clamps reload to what is left', () {
    final w = WeaponSystem(def: _pistol());
    w.setup(7, 3);
    w.beginReload();
    w.update(0.51, false);
    // Needed = capacity 8 - current 7 = 1, but only 3 in reserve -> take 1.
    expect(w.magazine, 8);
    expect(w.reserve, 2);
  });

  test('ammo pickups add to reserve only', () {
    final w = WeaponSystem(def: _pistol());
    w.setup(5, 10);
    w.addReserve(24);
    expect(w.magazine, 5);
    expect(w.reserve, 34);
  });

  test('manual reload while trigger held does not fire during it', () {
    var fired = 0;
    final w = WeaponSystem(def: _pistol(), onFire: () => fired++);
    w.setup(6, 40);
    w.beginReload();
    for (var i = 0; i < 4; i++) {
      w.update(0.1, true); // 0.4s: still reloading
    }
    expect(fired, 0, reason: 'reloading (0.5s) blocks all shots');
    w.update(0.11, true); // reload completes
    expect(w.magazine, 8);
    w.update(0.26, true); // one shot fires after the reload
    expect(fired, 1);
  });
}
