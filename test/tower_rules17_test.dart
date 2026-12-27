// The Tower's rules 17, the loot every 3 floors (the user's "too much loot"):
// a climb's loot table (pouches, cards) comes on floors 1, 4, 7, ... 28
// only, 2 chest tiers richer, with retuned foes. A climb begun on rules 16 or
// before keeps its loot on every floor.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('rules 17 was live; 20 is now the newest', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerLootEveryRules, 17);
  });

  test('the loot floors: 1, 4, 7, ... 28 on rules 17, every floor before', () {
    final loot = [
      for (var f = 1; f <= towerTop; f++)
        if (towerLootFloorOf(17, f)) f,
    ];
    expect(loot, [for (var f = 1; f <= 28; f += 3) f]);
    for (var f = 1; f <= towerTop; f++) {
      expect(towerLootFloorOf(16, f), isTrue, reason: 'rules 16, floor $f');
    }
  });

  TowerRun start(int rules, int floor) => towerStart(
        seed: 7,
        raceId: 'human',
        professionId: 'rogue',
        rules: rules,
        events: 0,
        data: data,
      ).copyWith(floor: floor);

  test(
    'the next loot floor: the floor itself on rules 16, every third on 17',
    () {
      expect(
        [
          for (final f in [1, 2, 3, 4, 29]) towerNextLootFloor(start(17, f)),
        ],
        [1, 4, 4, 4, null],
      );
      for (final f in [1, 2, 3, 4, 29]) {
        expect(towerNextLootFloor(start(16, f)), f);
      }
    },
  );

  test('a climb begun on rules 16 keeps its rules; a new one plays 17', () {
    expect(start(17, 1).rules, 17);
    final old = TowerRun.fromJson(
      jsonDecode(jsonEncode(start(16, 5).toJson())) as Map<String, dynamic>,
    );
    expect(old.rules, 16);
    expect(towerNextLootFloor(old), 5);
  });

  test(
    'a bot climb on rules 17 is dealt the loot table on loot floors only',
    () {
      final floors = <int>[];
      for (var seed = 1; seed <= 6; seed++) {
        playTowerRun(
          seed: seed,
          data: data,
          rules: 17,
          onTable: (run, index) {
            if (run.table == TowerTableKind.loot) floors.add(run.floor);
          },
        );
      }
      expect(floors, isNotEmpty);
      for (final f in floors) {
        expect(
          towerLootFloorOf(17, f),
          isTrue,
          reason: 'loot dealt on floor $f',
        );
      }
    },
  );
}
