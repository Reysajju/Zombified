import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../game_session.dart';
import '../paposh_game.dart';

/// Flutter-side HUD + touch controls + pause/death/win overlays.
///
/// Everything here renders above the Flame game through GameWidget's
/// overlayBuilderMap - the documented Flutter<->Flame bridge. Touch buttons
/// write into the same [PaposhGame.input] hub the keyboard writes to, so
/// there is exactly one gameplay action path (SKILL section 7).

// ------------------------------------------------------------------- HUD

class HudOverlay extends StatelessWidget {
  const HudOverlay({required this.game, super.key});

  final PaposhGame game;

  @override
  Widget build(BuildContext context) {
    final session = game.session;
    return AnimatedBuilder(
      animation: Listenable.merge([session, game.settings]),
      builder: (context, _) {
        return SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _LeftHud(session: session)),
                    _RightHud(game: game),
                  ],
                ),
              ),
              if (session.bossActive)
                _BossBar(session: session),
              const Spacer(),
            ],
          ),
        );
      },
    );
  }
}

class _LeftHud extends StatelessWidget {
  const _LeftHud({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final hp = session.health.clamp(0.0, session.maxHealth);
    final hpFrac = hp / session.maxHealth;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _objPanel(session.objectiveText),
        const SizedBox(height: 4),
        _hudRow(
          child: Row(
            children: [
              _bar(
                width: 150,
                fraction: hpFrac,
                color: hpFrac > 0.5
                    ? const Color(0xFF3fae60)
                    : hpFrac > 0.25
                        ? const Color(0xFFe0a63f)
                        : const Color(0xFFd95050),
              ),
              const SizedBox(width: 8),
              Text(
                '${hp.round()}/${session.maxHealth.round()}',
                style: const TextStyle(
                  color: Color(0xFFe8f0e0),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(blurRadius: 2, color: Colors.black)],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 4),
        _hudRow(
          child: Row(
            children: [
              const Icon(Icons.local_police, color: Color(0xFFf5c542), size: 16),
              const SizedBox(width: 6),
              if (session.reloading)
                _bar(width: 90, fraction: session.reloadProgress,
                    color: const Color(0xFF6fa3c8))
              else
                Text(
                  '${session.magazine} / ${session.reserve}',
                  style: const TextStyle(
                    color: Color(0xFFe8f0e0),
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    shadows: [Shadow(blurRadius: 2, color: Colors.black)],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _objPanel(String text) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(4),
        ),
        child: Text(
          'OBJ: $text',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: Color(0xFFf5c542), fontSize: 12),
        ),
      );

  Widget _hudRow({required Widget child}) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: Colors.black38,
          borderRadius: BorderRadius.circular(4),
        ),
        child: child,
      );

  Widget _bar({required double width, required double fraction, required Color color}) {
    return Container(
      width: width,
      height: 10,
      decoration: BoxDecoration(
        color: Colors.black38,
        border: Border.all(color: const Color(0xFF8f98a3), width: 1),
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: fraction.clamp(0.0, 1.0),
        child: Container(color: color),
      ),
    );
  }
}

class _RightHud extends StatelessWidget {
  const _RightHud({required this.game});

  final PaposhGame game;

  @override
  Widget build(BuildContext context) {
    final session = game.session;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: Colors.black38,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Row(
            children: [
              Image.asset('assets/images/ui/coin.png', width: 16, height: 16),
              const SizedBox(width: 4),
              Text(
                '${session.coins}',
                style: const TextStyle(
                  color: Color(0xFFf5c542),
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 6),
        _PauseButton(game: game),
      ],
    );
  }
}

class _PauseButton extends StatelessWidget {
  const _PauseButton({required this.game});

  final PaposhGame game;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Image.asset('assets/images/ui/btn_pause.png', width: 40, height: 40),
        onPressed: () => game.togglePause(),
      ),
    );
  }
}

class _BossBar extends StatelessWidget {
  const _BossBar({required this.session});

  final GameSession session;

  @override
  Widget build(BuildContext context) {
    final frac = session.bossHealth / session.bossMaxHealth;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 60, vertical: 2),
      child: Column(
        children: [
          const Text(
            'OUTBREAK BRUTE',
            style: TextStyle(
              color: Color(0xFFff8f7a),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            height: 12,
            decoration: BoxDecoration(
              color: Colors.black38,
              border: Border.all(color: const Color(0xFFff8f7a), width: 1),
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: frac.clamp(0.0, 1.0),
              child: Container(color: const Color(0xFFc1554b)),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------- touch controls

class TouchControlsOverlay extends StatelessWidget {
  const TouchControlsOverlay({required this.game, super.key});

  final PaposhGame game;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: game.settings,
      builder: (context, _) {
        final scale = game.settings.controlScale;
        final opacity = game.settings.controlOpacity;
        final leftHanded = game.settings.leftHanded;
        return IgnorePointer(
          ignoring: !(game.session.isPlaying),
          child: Opacity(
            opacity: opacity,
            child: SafeArea(
              child: Stack(
                children: [
                  Align(
                    alignment: leftHanded ? Alignment.bottomRight : Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _Joystick(
                        size: 132 * scale,
                        onChanged: (dx) => game.input.moveAxis(dx),
                      ),
                    ),
                  ),
                  Align(
                    alignment: leftHanded ? Alignment.bottomLeft : Alignment.bottomRight,
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: _ActionButtons(game: game, scale: scale),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _Joystick extends StatefulWidget {
  const _Joystick({required this.size, required this.onChanged});

  final double size;
  final void Function(double dx) onChanged;

  @override
  State<_Joystick> createState() => _JoystickState();
}

class _JoystickState extends State<_Joystick> {
  Offset _knob = Offset.zero;

  double get _maxKnob => widget.size * 0.31;

  void _update(DragUpdateDetails d) {
    setState(() {
      final max = _maxKnob;
      var next = _knob + d.delta;
      if (next.distance > max) {
        next = Offset.fromDirection(next.direction, max);
      }
      _knob = next;
      widget.onChanged((_knob.dx / max).clamp(-1.0, 1.0));
    });
  }

  void _release() {
    setState(() => _knob = Offset.zero);
    widget.onChanged(0);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onPanUpdate: _update,
      onPanEnd: (_) => _release(),
      onPanCancel: _release,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset('assets/images/ui/joy_base.png', fit: BoxFit.contain),
            Transform.translate(
              offset: _knob,
              child: Image.asset(
                'assets/images/ui/joy_knob.png',
                width: widget.size * 0.5,
                height: widget.size * 0.5,
                fit: BoxFit.contain,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.game, required this.scale});

  final PaposhGame game;
  final double scale;

  @override
  Widget build(BuildContext context) {
    final fireSize = 88.0 * scale;
    final sideSize = 64.0 * scale;
    return SizedBox(
      width: 190 * scale,
      height: 160 * scale,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _HoldButton(
                image: 'assets/images/ui/btn_reload.png',
                size: sideSize * 0.8,
                onTapDown: () => game.input.reloadDown(),
              ),
              const SizedBox(width: 10 * 1),
              _HoldButton(
                image: 'assets/images/ui/btn_interact.png',
                size: sideSize * 0.8,
                onTapDown: () => game.input.interactDown(),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              _HoldButton(
                image: 'assets/images/ui/btn_jump.png',
                size: sideSize,
                onTapDown: () => game.input.jumpDown(),
                onTapUp: () => game.input.jumpUp(),
              ),
              const SizedBox(width: 12 * 1),
              _HoldButton(
                image: 'assets/images/ui/btn_fire.png',
                size: fireSize,
                onTapDown: () => game.input.fireDown(),
                onTapUp: () => game.input.fireUp(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HoldButton extends StatelessWidget {
  const _HoldButton({
    required this.image,
    required this.size,
    this.onTapDown,
    this.onTapUp,
  });

  final String image;
  final double size;
  final void Function()? onTapDown;
  final void Function()? onTapUp;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) {
        HapticFeedback.selectionClick();
        onTapDown?.call();
      },
      onTapUp: (_) => onTapUp?.call(),
      onTapCancel: () => onTapUp?.call(),
      child: Image.asset(image, width: size, height: size, fit: BoxFit.contain),
    );
  }
}

// --------------------------------------------------------------- overlays

class PauseOverlay extends StatelessWidget {
  const PauseOverlay({required this.game, super.key});

  final PaposhGame game;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          color: const Color(0xFF141a24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('PAUSED',
                    style: TextStyle(color: Color(0xFFf5c542), fontSize: 28, letterSpacing: 4)),
                const SizedBox(height: 20),
                _menuBtn('RESUME', () => game.resumeFromPause()),
                _menuBtn('RESTART LEVEL', () => game.onRestartRequested?.call()),
                _menuBtn('QUIT TO MENU', () => game.onQuitRequested?.call()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GameOverOverlay extends StatefulWidget {
  const GameOverOverlay({required this.game, super.key});

  final PaposhGame game;

  @override
  State<GameOverOverlay> createState() => _GameOverOverlayState();
}

class _GameOverOverlayState extends State<GameOverOverlay> {
  bool _loadingAd = false;
  String? _errorMsg;

  Future<void> _watchAdContinue() async {
    final m = widget.game.monetization;
    if (m == null) {
      widget.game.retryFromCheckpoint();
      return;
    }
    setState(() {
      _loadingAd = true;
      _errorMsg = null;
    });
    final earned = await m.watchRewardedAd();
    if (!mounted) return;
    setState(() => _loadingAd = false);
    if (earned) {
      widget.game.retryFromCheckpoint();
    } else {
      setState(() {
        _errorMsg = 'Ad not ready yet. Use an Extra Life or try again.';
      });
    }
  }

  Future<void> _useExtraLife() async {
    final m = widget.game.monetization;
    if (m == null) {
      widget.game.retryFromCheckpoint();
      return;
    }
    final consumed = await m.consumeExtraLife();
    if (!mounted) return;
    if (consumed) {
      widget.game.retryFromCheckpoint();
    } else {
      setState(() {
        _errorMsg = 'No Extra Lives left. Watch an ad to continue!';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final m = widget.game.monetization;
    final lives = m?.extraLives ?? 0;
    return Container(
      color: const Color(0xB3000000),
      child: Center(
        child: Card(
          color: const Color(0xFF241414),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('YOU DIED',
                    style: TextStyle(color: Color(0xFFd95050), fontSize: 26, letterSpacing: 3)),
                const SizedBox(height: 6),
                const Text('Continue from your checkpoint?',
                    style: TextStyle(color: Colors.white70)),
                if (_errorMsg != null) ...[
                  const SizedBox(height: 8),
                  Text(_errorMsg!,
                      style: const TextStyle(color: Color(0xFFf5c542), fontSize: 12),
                      textAlign: TextAlign.center),
                ],
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: SizedBox(
                    width: 260,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2b6b45),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.ondemand_video, size: 18),
                      onPressed: _loadingAd ? null : _watchAdContinue,
                      label: Text(
                        _loadingAd ? 'LOADING AD...' : 'WATCH AD TO CONTINUE',
                        style: const TextStyle(letterSpacing: 1.2),
                      ),
                    ),
                  ),
                ),
                if (lives > 0)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5),
                    child: SizedBox(
                      width: 260,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF8c4a1c),
                          foregroundColor: Colors.white,
                        ),
                        icon: const Icon(Icons.favorite, size: 18),
                        onPressed: _loadingAd ? null : _useExtraLife,
                        label: Text(
                          'USE EXTRA LIFE ($lives LEFT)',
                          style: const TextStyle(letterSpacing: 1.2),
                        ),
                      ),
                    ),
                  ),
                _menuBtn('RESTART LEVEL', () => widget.game.onRestartRequested?.call()),
                _menuBtn('QUIT TO MENU', () => widget.game.onQuitRequested?.call()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class LevelCompleteOverlay extends StatelessWidget {
  const LevelCompleteOverlay({required this.game, super.key});

  final PaposhGame game;

  @override
  Widget build(BuildContext context) {
    final session = game.session;
    final stars = session.computeStars();
    return Container(
      color: const Color(0xB3000000),
      child: Center(
        child: Card(
          color: const Color(0xFF12241a),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('LEVEL COMPLETE',
                    style: TextStyle(color: Color(0xFF3fae60), fontSize: 24, letterSpacing: 3)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(3, (i) {
                    return Image.asset(
                      i < stars
                          ? 'assets/images/ui/star.png'
                          : 'assets/images/ui/star_empty.png',
                      width: 44,
                      height: 44,
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Text(
                  'Kills: ${session.kills}   Coins: ${session.coins}/${session.coinTotal}\n'
                  'Time: ${(session.elapsed).toStringAsFixed(0)}s   Deaths: ${session.deaths}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(height: 16),
                _menuBtn('CONTINUE', () => game.onLevelCompleted?.call(stars)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _menuBtn(String label, VoidCallback action) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: SizedBox(
      width: 240,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF1d6a6a),
          foregroundColor: Colors.white,
        ),
        onPressed: action,
        child: Text(label, style: const TextStyle(letterSpacing: 1.5)),
      ),
    ),
  );
}
