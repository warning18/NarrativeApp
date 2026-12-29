// A Bastion Carver's Ram (Tower floor 16 up: the whole armour meter on the
// strike) is in the number shown before Confirm, alone and with Shoulder In.
import 'package:flutter/foundation.dart' show Key;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';

import 'dec_fight_harness.dart';
import 'support/fight_bars.dart';

FightBar _bar(WidgetTester tester) =>
    fightBars(tester).singleWhere((b) => b.max != 400);

void main() {
  testWidgets('the bar counts the Ram, and that is what lands', (tester) async {
    carverCoreOverride = true;
    addTearDown(() => carverCoreOverride = null);
    final fight = await enterDecFight(tester,
        professionId: 'warrior',
        faces: [
          {
            'faceName': 'Gleam',
            'type': 'Attack',
            'value': 4,
            'element': 'Light'
          },
        ],
        foes: [
          sturdyFoe({'damage': 1, 'weakTo': <String>[], 'resists': <String>[]}),
        ],
        session: const {'baseArmor': 9},
        modifiers: const EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 20,
            armourMeter: true,
            towerDecFixes: true,
            forcedCondition: BattlefieldCondition.highGround,
            forcedGoal: FightGoal.slay));
    final api = carverFuryApi!;
    var rams = 0;
    for (var round = 0; round < 12 && rams < 2; round++) {
      await fight.roll();
      final plain = _bar(tester).pending;
      final ram = api.canUseArt('ram');
      if (ram) {
        api.useArt('ram');
        rams++;
        await tester.pump(const Duration(milliseconds: 100));
        expect(_bar(tester).pending, greaterThan(plain),
            reason: 'the Ram adds the meter (plain $plain)');
      }
      final before = _bar(tester);
      // Light not tried on the foe yet: the sure loss and "?" (#1918).
      final unsure =
          find.byKey(const Key('fight_plate_unsure')).evaluate().isNotEmpty;
      expect(unsure, round == 0, reason: 'round $round');
      await fight.confirm();
      final dealt = before.current - _bar(tester).current;
      expect(before.pending, unsure ? lessThan(dealt) : dealt,
          reason: 'round $round, ram $ram');
    }
    await fight.end();
    expect(rams, 2);
  });
}
