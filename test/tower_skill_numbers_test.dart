// The shared skill numbers (tower_skill_numbers.dart, #1856): what a card
// says a skill does is what the fight does. Real Tower fights, one skill on
// the die, a hero in gear with abilities: the foe loses the damage given.
import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show SimCharacter;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';
import 'package:narrative_data_app/data/tower/tower_skill_numbers.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'skill_fight_harness.dart'
    show gamedata, pumpUntil, settle, shows, tapWhenEnabled;
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun climb(String calling) =>
      towerStart(seed: 3, raceId: 'human', professionId: calling, data: data);

  /// A hero of [calling] in gear that adds damage, one die of [faces].
  SimCharacter hero(String calling, List<Map<String, dynamic>> faces,
      {Map<String, int> tiers = const {}}) {
    final h = towerHeroOf(climb(calling), data)
      ..diceId = 'numbers_die'
      ..diceFaces = faces
      ..diceSkillAssignments = {}
      ..luck = 0
      ..perception = 0
      ..wisdom = 12
      ..strength = 14
      ..intelligence = 14;
    h.equippedBySlot
      ..clear()
      ..['weapon'] = 'sword_t2';
    h.skillTiers.addAll(tiers);
    return h;
  }

  Map<String, dynamic> skillFace(String id) => {
        'faceName': 'Test',
        'type': 'Skill',
        'value': 0,
        'linkedSkillID': id,
        'element': 'None',
      };

  /// What the first foe and the second lose to one round of [h]'s die.
  Future<(int, int)> played(WidgetTester tester, SimCharacter h) async {
    mockTts();
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({
      'combat_dice_speed': 'quad',
      'gamedb_dice': jsonEncode({
        ...gamedata('dice.json'),
        'numbers_die': {
          'diceName': 'numbers_die',
          'numberOfFaces': h.diceFaces.length,
          'faces': h.diceFaces,
        },
      }),
    });
    usePhone(tester, const Size(600, 1600));
    await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
        child: const MyApp()));
    await settle(tester);
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final session =
        towerSessionOf(climb(h.professionId), data, hero: h).toJson();
    await tester.runAsync(() => container
        .read(playerSessionProvider.notifier)
        .loadSession(PlayerSession.fromJson({
          ...session,
          'ownedDiceIds': ['numbers_die'],
          'equippedDiceId': 'numbers_die',
          'maxHealth': 400,
          'currentHealth': 400,
        })));
    final foe = {
      ...gamedata('enemies.json')['slum_thug'] as Map<String, dynamic>,
      'maxHealth': 900,
      'reaction': '',
      'weakness': 'None',
      'resistance': 'None',
      'armor': 0,
      'skillMoves': <dynamic>[],
    };
    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .push(MaterialPageRoute<bool>(
            builder: (_) => FightScreen(
                  enemyId: 'foe_0',
                  enemy: foe,
                  additionalEnemyIds: const ['foe_1'],
                  additionalEnemies: {'foe_1': foe},
                  modifiers: const EncounterModifiers(
                      tower: true, calmOpening: true, towerFloor: 20),
                )));
    await pumpUntil(tester, () => shows('Enter Battle'));
    await tester.tap(find.text('Enter Battle'));
    await settle(tester);
    await pumpUntil(tester, () => shows('Roll Dice'));
    List<int> foes() => [
          for (final m in RegExp(r'(\d+)/\d+').allMatches(
              container.read(fightSnapshotProvider).read()!['foes']!))
            int.parse(m[1]!),
        ];
    final before = foes();
    await tapWhenEnabled(tester, 'Roll Dice');
    await pumpUntil(tester, () => shows('Confirm'));
    await settle(tester);
    await tapWhenEnabled(tester, 'Confirm');
    await tester.pump();
    await pumpUntil(tester, () => foes()[0] < before[0]);
    final after = foes();
    await tester.pump(const Duration(seconds: 3));
    return (before[0] - after[0], before[1] - after[1]);
  }

  for (final (calling, id, tier) in [
    ('warrior', 'power_strike', 0),
    ('warrior', 'power_strike', 2),
    ('rogue', 'rogue_gale_cut', 1),
    ('warrior', 'rogue_gale_cut', 1),
    ('rogue', 'power_strike', 0),
    ('ranger', 'ranger_rain_of_arrows', 0),
  ]) {
    testWidgets('$id at tier $tier deals what its numbers say', (tester) async {
      final h = hero(calling, [skillFace(id)], tiers: {id: tier});
      final n = towerSkillNumbersOf(h, data, id)!;
      expect(n.tier, tier);
      expect(n.main!.kind, SkillPowerKind.damage);
      expect(
          n.damage,
          greaterThan(skillPowerAt(
                  data.skills[id] as Map<String, dynamic>, tier,
                  baseDamage: hero(calling, []).baseDamage)!
              .value),
          reason: 'the gear counts');
      expect(await played(tester, h), (n.damage, n.splash));
    });
  }

  testWidgets('a skill on an Attack face deals its lower number',
      (tester) async {
    final h = hero('warrior', [
      {'faceName': 'Slash', 'type': 'Attack', 'value': 1, 'element': 'None'},
    ])
      ..diceSkillAssignments = {'0': 'heavy_attack'}
      ..unlockedSkillIds.add('heavy_attack');
    final on = towerSkillNumbersOf(h, data, 'heavy_attack', face: 0)!;
    expect(on.damage,
        lessThan(towerSkillNumbersOf(h, data, 'heavy_attack')!.damage));
    expect((await played(tester, h)).$1, on.damage);
  });

  test('the cards: a new skill, a rank-up, a merge, a basic face', () {
    final run = climb('warrior');
    final h = towerHeroOf(run, data);
    TowerReward card(TowerRewardKind kind, String id) =>
        TowerReward(kind, id: id);
    final fresh = towerCardNumbersOf(
        run, data, card(TowerRewardKind.skill, 'power_strike'))!;
    expect(fresh.before, isNull);
    expect(fresh.after.damage, greaterThan(0));

    final rank = towerCardNumbersOf(
        run, data, card(TowerRewardKind.rankUp, 'power_strike'))!;
    expect(rank.after.tier, rank.before!.tier + 1);
    expect(rank.after.damage, greaterThan(rank.before!.damage));

    final strike = towerCardNumbersOf(
        run, data, card(TowerRewardKind.rankUp, 'basic_strike'))!;
    expect(strike.after.damage, strike.before!.damage + 1);
    final faces = [
      for (final f in h.diceFaces)
        if (f['type'] == 'Attack') (f['value'] as num).toInt(),
    ];
    expect(strike.before!.damage,
        h.casterDamage(data.items, 'None') + faces.reduce(max));

    expect(run.mergeRules, isTrue);
    final merge = towerCardNumbersOf(
        run, data, card(TowerRewardKind.fuse, 'venomous_ambush'))!;
    expect(merge.after.skillId, 'tower_venomous_ambush');
    expect(merge.after.statuses.single.type, StatusEffectType.poison);
    expect(merge.after.statuses.single.turns, greaterThan(0));

    expect(
        towerCardNumbersOf(run, data, card(TowerRewardKind.purse, '')), isNull);
  });

  test('ink, heals and shields count the hero\'s Wisdom, as the fight', () {
    final h = hero('mage', []);
    final base = data.skills['mage_channel']['manaGain'] as int;
    final channel = towerSkillNumbersOf(h, data, 'mage_channel')!;
    expect(channel.main!.kind, SkillPowerKind.mana);
    expect(channel.mana, base + 12 ~/ 2);
    final ward = towerSkillNumbersOf(h, data, 'mage_glacial_ward')!;
    expect(ward.main!.kind, SkillPowerKind.block);
    expect(ward.statuses.single.whenShieldStruck, isTrue);
    final dawn = towerSkillNumbersOf(h, data, 'cleric_second_dawn')!;
    expect(dawn.healsAll, isTrue);
    expect(dawn.heal, 4 + 12 ~/ 4);
  });

  test('every skill a hero can meet has numbers or an affliction', () {
    final h = hero('warrior', []);
    for (final MapEntry(:key, :value) in data.skills.entries) {
      if (value is! Map || value['enemyOnly'] == true) continue;
      if (value['basicFace'] != null) continue;
      final n = towerSkillNumbersOf(h, data, key);
      expect(n, isNotNull, reason: key);
    }
    expect(towerSkillNumbersOf(h, data, 'no_such_skill'), isNull);
  });

  test('which dice hold an Ink face', () {
    final ink = {for (final id in data.dice.keys) id: towerDieHasInk(data, id)};
    expect(ink.values.toSet(), {true, false});
  });
}
