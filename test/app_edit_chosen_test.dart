// Edit mode chosen, not only defaulted (the December review, v2.10.45x):
// the Tower's and the Descent's fights show edit mode's win button only to
// whoever turned edit mode on in Settings (appEditChosenProvider); the app's
// default (no mode saved) keeps it hidden there.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/providers/app_mode_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<ProviderContainer> opened(Map<String, Object> prefs) async {
    SharedPreferences.setMockInitialValues(prefs);
    final c = ProviderContainer();
    c.read(appModeProvider);
    for (var i = 0; i < 20; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    return c;
  }

  test('no mode saved: edit by default, but not chosen', () async {
    final c = await opened({});
    expect(c.read(appModeProvider), AppMode.edit);
    expect(c.read(appEditChosenProvider), isFalse);
    c.dispose();
  });

  test('edit saved: chosen; in-game saved: not', () async {
    var c = await opened({'app_mode': 'edit'});
    expect(c.read(appEditChosenProvider), isTrue);
    c.dispose();
    c = await opened({'app_mode': 'inGame'});
    expect(c.read(appModeProvider), AppMode.inGame);
    expect(c.read(appEditChosenProvider), isFalse);
    c.dispose();
  });

  test('turned on in Settings: chosen at once; turned off: not', () async {
    final c = await opened({});
    await c.read(appModeProvider.notifier).setMode(AppMode.edit);
    expect(c.read(appEditChosenProvider), isTrue);
    await c.read(appModeProvider.notifier).setMode(AppMode.inGame);
    expect(c.read(appEditChosenProvider), isFalse);
    c.dispose();
  });
}
