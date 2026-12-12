import 'package:flame_audio/flame_audio.dart';

import '../services/settings_service.dart';

/// Thin wrapper over flame_audio: separate Music/SFX channels, live volume
/// updates from [SettingsService], fail-safe (audio must never crash the
/// game on a device with a broken audio backend).
class AudioService {
  AudioService({SettingsService? settings}) : _settings = settings {
    _syncVolumes();
  }

  SettingsService? _settings;

  double _musicVolume = 0.8;
  double _sfxVolume = 1.0;

  /// Subscribes to settings changes so volume sliders act immediately.
  void attachSettings(SettingsService settings) {
    _settings = settings;
    settings.addListener(_syncVolumes);
    _syncVolumes();
  }

  void _syncVolumes() {
    _musicVolume = _settings?.music ?? _musicVolume;
    _sfxVolume = _settings?.sfx ?? _sfxVolume;
  }

  Future<void> playBgm(String file) async {
    try {
      await FlameAudio.bgm.stop();
      await FlameAudio.bgm.play(file, volume: _musicVolume);
    } catch (_) {
      // Audio focus problems on some devices must never break gameplay.
    }
  }

  Future<void> stopBgm() async {
    try {
      await FlameAudio.bgm.stop();
    } catch (_) {}
  }

  void playSfx(String file, {double? volume}) {
    try {
      FlameAudio.play(file, volume: _sfxVolume * (volume ?? 1.0));
    } catch (_) {}
  }

  Future<void> dispose() async {
    await stopBgm();
  }
}
