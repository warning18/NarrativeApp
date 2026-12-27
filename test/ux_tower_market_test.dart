// The Market as a screen of its own (v2.10.276, tower_market_screen.dart), the
// bonfire stage with its merchants seated in front of the fire (v2.10.289):
// only the open stalls' merchants are there (the smith's not before his floor),
// a tap on the trader opens his goods in a sheet and a purchase is made there;
// Leave closes the store. The tests keep the store's menu on
// the floor (towerMarketScreenOn off in test/flutter_test_config.dart), this
// one turns the room on.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerMarketScreenOn = true);
  tearDown(() => towerMarketScreenOn = false);

  testWidgets(
    'the trader sits by the fire and sells; a closed stall has no merchant',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      // Hurt: a salve is not sold at full health (#1805).
      final run = climb152(5)
          .copyWith(floor: 11, store: 10, coins: 40, health: 20);
      final rig = Rig152(tester, '/tmp/ux_market', AppLanguage.en);
      rig.listen();
      await rig.boot(
        runPrefs152(run),
        size: const Size(384, 832),
        fightSeed: 7,
      );
      await rig.openTower();
      await rig.settle(30);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('tower_market')), findsOneWidget);
      expect(find.byKey(const Key('tower_market_hint')), findsOneWidget);
      expect(find.byKey(const Key('tower_bonfire')), findsOneWidget);
      expect(find.byKey(const Key('tower_stall_0')), findsOneWidget);
      expect(find.byKey(const Key('tower_market_leave_icon')), findsOneWidget);
      // Before landing 21 the smith's stall is closed: no merchant sits there.
      expect(find.byKey(const Key('tower_stall_1')), findsNothing);
      expect(find.byKey(const Key('tower_stall_2')), findsNothing);
      // The trader opens his goods, and a purchase is made in the sheet.
      await tester.tap(find.byKey(const Key('tower_stall_0')));
      await rig.settle(30);
      expect(find.byKey(const Key('tower_market_sheet_0')), findsOneWidget);
      expect(find.byKey(const Key('tower_store_menu')), findsOneWidget);
      // The shop is a wooden stall: a sign with his name, his portrait and a
      // greeting, and a counter to leave by.
      expect(find.byKey(const Key('tower_market_sign')), findsOneWidget);
      expect(find.byKey(const Key('tower_market_portrait')), findsOneWidget);
      expect(find.byKey(const Key('tower_market_greeting')), findsOneWidget);
      await tester.tap(find.byKey(const Key('tower_good_salve')));
      await rig.settle(30);
      await tester.tap(find.byKey(const Key('tower_good_buy')));
      await rig.settle(30);
      expect(find.text('Sold out'), findsNothing);
      expect(find.byKey(const Key('tower_market_sheet_0')), findsOneWidget);
      // Leave closes the shop; the Market stays.
      await tester.tap(find.byKey(const Key('tower_market_close')));
      await rig.settle(10);
      expect(find.byKey(const Key('tower_market_sheet_0')), findsNothing);
      expect(find.byKey(const Key('tower_market')), findsOneWidget);
      expect(rig.errors, isEmpty);
    },
  );
}
