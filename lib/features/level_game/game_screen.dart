import 'package:flame/game.dart' show GameWidget;
import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/save/save_service.dart';
import '../../core/services/monetization_service.dart';
import '../../core/services/settings_service.dart';
import '../../game/data/models.dart';
import '../../game/hud/hud_overlays.dart';
import '../../game/paposh_game.dart';

/// Hosts the Flame game with all overlays; owns win/quit/restart wiring.
class GameScreen extends StatefulWidget {
  const GameScreen({
    required this.settings,
    required this.save,
    required this.audio,
    this.monetization,
    super.key,
  });

  final SettingsService settings;
  final SaveService save;
  final AudioService audio;
  final MonetizationService? monetization;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  PaposhGame? game;
  int _rebuilds = 0;

  @override
  void initState() {
    super.initState();
    _buildGame();
  }

  Future<void> _buildGame() async {
    final level = await LevelDef.load('assets/data/levels/level_01.json');
    final g = PaposhGame(
      level: level,
      settings: widget.settings,
      audio: widget.audio,
      monetization: widget.monetization,
      onLevelCompleted: _onLevelCompleted,
      onQuitRequested: _onQuitRequested,
      onRestartRequested: () async {
        await widget.monetization?.showInterstitialIfAllowed();
        await _buildGame();
      },
    );
    setState(() {
      game = g;
      _rebuilds++;
    });
    g.startMusic();
  }

  Future<void> _onLevelCompleted(int stars) async {
    final reward = widget.save.grantLevelCompletion(
      levelIndex: 1,
      stars: stars,
      coinReward: 150.0,
      xpReward: 300.0,
    );
    await widget.audio.stopBgm();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/results', arguments: {
        'stars': stars,
        'session': game!.session,
        'reward': reward,
      });
    }
  }

  void _onQuitRequested() {
    widget.audio.stopBgm();
    if (mounted) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final g = game;
    if (g == null) {
      return const Scaffold(
        backgroundColor: Color(0xFF0d1119),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF2c8a89))),
      );
    }
    return Scaffold(
      backgroundColor: const Color(0xFF0d1119),
      body: GameWidget(
        key: ValueKey('game-$_rebuilds'),
        game: g,
        overlayBuilderMap: {
          'hud': (ctx, PaposhGame gg) => HudOverlay(game: gg),
          'controls': (ctx, PaposhGame gg) => TouchControlsOverlay(game: gg),
          'pause': (ctx, PaposhGame gg) => PauseOverlay(game: gg),
          'gameover': (ctx, PaposhGame gg) => GameOverOverlay(game: gg),
          'levelcomplete': (ctx, PaposhGame gg) => LevelCompleteOverlay(game: gg),
        },
      ),
    );
  }
}
