// The Tower's tight spots at 360 wide (v2.10.161, issue #1378): the Courtier's
// Bargain keeps its buttons on the screen in French (its story no longer says
// the price twice), a pack foe's long name gets a plate that holds it, and a
// long people name shrinks to its half of the step row.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_peaceful_cards.dart';
import 'package:narrative_data_app/widgets/fight_block.dart';

import 'support/pump.dart';

void main() {
  testWidgets('the Courtier: both buttons on the screen, the price said once', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 740));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.runAsync(
      () => container
          .read(appLanguageProvider.notifier)
          .setLanguage(AppLanguage.fr),
    );
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: TowerBargainCard(
                maxHealthCost: 7,
                stat: 'strength',
                deal: TowerBargainDeal.courtier,
                dealCost: 1,
                dealGain: 3,
                onAccept: () {},
                onRefuse: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(
      find.textContaining('En échange'),
      findsNothing,
      reason: 'the gain and cost block says it, not the story',
    );
    final refuse = tester.getRect(
      find.byKey(const Key('tower_bargain_refuse')),
    );
    expect(
      refuse.bottom,
      lessThanOrEqualTo(740 - 44),
      reason: 'the way out is in sight, above the tab bar of a 740 screen',
    );
  });

  testWidgets('a long foe name is set to fit, not squeezed to 6 px', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(360, 640));
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(
              width: 150,
              height: 120,
              child: FightBlock(
                name: 'Armoured Frenzied Harbour Rat',
                plateColor: Colors.brown,
                rank: FightRank.normal,
                marks: [],
                head: SizedBox(),
                bar: SizedBox(height: 10),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    final text = find.text('Armoured Frenzied Harbour Rat');
    expect(text, findsOneWidget);
    // Three lines at 8 px fit the plate: the fitting box does not shrink them.
    final fitted = find.ancestor(of: text, matching: find.byType(FittedBox));
    expect(tester.getSize(fitted.first).height, greaterThanOrEqualTo(23));
    expect(tester.widget<Text>(text).style!.fontSize, 8);
    expect(tester.takeException(), isNull);
  });
}
