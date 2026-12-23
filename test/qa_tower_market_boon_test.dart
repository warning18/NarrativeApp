// QA guard (played by hand on 2.10.411): a boon bought in the Market's room
// must lay out its three cards. The room never drew them, and leaving it took
// the first card for the player (towerLeaveStore), after 15 coins for "your
// pick of three".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerMarketScreenOn = true);
  tearDown(() => towerMarketScreenOn = false);

  testWidgets('a boon bought in the Market shows its cards', (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(5).copyWith(floor: 11, store: 10, coins: 40);
    final rig = Rig152(tester, '/tmp/qa_market', AppLanguage.en);
    await rig.boot(runPrefs152(run), size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await tester.pump(const Duration(seconds: 2));
    final cards = find.byKey(const Key('tower_card_1'));
    for (final k in ['tower_stall_0', 'tower_good_boon', 'tower_good_buy']) {
      await tester.tap(find.byKey(Key(k)));
      await rig.settle(30);
    }
    // At once, or as soon as the stall or the room is left.
    for (final k in ['tower_market_close', 'tower_market_leave']) {
      if (cards.evaluate().isNotEmpty) break;
      final f = find.byKey(Key(k));
      if (f.evaluate().isEmpty) continue;
      await tester.tap(f);
      await rig.settle(30);
    }
    expect(cards, findsOneWidget, reason: 'the three cards were never shown');
  }, skip: true); // waits for #1741
}
