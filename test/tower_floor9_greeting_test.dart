// Floor 9's trader (#1241) says who waits on the next floor, in place of his
// usual greeting, in French on a small phone.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerMarketScreenOn = true);
  tearDown(() => towerMarketScreenOn = false);

  test('the line is short', () {
    for (final lang in [AppLanguage.en, AppLanguage.fr]) {
      expect(
        trFor(lang, 'tower_market_greet_floor9').length,
        lessThanOrEqualTo(90),
      );
    }
  });

  testWidgets('floor 9\'s trader names the Judge', (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(5)
        .copyWith(floor: 10, store: 9, coins: 8, health: 20, floor9Stall: true);
    final rig = Rig152(tester, '/tmp/floor9_greeting', AppLanguage.fr);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(320, 640), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('tower_market')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_stall_0')));
    await rig.settle(30);
    final line = tester.widget<Text>(
      find.byKey(const Key('tower_market_greeting')),
    );
    expect(line.data, trFor(AppLanguage.fr, 'tower_market_greet_floor9'));
    expect(find.byKey(const Key('tower_good_salve')), findsOneWidget);
    expect(rig.errors, isEmpty);
  });
}
