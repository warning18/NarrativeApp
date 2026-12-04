// Calling mastery (tower_mastery.dart; the user's go of 4 December 2026):
// points earned by every climb, saved with the record whatever the switch,
// ranks, rank 2's sidegrade die, and an old save's seeding. The clans'
// favour is counted alongside (no effect yet).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_mastery.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/combat_settings_provider.dart';
import 'package:narrative_data_app/screens/settings_screen.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start(String calling, {int points = 0}) => towerStart(
      seed: 3,
      raceId: 'human',
      professionId: calling,
      masteryPoints: points,
      data: data);

  tearDown(() => towerMasteryOverride = null);

  test('on since v2.10.162; the points of a climb', () {
    expect(towerMasteryOn, isTrue);
    final run = start('warrior');
    expect(run.mastery, isTrue);
    // No points yet: no die.
    expect(run.masteryDie, isEmpty);
    // Going on: nothing yet.
    expect(towerMasteryPointsOf(run), 0);
    // Dead on floor 13 (12 cleared): 12 floors, the Warden of 5, the boss
    // of 10.
    final dead = run.copyWith(floor: 13, status: TowerStatus.dead);
    expect(towerMasteryPointsOf(dead), 12 + 2 + 5);
    // The top won: 30 floors, three Wardens, two bosses, the top.
    final won = run.copyWith(floor: towerTop, status: TowerStatus.won);
    expect(towerMasteryPointsOf(won), 30 + 3 * 2 + 2 * 5 + 10);
    // Heat 2: each boss beaten (10, 20, the top) +2.
    final hot = towerStart(
            seed: 3,
            raceId: 'human',
            professionId: 'warrior',
            heat: 2,
            data: data)
        .copyWith(floor: towerTop, status: TowerStatus.won);
    expect(towerMasteryPointsOf(hot), towerMasteryPointsOf(won) + 3 * 2);
  });

  test('ranks and the points to the next', () {
    expect(towerMasteryRankOf(0), 0);
    expect(towerMasteryRankOf(24), 0);
    expect(towerMasteryRankOf(25), 1);
    expect(towerMasteryRankOf(75), 2);
    expect(towerMasteryRankOf(499), 4);
    expect(towerMasteryRankOf(9999), 5);
    expect(towerMasteryToNextOf(20), 5);
    expect(towerMasteryToNextOf(500), isNull);
  });

  test('the record counts the points, switch on or off, and saves them', () {
    final dead = start('mage').copyWith(floor: 13, status: TowerStatus.dead);
    final after = const TowerProgress().afterRun(dead).afterRun(dead);
    expect(after.masteryOf('mage'), 2 * 19);
    expect(after.masteryOf('warrior'), 0);
    final back = TowerProgress.fromJson(
        jsonDecode(jsonEncode(after.toJson())) as Map<String, dynamic>);
    expect(back.mastery, {'mage': 38});
    // A climb going on adds nothing.
    expect(const TowerProgress().afterRun(start('mage')).mastery, isEmpty);
  });

  test('an old save: a calling that has won starts at rank 2', () {
    final old = TowerProgress.fromJson(const {
      'marks': 3,
      'heatWonBy': {'mage': 0, 'rogue': 2},
    });
    expect(old.mastery, {
      'mage': towerMasteryOldWinPoints,
      'rogue': towerMasteryOldWinPoints,
    });
    expect(towerMasteryRankOf(old.masteryOf('mage')), towerMasteryDieRank);
    // A save from before Heat with a win: every open calling won.
    final older = TowerProgress.fromJson(const {'wins': 1});
    expect(older.masteryOf('warrior'), towerMasteryOldWinPoints);
    // No win: nothing.
    expect(TowerProgress.fromJson(const {'marks': 3}).mastery, isEmpty);
    // Once saved with mastery, never seeded again.
    final saved = TowerProgress.fromJson(
        jsonDecode(jsonEncode(old.toJson())) as Map<String, dynamic>);
    expect(saved.mastery, old.mastery);
    final read = TowerProgress.fromJson({
      ...old.toJson(),
      'mastery': {'mage': 10},
    });
    expect(read.mastery, {'mage': 10});
  });

  test('the sidegrade dice: six faces, the same total, named', () {
    for (final MapEntry(key: calling, value: spec)
        in towerMasteryDice.entries) {
      final faces = data.facesOf(spec.id);
      final base = data.facesOf(spec.base);
      expect(faces, hasLength(6), reason: spec.id);
      num total(List<Map<String, dynamic>> f) =>
          f.fold<num>(0, (sum, face) => sum + ((face['value'] as num?) ?? 0));
      expect(total(faces), total(base), reason: spec.id);
      // One face changed: the multiset of names differs from the base's.
      final names = [for (final f in faces) f['faceName']]..sort();
      final baseNames = [for (final f in base) f['faceName']]..sort();
      expect(names, isNot(baseNames), reason: spec.id);
      expect(dieDisplayName(spec.id), trFor(AppLanguage.en, spec.nameKey));
      expect(dieDisplayName(spec.id, language: AppLanguage.fr),
          trFor(AppLanguage.fr, spec.nameKey));
      expect(dieDisplayName(spec.id), isNot(spec.nameKey));
      expect(hasStringKey(spec.lineKey), isTrue, reason: spec.lineKey);
      // Earned, never drawn as a reward.
      expect(towerExcludedDice, contains(spec.id));
      expect(
          towerStart(
                  seed: 1, raceId: 'human', professionId: calling, data: data)
              .dieChoice,
          isNot(spec.id));
    }
  });

  test('rank 2 opens the die: in the bag from the start, replayed', () {
    expect(towerMasteryDieFor('warrior', 75, on: false), isEmpty);
    expect(towerMasteryDieFor('warrior', 74), isEmpty);
    expect(towerMasteryDieFor('warrior', 75), 'warrior_mastery_die');
    towerMasteryOverride = true;
    final run = start('warrior', points: 80);
    expect(run.mastery, isTrue);
    expect(run.masteryDie, 'warrior_mastery_die');
    final hero = towerHeroOf(run, data);
    expect(hero.ownedDice.keys, contains('warrior_mastery_die'));
    // The calling's own die still in play.
    expect(hero.diceId, isNot('warrior_mastery_die'));
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
    expect(back.masteryDie, run.masteryDie);
    expect(towerHeroOf(back, data).ownedDice.keys,
        contains('warrior_mastery_die'));
    // Under rank 2: none.
    expect(start('warrior', points: 30).masteryDie, isEmpty);
    // A climb without the trial writes neither field.
    towerMasteryOverride = false;
    final plain = start('warrior').toJson();
    expect(plain.containsKey('mastery') || plain.containsKey('masteryDie'),
        isFalse);
  });

  test('the clans\' favour: sworn, gifts, bosses while sworn, the Tally-Clerk',
      () {
    final sworn = towerStart(
        seed: 3,
        raceId: 'human',
        professionId: 'warrior',
        clanId: 'mire',
        data: data);
    final dead = sworn.copyWith(
      floor: 13,
      status: TowerStatus.dead,
      taken: {
        ...sworn.taken,
        2: const TowerReward(TowerRewardKind.skill, id: 'x', clan: 'vigil'),
      },
      bargains: {7: 2},
    );
    expect(towerFavourOf(dead), {
      'mire': towerFavourSworn + towerFavourSwornPerBoss,
      'vigil': towerFavourPerGift,
      'dominion': towerFavourPerBargain,
    });
    expect(towerFavourOf(sworn), isEmpty);
    final after = const TowerProgress().afterRun(dead);
    expect(after.favour, towerFavourOf(dead));
    final back = TowerProgress.fromJson(
        jsonDecode(jsonEncode(after.toJson())) as Map<String, dynamic>);
    expect(back.favour, after.favour);
  });

  test('every rank title and the Settings words, in English and French', () {
    for (final calling in towerMasteryDice.keys) {
      for (var rank = 1; rank <= towerMasteryRanks.length; rank++) {
        final key = 'tower_mastery_title_${calling}_$rank';
        expect(hasStringKey(key), isTrue, reason: key);
        expect(trFor(AppLanguage.fr, key), isNot(key), reason: key);
      }
    }
    for (final key in [
      'tower_mastery_setting_title',
      'tower_mastery_setting_desc',
      'tower_mastery_rank_line',
      'tower_mastery_look_unlocked',
      for (final c in towerMasteryDice.keys) 'tower_mastery_epithet_$c',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });

  testWidgets('the Settings row turns the trial off', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('tower_mastery_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(towerMasteryProvider), isTrue);
    await tester.tap(row);
    await tester.pump();
    expect(container.read(towerMasteryProvider), isFalse);
  });
}
