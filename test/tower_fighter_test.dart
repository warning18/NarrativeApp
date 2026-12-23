// The clan fighter (v2.10.453): after the oath, one fighter beside the hero
// for two floors, three at clan rank 3; a new climb's rule, saved; an old
// climb has none.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_fighter.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun sworn(
          {int oath = 6, int floor = 7, Map<String, int> ranks = const {}}) =>
      towerStart(seed: 9, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(
        floor: floor,
        clanRanks: ranks,
        taken: {oath: const TowerReward(TowerRewardKind.clanOath, id: 'mire')},
      );

  test('a new climb has it; a climb saved before has none', () {
    expect(towerClanFighterOn, isTrue);
    final run = sworn();
    expect(run.clanFighter, isTrue);
    final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>);
    expect(back.clanFighter, isTrue);
    final old = TowerRun.fromJson({...run.toJson()}..remove('clanFighter'));
    expect(old.clanFighter, isFalse);
    expect(towerFighterAt(old, 7), isFalse);
  });

  test('two floors after the oath, three at clan rank 3', () {
    final run = sworn();
    expect(towerOathFloorOf(run), 6);
    expect([for (var f = 5; f <= 10; f++) towerFighterAt(run, f)],
        [false, false, true, true, false, false]);
    final ranked = sworn(ranks: {'mire': towerFighterRank});
    expect([for (var f = 5; f <= 10; f++) towerFighterAt(ranked, f)],
        [false, false, true, true, true, false]);
    // Below rank 3: two floors.
    expect(towerFighterStayOf(sworn(ranks: {'mire': 2})), towerFighterFloors);
    // No oath: no fighter.
    final none = towerStart(
            seed: 9, raceId: 'human', professionId: 'warrior', data: data)
        .copyWith(floor: 7);
    expect(towerFighterAt(none, 7), isFalse);
  });

  test('what the screen reads: companion, clan, floors left, health, die', () {
    final first = towerFighterOf(sworn(floor: 7), data, level: 7);
    expect(first, isNotNull);
    expect(first!.clanId, 'mire');
    expect(first.floorsLeft, 2);
    expect(first.maxHealth, greaterThan(0));
    expect(data.companions[first.companionId], isA<Map>());
    expect(first.companionId, isNot('vica'));
    expect(towerFighterOf(sworn(floor: 8), data, level: 8)!.floorsLeft, 1);
    expect(towerFighterOf(sworn(floor: 9), data, level: 9), isNull);
    // At full health every floor (a fall costs no floor).
    final ally = towerFighterAllyOf(sworn(floor: 8), data, level: 8)!;
    expect(ally.currentHealth, ally.maxHealth);
    expect(ally.faces, isNotEmpty);
  });
}
