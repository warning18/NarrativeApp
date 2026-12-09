// The Market as a screen of its own (v2.10.276, tower_market_screen.dart):
// three stalls in a row; the smith's under closed cloth before landing 21 (a
// tap does nothing), the trader's opens its goods in a sheet and a purchase
// is made there; Leave closes the store. The tests keep the store's menu on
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

  testWidgets('three stalls; the trader sells, the smith is closed',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(5).copyWith(floor: 11, store: 10, coins: 40);
    final rig = Rig152(tester, '/tmp/ux_market', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('tower_market')), findsOneWidget);
    expect(find.byKey(const Key('tower_market_hint')), findsOneWidget);
    expect(find.byKey(const Key('tower_market_hero')), findsOneWidget);
    for (var i = 0; i < 3; i++) {
      expect(find.byKey(Key('tower_stall_$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('tower_market_leave_icon')), findsOneWidget);
    // Before landing 21 the smith's stall is closed cloth: nothing opens.
    await tester.tap(find.byKey(const Key('tower_stall_1')));
    await rig.settle(10);
    expect(find.byKey(const Key('tower_market_sheet_1')), findsNothing);
    // The closed third does nothing either.
    await tester.tap(find.byKey(const Key('tower_stall_2')));
    await rig.settle(10);
    expect(find.byKey(const Key('tower_market_sheet_2')), findsNothing);
    // The trader opens his goods, and a purchase is made in the sheet.
    await tester.tap(find.byKey(const Key('tower_stall_0')));
    await rig.settle(30);
    expect(find.byKey(const Key('tower_market_sheet_0')), findsOneWidget);
    expect(find.byKey(const Key('tower_store_menu')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_good_salve')));
    await rig.settle(30);
    await tester.tap(find.byKey(const Key('tower_good_buy')));
    await rig.settle(30);
    expect(find.text('Sold out'), findsNothing);
    expect(find.byKey(const Key('tower_market_sheet_0')), findsOneWidget);
    expect(rig.errors, isEmpty);
  });
}
