import 'package:flutter/material.dart';

import '../../core/audio/audio_service.dart';
import '../../core/save/save_service.dart';
import '../../core/services/monetization_service.dart';
import '../../core/services/settings_service.dart';

/// Main menu with the dark skyline art, rain, and neon title.
class MainMenuScreen extends StatefulWidget {
  const MainMenuScreen({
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
  State<MainMenuScreen> createState() => _MainMenuScreenState();
}

class _MainMenuScreenState extends State<MainMenuScreen> {
  @override
  void initState() {
    super.initState();
    widget.audio.attachSettings(widget.settings);
    widget.audio.playBgm('audio/music/menu.wav');
  }

  @override
  void dispose() {
    widget.audio.stopBgm();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasProgress = widget.save.current.levelsCompleted.isNotEmpty;
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/ui/menu_bg.png',
            fit: BoxFit.cover,
          ),
          Container(color: Colors.black26),
          SafeArea(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 24),
                  const Text(
                    'ZOMBIFIED',
                    style: TextStyle(
                      color: Color(0xFFf5c542),
                      fontSize: 44,
                      letterSpacing: 7,
                      fontWeight: FontWeight.w900,
                      shadows: [Shadow(blurRadius: 12, color: Colors.black)],
                    ),
                  ),
                  const Text(
                    'SURVIVAL EDITION',
                    style: TextStyle(
                      color: Color(0xFF2c8a89),
                      fontSize: 16,
                      letterSpacing: 8,
                      shadows: [Shadow(blurRadius: 8, color: Colors.black)],
                    ),
                  ),
                  const SizedBox(height: 32),
                  _btn(
                    hasProgress ? 'CONTINUE' : 'PLAY LEVEL 1',
                    const Color(0xFF1d6a6a),
                    () => _launch(),
                  ),
                  if (hasProgress) _btn('NEW GAME', const Color(0xFF3a2c1f), _confirmWipe),
                  if (widget.monetization != null)
                    _btn('STORE & LIVES', const Color(0xFF2b5442),
                        () => Navigator.of(context).pushNamed('/store')),
                  _btn('SETTINGS', const Color(0xFF22303c),
                      () => _goSettings()),
                  _btn('CREDITS', const Color(0xFF22303c), _showCredits),
                  const SizedBox(height: 16),
                  const Text(
                    'v1.0.0',
                    style: TextStyle(color: Colors.white38, fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _btn(String label, Color color, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: SizedBox(
        width: 260,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(backgroundColor: color),
          onPressed: () {
            widget.audio.playSfx('sfx/uiclick.wav');
            onTap();
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(label, style: const TextStyle(letterSpacing: 2)),
          ),
        ),
      ),
    );
  }

  void _launch() {
    Navigator.of(context).pushNamed('/briefing');
  }

  void _goSettings() {
    Navigator.of(context).pushNamed('/settings');
  }

  void _confirmWipe() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Start over?'),
        content: const Text(
            'This wipes your campaign progress, coins and star ratings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              widget.save.wipe();
              Navigator.pop(ctx);
            },
            child: const Text('WIPE & PLAY'),
          ),
        ],
      ),
    );
  }

  void _showCredits() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF141a24),
        title: const Text('CREDITS', style: TextStyle(color: Color(0xFFf5c542))),
        content: const SingleChildScrollView(
          child: Text(
            'Zombified\n\n'
            'A 2D zombie survival action game. All characters, shops\n'
            'and events are fictional.\n\n'
            'Engine: Flutter + Flame\n'
            'Art & audio: procedurally generated for this project\n'
            '(see ASSET_CREDITS.md).',
            style: TextStyle(color: Colors.white70, height: 1.5),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('CLOSE'),
          ),
        ],
      ),
    );
  }
}
