// The Tower's rules 16, Heat à la carte (H2; the user's go of 3 December
// 2026): after a win at Heat 2 or more with any calling, a new climb may
// pick 2 or 3 of the five Heat rules instead of a ladder level, fixed for
// the whole climb. Each picked rule plays as its ladder level's; the marks
// are raised by the picked rules' weights; the record keeps the best floor
// and the wins per set of picks, and opens no ladder level. A climb begun
// on rules 15 or before keeps its ladder.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_fast_rounds.dart';
import 'package:narrative_data_app/data/tower/tower_heat_carte.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  const smokeAsh = {TowerHeatRule.smoke, TowerHeatRule.ash};
  final heat = towerCarteHeatOf(smokeAsh)!;

  test('rules 16 was live; 18 is now the newest', () {
    expect(towerRulesLive, 18);
    expect(towerRulesMax, 18);
    expect(towerCarteRules, 16);
  });

  test('picks: 2 or 3 rules, kept in the heat', () {
    expect(towerCarteHeatOf({TowerHeatRule.ash}), isNull);
    expect(towerCarteHeatOf({...TowerHeatRule.values.take(4)}), isNull);
    expect(heat, towerCarteBase + 2 + 16);
    expect(towerIsCarte(heat), isTrue);
    expect(towerCartePicksOf(heat), [TowerHeatRule.smoke, TowerHeatRule.ash]);
    expect(towerCarteKey(heat), 'smoke+ash');
    for (var ladder = 0; ladder <= towerHeatMax; ladder++) {
      expect(towerIsCarte(ladder), isFalse);
      expect(towerCartePicksOf(ladder), isEmpty);
      expect(towerHeatValid(ladder), isTrue);
    }
    expect(towerHeatValid(towerCarteBase + 1), isFalse, reason: 'one pick');
    expect(towerHeatValid(towerCarteBase + 31), isFalse, reason: 'five');
    expect(towerHeatValid(towerCarteBase + 64), isFalse, reason: 'no rule');
    expect(towerHeatKept(towerCarteBase + 1), 0);
    expect(towerHeatKept(9), towerHeatMax);
  });

  test('each picked rule plays as its ladder level, the others not', () {
    expect(towerHeatHas(heat, 2), isTrue);
    expect(towerHeatHas(heat, 5), isTrue);
    for (final level in [1, 3, 4]) {
      expect(towerHeatHas(heat, level), isFalse);
    }
    // Smoke: the peaks' affixes; Ash: the rival ripple and the rest door.
    expect(towerHeatAffixesOf(heat, TowerFloorKind.warden, floor: 5),
        towerHeatAffixesOf(2, TowerFloorKind.warden, floor: 5));
    expect(towerRivalStandingOf(heat), towerRivalStandingOf(5));
    expect(towerDoorRestShareOf(heat), towerDoorRestShareOf(5));
    // No Embers, Flame or Pyre.
    expect(towerHeatScaleOf(heat, 5), 1.0);
    expect(towerRecoveryShareOf(heat), towerRecoveryShareOf(0));
    expect(towerEliteChanceOf(heat, 15, .1), towerEliteChanceOf(0, 15, .1));
    expect(towerBoonFloorsOf(heat), towerBoonFloorsOf(0));
    expect(towerPityOathFloorOf(heat), towerPityOathFloorOf(0));
    // Ash picked: no fast rounds; Embers and Flame only: offered.
    expect(towerFastRoundsOffered(TowerFloorKind.fight, heat), isFalse);
    final low = towerCarteHeatOf({TowerHeatRule.embers, TowerHeatRule.flame})!;
    expect(towerFastRoundsOffered(TowerFloorKind.fight, low), isTrue);
    expect(towerHeatScaleOf(low, 5), towerHeatScaleOf(1, 5));
    expect(towerRecoveryShareOf(low), towerRecoveryShareOf(3));
    // The curse rows: the picked ones only.
    expect(towerHeatCursesOf(heat).length, 2);
    expect(towerHeatLevelOf(heat), isNull);
  });

  test('marks: 1 plus the picked weights', () {
    expect(towerHeatMarksFactor(heat), closeTo(1.60, 1e-9));
    expect(towerCarteMarksFactor(smokeAsh), closeTo(1.60, 1e-9));
    for (var ladder = 0; ladder <= towerHeatMax; ladder++) {
      expect(towerHeatMarksFactor(ladder), 1 + .25 * ladder);
    }
  });

  TowerRun start({int rules = towerRulesLive}) => towerStart(
      seed: 7,
      raceId: 'human',
      professionId: 'rogue',
      heat: heat,
      rules: rules,
      events: 0,
      data: data);

  test('a new climb keeps its picks; one on rules 15 plays the plain climb',
      () {
    expect(start().heat, heat);
    expect(start().carte, isTrue);
    expect(start(rules: 15).heat, 0);
    final saved = TowerRun.fromJson(
        jsonDecode(jsonEncode(start().toJson())) as Map<String, dynamic>);
    expect(saved.heat, heat);
  });

  test('open after a win at Heat 2 or more, any calling', () {
    expect(towerCarteOpen(const TowerProgress(heatWon: 1)), isFalse);
    expect(towerCarteOpen(const TowerProgress(heatWon: 2)), isTrue);
    expect(const TowerProgress(heatWon: 1).isHeatOpen(heat), isFalse);
    expect(const TowerProgress(heatWon: 2).isHeatOpen(heat), isTrue);
    expect(const TowerProgress(heatWon: 5).isHeatOpen(towerCarteBase + 1),
        isFalse);
  });

  test('the record: best floor and wins per picks, no ladder level', () {
    const before = TowerProgress(heatWon: 2, heatWonBy: {'rogue': 2});
    final won = start().copyWith(status: TowerStatus.won, floor: towerTop);
    expect(towerFirstWinBonusOf(won, 2), 0);
    final after = before.afterRun(won);
    expect(after.heatWon, 2);
    expect(after.heatWonBy, {'rogue': 2});
    expect(after.carteWon, {'smoke+ash'});
    expect(after.carteBest['smoke+ash'], won.floorReached);
    final dead = start().copyWith(status: TowerStatus.dead, floor: 12);
    expect(after.afterRun(dead).carteBest['smoke+ash'], won.floorReached);
    final read = TowerProgress.fromJson(
        jsonDecode(jsonEncode(after.toJson())) as Map<String, dynamic>);
    expect(read.carteWon, after.carteWon);
    expect(read.carteBest, after.carteBest);
  });
}
