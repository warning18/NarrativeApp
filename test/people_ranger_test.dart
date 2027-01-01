// The ranger's people skills (rules 39, people_core.dart; the manager's
// answers of 31 December 2026, the user's yes of 1 January 2027), on the
// peoples' one switch: the troll's volley and readied shot under the one
// sky, the goblin's 6 / 12 / 24, the naga's swell (roots on every foe),
// the human's word "It will be you" and the voidkin's debt (the arrow
// again next turn); every face lands the plain blow.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/carver_core.dart'
    show carverFaceStrikes;
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show debugPeopleStats;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';

import 'dec_fight_harness.dart';
import 'support/tower_data.dart';

const _peopleFace = {'faceName': 'People', 'type': 'Skill', 'value': 0};

Future<DecFight> _enter(WidgetTester tester, String race, String skill,
        {int foes = 2}) =>
    enterDecFight(tester,
        modifiers: const EncounterModifiers(
            tower: true, calmOpening: true, towerFloor: 20),
        professionId: 'ranger',
        // One face: it always lands.
        faces: const [
          _peopleFace
        ],
        foes: [
          for (var i = 0; i < foes; i++) sturdyFoe()
        ],
        session: {
          'raceId': race,
          'unlockedSkillIds': [skill],
          'diceSkillAssignments': {
            'dec_die': {'0': skill},
          },
        });

/// Every foe's health on the screen, in order.
List<int> _foeHealth(DecFight fight) => [
      for (final part in fight.container
          .read(fightSnapshotProvider)
          .read()!['foes']!
          .split(', '))
        int.parse(part.split(' ').last.split('/').first),
    ];

