// The rogue's people skills (rules 39, people_core.dart; the user's yes of
// 31 December 2026), behind their own switch (peopleRogueLive, off): Two
// Faces (night: 3 hits of 4 at random; day: the plain hit and the next blow
// taken halved), Stink Bomb (the plain hit, poison 2 / 3 / 5 on every foe,
// the goblin's explosion; the goblin rogue keeps Stoneskin known), Quicksand
// (the plain hit, the marked foe's attack halved as the next turn opens),
// No one will touch me (the plain hit, the vow face guarding 4: no damage
// before your next turn and the next hit counts double), Stolen Memory (the
// plain hit and a flat blow as hard as the foe's announced move, 4 to 12).
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show debugPeopleStats;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'dec_fight_harness.dart';
import 'support/tower_data.dart';

const _peopleFace = {'faceName': 'People', 'type': 'Skill', 'value': 0};

Future<DecFight> _enter(WidgetTester tester, String race, String skill) =>
    enterDecFight(tester,
        modifiers: const EncounterModifiers(
            tower: true, calmOpening: true, towerFloor: 20),
        professionId: 'rogue',
        // One face: it always lands.
        faces: const [
          _peopleFace
        ],
        foes: [
          sturdyFoe(),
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
  tearDown(() => debugPeopleRogue = false);

  test('the switch: off, the rogue keeps its technique', () {
    expect(peopleRogueLive, isFalse);
    expect(peopleSkillFor('dwarf', 'rogue'), isNull);
    debugPeopleRogue = true;
    expect(peopleSkillFor('orc', 'rogue'), 'rogue_troll_faces');
    expect(peopleSkillFor('dwarf', 'rogue'), 'rogue_goblin_stink');
    expect(peopleCallingOfSkillId('rogue_troll_faces_day'), 'rogue');
  });

  test('the troll: three hits by night, the next blow taken halved by day', () {
    final p = PeopleFight(PeopleRule.troll, calling: 'rogue');
    p.openTurn(foesStanding: 2);
    p.turnSky();
    expect(p.cast(foesStanding: 2, roll: () => 0.5).hits, peopleTwoFacesHits);
    expect(p.halveNext, isFalse);
    p.turnSky();
    p.cast(foesStanding: 2, roll: () => 0.5);
    // Once.
    expect(p.takeHalve(), isTrue);
    expect(p.takeHalve(), isFalse);
  });

  test('the goblin: poison 2 / 3 / 5 by version', () {
    final p = PeopleFight(PeopleRule.goblin, calling: 'rogue');
    expect([
      for (var i = 0; i < 3; i++)
        p.cast(foesStanding: 2, roll: () => 0.9).poison
    ], peopleStinkPoison);
  });

  test('the human: the vow guards 4; untouched, the next hit counts double',
      () {
    PeopleFight vowed() {
      final p = PeopleFight(PeopleRule.human, calling: 'rogue');
      p.openTurn(foesStanding: 1);
      expect(
          p.cast(foesStanding: 1, roll: () => 0.5).guard, peopleUntouchedGuard);
      return p;
    }

    final kept = vowed();
    expect(kept.openTurn(foesStanding: 1).vowCost, 0);
    expect(kept.lastVow!.kept, isTrue);
    expect(kept.takeDouble(0), 0);
    expect(kept.takeDouble(7), 7);
    expect(kept.takeDouble(7), 0);
    final broken = vowed()..hurt(3);
    expect(broken.openTurn(foesStanding: 1).vowCost, peopleVowBroken);
    expect(broken.takeDouble(7), 0);
  });

  test('the voidkin: the foe\'s announced blow, 4 to 12', () {
    expect(peopleMemoryBlow(attacks: true, damage: 7), 7);
    expect(peopleMemoryBlow(attacks: true, damage: 2), peopleMemoryMin);
    expect(peopleMemoryBlow(attacks: true, damage: 30), peopleMemoryMax);
    expect(peopleMemoryBlow(attacks: false, damage: 9), peopleMemoryMin);
  });

  group('the data', () {
    final data = towerDataFromAssets();

    test('every face lands the plain hit but the troll\'s night side', () {
      int damage(String id) {
        final s = data.skills[id] as Map;
        return ((4 + (s['damageMod'] as num)) * (s['damageMultiplier'] as num))
            .round();
      }

      for (final id in [
        'rogue_troll_faces_day',
        'rogue_goblin_stink',
        'rogue_goblin_stink_2',
        'rogue_goblin_stink_3',
        'rogue_naga_quicksand',
        'rogue_human_untouched',
        'rogue_voidkin_memory',
      ]) {
        expect(damage(id), 4, reason: id);
      }
      expect(damage('rogue_troll_faces'), 0);
      for (final id in peopleSkillIds['rogue']!.values) {
        expect((data.skills[id] as Map)['restrictedProfessionID'], 'rogue');
      }
    });

    test('the goblin rogue keeps Stoneskin known, off the die; no other', () {
      debugPeopleRogue = true;
      TowerRun climb(String race) => towerStart(
          seed: 3, raceId: race, professionId: 'rogue', data: data, rules: 39);
      final goblin = towerHeroOf(climb('dwarf'), data);
      expect(goblin.unlockedSkillIds, contains('dwarf_stoneskin'));
      expect(goblin.diceSkillAssignments.values,
          isNot(contains('dwarf_stoneskin')));
      expect(
          goblin.diceSkillAssignments.values, contains('rogue_goblin_stink'));
      final troll = towerHeroOf(climb('orc'), data);
      expect(troll.unlockedSkillIds, isNot(contains('orc_berserk_rage')));
    });

    test('the simulator plays every rogue rule, and none with it off', () {
      void climbs(String race) {
        for (var seed = 1; seed <= 3; seed++) {
          playTowerRun(
              seed: seed,
              data: data,
              raceId: race,
              professionId: 'rogue',
              rules: 39,
              progress: towerAllUnlocked);
        }
      }

      debugPeopleStats.clear();
      climbs('elf');
      expect(debugPeopleStats, isEmpty);
      debugPeopleRogue = true;
      const want = {
        'orc': ['hitsDealt', 'halved'],
        'dwarf': ['poisoned'],
        'elf': ['quicksand'],
        'human': ['vow'],
        'voidkin': ['paid', 'memoryDealt'],
      };
      for (final MapEntry(key: race, value: keys) in want.entries) {
        debugPeopleStats.clear();
        climbs(race);
        for (final key in keys) {
          expect(debugPeopleStats[key] ?? 0, greaterThan(0),
              reason: '$race $key');
        }
      }
    });
  });

  testWidgets('the human on the screen: the vow face guards', (tester) async {
    debugPeopleRogue = true;
    final fight = await _enter(tester, 'human', 'rogue_human_untouched');
    final api = peopleFightApi!;
    expect(api.state.rogue, isTrue);
    await fight.roll();
    await fight.confirm();
    // Judged as the next turn opened: kept or broken, never pending.
    expect(api.state.vowPending, isFalse);
    expect(api.state.lastVow, isNotNull);
    await fight.end();
  });

  testWidgets('the voidkin on the screen: the price and the stolen blow',
      (tester) async {
    debugPeopleRogue = true;
    final fight = await _enter(tester, 'voidkin', 'rogue_voidkin_memory');
    final health = fight.health;
    await fight.roll();
    await fight.confirm();
    expect(fight.health, lessThanOrEqualTo(health - peopleVoidkinCost));
    await fight.end();
  });
}
