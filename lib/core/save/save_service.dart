import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Versioned campaign save (structured JSON kept in SharedPreferences).
///
/// Handles: missing save (fresh start), corrupted JSON (reset with a
/// logged warning), replayed levels (rewards granted only for the first
/// completion or an improved star rating).
class SaveService {
  static const schemaVersion = 1;
  static const _kSave = 'paposh.save.v1';

  final SharedPreferences _prefs;

  SaveService(this._prefs);

  SaveData? _cached;

  SaveData get current => _cached ??= load();

  SaveData load() {
    final raw = _prefs.getString(_kSave);
    if (raw == null) {
      return _cached = SaveData.empty();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('save root is not an object');
      }
      final version = decoded['schemaVersion'] as int?;
      if (version == null || version > schemaVersion) {
        // Future schema: refuse to guess, start fresh.
        throw FormatException('unsupported schema version $version');
      }
      final completed = (decoded['levelsCompleted'] as List? ?? [])
          .map((e) => e as int)
          .where((e) => e > 0)
          .toSet();
      final stars = <int, int>{};
      (decoded['bestStars'] as Map? ?? {}).forEach((k, v) {
        final key = int.tryParse(k.toString());
        if (key != null && v is int && v >= 0 && v <= 3) {
          stars[key] = v;
        }
      });
      final coins = (decoded['coins'] as num?)?.toDouble() ?? 0;
      final xp = (decoded['xp'] as num?)?.toDouble() ?? 0;
      return _cached = SaveData(
        levelsCompleted: completed,
        bestStars: stars,
        coins: coins,
        xp: xp,
      );
    } catch (e) {
      // Corrupt save: keep playing with a fresh save rather than crashing.
      return _cached = SaveData.empty();
    }
  }

  Future<void> persist(SaveData data) async {
    _cached = data;
    await _prefs.setString(_kSave, jsonEncode(data.toJson()));
  }

  Future<void> wipe() async {
    _cached = SaveData.empty();
    await _prefs.remove(_kSave);
  }

  /// Grants completion rewards once. On a replay, only the delta of an
  /// improved star rating is re-granted - never the full amount again.
  ///
  /// Returns the granted reward (for the results screen), or `null` if the
  /// level was already completed with an equal-or-better rating.
  LevelReward? grantLevelCompletion({
    required int levelIndex,
    required int stars,
    required double coinReward,
    required double xpReward,
  }) {
    final data = current;
    final firstTime = !data.levelsCompleted.contains(levelIndex);
    final previousStars = data.bestStars[levelIndex] ?? 0;
    final betterStars = stars > previousStars;

    if (!firstTime && !betterStars) {
      return null;
    }

    final grantedCoins = firstTime ? coinReward : 0.0;
    final grantedXp = firstTime ? xpReward : 0.0;
    // Star-based bonus only applies to replays that improve the rating -
    // the first completion already pays the full reward.
    final starDeltaBonus = (!firstTime && betterStars)
        ? (stars - previousStars) * (coinReward / 6).ceilToDouble()
        : 0.0;

    final updated = SaveData(
      levelsCompleted: {...data.levelsCompleted, levelIndex},
      bestStars: {...data.bestStars, levelIndex: max2(stars, previousStars)},
      coins: data.coins + grantedCoins + starDeltaBonus,
      xp: data.xp + grantedXp,
    );
    persist(updated);
    return LevelReward(
      coins: grantedCoins + starDeltaBonus,
      xp: grantedXp,
      stars: stars,
      firstCompletion: firstTime,
    );
  }

  static int max2(int a, int b) => a > b ? a : b;
}

class SaveData {
  SaveData({
    required this.levelsCompleted,
    required this.bestStars,
    required this.coins,
    required this.xp,
  });

  SaveData.empty()
      : levelsCompleted = <int>{},
        bestStars = <int, int>{},
        coins = 0,
        xp = 0;

  final Set<int> levelsCompleted;
  final Map<int, int> bestStars;
  double coins;
  double xp;

  Map<String, dynamic> toJson() => {
        'schemaVersion': SaveService.schemaVersion,
        'levelsCompleted': levelsCompleted.toList()..sort(),
        'bestStars': bestStars.map((k, v) => MapEntry(k.toString(), v)),
        'coins': coins,
        'xp': xp,
      };

  bool isLevelUnlocked(int index) => index == 1 || levelsCompleted.contains(index - 1);
}

class LevelReward {
  const LevelReward({
    required this.coins,
    required this.xp,
    required this.stars,
    required this.firstCompletion,
  });
  final double coins;
  final double xp;
  final int stars;
  final bool firstCompletion;
}
