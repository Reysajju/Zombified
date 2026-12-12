import 'package:flutter_test/flutter_test.dart';
import 'package:zombified/game/data/models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('level 1 JSON loads and validates', () async {
    final level = await LevelDef.load('assets/data/levels/level_01.json');
    expect(level.id, 'level_01_outbreak');
    expect(level.grid, isNotEmpty);
    // Equal row lengths (validated by the loader, but assert anyway).
    final w = level.grid.first.length;
    expect(level.grid.every((r) => r.length == w), isTrue);
    expect(level.playerStart.x, greaterThan(0));
    expect(level.extractionCol, greaterThan(0));
    expect(level.coinTotal, greaterThan(0));
    expect(level.objectives.length, 3);
    expect(level.objectives.map((o) => o.type),
        containsAll(['distance', 'killBoss', 'extraction']));
  });

  test('enemy roster loads with sane stats', () async {
    final defs = await LevelDef.loadEnemies();
    final ids = defs.map((d) => d.id).toSet();
    expect(ids, containsAll(['walker', 'runner', 'brute', 'boss']));
    final boss = defs.firstWhere((d) => d.id == 'boss');
    expect(boss.health, greaterThan(200));
    expect(boss.dashSpeed, greaterThan(boss.speed * 3),
        reason: 'charge must be clearly faster than walking');
    final walker = defs.firstWhere((d) => d.id == 'walker');
    final runner = defs.firstWhere((d) => d.id == 'runner');
    expect(runner.speed, greaterThan(walker.speed * 2));
    expect(walker.health, greaterThan(runner.health));
  });

  test('weapon data is loaded and complete', () async {
    final weapons = await LevelDef.loadWeapons();
    expect(weapons, hasLength(1));
    final pistol = weapons.single;
    expect(pistol.id, 'pistol');
    expect(pistol.magazine, 8);
    expect(pistol.damage, 12);
    expect(pistol.fireRate, greaterThan(0));
    expect(pistol.reserveStart, greaterThanOrEqualTo(pistol.magazine));
  });

  test('grids have exactly one player start and one extraction', () async {
    final level = await LevelDef.load('assets/data/levels/level_01.json');
    final flat = level.grid.join();
    expect(flat.split('').where((c) => c == 'P').length, 1);
    expect(flat.split('').where((c) => c == 'E').length, 1);
    expect(flat.split('').where((c) => c == 'X').length, 1);
  });
}
