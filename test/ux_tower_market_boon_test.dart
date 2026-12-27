// #1741: a boon bought in the Market shows its three cards in the Market's
// room (the same table as a floor's stall: tower_stall_boon_table), the shop
// closing to let them show. One rig a file: the rig keeps the error hook.
import 'package:flutter/material.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerMarketScreenOn = true);
  tearDown(() => towerMarketScreenOn = false);

  // #1741: a boon bought here shows its three cards in the Market's room (the
  // same table as a floor's stall), the shop closing to let them show.
  testWidgets('a boon bought at the trader deals its three cards on the table',
      (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(5).copyWith(floor: 11, store: 10, coins: 40);
    final rig = Rig152(tester, '/tmp/ux_market_boon', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await tester.pump(const Duration(seconds: 2));
    await tester.tap(find.byKey(const Key('tower_stall_0')));
    await rig.settle(30);
    await tester.tap(find.byKey(const Key('tower_good_boon')));
    await rig.settle(30);
    await tester.tap(find.byKey(const Key('tower_good_buy')));
    await rig.settle(40);
    expect(
      find.byKey(const Key('tower_market_sheet_0')),
      findsNothing,
      reason: 'the shop closes to show the cards',
    );
    expect(
      find.byKey(const Key('tower_market_boon')),
      findsOneWidget,
      reason: 'the Market room swaps to its boon table',
    );
    expect(find.byKey(const Key('tower_stall_boon_table')), findsOneWidget);
    for (final k in ['tower_card_0', 'tower_card_1', 'tower_card_2']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    // The title says a boon, and there is no way out but a card: it is paid for.
    expect(find.text('Your boon'), findsOneWidget);
    expect(find.text('Choose one of three'), findsOneWidget);
    expect(find.byKey(const Key('tower_refuse')), findsNothing);
    // The cards of the live look (the fan of styled cards, panels and all), and
    // no Reroll, Banish or skip: the boon is paid for.
    expect(find.byType(TowerStyledCard), findsNWidgets(3));
    expect(find.byKey(const Key('tower_reroll')), findsNothing);
    expect(find.byKey(const Key('tower_cleared')), findsOneWidget);
    // Back does not leave with a card taken for you: it says to choose.
    await tester.binding.handlePopRoute();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_boon_choose_first')), findsOneWidget);
    expect(
      find.byKey(const Key('tower_stall_boon_table')),
      findsOneWidget,
      reason: 'the table stays: one of the three is still to be taken',
    );
    // The panels and grounds are decoded off the fake clock: let them in.
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 400)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await rig.shot('boon-table');
    expect(rig.errors, isEmpty);
  });
}
