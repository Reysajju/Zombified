import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zombified/core/save/save_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('roundtrip save/load keeps progress', () async {
    final prefs = await SharedPreferences.getInstance();
    final save = SaveService(prefs);
    save.grantLevelCompletion(
        levelIndex: 1, stars: 3, coinReward: 150, xpReward: 300);

    // New instance reads persisted state.
    final save2 = SaveService(await SharedPreferences.getInstance());
    expect(save2.current.levelsCompleted, {1});
    expect(save2.current.bestStars[1], 3);
    expect(save2.current.coins, 150);
    expect(save2.current.xp, 300);
    expect(save2.current.isLevelUnlocked(1), isTrue);
  });

  test('replaying the same level does not double-grant rewards', () async {
    final prefs = await SharedPreferences.getInstance();
    final save = SaveService(prefs);
    save.grantLevelCompletion(
        levelIndex: 1, stars: 2, coinReward: 150, xpReward: 300);
    final replay = save.grantLevelCompletion(
        levelIndex: 1, stars: 2, coinReward: 150, xpReward: 300);
    expect(replay, isNull, reason: 'same stars on replay grants nothing');
    expect(save.current.coins, 150);

    final better = save.grantLevelCompletion(
        levelIndex: 1, stars: 3, coinReward: 150, xpReward: 300);
    expect(better, isNotNull, reason: 'star improvement grants the delta');
    // 2 -> 3 stars: (3-2) * ceil(150/6) = +25 coins on top of the kept 150.
    expect(save.current.coins, 175);
    expect(save.current.xp, 300, reason: 'xp is first-completion only');
  });

  test('corrupted save falls back to fresh defaults', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('paposh.save.v1', '{not valid json');
    final save = SaveService(prefs);
    final data = save.load();
    expect(data.levelsCompleted, isEmpty);
    expect(data.coins, 0);
    expect(data.bestStars, isEmpty);
  });

  test('future schema versions are rejected safely', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('paposh.save.v1',
        '{"schemaVersion": 99, "levelsCompleted": [1], "coins": 400}');
    final save = SaveService(prefs);
    expect(save.load().levelsCompleted, isEmpty);
  });

  test('wipe clears everything', () async {
    final prefs = await SharedPreferences.getInstance();
    final save = SaveService(prefs);
    save.grantLevelCompletion(
        levelIndex: 1, stars: 3, coinReward: 150, xpReward: 300);
    await save.wipe();
    final save2 = SaveService(await SharedPreferences.getInstance());
    expect(save2.load().levelsCompleted, isEmpty);
  });
}
