import 'package:flutter/foundation.dart';

import 'data/models.dart';

/// The Flutter <-> Flame bridge: one ChangeNotifier holding the live run
/// state. Flame components push updates into it; Flutter overlays
/// (HUD/results) rebuild off it. This is the documented, single bridge
/// between the game world and app UI.
class GameSession extends ChangeNotifier {
  GameSession({required this.level});

  final LevelDef level;

  // ---- hero vitals ----
  double health = 100;
  double maxHealth = 100;

  // ---- weapon ----
  int magazine = 0;
  int reserve = 0;
  double reloadProgress = 1.0;
  bool reloading = false;

  // ---- run stats ----
  int coins = 0;
  int coinTotal = 0;
  int kills = 0;
  int deaths = 0;
  double elapsed = 0;

  // ---- objective ----
  String objectiveText = '';

  // ---- boss ----
  bool bossActive = false;
  double bossHealth = 0;
  double bossMaxHealth = 0;
  bool bossPhase2 = false;

  // ---- run state ----
  GameRunState runState = GameRunState.playing;

  bool get isPlaying => runState == GameRunState.playing;
  bool get isDead => runState == GameRunState.dead;
  bool get isVictory => runState == GameRunState.victory;

  // ----------------------------------------------------------- mutators

  void onPlayerHealthChanged() => notifyListeners();

  void setHealth(double hp) {
    health = hp;
    notifyListeners();
  }

  void onAmmoChanged() => notifyListeners();

  void setAmmo(int mag, int reserveAmmo, {double? reloadProgress, bool? reloading}) {
    final changed = magazine != mag ||
        reserve != reserveAmmo ||
        this.reloadProgress != reloadProgress ||
        this.reloading != reloading;
    magazine = mag;
    reserve = reserveAmmo;
    this.reloadProgress = reloadProgress ?? 1.0;
    this.reloading = reloading ?? false;
    if (changed) {
      notifyListeners();
    }
  }

  void addCoin() {
    coins++;
    notifyListeners();
  }

  void addKill() {
    kills++;
    notifyListeners();
  }

  void setObjective(String text) {
    if (objectiveText != text) {
      objectiveText = text;
      notifyListeners();
    }
  }

  void onBossEngaged(double hp) {
    bossActive = true;
    bossMaxHealth = hp;
    bossHealth = hp;
    notifyListeners();
  }

  void onBossHealthChanged(double hp) {
    bossHealth = hp.clamp(0, bossMaxHealth);
    notifyListeners();
  }

  void onBossDefeated() {
    bossActive = false;
    notifyListeners();
  }

  void onBossPhase2() {
    bossPhase2 = true;
    notifyListeners();
  }

  void markDead() {
    runState = GameRunState.dead;
    notifyListeners();
  }

  void markPlaying() {
    runState = GameRunState.playing;
    notifyListeners();
  }

  void markVictory() {
    runState = GameRunState.victory;
    notifyListeners();
  }

  void tick(double dt) {
    elapsed += dt;
  }

  /// 1-3 star rating: completion + no-death + coin hunt.
  int computeStars() {
    var stars = 1;
    if (deaths == 0) stars++;
    final ratio = coinTotal == 0 ? 1.0 : coins / coinTotal;
    if (ratio >= 0.9) stars++;
    return stars.clamp(1, 3);
  }
}

enum GameRunState { playing, dead, victory }
