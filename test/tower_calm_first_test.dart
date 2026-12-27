// The climb's first fight a plain one, an ambush straight into its fight
// (tower_calm_first.dart, the user's feedback of 5 December 2026): off by
// default, saved with the climb.
import 'dart:convert';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_calm_first.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show TowerRewardKind, towerTop;
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
  towerPinRulesOff();
  final data = towerDataFromAssets();
  tearDown(() {
    towerCalmFirstOverride = false;
    towerSkillFaceOverride = null;
  });
  // Rules 21: the calm first fight beside the forced ambushes of floors 2
  // and 3 (rules 22 has none, tower_rules22_test.dart).
  TowerRun start(int seed, {bool calm = true}) => towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        rules: 21,
        data: data,
      ).copyWith(calmFirst: calm);

  test('off by default; saved with the climb', () {
    expect(towerCalmFirstOn, isFalse);
    expect(
      towerStart(
        seed: 1,
        raceId: 'human',
        professionId: 'mage',
        data: data,
      ).calmFirst,
      isFalse,
    );
    final run = start(1);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>,
    );
    expect(back.calmFirst, isTrue);
  });

  test(
    'floor 1 is plain: no ambush, Elite, affix, condition, anomaly or event',
    () {
      var events = 0, anomalies = 0, elites = 0;
      for (var seed = 1; seed <= 300; seed++) {
        final off = start(seed, calm: false);
        final run = start(seed);
        final floor = towerFloorOf(run, data);
        expect(floor.calm, isTrue);
        expect(floor.ambush, isFalse);
        expect(floor.elite, isFalse);
        expect(floor.affixes, isEmpty);
        final modifiers = floor.modifiersFor(run.professionId);
        expect(modifiers.calmOpening, isTrue);
        expect(modifiers.forcedCondition, isNot(BattlefieldCondition.ambush));
        expect(towerFightWeatherOf(run, floor)?.anomaly, isNull);
        expect(towerEventKindOf(run), isNull);
        // Off: as before.
        expect(towerFloorOf(off, data).ambush, isTrue);
        if (towerEventKindOf(off) != null) events++;
        // Rules 30's skies: rules 31 rolls no anomaly on an ordinary floor.
        if (towerFightWeatherFor(off.seed, 1, rules: 30).anomaly != null) {
          anomalies++;
        }
        // The fight's own roll: never an Elite or an affix.
        towerBotFight(
          run: run,
          floor: floor,
          hero: towerHeroOf(run, data),
          data: data,
          random: Random(seed),
          onRolled: (elite, affixes) {
            if (elite) elites++;
            expect(affixes.every((a) => a.isEmpty), isTrue);
          },
        );
      }
      expect(elites, 0);
      // The seeds do draw events and anomalies on floor 1 with the trial off.
      expect(events, greaterThan(0));
      expect(anomalies, greaterThan(0));
    },
  );

  test('an ambush floor: no choice event, the fight at once', () {
    var choices = 0, tests = 0;
    for (var seed = 1; seed <= 400; seed++) {
      for (final f in [2, 3]) {
        final off = start(seed, calm: false).copyWith(floor: f);
        final run = start(seed).copyWith(floor: f);
        expect(towerFloorOf(run, data).ambush, isTrue);
        final kind = towerEventKindOf(run);
        expect(kind, isNot(TowerEventKind.parley));
        expect(kind, isNot(TowerEventKind.shortcut));
        if (towerEventKindOf(off)
            case TowerEventKind.parley || TowerEventKind.shortcut) {
          choices++;
        }
        if (kind == TowerEventKind.test || kind == TowerEventKind.rival) {
          tests++;
        }
        expect(towerLandingStepOf(run, data), TowerLandingStep.fight);
      }
    }
    expect(choices, greaterThan(0));
    expect(tests, greaterThan(0));
  });

  test('the parleys and shortcuts dropped come back on floor 4 or later', () {
    int count(TowerRun run, TowerEventKind kind, {int from = 1}) => [
          for (var f = from; f < towerTop; f++)
            if (towerEventKindOf(run.copyWith(floor: f)) == kind) f,
        ].length;
    var moved = 0, kept = 0, all = 0;
    for (var seed = 1; seed <= 400; seed++) {
      final off = start(seed, calm: false);
      final on = start(seed);
      for (final kind in [TowerEventKind.parley, TowerEventKind.shortcut]) {
        // Never more; fewer only when no floor above has room (a door
        // climb's forks keep their own events; a shortcut needs its skip).
        expect(
          count(on, kind),
          lessThanOrEqualTo(count(off, kind)),
          reason: 'seed $seed $kind',
        );
        all += count(off, kind);
        kept += count(on, kind);
        moved += count(on, kind, from: 4) - count(off, kind, from: 4);
      }
      for (final MapEntry(key: f, value: kind) in towerCalmMovedOf(
        on,
      ).entries) {
        expect(f, greaterThanOrEqualTo(4));
        expect(towerEventKindOf(on.copyWith(floor: f)), kind);
      }
      // Nothing else moves.
      for (final kind in [TowerEventKind.rival, TowerEventKind.test]) {
        expect(count(on, kind, from: 4), count(off, kind, from: 4));
      }
    }
    expect(moved, greaterThan(0));
    expect(kept / all, greaterThan(.95));
  });

  test(
      'a new skill waiting is placed before the ambush\'s fight (v2.10.332, '
      'the user\'s hand test)', () {
    towerSkillFaceOverride = true;
    final skill = [
      for (final MapEntry(:key, :value) in data.skills.entries)
        if (value is Map &&
            key != 'heavy_attack' &&
            (value['manaCost'] as num? ?? 0) == 0)
          key,
    ].first;
    final base = start(9).copyWith(skillFace: true);
    TowerRun on(int f) => base.copyWith(
          floor: f,
          taken: {1: TowerReward(TowerRewardKind.skill, id: skill)},
        );
    // Floor 2 is an ambush taken straight into its fight; the skill card
    // taken on floor 1 waits for its face: the face first.
    expect(towerStraightAmbush(on(2)), isTrue);
    expect(towerPendingSkillOf(on(2), data), skill);
    expect(towerLandingStepOf(on(2), data), TowerLandingStep.placeSkill);
    // Placed on a face: saved on the run, then the ambush's fight.
    final face = towerSkillFacesOf(
      on(2),
      data,
    ).firstWhere((f) => !f.locked && f.skillId != skill).index;
    final placed = towerPlaceSkill(on(2), data, face);
    expect(placed.skillPlaced, isNotEmpty);
    expect(towerHeroOf(placed, data).diceSkillAssignments['$face'], skill);
    expect(towerPendingSkillOf(placed, data), isNull);
    expect(towerLandingStepOf(placed, data), TowerLandingStep.fight);
    // Declined ("keep my die as it is"): saved too, then the fight.
    final declined = towerPlaceSkill(on(2), data, towerSkillKeptOff);
    expect(declined.skillPlaced, isNotEmpty);
    expect(towerLandingStepOf(declined, data), TowerLandingStep.fight);
    // The bot does the same: its face before the ambush's first round.
    expect(towerPendingSkillOf(towerBotPlaceSkills(on(2), data), data), isNull);
  });

  test('the bot climbs with it', () {
    towerCalmFirstOverride = true;
    final run = playTowerRun(seed: 7, data: data);
    expect(run.calmFirst, isTrue);
    expect(run.floorReached, greaterThanOrEqualTo(1));
  });

  test('the words', () {
    for (final key in [
      'tower_calm_first_setting_title',
      'tower_calm_first_setting_desc',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });
}
