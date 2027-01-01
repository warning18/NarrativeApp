// The cleric's and the mage's people skills (rules 39, people_core.dart;
// the user's yes of 1 January 2027), on the peoples' one switch:
// - the troll: the cleric's song heals 6 and hits by day, a fire hit that
//   burns by night; the mage's rite guards 4 with 2 ink by day, a fire hit
//   and the next spell +5 by night;
// - the goblin: the cleric's machine heals 3 / 5 / 8, the third may blow up
//   and heal everyone by 3, foes too; the mage's spark hits 3 / 5 / 8
//   (×1 / ×1.5 / ×2), the third may blow up on everyone and cost 2 ink;
// - the naga's swell: the cleric's heals 5 / 8 / 11 / 14, the mage's fills
//   1 / 1 / 2 / 2 ink;
// - the human's word: the cleric's kept by a guard, a heal or a spell (its
//   +3 / +5 / +7 on the guard or the heal); the mage's gives 1 ink, holds
//   two turns, kept by the first spell cast (+3 / +5 / +7 on that spell);
// - the voidkin's debt (3 back a fight won): the cleric's marks the foe,
//   which loses what the hero loses until the next turn, up to 6 / 9 / 12 /
//   15; the mage's next spell costs 2 / 3 / 3 / 4 ink less.
// The goblin, troll and voidkin cleric and the human mage keep their old
// technique known.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/fight_events.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show debugPeopleStats;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/tower_data.dart';

const _id = 'street_bandit';

Map<String, dynamic> _foe() => foe(_id, health: 400, also: {
      'weakTo': <String>[],
      'resists': <String>[],
      'damage': 1,
      'phases': <dynamic>[],
    });

