// #1842: the Tower and the Descent start every climb at 0 gold, so their hero
// page promises none: no "+20 Gold" for a human, no "+30 Gold" for the Inker,
// on the cards or in the compare sheet. The story's page keeps it.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';
import 'package:narrative_data_app/widgets/race_profession_cards.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

final _gold = RegExp(r'[+-]\d+ Gold');

bool _promisesGold() => find
    .byWidgetPredicate((w) => w is Text && _gold.hasMatch(w.data ?? ''))
    .evaluate()
    .isNotEmpty;

void main() {
  testWidgets('the chips show the gold unless told not to', (tester) async {
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    const human = {'startingGoldBonus': 20, 'bonusMaxHealth': 5};
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: StatChips(record: human)),
        ),
      ),
    );
    await tester.pump();
    expect(_promisesGold(), isTrue);
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(body: StatChips(record: human, gold: false)),
        ),
      ),
    );
    await tester.pump();
    expect(_promisesGold(), isFalse);
    expect(
      find.textContaining('HP'),
      findsOneWidget,
      reason: 'the other bonuses stay',
    );
  });

  for (final descent in [false, true]) {
    testWidgets(
      'no gold promised on the ${descent ? 'Descent' : 'Tower'} page',
      (tester) async {
        rootBundle.clear();
        InkSprites.reset();
        await tester.runAsync(loadAppFonts);
        mockTts();
        SharedPreferences.setMockInitialValues({
          'app_language': 'en',
          'tutorial_enabled': false,
        });
        usePhone(tester, const Size(412, 860));
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: TowerNight(
                child: RaceProfessionScreen(
                  descent: descent,
                  onChosen: (r, p) async {},
                ),
              ),
            ),
          ),
        );
        await settleRounds(tester, rounds: 25, realMs: 60);
        // Each people, then each calling (the Inker's +30), and the compare
        // sheet of each step.
        for (final step in [0, 1]) {
          if (step == 1) {
            await tester.tap(find.byKey(const Key('rp_doll_choose')));
            await settleRounds(tester, rounds: 20, realMs: 60);
          }
          if (step == 0) {
            // Each people in turn (the human's +20).
            for (var i = 0; i < 6; i++) {
              expect(_promisesGold(), isFalse, reason: 'people $i');
              await tester.tap(find.byKey(const Key('rp_doll_next')));
              await settleRounds(tester, rounds: 10, realMs: 40);
            }
          } else {
            for (final calling in const [
              'warrior',
              'mage',
              'rogue',
              'cleric',
              'ranger',
            ]) {
              await tester.tap(find.byKey(Key('rp_calling_tile_$calling')));
              await settleRounds(tester, rounds: 12, realMs: 40);
              expect(_promisesGold(), isFalse, reason: calling);
            }
          }
          final compare = find.byKey(const Key('rp_compare'));
          if (compare.evaluate().isNotEmpty) {
            await tester.ensureVisible(compare);
            await tester.tap(compare);
            await settleRounds(tester, rounds: 12, realMs: 40);
            expect(_promisesGold(), isFalse, reason: 'compare, step $step');
            await tester.tapAt(const Offset(20, 20));
            await settleRounds(tester, rounds: 12, realMs: 40);
          }
        }
      },
    );
  }
}
