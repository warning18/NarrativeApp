// The rogue's people skills (rules 39, people_core.dart; the user's yes of
// 31 December 2026 and 1 January 2027), on the peoples' one switch: Two
// Faces (night: 3 hits of 4 at random; day: the plain hit and the next blow
// taken halved), Stink Bomb (the plain hit, poison 2 / 3 / 5 on every foe,
// the goblin's explosion; the goblin rogue keeps Stoneskin known), the
// swell (the plain hit, every foe's next attack −30/45/60/75%), the word
// "No one will touch me" (kept losing 5 health or less, +3/+5/+7 on the next
// strike), the debt (the foe's announced blow back, 4 to 12, ×0.75 to ×1.5
// by the debt; 1 back a fight won).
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
  test('the rogue\'s five, on the peoples\' one switch', () {
    expect(peopleSkillFor('orc', 'rogue'), 'rogue_troll_faces');
    expect(peopleSkillFor('dwarf', 'rogue'), 'rogue_goblin_stink');
    expect(peopleCallingOfSkillId('rogue_troll_faces_day'), 'rogue');
  });

  test('the troll: three hits by night, the next blow taken halved by day', () {
    final p = PeopleFight(PeopleRule.troll, calling: 'rogue');
    p.openTurn();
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

  test('the naga\'s swell: every foe\'s next attack −30/45/60/75%', () {
    final p = PeopleFight(PeopleRule.naga, calling: 'rogue');
    p.openTurn();
    expect((p.swellWeakNow, p.swellHitNow), (30, 0));
    p.openTurn();
    p.openTurn();
    expect(p.swellWeakNow, 60);
    final cast = p.cast(foesStanding: 2, roll: () => 0.5);
    expect((cast.swellLevel, cast.swellHit), (3, 0));
    expect(p.swell, 1);
  });

  test('the human\'s word: kept losing 5 or less, its bonus on the next strike',
      () {
    PeopleFight promised() {
      final p = PeopleFight(PeopleRule.human, calling: 'rogue');
      p.openTurn();
      expect(p.makePromise(), isTrue);
      return p;
    }

    final kept = promised()..hurt(peopleUntouchedLoss);
    expect(kept.openTurn().vowCost, 0);
    expect(kept.lastVow!.kept, isTrue);
    expect(kept.takeWordBonus(0), 0);
    expect(kept.takeWordBonus(7), 3);
    expect(kept.takeWordBonus(7), 0);
    // A second kept in a row: +5.
    kept.makePromise();
    expect(kept.openTurn().vowCost, 0);
    expect(kept.takeWordBonus(7), 5);
    final broken = promised()..hurt(peopleUntouchedLoss + 1);
    expect(broken.openTurn().vowCost, peopleVowBroken);
    expect(broken.takeWordBonus(7), 0);
    expect(broken.wordStreak, 0);
  });

  test('the voidkin\'s debt: the foe\'s blow, 4 to 12, by the debt', () {
    expect(peopleMemoryBlow(attacks: true, damage: 8), 6);
    expect(peopleMemoryBlow(attacks: true, damage: 8, debt: 3), 8);
    expect(peopleMemoryBlow(attacks: true, damage: 8, debt: 9), 12);
    expect(peopleMemoryBlow(attacks: true, damage: 2), peopleMemoryMin);
    expect(
        peopleMemoryBlow(attacks: true, damage: 30, debt: 3), peopleMemoryMax);
    expect(peopleMemoryBlow(attacks: false, damage: 9, debt: 6), 5);
    final p = PeopleFight(PeopleRule.voidkin, calling: 'rogue');
    expect(p.cast(foesStanding: 2, roll: () => 0.5).debtBorrow, isTrue);
    expect(p.borrow(30), 3);
    expect(p.repayWon(), peopleDebtRepaidLight);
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
        'rogue_human_untouched',
        'rogue_voidkin_memory',
      ]) {
        expect(damage(id), 4, reason: id);
      }
      expect(damage('rogue_troll_faces'), 0);
      // The quicksand hits +2 (the user's call of 1 January 2027).
      expect(damage('rogue_naga_quicksand'), 6);
      for (final id in peopleSkillIds['rogue']!.values) {
        expect((data.skills[id] as Map)['restrictedProfessionID'], 'rogue');
      }
    });

    test('the goblin rogue keeps Stoneskin known, off the die; no other', () {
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

    test('the simulator plays every rogue rule', () {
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

      const want = {
        'orc': ['hitsDealt', 'halved'],
        'dwarf': ['poisoned'],
        'elf': ['cast'],
        'human': ['promise', 'vowKept'],
        'voidkin': ['memoryDealt'],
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

  testWidgets('the human on the screen: the promise judged as the turn opens',
      (tester) async {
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

  testWidgets('the voidkin on the screen: 3 borrowed and the stolen blow',
      (tester) async {
    final fight = await _enter(tester, 'voidkin', 'rogue_voidkin_memory');
    final health = fight.health;
    await fight.roll();
    await fight.confirm();
    expect(fight.health, lessThanOrEqualTo(health - peopleDebtStep));
    expect(peopleFightApi!.state.debt, 3);
    await fight.end();
  });
}
