import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/audio/audio_service.dart';
import 'core/save/save_service.dart';
import 'core/services/monetization_service.dart';
import 'core/services/settings_service.dart';
import 'features/home/main_menu_screen.dart';
import 'features/level_briefing/briefing_screen.dart';
import 'features/level_game/game_screen.dart';
import 'features/level_results/results_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/store/store_screen.dart';
import 'game/data/models.dart';

/// App shell: dark theme, landscape lock, and service injection through
/// routes. Game code stays platform-neutral; only this file touches
/// platform orientation APIs.
class ZombifiedApp extends StatelessWidget {
  const ZombifiedApp({
    required this.settings,
    required this.save,
    required this.audio,
    required this.monetization,
    super.key,
  });

  final SettingsService settings;
  final SaveService save;
  final AudioService audio;
  final MonetizationService monetization;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Zombified',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0d1119),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF1d6a6a),
          secondary: Color(0xFFf5c542),
          surface: Color(0xFF141a24),
        ),
        fontFamily: 'Roboto',
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => MainMenuScreen(
              settings: settings,
              save: save,
              audio: audio,
              monetization: monetization,
            ),
        '/briefing': (_) => FutureBuilder<LevelDef>(
              future: LevelDef.load('assets/data/levels/level_01.json'),
              builder: (context, snap) {
                if (!snap.hasData) {
                  return const Scaffold(
                      backgroundColor: Color(0xFF0d1119),
                      body: Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF2c8a89))));
                }
                return BriefingScreen(level: snap.data!);
              },
            ),
        '/game': (_) => GameScreen(
              settings: settings,
              save: save,
              audio: audio,
              monetization: monetization,
            ),
        '/results': (_) => const ResultsScreen(),
        '/settings': (_) => SettingsScreen(
              settings: settings,
              monetization: monetization,
            ),
        '/store': (_) => StoreScreen(monetization: monetization),
      },
    );
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  final prefs = await SharedPreferences.getInstance();
  final settings = SettingsService(prefs);
  await settings.load();
  final save = SaveService(prefs);
  save.load();
  final audio = AudioService(settings: settings);
  audio.attachSettings(settings);
  final monetization = MonetizationService(prefs);
  await monetization.load();

  runApp(ZombifiedApp(
    settings: settings,
    save: save,
    audio: audio,
    monetization: monetization,
  ));
}
