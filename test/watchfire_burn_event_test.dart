// The Watchfire's burn at the round's end publishes its number
// (FightEvents.burns, display data for the fight page): the foe it burned
// and the health it took.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/fight_events.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';

import 'dec_fight_harness.dart';

void main() {
  testWidgets('a cleric\'s Watchfire burn says whom it burned and how much',
      (tester) async {
    final fight = await enterDecFight(tester, professionId: 'cleric', faces: [
      manaFace
    ], foes: [
      sturdyFoe({
        'maxHealth': 400,
        'skillMoves': [always('brace')],
      })
    ]);
    final burns = <FightWatchfireBurnEvent>[];
    final sub =
        fight.container.read(fightEventsProvider).burns.listen(burns.add);
    addTearDown(sub.cancel);
    await fight.roll();
    await fight.confirm();
    expect(burns, isNotEmpty, reason: 'the round closed with a fire');
    expect(burns.first.target.isFoe, isTrue);
    expect(burns.first.amount, greaterThan(0));
    // Round 1's fire burns as round 2 opens, after the foes' turn.
    expect(burns.first.round, 2);
    await fight.end();
  });
}
