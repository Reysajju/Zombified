import '../data/models.dart';

/// Tracks the level's mission objectives and exposes the active objective
/// text for the HUD.
class ObjectiveSystem {
  ObjectiveSystem(this.level) {
    remaining = List.of(level.objectives);
  }

  final LevelDef level;
  late List<ObjectiveDef> remaining;
  final List<ObjectiveDef> completed = [];

  ObjectiveDef get current => remaining.first;

  String get currentText => remaining.isEmpty ? 'Mission complete' : current.text;

  bool get allDone => remaining.isEmpty;

  /// Marks [id] done; returns true when it was newly completed.
  bool complete(String id) {
    final idx = remaining.indexWhere((o) => o.id == id);
    if (idx == -1) return false;
    completed.add(remaining.removeAt(idx));
    return true;
  }
}

/// Respawn point bookkeeping.
class CheckpointSystem {
  CheckpointSystem(this.level);

  final LevelDef level;
  bool activated = false;

  bool get hasCheckpoint => level.checkpoint > 0;

  double get respawnX => (level.checkpoint * 32.0) + 4;

  void activate() => activated = true;
}
