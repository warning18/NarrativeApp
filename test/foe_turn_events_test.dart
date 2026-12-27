// The foes' turn tells the fight page what happened (FightEvents, view
// only): a foe raising its guard, and a wind-up broken before its blow.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/providers/fight_events_provider.dart';

import 'dec_fight_harness.dart';

void main() {
  testWidgets('a foe that guards says so, with its name and the amount', (
    tester,
  ) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'warrior',
      faces: [slashFace],
      foes: [
        sturdyFoe({
          'skillMoves': [always('brace')],
        }),
      ],
    );
    final guards = <FightFoeGuardEvent>[];
    final sub = fight.container
        .read(fightEventsProvider)
        .guards
        .listen(guards.add);
    addTearDown(sub.cancel);
    await fight.roll();
    await fight.confirm();
    expect(guards, isNotEmpty, reason: 'the foe guarded in its turn');
    expect(guards.first.target.isFoe, isTrue);
    expect(guards.first.amount, greaterThan(0));
    expect(guards.first.name, isNotEmpty);
    await fight.end();
  });

  testWidgets('a wind-up broken by a hard round says so', (tester) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'warrior',
      faces: [
        {'faceName': 'Slash', 'type': 'Attack', 'value': 60},
      ],
      foes: [
        sturdyFoe({
          'maxHealth': 400,
          'skillMoves': [always('heavy_windup')],
        }),
      ],
    );
    final lost = <FightWindupLostEvent>[];
    final sub = fight.container
        .read(fightEventsProvider)
        .windupsLost
        .listen(lost.add);
    addTearDown(sub.cancel);
    for (var i = 0; i < 4 && lost.isEmpty && fight.won == null; i++) {
      await fight.roll();
      await fight.confirm();
    }
    expect(lost, isNotEmpty, reason: 'the wind-up was broken');
    expect(lost.first.why, FightWindupEnd.broken);
    expect(lost.first.target.isFoe, isTrue);
    await fight.end();
  });
}
