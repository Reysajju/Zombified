import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zombified/core/services/monetization_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('monetization defaults to 1 extra life and personalized ads on', () async {
    final prefs = await SharedPreferences.getInstance();
    final m = MonetizationService(prefs);
    await m.load();

    expect(m.adsRemoved, isFalse);
    expect(m.extraLives, 1);
    expect(m.personalizedAds, isTrue);
  });

  test('consumeExtraLife decrements and stops at zero', () async {
    final prefs = await SharedPreferences.getInstance();
    final m = MonetizationService(prefs);
    await m.load();

    expect(await m.consumeExtraLife(), isTrue);
    expect(m.extraLives, 0);
    expect(await m.consumeExtraLife(), isFalse);

    await m.addExtraLives(3);
    expect(m.extraLives, 3);
  });

  test('personalized ads preference persists across instances', () async {
    final prefs = await SharedPreferences.getInstance();
    final m1 = MonetizationService(prefs);
    await m1.load();
    await m1.setPersonalizedAds(false);

    final m2 = MonetizationService(await SharedPreferences.getInstance());
    await m2.load();
    expect(m2.personalizedAds, isFalse);
  });
}
