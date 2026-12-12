import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show KeyEventResult;

/// Input abstraction: the ONLY source of truth for gameplay actions.
///
/// Touch controls and the keyboard write into this hub; the player component
/// reads from it every frame. Both input paths therefore drive the exact
/// same player action code (no separate touch-only gameplay logic).
class InputHub {
  /// Continuous movement axis, -1..1 (joystick / keys).
  double axis = 0;

  bool _jump = false;
  bool _fire = false;

  // Consumed (edge-triggered) flags.
  bool _jumpQueued = false;
  bool _reloadQueued = false;
  bool _interactQueued = false;
  bool _pauseQueued = false;

  void moveAxis(double v) => axis = v.clamp(-1.0, 1.0);

  void jumpDown() {
    _jump = true;
    _jumpQueued = true;
  }

  void jumpUp() => _jump = false;

  bool get jumpHeld => _jump;

  void fireDown() => _fire = true;

  void fireUp() => _fire = false;

  bool get fireHeld => _fire;

  void reloadDown() => _reloadQueued = true;

  void reloadUp() {}

  void interactDown() => _interactQueued = true;

  void interactUp() {}

  void pauseDown() => _pauseQueued = true;

  bool consumeJumpQueued() {
    final q = _jumpQueued;
    _jumpQueued = false;
    return q;
  }

  bool consumeReloadQueued() {
    final q = _reloadQueued;
    _reloadQueued = false;
    return q;
  }

  bool consumeInteractQueued() {
    final q = _interactQueued;
    _interactQueued = false;
    return q;
  }

  bool consumePauseQueued() {
    final q = _pauseQueued;
    _pauseQueued = false;
    return q;
  }

  /// Returns true when the interact action fired this frame.
  bool get interactTriggered => _interactQueued;

  void resetAll() {
    axis = 0;
    _jump = _fire = false;
    _jumpQueued = _reloadQueued = _interactQueued = _pauseQueued = false;
  }

  /// Fills the hub from a keyboard event stream (dev/testing input path).
  KeyEventResult onKey(KeyEvent event, Set<LogicalKeyboardKey> pressed) {
    final key = event.logicalKey;
    final left = <LogicalKeyboardKey>{
      LogicalKeyboardKey.arrowLeft,
      LogicalKeyboardKey.keyA,
    };
    final right = <LogicalKeyboardKey>{
      LogicalKeyboardKey.arrowRight,
      LogicalKeyboardKey.keyD,
    };
    final isDown = event is KeyDownEvent;
    if (left.contains(key)) {
      moveAxis(isDown ? -1 : (pressed.any(right.contains) ? 1 : 0));
    } else if (right.contains(key)) {
      moveAxis(isDown ? 1 : (pressed.any(left.contains) ? -1 : 0));
    } else if (key == LogicalKeyboardKey.space ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.keyW) {
      isDown ? jumpDown() : jumpUp();
    } else if (key == LogicalKeyboardKey.keyJ ||
        key == LogicalKeyboardKey.keyF ||
        key == LogicalKeyboardKey.controlLeft) {
      isDown ? fireDown() : fireUp();
    } else if (key == LogicalKeyboardKey.keyR) {
      if (isDown) reloadDown();
    } else if (key == LogicalKeyboardKey.keyE ||
        key == LogicalKeyboardKey.keyI) {
      if (isDown) interactDown();
    } else if (key == LogicalKeyboardKey.escape ||
        key == LogicalKeyboardKey.keyP) {
      if (isDown) pauseDown();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }
}
