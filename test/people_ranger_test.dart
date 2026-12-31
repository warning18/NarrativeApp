// The ranger's people skills (rules 39, people_core.dart; the manager's
// answers of 31 December 2026), behind their own switch (peopleRangerLive,
// off): the troll's volley and readied shot under the one sky, the
// goblin's 6 / 12 / 24, the naga's roots, the human's "It will be you" and the
// voidkin's shot that strikes again; the user's yes of 31 December 2026:
// the troll's two sides and the naga's face land the plain blow, the
// goblin 6 an arrow.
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
  tearDown(() => debugPeopleRanger = false);

  test('the switch: off, the ranger keeps its technique', () {
    expect(peopleRangerLive, isFalse);
    expect(peopleSkillFor('orc', 'ranger'), isNull);
    expect(peopleSkillFor('orc', 'warrior'), 'warrior_troll_rite');
    debugPeopleRanger = true;
    expect(peopleSkillFor('orc', 'ranger'), 'ranger_troll_volley');
    expect(peopleSkillFor('voidkin', 'ranger'), 'ranger_voidkin_shot');
    expect(peopleCallingOfSkillId('ranger_goblin_arrows_3'), 'ranger');
    expect(peopleCallingOfSkillId('warrior_troll_rite_day'), 'warrior');
    expect(peopleRuleOfSkillId('ranger_naga_roots'), PeopleRule.naga);
  });

  test('the troll: a volley by night, the next shot readied by day', () {
    final p = PeopleFight(PeopleRule.troll, calling: 'ranger');
    p.openTurn(foesStanding: 2);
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
    p.openTurn(foesStanding: 2);
    // A blow that deals nothing keeps it; the next that lands spends it.
    expect(p.takeReadied(0), isFalse);
    expect(p.takeReadied(4), isTrue);
    expect(p.takeReadied(4), isFalse);
  });

  test('the naga\'s roots: 5 each, 8 on a foe alone', () {
    expect(peopleRootsOn(3), peopleRootsHit);
    expect(peopleRootsOn(1), peopleRootsAlone);
    final p = PeopleFight(PeopleRule.naga, calling: 'ranger');
    p.openTurn(foesStanding: 2);
    p.cast(foesStanding: 2, roll: () => 0.5);
    expect(p.openTurn(foesStanding: 2).wave, isTrue);
  });

  test('the human: the vow on one foe, the blow again as its bonus', () {
    PeopleFight vowed() {
      final p = PeopleFight(PeopleRule.human, calling: 'ranger');
      p.openTurn(foesStanding: 2);
      p.cast(foesStanding: 2, roll: () => 0.5);
      p.vowTarget = 'a';
      p.openTurn(foesStanding: 2);
      return p;
    }

    // On the foe vowed: kept, the blow again.
    final kept = vowed().judgeVow(strikes: true, blow: 6)!;
    expect((kept.kept, kept.bonus), (true, 6));
    // Another foe struck: broken.
    final other = vowed().judgeVow(strikes: true, onTarget: false, blow: 6)!;
    expect((other.kept, other.cost), (false, peopleVowBroken));
    // The foe fell: kept, the blow again on whoever it struck.
    final gone =
        vowed().judgeVow(strikes: true, targetGone: true, onTarget: false)!;
    expect(gone.kept, isTrue);
    // A stunned turn keeps the vow for the next.
    final p = PeopleFight(PeopleRule.human, calling: 'ranger');
    p.openTurn(foesStanding: 2);
    p.cast(foesStanding: 2, roll: () => 0.5);
    expect(p.openTurn(foesStanding: 2, lost: true).vowWaits, isTrue);
  });

  test('the voidkin: the price, and the shot again as the turn opens', () {
    final p = PeopleFight(PeopleRule.voidkin, calling: 'ranger');
    p.openTurn(foesStanding: 2);
    expect(p.cast(foesStanding: 2, roll: () => 0.5, blow: 5).cost,
        peopleVoidkinCost);
    expect(p.takeStrikeAgain(), 5);
    expect(p.takeStrikeAgain(), 0);
    // The warrior's strikes once.
    final w = PeopleFight(PeopleRule.voidkin);
    w.cast(foesStanding: 2, roll: () => 0.5, blow: 9);
    expect(w.takeStrikeAgain(), 0);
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
      // The troll's two sides and the naga's face land the plain blow (the
      // same yes); the human's vow deals nothing now.
      for (final id in [
        'ranger_troll_volley',
        'ranger_troll_volley_day',
        'ranger_naga_roots',
      ]) {
        expect(damage(id), 4, reason: id);
      }
      expect(damage('ranger_human_mark'), 0);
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

    test('the simulator plays every ranger rule, and none with it off', () {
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

      debugPeopleStats.clear();
      climbs('orc');
      expect(debugPeopleStats, isEmpty);
      debugPeopleRanger = true;
      const want = {
        'orc': ['volley', 'readiedShot', 'skyFish'],
        'dwarf': ['goblin3'],
        'elf': ['roots'],
        'human': ['vowKept'],
        'voidkin': ['paid', 'again'],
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
    debugPeopleRanger = true;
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

  testWidgets('the voidkin on the screen: the shot strikes again',
      (tester) async {
    debugPeopleRanger = true;
    final fight = await _enter(tester, 'voidkin', 'ranger_voidkin_shot');
    final health = fight.health;
    await fight.roll();
    await fight.confirm();
    // The price paid (the foes' blows on top).
    expect(fight.health, lessThanOrEqualTo(health - peopleVoidkinCost));
    final before = _foeHealth(fight);
    // As the next turn opened the shot struck again: nothing pending.
    expect(peopleFightApi!.state.strikeAgainPending, 0);
    await fight.roll();
    await fight.confirm();
    expect(_foeHealth(fight).first, lessThan(before.first));
    await fight.end();
  });
}
