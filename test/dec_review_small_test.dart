// The December review's small fixes: #1815 (the blow cap and the Watchfire),
// #1830 (a Descent cache under Pyre), #1802 (Hexborn's finer chest in the
// pouches), #1816 (the simulator's new player and the late oaths), #1874 (the stacks on
// the foe's sheet).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'dec_fight_harness.dart';
import 'support/any_sheet.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  /// The map's edges down to [node], from the top.
  List<String> pathTo(int seed, DescentNode node) {
    final map = descentMapOf(seed);
    final path = [node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values.firstWhere(
        (p) => p.depth == up.depth - 1 && p.next.contains(up.id),
      );
      path.insert(0, up.id);
    }
    return path;
  }

  testWidgets('#1815: the blow is capped before the Watchfire soaks it', (
    tester,
  ) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'cleric',
      faces: [manaFace],
      foes: [
        sturdyFoe({'damage': 900}),
      ],
      modifiers: const EncounterModifiers(
        tower: true,
        calmOpening: true,
        towerFloor: 1,
        towerBlowCap: 0.3,
      ),
    );
    await fight.roll();
    await fight.confirm();
    // The cap alone is 120 of 400: the fire takes its part of that.
    expect(fight.health, greaterThan(400 - 120));
    await fight.end();
  });

  testWidgets('#1874: the foe\'s sheet counts its Chill, not its turns', (
    tester,
  ) async {
    final fight = await enterDecFight(
      tester,
      professionId: 'warrior',
      faces: [
        {
          'faceName': 'Rime Lance',
          'type': 'Skill',
          'value': 0,
          'linkedSkillID': 'mage_rime_lance',
        },
        manaFace,
      ],
      foes: [
        sturdyFoe({'weakTo': <String>[], 'resists': <String>[]}),
      ],
      modifiers: const EncounterModifiers(
        tower: true,
        calmOpening: true,
        towerFloor: 1,
        practiceFaces: [0, 1],
      ),
    );
    await fight.roll();
    await fight.confirm();
    // The foe's card, long pressed (its chips take a press of their own).
    tester.widget<FightFoePlate>(find.byType(FightFoePlate)).onLongPress!();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    final sheet = anySheet;
    expect(sheet, findsOneWidget);
    expect(
      find.descendant(of: sheet, matching: find.text('1/3')),
      findsOneWidget,
    );
    for (final t in tester.widgetList<Text>(find.byType(Text))) {
      expect(t.data ?? '', isNot(matches(RegExp(r'\d{6}'))));
    }
    Navigator.of(tester.element(sheet)).pop();
    await tester.pump(const Duration(milliseconds: 600));
    await fight.end();
  });

  testWidgets('the foe\'s sheet says its big hit, as its die does', (
    tester,
  ) async {
    Future<List<String>> sheetOf(
      List<Map<String, dynamic>> moves, {
      int read = 0,
    }) async {
      final fight = await enterDecFight(
        tester,
        professionId: 'warrior',
        faces: [guardFace],
        foes: [
          sturdyFoe({'damage': 4, 'skillMoves': moves}),
        ],
        modifiers: EncounterModifiers(
          tower: true,
          calmOpening: true,
          towerFloor: 1,
          foeDiceRead: read,
        ),
      );
      tester.widget<FightFoePlate>(find.byType(FightFoePlate)).onLongPress!();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      final sheet = anySheet;
      final lines = [
        for (final t in tester.widgetList<Text>(
          find.descendant(of: sheet, matching: find.byType(Text)),
        ))
          t.data ?? '',
      ];
      Navigator.of(tester.element(sheet)).pop();
      await tester.pump(const Duration(milliseconds: 600));
      await fight.end();
      return lines;
    }

    // A plain blow of 5 (the 4 scaled); the big hit lands (5 + 1) x 2.
    const line = 'Big hit: 12, unless you break it';
    // It winds up now: the board says so with its number, read or not.
    expect(await sheetOf([always('heavy_windup')], read: 100), contains(line));
    expect(await sheetOf([always('heavy_windup')]), contains(line));
    // A big hit on its die it does not make now: only when the die is read.
    final held = [
      {...always('heavy_windup'), 'chance': 0.0001},
      always('brace'),
    ];
    expect(await sheetOf(held, read: 100), contains(line));
    // In the Tower every move is told now (the user's rule of 26 December
    // 2026, towerMovesAlwaysTold): its die read whatever the Perception.
    expect(await sheetOf(held), contains(line));
    // With the read by Perception, as before: only when the die is read.
    towerMovesAlwaysToldOverride = false;
    addTearDown(() => towerMovesAlwaysToldOverride = null);
    expect(await sheetOf(held), isNot(contains(startsWith('Big hit: '))));
    // No big hit on its die.
    expect(
      await sheetOf([always('brace')], read: 100),
      isNot(contains(startsWith('Big hit: '))),
    );
  });

  test('#1830: a cache of the Descent is never empty, Pyre or not', () {
    final heat = [
      for (var h = 0; h <= 5; h++)
        if (towerHeatEmptyFloorsOf(h).isNotEmpty) h,
    ].first;
    var caches = 0;
    for (var seed = 1; seed <= 200 && caches < 10; seed++) {
      for (final node in descentMapOf(seed).nodes.values) {
        if (node.kind != DescentNodeKind.treasure ||
            !towerHeatEmptyFloorsOf(heat).contains(node.depth)) {
          continue;
        }
        final run = descentStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          heat: heat,
          data: data,
        ).copyWith(floor: node.depth, path: pathTo(seed, node));
        final opened = descentChooseStop(run, data, 0);
        expect(
          opened.atPouchStep || opened.offer.isNotEmpty,
          isTrue,
          reason: 'seed $seed, depth ${node.depth}',
        );
        caches++;
      }
    }
    expect(caches, greaterThan(0));
  });

  group('#1802: Hexborn', () {
    const card = TowerReward(TowerRewardKind.rare, id: towerRareHexborn);
    TowerRun at(int floor, {required bool hexborn, required int hex}) =>
        towerStart(
          seed: 3,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        ).copyWith(
          floor: floor,
          levelUps: {
            if (hexborn) 3: [card],
          },
          gambles: {
            hex: [towerHexMark],
          },
          table: TowerTableKind.loot,
          status: TowerStatus.choosing,
        );
    int tierOf(TowerRun run) => towerPouchesOf(run, data).first.tier;
    final base = at(6, hexborn: false, hex: 5);
    final loot = [
      for (var f = 7; f < 25; f++)
        if (towerLootFloorOf(base.rules, f) &&
            !towerLootFloorOf(base.rules, f - 1))
          f,
    ].first;

    test('a hexed floor deals a finer chest in the pouches', () {
      final plain = tierOf(at(loot, hexborn: false, hex: loot - 1));
      expect(tierOf(at(loot, hexborn: true, hex: loot - 1)), plain + 1);
    });

    test('a hexed floor with no table pays on the next one', () {
      final hexed = at(loot - 1, hexborn: true, hex: loot - 2);
      expect(towerHexedOf(hexed), isTrue);
      final kept = towerDealTable(
        hexed,
        data,
        towerHeroOf(hexed, data),
        TowerTableKind.loot,
      );
      final next = kept.copyWith(floor: loot, table: TowerTableKind.loot);
      expect(towerHexedOf(next), isFalse);
      expect(tierOf(next), tierOf(at(loot, hexborn: false, hex: loot - 2)) + 1);
    });
  });

  test('#1816: the simulated new player gets no oath before floor 10', () {
    TowerRun? first;
    playTowerRun(
      seed: 1,
      data: data,
      progress: const TowerProgress(),
      onTable: (run, _) => first ??= run,
    );
    expect(first, isNotNull);
    expect(first!.oathsLate, isTrue);
  });
}
