// Rules 39: what a people's power carries, over three fights in a row in the
// app, is what the simulator carries. The simulator opens each fight's
// people rule from the climb (tower_bot: run.goblinUses, run.trollNight,
// run.voidkinDebt) and hands back the rule's state as the fight ended
// (sim_fight_end), which towerAfterFight keeps. The app must do the same
// through its own path: the fight's modifiers from the climb, the fight
// screen's state as it ends, TowerFightSession.after (QA's blocker A, the
// manager's ask of 1 January 2027).
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/providers/tower_fight_session.dart';

import 'dec_fight_harness.dart';
import 'support/tower_data.dart';

const _peopleFace = {'faceName': 'People', 'type': 'Skill', 'value': 0};

typedef _Carried = ({int goblinUses, bool trollNight, int voidkinDebt});

_Carried _of(TowerRun run) => (
      goblinUses: run.goblinUses,
      trollNight: run.trollNight,
      voidkinDebt: run.voidkinDebt
    );

void main() {
  final data = towerDataFromAssets();

  for (final (race, calling, skill) in const [
    ('dwarf', 'warrior', 'warrior_goblin_hammer'),
    ('orc', 'warrior', 'warrior_troll_rite'),
    ('voidkin', 'cleric', 'cleric_voidkin_wound'),
  ]) {
    testWidgets('the $race $calling: three fights carry as the simulator',
        (tester) async {
      var run = towerStart(
          seed: 1,
          raceId: race,
          professionId: calling,
          rules: towerPeopleSkillsRules,
          data: data);
      for (var fightNo = 1; fightNo <= 3; fightNo++) {
        // The launcher's session: what an earlier fight left is not this
        // one's.
        final session = TowerFightSession(run, data);
        final fight = await enterDecFight(tester,
            professionId: calling,
            // The people face on every side: it lands each turn.
            faces: const [_peopleFace],
            // A foe that falls in a few blows, so the fight is won (the
            // goblin's in two: its count does not wrap back to the first).
            foes: [
              sturdyFoe({'maxHealth': race == 'dwarf' ? 14 : 24, 'damage': 2})
            ],
            modifiers: EncounterModifiers(
                tower: true,
                calmOpening: true,
                towerFloor: 5,
                // As the launcher and the simulator open it: from the climb.
                peopleGoblinUses: run.goblinUses,
                peopleTrollNight: run.trollNight,
                peopleVoidkinDebt: run.voidkinDebt),
            session: {
              'raceId': race,
              'unlockedSkillIds': [skill],
              'diceSkillAssignments': {
                'dec_die': {'0': skill},
              },
            });
        final state = peopleFightApi!.state;
        // Opened on what the climb carried (the simulator's _peopleSetup).
        expect((
          goblinUses: state.goblinUses,
          trollNight: state.skyNight,
          voidkinDebt: state.debt
        ), _of(run), reason: 'fight $fightNo opens');
        for (var r = 0; r < 30 && fight.won == null; r++) {
          await fight.roll();
          await fight.confirm();
        }
        await fight.end();
        expect(fight.won, isTrue, reason: 'fight $fightNo is won');
        // The rule's state as the fight ended: what the simulator hands back
        // for its people (sim_fight_end), the others as the climb had them.
        final ended = (
          goblinUses: state.rule == PeopleRule.goblin
              ? state.goblinUses
              : run.goblinUses,
          trollNight:
              state.rule == PeopleRule.troll ? state.skyNight : run.trollNight,
          voidkinDebt:
              state.rule == PeopleRule.voidkin ? state.debt : run.voidkinDebt,
        );
        final before = _of(run);
        final after = session.after(run, won: true);
        expect(_of(after), ended, reason: 'fight $fightNo carries');
        if (fightNo == 1 && calling == 'cleric') {
          // The cleric's won fight repays the whole debt (the user's call
          // of 1 January 2027): it comes back to 0.
          expect(after.voidkinDebt, 0, reason: 'the whole debt repaid');
        } else if (fightNo == 1) {
          expect(_of(after), isNot(before), reason: 'the first fight moved it');
        }
        // The floor's steps between two fights (the level-up, the pouch,
        // the card) keep these fields; the next fight is the climb's next
        // floor, as the bot and the floor page reach it.
        run = towerStart(
                seed: 1,
                raceId: race,
                professionId: calling,
                rules: towerPeopleSkillsRules,
                data: data)
            .copyWith(
                goblinUses: after.goblinUses,
                trollNight: after.trollNight,
                voidkinDebt: after.voidkinDebt);
      }
    });
  }
}
