import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// User settings, persisted in SharedPreferences (small key/value data).
///
/// Campaign progress is NOT stored here - see [SaveService] which keeps a
/// versioned JSON save.
class SettingsService extends ChangeNotifier {
  SettingsService(this._prefs);

  final SharedPreferences _prefs;

  static const _kMusic = 'paposh.music';
  static const _kSfx = 'paposh.sfx';
  static const _kShake = 'paposh.shake';
  static const _kControlScale = 'paposh.controlScale';
  static const _kControlOpacity = 'paposh.controlOpacity';
  static const _kLeftHanded = 'paposh.leftHanded';

  double _music = 0.8;
  double _sfx = 1.0;
  bool _screenShake = true;
  double _controlScale = 1.0;
  double _controlOpacity = 0.8;
  bool _leftHanded = false;

  double get music => _music;
  double get sfx => _sfx;
  bool get screenShake => _screenShake;
  double get controlScale => _controlScale;
  double get controlOpacity => _controlOpacity;
  bool get leftHanded => _leftHanded;

  Future<void> load() async {
    _music = _prefs.getDouble(_kMusic) ?? 0.8;
    _sfx = _prefs.getDouble(_kSfx) ?? 1.0;
    _screenShake = _prefs.getBool(_kShake) ?? true;
    _controlScale = _prefs.getDouble(_kControlScale) ?? 1.0;
    _controlOpacity = _prefs.getDouble(_kControlOpacity) ?? 0.8;
    _leftHanded = _prefs.getBool(_kLeftHanded) ?? false;
    notifyListeners();
  }

  Future<void> setMusic(double v) async {
    _music = v.clamp(0.0, 1.0);
    await _prefs.setDouble(_kMusic, _music);
    notifyListeners();
  }

  Future<void> setSfx(double v) async {
    _sfx = v.clamp(0.0, 1.0);
    await _prefs.setDouble(_kSfx, _sfx);
    notifyListeners();
  }

  Future<void> setScreenShake(bool v) async {
    _screenShake = v;
    await _prefs.setBool(_kShake, v);
    notifyListeners();
  }

  Future<void> setControlScale(double v) async {
    _controlScale = v.clamp(0.7, 1.3);
    await _prefs.setDouble(_kControlScale, _controlScale);
    notifyListeners();
  }

  Future<void> setControlOpacity(double v) async {
    _controlOpacity = v.clamp(0.3, 1.0);
    await _prefs.setDouble(_kControlOpacity, _controlOpacity);
    notifyListeners();
  }

  Future<void> setLeftHanded(bool v) async {
    _leftHanded = v;
    await _prefs.setBool(_kLeftHanded, v);
    notifyListeners();
  }
}