void main() {
  test('the ranger\'s five, on the peoples\' one switch', () {
    expect(peopleSkillFor('orc', 'warrior'), 'warrior_troll_rite');
    expect(peopleSkillFor('orc', 'ranger'), 'ranger_troll_volley');
    expect(peopleSkillFor('voidkin', 'ranger'), 'ranger_voidkin_shot');
    expect(peopleCallingOfSkillId('ranger_goblin_arrows_3'), 'ranger');
    expect(peopleCallingOfSkillId('warrior_troll_rite_day'), 'warrior');
    expect(peopleRuleOfSkillId('ranger_naga_roots'), PeopleRule.naga);
  });

  test('the troll: a volley by night, the next shot readied by day', () {
    final p = PeopleFight(PeopleRule.troll, calling: 'ranger');
    p.openTurn();
    p.turnSky();
    expect(p.cast(foesStanding: 2, roll: () => 0.5).volley, peopleVolley);
    expect(p.cast(foesStanding: 1, roll: () => 0.5).volley, peopleVolleyAlone);
    // The warrior's preparation is not the ranger's.
    expect(p.nightPrep, 0);
    p.turnSky();
    expect(p.cast(foesStanding: 2, roll: () => 0.5).volley, 0);
    expect(p.readied, isTrue);
    // Its own face's blow does not spend it: the next shot does.
    expect(p.takeReadied(4), isFalse);
    p.openTurn();
    // A blow that deals nothing keeps it; the next that lands spends it.
    expect(p.takeReadied(0), isFalse);
    expect(p.takeReadied(4), isTrue);
    expect(p.takeReadied(4), isFalse);
  });

  test('the naga\'s swell: roots 2/3/5/7 on every foe, held at 4', () {
    final p = PeopleFight(PeopleRule.naga, calling: 'ranger');
    p.openTurn();
    expect((p.swellHitNow, p.swellHoldsNow), (2, false));
    for (var i = 0; i < 3; i++) {
      p.openTurn();
    }
    expect((p.swellHitNow, p.swellHoldsNow), (7, true));
    // The level is the fight's to play (every foe): no warrior hit.
    final cast = p.cast(foesStanding: 2, roll: () => 0.5);
    expect((cast.swellLevel, cast.swellHit), (4, 0));
    expect(p.swell, 1);
    expect(peopleRangerSwellHits, [2, 3, 5, 7]);
  });

  test('the human\'s word: on the named foe, +3/+5/+7', () {
    PeopleFight promised() {
      final p = PeopleFight(PeopleRule.human, calling: 'ranger');
      p.openTurn();
      expect(p.makePromise(), isTrue);
      p.vowTarget = 'a';
      p.openTurn();
      return p;
    }

    // On the named foe: kept, +3.
    final kept = promised().judgeVow(strikes: true)!;
    expect((kept.kept, kept.bonus), (true, 3));
    // Another foe struck: broken.
    final other = promised().judgeVow(strikes: true, onTarget: false)!;
    expect((other.kept, other.cost), (false, peopleVowBroken));
    // The foe fell: kept.
    final gone =
        promised().judgeVow(strikes: true, targetGone: true, onTarget: false)!;
    expect(gone.kept, isTrue);
    // A stunned turn keeps the promise for the next.
    final p = PeopleFight(PeopleRule.human, calling: 'ranger');
    p.openTurn();
    p.makePromise();
    expect(p.openTurn(lost: true).vowWaits, isTrue);
  });

  test('the voidkin\'s debt: the arrow again 4/6/8/10, 1 back a fight won', () {
    final p = PeopleFight(PeopleRule.voidkin, calling: 'ranger');
    p.openTurn();
    expect(p.debtBlowNow, 4);
    expect(p.cast(foesStanding: 2, roll: () => 0.5).debtBorrow, isTrue);
    expect(p.takeStrikeAgain(), 4);
    expect(p.takeStrikeAgain(), 0);
    expect(p.borrow(30), 3);
    expect(p.debtBlowNow, 6);
    p.cast(foesStanding: 2, roll: () => 0.5);
    expect(p.takeStrikeAgain(), 6);
    expect(p.repayWon(), peopleDebtRepaidLight);
    expect(p.debt, 2);
    // The warrior's strikes once, pays 3 back.
    final w = PeopleFight(PeopleRule.voidkin)..debt = 6;
    expect(w.cast(foesStanding: 2, roll: () => 0.5).debtBlow, 11);
    expect(w.takeStrikeAgain(), 0);
    expect(w.repayWon(), peopleDebtRepaid);
  });

  group('the data', () {
    final data = towerDataFromAssets();

    test('the card numbers at a hero of 4 damage', () {
      int damage(String id) {
        final s = data.skills[id] as Map;
        return ((4 + (s['damageMod'] as num)) * (s['damageMultiplier'] as num))
            .round();
      }

      // 6 an arrow: 1, 2 then 4 arrows (the user's yes of 31 December 2026).
      expect(damage('ranger_goblin_arrows'), 6);
      expect(damage('ranger_goblin_arrows_2'), 12);
      expect(damage('ranger_goblin_arrows_3'), 24);
      expect(damage('ranger_voidkin_shot'), 5);
      // The troll's two sides, the naga's and the human's faces land the
      // plain blow.
      for (final id in [
        'ranger_troll_volley',
        'ranger_troll_volley_day',
        'ranger_naga_roots',
        'ranger_human_mark',
      ]) {
        expect(damage(id), 4, reason: id);
      }
      // Both troll sides strike (they carve Aim).
      expect(
          carverFaceStrikes('Skill',
              data.skills['ranger_troll_volley'] as Map<String, dynamic>),
          isTrue);
      expect(
          carverFaceStrikes('Skill',
              data.skills['ranger_troll_volley_day'] as Map<String, dynamic>),
          isTrue);
      for (final id in peopleSkillIds['ranger']!.values) {
        expect((data.skills[id] as Map)['restrictedProfessionID'], 'ranger');
      }
    });

    test('the simulator plays every ranger rule', () {
      void climbs(String race) {
        for (var seed = 1; seed <= 3; seed++) {
          playTowerRun(
              seed: seed,
              data: data,
              raceId: race,
              professionId: 'ranger',
              rules: 39,
              progress: towerAllUnlocked);
        }
      }

      const want = {
        'orc': ['volley', 'readiedShot', 'skyFish'],
        'dwarf': ['goblin3'],
        'elf': ['swellDealt'],
        'human': ['promise', 'vowKept'],
        'voidkin': ['again'],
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

  testWidgets('the troll on the screen: the volley strikes every foe',
      (tester) async {
    final fight = await _enter(tester, 'orc', 'ranger_troll_volley');
    final api = peopleFightApi!;
    expect(api.state.ranger, isTrue);
    expect(api.state.day, isTrue);
    final before = _foeHealth(fight);
    // The face lands: night, and the volley on both foes.
    await fight.roll();
    expect(api.state.night, isTrue);
    await fight.confirm();
    final after = _foeHealth(fight);
    expect(after[0], lessThan(before[0]));
    expect(after[1], lessThan(before[1]));
    // Next turn it lands again: day, the next shot readied.
    await fight.roll();
    expect(api.state.day, isTrue);
    await fight.confirm();
    expect(api.state.readied, isTrue);
    await fight.end();
  });

  testWidgets('the voidkin on the screen: 3 borrowed, the arrow again',
      (tester) async {
    final fight = await _enter(tester, 'voidkin', 'ranger_voidkin_shot');
    final health = fight.health;
    await fight.roll();
    await fight.confirm();
    // 3 borrowed (the foes' blows on top).
    expect(fight.health, lessThanOrEqualTo(health - peopleDebtStep));
    expect(peopleFightApi!.state.debt, 3);
    final before = _foeHealth(fight);
    // As the next turn opened the arrow struck again: nothing pending.
    expect(peopleFightApi!.state.strikeAgainPending, 0);
    await fight.roll();
    await fight.confirm();
    expect(_foeHealth(fight).first, lessThan(before.first));
    await fight.end();
  });

  testWidgets('the naga on the screen: the roots strike every foe',
      (tester) async {
    final fight = await _enter(tester, 'elf', 'ranger_naga_roots');
    final before = _foeHealth(fight);
    await fight.roll();
    await fight.confirm();
    final after = _foeHealth(fight);
    expect(after[0], lessThan(before[0]));
    expect(after[1], lessThan(before[1]));
    await fight.end();
  });
}
