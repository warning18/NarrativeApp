// Leaving a Tower step and coming back shows the same step (QA's transitions
// sweep, docs/qa/tower-transitions-2.10.113.md, items 9 and 10):
// - a card taken on the table and waiting on its gear question (or its
//   Confirm) is saved with the run (TowerRun.held): Continue shows the gear
//   question again, not the table;
// - the pre-battle screen open is saved (TowerRun.fightOpen): Continue opens
//   the fight again, not the floor stand.
// Old saves (neither field) read as none; the bot never sets them.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart' show TowerData;
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_gear_replace.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  // The asset cache holds futures of the test before: each test loads anew.
  setUp(rootBundle.clear);

  /// A run on its first floor's loot table, the Gear pouch opened: gear
  /// cards on the table.
  TowerRun gearTable() {
    for (var seed = 1; seed < 400; seed++) {
      final won = towerAfterFight(
        towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        ),
        data,
        won: true,
        healthLeft: 30,
      );
      if (!won.atPouchStep) continue;
      final pouches = towerPouchesOf(won, data);
      final g = pouches.indexWhere((p) => p.kind == TowerPouchKind.gear);
      if (g < 0) continue;
      final open = towerOpenPouch(won, data, g);
      if (open.offer.any((c) => c.kind == TowerRewardKind.gear)) return open;
    }
    throw StateError('no gear table');
  }

  test('held and fightOpen: saved, read back, absent in an old save', () {
    final table = gearTable();
    final card = table.offer.firstWhere((c) => c.kind == TowerRewardKind.gear);
    final held = table.copyWith(held: card);
    final back = TowerRun.fromJson(
      jsonDecode(jsonEncode(held.toJson())) as Map<String, dynamic>,
    );
    expect(back.held, card);
    expect(table.toJson().containsKey('held'), isFalse);
    expect(TowerRun.fromJson(table.toJson()).held, isNull);
    expect(held.copyWith(clearHeld: true).held, isNull);

    final climbing = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final open = climbing.copyWith(fightOpen: true);
    expect(open.toJson()['fightOpen'], isTrue);
    expect(TowerRun.fromJson(open.toJson()).fightOpen, isTrue);
    expect(climbing.toJson().containsKey('fightOpen'), isFalse);
    // The fight begun: no longer the pre-battle screen.
    expect(towerBeginFight(open).fightOpen, isFalse);
  });

  Future<ProviderContainer> open(
    WidgetTester t,
    TowerRun run, {
    TowerFightLauncher? launcher,
  }) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(t, const Size(400, 1600));
    final c = ProviderContainer(
      overrides: [
        if (launcher != null)
          towerFightLauncherProvider.overrideWithValue(launcher),
      ],
    );
    addTearDown(c.dispose);
    await t.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: TowerFloorScreen()),
      ),
    );
    await settleRounds(t, rounds: 12, realMs: 30);
    return c;
  }

  testWidgets('a gear card held when left: Continue shows its question', (
    t,
  ) async {
    final table = gearTable();
    final card = table.offer.firstWhere((c) => c.kind == TowerRewardKind.gear);
    // Not held: the table.
    await open(t, table);
    expect(find.byType(TowerGearReplace), findsNothing);
    await t.pumpWidget(const SizedBox());
    // Held (Take tapped, then the app left): the gear question again.
    await open(t, table.copyWith(held: card));
    expect(t.takeException(), isNull);
    expect(find.byType(TowerGearReplace), findsOneWidget);
    // A table changed since (the card is no longer on it): nothing held.
    await t.pumpWidget(const SizedBox());
    await open(
      t,
      table.copyWith(
        held: const TowerReward(TowerRewardKind.gear, id: 'no_such_item'),
      ),
    );
    expect(find.byType(TowerGearReplace), findsNothing);
  });

  testWidgets('left on the pre-battle screen: Continue opens the fight again', (
    t,
  ) async {
    final climbing = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    final seen = <TowerRun>[];
    Future<TowerFightResult?> launcher(
      BuildContext context,
      TowerRun run,
      TowerData data,
    ) async {
      seen.add(run);
      return null; // Back before the first roll.
    }

    // Not open: the floor stand, no fight.
    await open(t, climbing, launcher: launcher);
    expect(seen, isEmpty);
    await t.pumpWidget(const SizedBox());
    // Open when left: the fight opens by itself, once, on the floor's run
    // (the mark taken off: the result is worked out from the floor).
    await open(t, climbing.copyWith(fightOpen: true), launcher: launcher);
    // The fight opens a frame after the screen's first build.
    for (var i = 0; i < 40 && seen.isEmpty; i++) {
      await settleRounds(t, rounds: 2, realMs: 30);
    }
    await settleRounds(t, rounds: 4, realMs: 30);
    expect(seen, hasLength(1));
    expect(seen.single.fightOpen, isFalse);
    expect(seen.single.floor, climbing.floor);
  });
}
