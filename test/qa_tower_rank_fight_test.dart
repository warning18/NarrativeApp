// QA guard (rules 33, 2.10.530): the number a skill's card promises at a rank
// is the number the fight deals. The rank floor works out a rank from the
// hero's own damage: the card knew it, the fight had to be told. Every rank
// of skills whose ranks were empty before is struck on the real fight screen,
// and the health the foe loses is the card's number (skillPowerAt, with the
// climb's hero), one more at least than the rank before.
import 'dart:async' show unawaited;

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';

import 'dec_fight_harness.dart';
import 'skill_fight_harness.dart' show gamedata;
import 'support/tower_screens_152.dart' show climb152, data152;

void main() {
  // One rank step each that gave nothing before, on a hero of 4 damage.
  for (final (calling, id) in [
    ('warrior', 'warrior_shield_bash'),
    ('warrior', 'human_diplomacy'),
    ('mage', 'elf_arcane_focus'),
    ('ranger', 'elf_keen_eye'),
  ]) {
    testWidgets('$id: each rank deals what its card says', (tester) async {
      final skill = gamedata('skills.json')[id] as Map<String, dynamic>;
      final said = <int>[], dealt = <int>[];
      for (var rank = 0; rank <= maxSkillTier; rank++) {
        rootBundle.clear();
        final fight = await enterDecFight(tester,
            professionId: calling,
            faces: [
              {
                'faceName': id,
                'type': 'Skill',
                'value': 2,
                'linkedSkillID': id
              },
            ],
            foes: [
              sturdyFoe({
                'damage': 1,
                'weakTo': <String>[],
                'resists': <String>[],
              }),
            ],
            session: {
              'baseDamage': 4,
              'unlockedSkillIds': [id],
              'skillTiers': {id: rank},
            },
            modifiers: const EncounterModifiers(
                tower: true,
                calmOpening: true,
                towerFloor: 20,
                towerWardRanks: true,
                towerRankFloor: true,
                forcedGoal: FightGoal.slay));
        final hits = <FightHitEvent>[];
        final heard =
            fight.container.read(fightEventsProvider).hits.listen(hits.add);
        // A critical is luck: the first plain strike.
        FightHitEvent? plain;
        for (var round = 0; round < 6 && plain == null; round++) {
          hits.clear();
          await fight.roll();
          await fight.confirm();
          plain = hits
              .where(
                  (h) => h.kind == FightHitKind.strike && !h.crit && !h.dodged)
              .firstOrNull;
        }
        // (Not awaited: the test's clock does not run its future.)
        unawaited(heard.cancel());
        expect(plain, isNotNull, reason: 'rank $rank: no plain strike');
        dealt.add(plain!.amount);
        said.add(skillPowerAt(skill, rank,
                baseDamage: 4, wardRanks: true, rankFloor: true)!
            .value);
        await fight.end();
      }
      debugPrint('RANKS $id card $said fight $dealt');
      expect(dealt, said);
      for (var rank = 1; rank < said.length; rank++) {
        expect(said[rank], greaterThan(said[rank - 1]), reason: 'rank $rank');
      }
    }, timeout: const Timeout(Duration(minutes: 6)));
  }

  test('a climb begun now takes the rule into its fights', () {
    final run = climb152(3).copyWith(floor: 4);
    final floor = towerFloorOf(run, data152);
    final screen = towerFightScreen(
        run,
        floor,
        {
          for (final id in floor.enemyIds)
            id: data152.enemies[id] as Map<String, dynamic>,
        },
        data: data152);
    expect(run.rankFloor, isTrue);
    expect(screen.modifiers.towerRankFloor, isTrue);
  });
}
