// Rules 39, the peoples' skills (2.10.565, the user's go of 31 December
// 2026; people_core.dart): behind towerPeopleSkillsLive (off). A climb or a
// descent begun on rules 39 has the warrior's people skill on its sixth
// face; the other callings, an older climb and the story keep the people's
// technique. The Trolls, Goblins and Nagas are named so on such a climb.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show debugPeopleStats;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_people_name.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart'
    show towerSkillInPool;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('the switch: off, live stays 38; the newest is 39', () {
    expect(towerPeopleSkillsLive, isFalse);
    expect(towerRulesLive, 38);
    expect(towerRulesMax, 39);
    expect(towerPeopleSkillsRules, 39);
  });

  TowerRun climb(String race, String calling, {int rules = 39}) => towerStart(
      seed: 3, raceId: race, professionId: calling, data: data, rules: rules);

  test('a climb and a descent begun on 39 carry it; before, and a save, keep',
      () {
    expect(climb('orc', 'warrior').peopleSkills, isTrue);
    expect(climb('orc', 'warrior', rules: 38).peopleSkills, isFalse);
    final descent = descentStart(
        seed: 3, raceId: 'orc', professionId: 'warrior', data: data, rules: 39);
    expect(descent.peopleSkills, isTrue);
    final saved = climb('orc', 'warrior');
    expect(TowerRun.fromJson(saved.toJson()).peopleSkills, isTrue);
    expect(
        TowerRun.fromJson(climb('orc', 'warrior', rules: 38).toJson())
            .peopleSkills,
        isFalse);
  });

  test('the warrior\'s sixth face: the people skill, for each people', () {
    const want = {
      'orc': 'warrior_troll_rite',
      'dwarf': 'warrior_goblin_hammer',
      'elf': 'warrior_naga_wave',
      'human': 'warrior_human_vow',
      'voidkin': 'warrior_voidkin_blow',
    };
    for (final MapEntry(key: race, value: skill) in want.entries) {
      final old = (data.races[race] as Map)['standardSkillID'] as String;
      final hero = towerHeroOf(climb(race, 'warrior'), data);
      expect(hero.diceSkillAssignments.values, contains(skill), reason: race);
      expect(hero.diceSkillAssignments.values, isNot(contains(old)));
      expect(hero.unlockedSkillIds, contains(skill));
      expect(hero.unlockedSkillIds, isNot(contains(old)));
      // On rules 38, the people's technique as before.
      final before = towerHeroOf(climb(race, 'warrior', rules: 38), data);
      expect(before.diceSkillAssignments.values, contains(old));
      expect(before.diceSkillAssignments.values, isNot(contains(skill)));
    }
  });

  test('every calling plays its people skill on 39', () {
    // The cleric and the mage last (1 January 2027); the troll cleric keeps
    // its technique known, off the die (people_cleric_mage_test.dart).
    for (final calling in ['mage', 'cleric']) {
      final hero = towerHeroOf(climb('orc', calling), data);
      expect(
          hero.diceSkillAssignments.values, isNot(contains('orc_berserk_rage')),
          reason: calling);
      expect(hero.diceSkillAssignments.values,
          contains(peopleSkillFor('orc', calling)),
          reason: calling);
    }
  });

  test('the people skills and their sides are never a card', () {
    for (final MapEntry(:key, :value) in data.skills.entries) {
      if (peopleBaseSkillId(key) == null) continue;
      expect(towerSkillOfferable(value as Map), isFalse, reason: key);
      expect(towerSkillRaisable(value), isFalse, reason: key);
    }
    final run = climb('orc', 'warrior');
    final view = towerHeroView(run, towerHeroOf(run, data));
    for (var step = 0; step < towerSkillRarities.length; step++) {
      expect(
          data.skills.entries.where((e) =>
              peopleBaseSkillId(e.key) != null &&
              towerSkillInPool(view, e.key, e.value, step)),
          isEmpty);
    }
  });

  test('the card numbers at a hero of 4 damage', () {
    int damage(String id) {
      final s = data.skills[id] as Map;
      return ((4 + (s['damageMod'] as num)) * (s['damageMultiplier'] as num))
          .round();
    }

    expect(damage('warrior_troll_rite'), 11);
    expect(damage('warrior_troll_rite_day'), 0);
    expect((data.skills['warrior_troll_rite_day'] as Map)['blockAmount'], 4);
    // The goblin's 8 / 12 / 19 (the user's yes of 31 December 2026).
    expect(damage('warrior_goblin_hammer'), 8);
    expect(damage('warrior_goblin_hammer_2'), 12);
    expect(damage('warrior_goblin_hammer_3'), 19);
    // The naga's draw hits at once (the user's yes of 31 December 2026).
    expect(damage('warrior_naga_wave'), 4);
    // The human's face strikes too, the voidkin's at +1 ×1.25 (the user's
    // yes of 1 January 2027).
    expect(damage('warrior_human_vow'), 4);
    expect(damage('warrior_voidkin_blow'), 6);
    expect((data.skills['warrior_voidkin_blow'] as Map)['pierces'], isTrue);
  });

  test('the Tower names of the peoples, on a climb of rules 39 only', () {
    String name(String id, bool on) =>
        towerPeopleNameIn(data.races, id, peopleSkills: on);
    expect(name('orc', true), 'Troll');
    expect(name('dwarf', true), 'Goblin');
    expect(name('elf', true), 'Naga');
    expect(name('human', true), 'Human');
    expect(name('voidkin', true), (data.races['voidkin'] as Map)['raceName']);
    expect(name('orc', false), 'Orc');
  });

  test('the simulator plays every people\'s rule for the warrior', () {
    const want = {
      'orc': 'night',
      'dwarf': 'goblin3',
      'elf': 'swellDealt',
      'human': 'promise',
      'voidkin': 'debtDealt',
    };
    for (final MapEntry(key: race, value: key) in want.entries) {
      debugPeopleStats.clear();
      for (var seed = 1; seed <= 3; seed++) {
        playTowerRun(
            seed: seed,
            data: data,
            raceId: race,
            professionId: 'warrior',
            rules: 39,
            progress: towerAllUnlocked);
      }
      expect(debugPeopleStats[key] ?? 0, greaterThan(0), reason: race);
    }
    // A climb before rules 39 plays no people rule.
    debugPeopleStats.clear();
    playTowerRun(
        seed: 1,
        data: data,
        raceId: 'orc',
        professionId: 'mage',
        rules: 38,
        progress: towerAllUnlocked);
    expect(debugPeopleStats, isEmpty);
  });

  // The goblin's hammer carries from fight to fight in a climb (the user's
  // yes of 31 December 2026): saved with the climb, back to 1 after 3.
  test('the goblin\'s count: saved with the climb, carried by the bot', () {
    final run = climb('dwarf', 'warrior').copyWith(goblinUses: 2);
    expect(TowerRun.fromJson(run.toJson()).goblinUses, 2);
    expect(
        climb('dwarf', 'warrior').toJson().containsKey('goblinUses'), isFalse);
    // A climb begun before rules 39 never counts.
    final before = playTowerRun(
        seed: 2,
        data: data,
        raceId: 'dwarf',
        professionId: 'warrior',
        rules: 38,
        progress: towerAllUnlocked);
    expect(before.goblinUses, 0);
    // The bot's climbs carry it: some end with a count other than 0.
    final counts = {
      for (var seed = 1; seed <= 6; seed++)
        playTowerRun(
                seed: seed,
                data: data,
                raceId: 'dwarf',
                professionId: 'warrior',
                rules: 39,
                progress: towerAllUnlocked)
            .goblinUses,
    };
    expect(counts.every((c) => c >= 0 && c < 3), isTrue);
    expect(counts.any((c) => c != 0), isTrue);
  });

  // The troll's sky carries from fight to fight in a climb (the user's yes
  // of 31 December 2026): saved with the climb; a climb, and an older save,
  // opens by day.
  test('the troll\'s sky: saved with the climb, carried by the bot', () {
    final run = climb('orc', 'warrior').copyWith(trollNight: true);
    expect(TowerRun.fromJson(run.toJson()).trollNight, isTrue);
    expect(climb('orc', 'warrior').toJson().containsKey('trollNight'), isFalse);
    expect(climb('orc', 'warrior').trollNight, isFalse);
    // A climb begun before rules 39 has no sky.
    final before = playTowerRun(
        seed: 2,
        data: data,
        raceId: 'orc',
        professionId: 'warrior',
        rules: 38,
        progress: towerAllUnlocked);
    expect(before.trollNight, isFalse);
    // The bot's climbs carry it: some end by night, some by day.
    final skies = {
      for (var seed = 1; seed <= 8; seed++)
        playTowerRun(
                seed: seed,
                data: data,
                raceId: 'orc',
                professionId: 'warrior',
                rules: 39,
                progress: towerAllUnlocked)
            .trollNight,
    };
    expect(skies, {true, false});
  });

  // The voidkin's debt carries from fight to fight in a climb (the user's
  // yes of 1 January 2027): saved with the climb; a climb opens with none.
  test('the voidkin\'s debt: saved with the climb, carried by the bot', () {
    final run = climb('voidkin', 'warrior').copyWith(voidkinDebt: 6);
    expect(TowerRun.fromJson(run.toJson()).voidkinDebt, 6);
    expect(climb('voidkin', 'warrior').toJson().containsKey('voidkinDebt'),
        isFalse);
    expect(climb('voidkin', 'warrior').voidkinDebt, 0);
    // The bot's climbs carry it: every debt within 0..9, some owing.
    final debts = {
      for (var seed = 1; seed <= 8; seed++)
        playTowerRun(
                seed: seed,
                data: data,
                raceId: 'voidkin',
                professionId: 'warrior',
                rules: 39,
                progress: towerAllUnlocked)
            .voidkinDebt,
    };
    expect(debts.every((d) => d >= 0 && d <= peopleDebtTop), isTrue);
    expect(debts.any((d) => d > 0), isTrue);
  });
}
