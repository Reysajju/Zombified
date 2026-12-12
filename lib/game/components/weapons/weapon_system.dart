import '../../data/models.dart';

/// Pure weapon state machine: magazine, reserve ammo, cooldown, reload.
/// Rendering/audio/effects are wired by the owner through callbacks, so this
/// class has no Flame or Flutter dependency and is fully unit-testable.
class WeaponSystem {
  WeaponSystem({
    required this.def,
    this.onFire,
    this.onReloadStart,
    this.onReloadEnd,
    this.onEmpty,
    this.onStateChanged,
  });

  final WeaponDef def;

  // Callbacks (owner wires audio + bullet spawning).
  final void Function()? onFire;
  final void Function()? onReloadStart;
  final void Function()? onReloadEnd;
  final void Function()? onEmpty;
  final void Function()? onStateChanged;

  int magazine = 0;
  int reserve = 0;

  double _cooldown = 0;
  double _reloadTimer = 0;
  bool _wantFire = false;

  bool get isReloading => _reloadTimer > 0;
  double get reloadProgress =>
      isReloading ? 1 - (_reloadTimer / def.reloadDuration) : 1;
  int get cooldownMs => (_cooldown * 1000).round();

  void setup(int mag, int reserveAmmo) {
    magazine = mag;
    reserve = reserveAmmo;
    _cooldown = 0;
    _reloadTimer = 0;
  }

  /// Called every frame with whether the trigger is held.
  void update(double dt, bool triggerHeld) {
    _cooldown = (_cooldown - dt).clamp(0, 10);
    if (_reloadTimer > 0) {
      _reloadTimer -= dt;
      if (_reloadTimer <= 0) {
        _reloadTimer = 0;
        _finishReload();
      }
      return;
    }
    _wantFire = triggerHeld;
    if (_wantFire && _cooldown <= 0) {
      if (magazine > 0) {
        _shoot();
      } else if (triggerHeld) {
        onEmpty?.call();
        _wantFire = false;
        _cooldown = 0.25; // avoids empty-click spam
      }
    }
  }

  void _shoot() {
    magazine--;
    _cooldown = 1 / def.fireRate;
    onFire?.call();
    onStateChanged?.call();
    if (magazine == 0 && reserve > 0) {
      // Auto reload after an emptied magazine.
      beginReload();
    }
  }

  bool beginReload() {
    if (isReloading || magazine >= def.magazine || reserve <= 0) {
      return false;
    }
    _reloadTimer = def.reloadDuration;
    onReloadStart?.call();
    onStateChanged?.call();
    return true;
  }

  void _finishReload() {
    final needed = def.magazine - magazine;
    final taken = needed > reserve ? reserve : needed;
    magazine += taken;
    reserve -= taken;
    onReloadEnd?.call();
    onStateChanged?.call();
  }

  void addReserve(int amount) {
    reserve += amount;
    onStateChanged?.call();
  }

  bool get hasAmmoAnywhere => magazine > 0 || reserve > 0;
}
