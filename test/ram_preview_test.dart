// A Bastion Carver's Ram (Tower floor 16 up: the whole armour meter on the
// strike) is in the number shown before Confirm, alone and with Shoulder In.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';

import 'dec_fight_harness.dart';
import 'support/todays_fight_page.dart';

InkHpBar _bar(WidgetTester tester) => tester
    .widgetList<InkHpBar>(find.byType(InkHpBar))
    .singleWhere((b) => b.max != 400);

void main() {
  pinTodaysFightPage();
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
      await fight.confirm();
      expect(before.pending, before.current - _bar(tester).current,
          reason: 'round $round, ram $ram');
    }
    await fight.end();
    expect(rams, 2);
  });
}
