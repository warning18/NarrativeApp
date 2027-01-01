// The peoples' skills in the app's fight (rules 39, fight_people.dart): the
// hero's sixth face plays its people's rule on the real screen, and the
// screens read it (peopleFightApi).
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/people_core.dart';

import 'dec_fight_harness.dart';

const _peopleFace = {'faceName': 'People', 'type': 'Skill', 'value': 0};

Future<DecFight> _enter(WidgetTester tester, String race, String skill,
        {int goblinUses = 0, bool trollNight = false, int voidkinDebt = 0}) =>
    enterDecFight(tester,
        modifiers: EncounterModifiers(
            tower: true,
            calmOpening: true,
            towerFloor: 20,
            peopleGoblinUses: goblinUses,
            peopleTrollNight: trollNight,
            peopleVoidkinDebt: voidkinDebt),
        professionId: 'warrior',
        // One face: it always lands (a skill holds a few faces at most).
        faces: const [
          _peopleFace
        ],
        foes: [
          sturdyFoe()
        ],
        session: {
          'raceId': race,
          'unlockedSkillIds': [skill],
          'diceSkillAssignments': {
            'dec_die': {'0': skill},
          },
        });

void main() {
  testWidgets('the goblin: each use the next version, on the screen',
      (tester) async {
    final fight = await _enter(tester, 'dwarf', 'warrior_goblin_hammer');
    final api = peopleFightApi!;
    expect(api.state.rule, PeopleRule.goblin);
    expect(api.state.goblinVersion, 1);
    // The next version's figure at the hero's damage.
    expect(api.goblinNextFigure(), greaterThan(0));
    for (final next in [2, 3, 1]) {
      await fight.roll();
      await fight.confirm();
      expect(api.state.goblinVersion, next);
    }
    await fight.end();
  });

  testWidgets('the troll: the face turns the sky as it lands', (tester) async {
    final fight = await _enter(tester, 'orc', 'warrior_troll_rite');
    final api = peopleFightApi!;
    expect(api.state.rule, PeopleRule.troll);
    // A climb's first fight opens by day: 4 rolls now, and day next as
    // things stand.
    expect(api.state.day, isTrue);
    expect((api.rollsNow(), api.rollsNext()), (4, 4));
    var ticks = 0;
    api.changes.addListener(() => ticks++);
    // The one face lands: night at once (the screen told), the turn's
    // rolls unchanged, 2 next.
    await fight.roll();
    expect(api.state.night, isTrue);
    expect(ticks, greaterThan(0));
    expect((api.rollsNow(), api.rollsNext()), (4, 2));
    expect(peopleTrollNightLeft, isTrue);
    await fight.confirm();
    // The next turn opens by night, 2 rolls.
    expect(api.state.rollsFor(3), 2);
    await fight.end();
  });

  testWidgets('the troll: the sky carried in from the last fight',
      (tester) async {
    final fight =
        await _enter(tester, 'orc', 'warrior_troll_rite', trollNight: true);
    final api = peopleFightApi!;
    expect(api.state.night, isTrue);
    expect(api.rollsNow(), 2);
    await fight.roll();
    // The face lands: day; the climb keeps it.
    expect(api.state.day, isTrue);
    expect(takePeopleTrollNight(), isFalse);
    expect(peopleTrollNightLeft, isNull);
    await fight.end();
  });

  testWidgets('the voidkin: the debt carried in, its blow, 3 borrowed',
      (tester) async {
    final fight =
        await _enter(tester, 'voidkin', 'warrior_voidkin_blow', voidkinDebt: 3);
    final api = peopleFightApi!;
    expect(api.state.rule, PeopleRule.voidkin);
    expect(api.state.debt, 3);
    expect(api.state.debtBlowNow, 9);
    expect(peopleVoidkinDebtLeft, 3);
    await fight.roll();
    final before = fight.health;
    await fight.confirm();
    // 3 borrowed, and the foe's blow on top: at least 3 less.
    expect(fight.health, lessThanOrEqualTo(before - peopleDebtStep));
    expect(api.state.debt, 6);
    expect(api.state.debtBlowNow, 11);
    // The climb keeps it.
    expect(takePeopleVoidkinDebt(), 6);
    expect(peopleVoidkinDebtLeft, isNull);
    await fight.end();
  });

  testWidgets('the naga: the swell rises as the turn opens and breaks',
      (tester) async {
    final fight = await _enter(tester, 'elf', 'warrior_naga_wave');
    final api = peopleFightApi!;
    expect(api.state.swell, 1);
    expect(api.targetKey(), isNotNull);
    await fight.roll();
    await fight.confirm();
    // It broke at 1 and rose again as the next turn opened.
    expect(api.state.swell, 2);
    expect(api.state.swellHitNow, 7);
    await fight.end();
  });

  testWidgets('the human: the face shown makes the promise', (tester) async {
    final fight = await _enter(tester, 'human', 'warrior_human_vow');
    final api = peopleFightApi!;
    await fight.roll();
    expect(api.state.promisePending, isTrue);
    await fight.confirm();
    // Judged next turn: armed now, or already a new one made.
    expect(api.state.promiseArmed || api.state.promisePending, isTrue);
    await fight.end();
  });

  testWidgets('the goblin: the count carried in from the last fight',
      (tester) async {
    final fight =
        await _enter(tester, 'dwarf', 'warrior_goblin_hammer', goblinUses: 2);
    final api = peopleFightApi!;
    expect(api.state.goblinVersion, 3);
    expect(peopleGoblinUsesLeft, 2);
    await fight.roll();
    await fight.confirm();
    // Back to the first version; the climb keeps the count.
    expect(api.state.goblinVersion, 1);
    expect(takePeopleGoblinUses(), 0);
    expect(peopleGoblinUsesLeft, isNull);
    await fight.end();
  });
}
