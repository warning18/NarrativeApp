// The Tower's practice fight has no Tide: past round 8 a real fight's blows grow
// each round, and the dummy, whose blow is 1, wore down a mage who kept
// rerolling. In a lesson its blow stays 1 however long it lasts, and the page
// never speaks of the Tide.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/context_rules.dart';
import 'package:narrative_data_app/combat/fight_length.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';

import 'support/practice_open.dart';

void main() {
  test('the still rule grows nothing; the others keep the Tide', () {
    for (final round in [1, tideStartRound, 30]) {
      for (final party in [true, false]) {
        expect(ContextRule.still.blow(10, round, byParty: party), 10);
      }
      expect(ContextRule.still.heal(10, round), 10);
      expect(ContextRule.still.tick(100, round), 0);
      expect(ContextRule.still.levelAt(round), 0);
    }
    expect(ContextRule.still.logStem, isNull);
    expect(ContextRule.tide.blow(10, 12, byParty: false), 15);
  });

  testWidgets('a mage who rerolls all takes 1 a round, past round 8',
      (tester) async {
    await openPractice(tester, 'mage');
    int hp() => tester.widget<FightHeroPlate>(find.byType(FightHeroPlate)).hp;
    final losses = <int>[];
    // Seven presses a round (the roll, the rerolls, Confirm): some 17 rounds.
    for (var i = 0; i < 120; i++) {
      final before = hp();
      await practicePress(tester, rerolls: true);
      expect(practiceIsOpen(), isTrue, reason: 'press $i');
      if (practiceStepOnScreen() == 'practice_close_page') break;
      if (hp() < before) losses.add(before - hp());
      expect(find.textContaining('Tide'), findsNothing, reason: 'press $i');
    }
    expect(losses.length, greaterThan(tideStartRound));
    expect(losses, everyElement(1));
  });
}