void main() {
  group('the rules', () {
    test('the ten, on the peoples\' one switch', () {
      for (final calling in ['cleric', 'mage']) {
        for (final race in ['orc', 'dwarf', 'elf', 'human', 'voidkin']) {
          final id = peopleSkillFor(race, calling);
          expect(id, isNotNull, reason: '$calling $race');
          expect(peopleCallingOfSkillId(id!), calling);
        }
      }
    });

    test('the troll: the mage\'s night readies the next spell', () {
      final p = PeopleFight(PeopleRule.troll, calling: 'mage');
      p.openTurn();
      p.turnSky();
      expect(p.cast(roll: () => 0.5).night, isTrue);
      expect(p.spellBonusPending, peopleMageNightSpell);
      p.spellCast();
      expect(p.spellBonusPending, 0);
    });

    test('the goblin: the cleric\'s burst heals, the mage\'s costs ink', () {
      PeopleCast third(String calling) {
        final p = PeopleFight(PeopleRule.goblin, calling: calling);
        p.cast(roll: () => 0.9);
        p.cast(roll: () => 0.9);
        return p.cast(roll: () => 0.0);
      }

      final cleric = third('cleric');
      expect((cleric.healBurst, cleric.explosion), (peopleClericBurst, 0));
      final mage = third('mage');
      expect(mage.inkLoss, peopleMageBurstInk);
      expect(mage.explosion, peopleGoblinExplosion);
    });

    test('the naga: the swell\'s level for the heal and the ink', () {
      final p = PeopleFight(PeopleRule.naga, calling: 'cleric');
      p.openTurn();
      p.openTurn();
      final cast = p.cast(roll: () => 0.5);
      expect((cast.swellLevel, cast.swellHit), (2, 0));
      expect(peopleClericSwellHeals[cast.swellLevel - 1], 8);
    });

    test('the cleric\'s word: a guard, a heal or a spell keeps it', () {
      PeopleFight promised() {
        final p = PeopleFight(PeopleRule.human, calling: 'cleric');
        p.openTurn();
        expect(p.makePromise(), isTrue);
        p.openTurn();
        return p;
      }

      expect(promised().judgeVow(strikes: false, guards: true)!.kept, isTrue);
      expect(promised().judgeVow(strikes: false, heals: true)!.kept, isTrue);
      expect((promised()..spellCast()).judgeVow(strikes: true)!.kept, isTrue);
      final broken = promised().judgeVow(strikes: true)!;
      expect((broken.kept, broken.cost), (false, peopleVowBroken));
    });

    test('the mage\'s word: two turns, kept by the first spell', () {
      PeopleFight promised() {
        final p = PeopleFight(PeopleRule.human, calling: 'mage');
        p.openTurn();
        expect(p.makePromise(), isTrue);
        // Armed as the next turn opens: its +3 on the next spell.
        expect(p.openTurn().vowCost, 0);
        expect(p.spellBonusPending, peopleWordBonus.first);
        return p;
      }

      // A spell in the second turn keeps it.
      final kept = promised();
      expect(kept.openTurn().vowCost, 0);
      expect(kept.spellCast()!.bonus, peopleWordBonus.first);
      expect(kept.spellBonusPending, 0);
      expect(kept.wordStreak, 1);
      // Both turns without one: broken, its bonus taken back.
      final broken = promised();
      broken.openTurn();
      expect(broken.openTurn().vowCost, peopleVowBroken);
      expect(broken.spellBonusPending, 0);
      expect(broken.wordStreak, 0);
    });

    test('the voidkin: the wound\'s cap and the discount by the debt', () {
      final cleric = PeopleFight(PeopleRule.voidkin, calling: 'cleric');
      expect(cleric.cast(roll: () => 0.5).woundCap, peopleClericWoundCaps[0]);
      cleric.borrow(30);
      expect(cleric.cast(roll: () => 0.5).woundCap, peopleClericWoundCaps[1]);
      expect(cleric.repayWon(), peopleDebtRepaid);
      final mage = PeopleFight(PeopleRule.voidkin, calling: 'mage');
      mage.cast(roll: () => 0.5);
      expect(mage.spellDiscountPending, peopleMageDebtDiscounts[0]);
      mage.spellCast();
      expect(mage.spellDiscountPending, 0);
      expect(mage.repayWon(), 0);
    });
  });

  group('the data', () {
    final data = towerDataFromAssets();

    test('the final numbers', () {
      num n(String id, String key) => (data.skills[id] as Map)[key] as num;
      expect(n('cleric_troll_song_day', 'healAmount'), 6);
      // Burn 3 (the user's call of 1 January 2027).
      expect(n('cleric_troll_song', 'statusMagnitude'), 3);
      expect([
        for (final v in ['', '_2', '_3'])
          n('cleric_goblin_machine$v', 'healAmount')
      ], [
        3,
        5,
        8
      ]);
      expect([
        for (final v in ['', '_2', '_3'])
          (
            n('mage_goblin_spark$v', 'damageMod'),
            n('mage_goblin_spark$v', 'damageMultiplier')
          )
      ], [
        (3, 1.0),
        (5, 1.5),
        (8, 2.0)
      ]);
      expect(n('mage_troll_rite_day', 'blockAmount'), 4);
      expect(n('mage_troll_rite_day', 'manaGain'), 2);
      expect(n('mage_human_speak', 'manaGain'), 1);
      expect((
        n('cleric_voidkin_wound', 'damageMod'),
        n('cleric_voidkin_wound', 'damageMultiplier')
      ), (
        2,
        1.5
      ));
      for (final calling in ['cleric', 'mage']) {
        for (final id in peopleSkillIds[calling]!.values) {
          expect((data.skills[id] as Map)['restrictedProfessionID'], calling);
        }
      }
    });

    test('the old technique stays known for four of the ten', () {
      TowerRun climb(String race, String calling) => towerStart(
          seed: 3, raceId: race, professionId: calling, data: data, rules: 39);
      for (final (race, calling, keeps) in const [
        ('dwarf', 'cleric', true),
        ('orc', 'cleric', true),
        ('voidkin', 'cleric', true),
        ('human', 'mage', true),
        ('elf', 'cleric', false),
        ('human', 'cleric', false),
        ('orc', 'mage', false),
      ]) {
        final old = (data.races[race] as Map)['standardSkillID'] as String;
        final hero = towerHeroOf(climb(race, calling), data);
        expect(hero.unlockedSkillIds.contains(old), keeps,
            reason: '$calling $race');
        expect(hero.diceSkillAssignments.values, isNot(contains(old)));
        expect(hero.diceSkillAssignments.values,
            contains(peopleSkillFor(race, calling)));
      }
    });

    test('the simulator plays every cleric and mage rule', () {
      const want = {
        ('cleric', 'elf'): ['swellHealed'],
        ('cleric', 'human'): ['promise', 'vowKept'],
        ('cleric', 'voidkin'): ['woundDealt', 'debtRepaid'],
        ('mage', 'orc'): ['spellBonus'],
        ('mage', 'human'): ['promise', 'vowKept'],
      };
      for (final MapEntry(key: (calling, race), value: keys) in want.entries) {
        debugPeopleStats.clear();
        for (var seed = 1; seed <= 3; seed++) {
          playTowerRun(
              seed: seed,
              data: data,
              raceId: race,
              professionId: calling,
              rules: 39,
              progress: towerAllUnlocked);
        }
        for (final key in keys) {
          expect(debugPeopleStats[key] ?? 0, greaterThan(0),
              reason: '$calling $race $key');
        }
      }
    });
  });

  group('on the screen: the preview is what lands', () {
    final was = simpleFightPage;
    setUpAll(loadAppFonts);
    setUp(() {
      rootBundle.clear();
      InkSprites.reset();
      simpleFightPage = true;
    });
    tearDown(() => simpleFightPage = was);

    Future<void> close(WidgetTester tester) async {
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }

    // The hero's die holds the people face alone: it always lands. Half
    // health, so a heal shows.
    Future<Scene> open(
            WidgetTester tester, String calling, String race, String skill) =>
        openStill(
            tester,
            Still('people', (_) async {}, calling: calling, faces: [
              skillFace(skill)
            ], foes: [
              (_id, _foe())
            ], session: {
              'raceId': race,
              'maxHealth': 400,
              'currentHealth': 200,
              // A pool deep enough that the ink shows.
              if (calling == 'mage') 'wisdom': 20,
              'unlockedSkillIds': [skill],
              'diceSkillAssignments': {
                'qa_die': {'0': skill},
              },
            }),
            AppLanguage.en,
            '');

    FightFoePlate plate(WidgetTester tester) =>
        tester.widget<FightFoePlate>(find.byType(FightFoePlate).first);

    int health(Scene scene) => int.parse(scene.now['hero']!.split('/').first);
    int mana(Scene scene) => int.parse(scene.now['mana']!.split('/').first);

    /// One round: what the preview said (the foe's loss, the hero's heal,
    /// ink and own cost) and what landed (the foe's blows on the hero put
    /// back, so the hero's change is his face's alone).
    Future<
        ({
          int said,
          int lost,
          PeopleHeroPreview? hero,
          int healthMoved,
          int inkMoved,
          int foeHits,
          int struck,
        })> round(WidgetTester tester, Scene scene) async {
      await scene.roll();
      final said = max(plate(tester).preview, plate(tester).previewMax);
      final hero = peopleFightApi!.heroPreview();
      final (hp, ink, foeHp) = (health(scene), mana(scene), plate(tester).hp);
      final hitsBefore = scene.hits.length;
      await scene.confirm();
      await scene.until(() => scene.page.canRoll || scene.won != null);
      final foeHits = scene.hits
          .skip(hitsBefore)
          .where((h) => h.kind == FightHitKind.foeMove)
          .fold<int>(0, (a, h) => a + h.amount);
      // The hero's strike alone (a fire face's burn ticks on the foe's turn,
      // after it).
      final struck = scene.hits
          .skip(hitsBefore)
          .where((h) => h.kind == FightHitKind.strike)
          .fold<int>(0, (a, h) => a + h.amount);
      return (
        said: said,
        lost: foeHp - plate(tester).hp,
        hero: hero,
        healthMoved: health(scene) - hp + foeHits,
        inkMoved: mana(scene) - ink,
        foeHits: foeHits,
        struck: struck,
      );
    }

    testWidgets('the cleric troll: the day\'s heal of 6', (tester) async {
      final scene = await open(tester, 'cleric', 'orc', 'cleric_troll_song');
      // The first face turns the sky to night; the second back to day.
      final night = await round(tester, scene);
      expect(night.struck, night.said);
      final day = await round(tester, scene);
      expect(day.hero!.heal, 6);
      expect(day.healthMoved, day.hero!.heal);
      expect(day.struck, day.said);
      await close(tester);
    });

    testWidgets('the cleric goblin: the machine\'s heal of 3', (tester) async {
      final scene =
          await open(tester, 'cleric', 'dwarf', 'cleric_goblin_machine');
      final first = await round(tester, scene);
      expect(first.hero!.heal, 3);
      expect(first.healthMoved, 3);
      await close(tester);
    });

    testWidgets('the cleric naga: the swell\'s heal and the hit',
        (tester) async {
      final scene = await open(tester, 'cleric', 'elf', 'cleric_naga_balm');
      final first = await round(tester, scene);
      expect(first.hero!.heal, peopleClericSwellHeals.first);
      expect(first.healthMoved, first.hero!.heal);
      expect(first.lost, first.said);
      await close(tester);
    });

    testWidgets('the cleric human: a hit breaks the promise, its 2 told',
        (tester) async {
      final scene =
          await open(tester, 'cleric', 'human', 'cleric_human_protect');
      await round(tester, scene);
      // Armed now: the face's plain hit neither guards nor heals.
      final second = await round(tester, scene);
      expect(second.hero!.selfCost, peopleVowBroken);
      expect(second.healthMoved, -second.hero!.selfCost);
      expect(second.lost, second.said);
      await close(tester);
    });

    testWidgets('the cleric voidkin: 3 borrowed, the foe shares the wound',
        (tester) async {
      final scene =
          await open(tester, 'cleric', 'voidkin', 'cleric_voidkin_wound');
      final first = await round(tester, scene);
      expect(first.hero!.selfCost, peopleDebtStep);
      expect(first.healthMoved, -first.hero!.selfCost);
      // The face's blow, then what the foe took from the hero, up to 6.
      expect(first.lost,
          first.said + min(first.foeHits, peopleClericWoundCaps.first));
      await close(tester);
    });

    testWidgets('the mage troll: the night readies +5, the day\'s 2 ink',
        (tester) async {
      final scene = await open(tester, 'mage', 'orc', 'mage_troll_rite');
      final night = await round(tester, scene);
      expect(night.struck, night.said);
      expect(peopleFightApi!.state.spellBonusPending, peopleMageNightSpell);
      final day = await round(tester, scene);
      // 2, and the Wisdom's bonus on a skill's ink.
      expect(day.hero!.ink, greaterThan(2));
      expect(day.inkMoved, day.hero!.ink);
      await close(tester);
    });

    testWidgets('the mage goblin: the spark\'s hit', (tester) async {
      final scene = await open(tester, 'mage', 'dwarf', 'mage_goblin_spark');
      // Fire: the strike alone (its burn ticks on the foe's turn).
      final first = await round(tester, scene);
      expect(first.struck, first.said);
      final second = await round(tester, scene);
      expect(second.struck, second.said);
      await close(tester);
    });

    testWidgets('the mage naga: the swell\'s ink', (tester) async {
      final scene = await open(tester, 'mage', 'elf', 'mage_naga_tide');
      // The swell at its first level gives no ink (0, 1, 2, 3: the user's
      // call of 1 January 2027); risen a level as the next turn opens, 1.
      final first = await round(tester, scene);
      expect(first.hero!.ink, peopleMageSwellInk.first);
      expect(first.inkMoved, first.hero!.ink);
      expect(first.lost, first.said);
      final second = await round(tester, scene);
      expect(second.hero!.ink, peopleMageSwellInk[1]);
      expect(second.inkMoved, second.hero!.ink);
      expect(second.lost, second.said);
      await close(tester);
    });

    testWidgets('the mage human: 1 ink, the promise armed for the spell',
        (tester) async {
      final scene = await open(tester, 'mage', 'human', 'mage_human_speak');
      final first = await round(tester, scene);
      // 1, and the Wisdom's bonus on a skill's ink.
      expect(first.hero!.ink, greaterThan(1));
      expect(first.inkMoved, first.hero!.ink);
      expect(peopleFightApi!.state.promiseArmed, isTrue);
      expect(peopleFightApi!.state.spellBonusPending, peopleWordBonus.first);
      await close(tester);
    });

    testWidgets('the mage voidkin: 3 borrowed, the next spell cheaper',
        (tester) async {
      final scene = await open(tester, 'mage', 'voidkin', 'mage_voidkin_ink');
      final first = await round(tester, scene);
      expect(first.hero!.selfCost, peopleDebtStep);
      expect(first.healthMoved, -first.hero!.selfCost);
      expect(first.lost, first.said);
      expect(peopleFightApi!.state.spellDiscountPending,
          peopleMageDebtDiscounts.first);
      await close(tester);
    });
  });
}
