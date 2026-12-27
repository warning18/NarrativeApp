// QA guard (issue #1606, the user's hand test of 12 December, fixed in
// v2.10.332): a skill card taken on floor 1 waits for its die face, and floor 2
// is an ambush taken straight into its fight. The face pick (or "Keep my die as
// it is") is applied and SAVED before the ambush's banner and fight: until it
// is made the placement page stays, no banner and no fight open, whatever the
// time; after it the saved run holds the placement, then the ambush plays.
// Core's tower_calm_first_test holds the engine's order; this plays the app.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/bundle.dart';
import 'support/fonts.dart';
import 'support/tower_guard_runs.dart';
import 'support/tower_screens_152.dart';

void main() {
  freshBundlePerTest();
  setUp(() {
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
  });

  /// Floor 2 (an ambush), the skill card of floor 1 waiting for its face.
  TowerRun waiting() {
    final skill = [
      for (final MapEntry(:key, :value) in guardData.skills.entries)
        if (value is Map &&
            key != 'heavy_attack' &&
            (value['manaCost'] as num? ?? 0) == 0)
          key,
    ].first;
    final base = guardClimb(9, events: 0, rules: 21).copyWith(skillFace: true);
    // Rules 21: floors 2 and 3 a forced ambush (none from rules 22).
    return base.copyWith(
      floor: 2,
      taken: {1: TowerReward(TowerRewardKind.skill, id: skill)},
    );
  }

  Future<TowerRun> saved(WidgetTester tester) async {
    final raw = await tester.runAsync(
      () async =>
          (await SharedPreferences.getInstance()).getString(towerRunPrefsKey),
    );
    return TowerRun.fromJson(jsonDecode(raw!) as Map<String, dynamic>);
  }

  for (final keep in [false, true]) {
    testWidgets(
      keep
          ? 'declined (Keep my die as it is): saved, then the ambush'
          : 'a face picked: saved, then the ambush',
      (tester) async {
        await tester.runAsync(loadAppFonts);
        final run = waiting();
        expect(towerPendingSkillOf(run, guardData), isNotNull);
        expect(towerAmbushFloor(run), isTrue);
        final rig = Rig152(tester, '/tmp/qa_pick_ambush', AppLanguage.en);
        await rig.boot(
          runPrefs152(run, arrival: true),
          size: const Size(412, 860),
        );
        await rig.openTower();
        // The page of the pick, and nothing of the ambush, for a long while.
        for (var i = 0; i < 80; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          expect(
            rig.has('tower_place_title'),
            isTrue,
            reason: 'the placement page left before the pick (frame $i)',
          );
          expect(
            rig.has('tower_ambush_banner'),
            isFalse,
            reason: 'the ambush banner came before the pick (frame $i)',
          );
          expect(
            find.byType(FightScreen).evaluate().isEmpty,
            isTrue,
            reason: 'the fight came before the pick (frame $i)',
          );
        }
        expect((await saved(tester)).skillPlaced, isEmpty);
        // The pick.
        final key = keep ? 'tower_place_keep' : 'tower_place_confirm';
        expect(rig.has(key), isTrue, reason: 'no $key button');
        await tester.ensureVisible(find.byKey(Key(key)));
        await tester.tap(find.byKey(Key(key)));
        await rig.settle(10);
        // Saved first.
        final after = await saved(tester);
        expect(
          after.skillPlaced,
          isNotEmpty,
          reason: 'the pick was not saved before the ambush',
        );
        expect(towerPendingSkillOf(after, guardData), isNull);
        // Then the ambush: its banner, its fight.
        var banner = false, fight = false;
        for (var i = 0; i < 80 && !fight; i++) {
          await tester.pump(const Duration(milliseconds: 100));
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 5)),
          );
          if (rig.has('tower_ambush_banner')) {
            banner = true;
            await tester.tap(find.byKey(const Key('tower_ambush_banner')));
          }
          fight = find.byType(FightScreen).evaluate().isNotEmpty;
        }
        expect(banner, isTrue, reason: 'no ambush banner after the pick');
        expect(fight, isTrue, reason: 'no fight after the pick');
      },
    );
  }
}
