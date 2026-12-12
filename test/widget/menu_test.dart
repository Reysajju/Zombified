import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zombified/core/audio/audio_service.dart';
import 'package:zombified/core/save/save_service.dart';
import 'package:zombified/core/services/settings_service.dart';
import 'package:zombified/features/home/main_menu_screen.dart';

void main() {
  testWidgets('main menu renders title and primary actions', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final settings = SettingsService(prefs);
    await settings.load();
    final save = SaveService(prefs);
    final audio = AudioService();

    await tester.pumpWidget(MaterialApp(
      home: MainMenuScreen(settings: settings, save: save, audio: audio),
    ));
    await tester.pump();

    expect(find.text('ZOMBIFIED'), findsOneWidget);
    expect(find.text('SURVIVAL EDITION'), findsOneWidget);
    // Fresh save: no CONTINUE, the play button targets level 1.
    expect(find.text('PLAY LEVEL 1'), findsOneWidget);
    expect(find.text('SETTINGS'), findsOneWidget);
    expect(find.text('CREDITS'), findsOneWidget);
  });

  testWidgets('progress turns the play button into CONTINUE', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final save = SaveService(prefs);
    save.grantLevelCompletion(levelIndex: 1, stars: 2, coinReward: 100, xpReward: 200);
    final settings = SettingsService(prefs);
    await settings.load();
    final audio = AudioService();

    await tester.pumpWidget(MaterialApp(
      home: MainMenuScreen(settings: settings, save: save, audio: audio),
    ));
    await tester.pump();

    expect(find.text('CONTINUE'), findsOneWidget);
    expect(find.text('NEW GAME'), findsOneWidget);
  });
}
