// The merchant's store as a menu of goods (v2.10.137, one choice a screen):
// each good is one line that opens its own pop-in; Buy is in the pop-in, a
// good one cannot pay says so there, a bought one is dimmed; Smith a face
// asks the die (when there are several), then the face. One test: a second
// leaks state.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart'
    show towerRunPrefsKey;
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  setUp(() {
    towerPouchOverride = false;
    towerCoinSinkOverride = true;
  });
  tearDown(() {
    towerPouchOverride = null;
    towerCoinSinkOverride = false;
  });

  final data = towerDataFromAssets();

  /// A merchant landing at floor 21 or 26 with the coin sink (rules 1, as
  /// tower_coin_sink_test finds them).
  TowerRun storeAt(int _, {List<String> unlocks = const []}) {
    for (var seed = 1; seed < 600; seed++) {
      for (final floor in const [20, 25]) {
        final base = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          events: towerEventsLive,
          data: data,
          rules: 2,
          startUnlocks: unlocks,
          unlocksOwned: unlocks.length,
        ).copyWith(coinSink: true);
        final on = base.copyWith(
          floor: floor,
          status: TowerStatus.climbing,
          offer: const [],
          health: towerHeroOf(base.copyWith(floor: floor), data).maxHealth,
        );
        // Rules 2: the loot table and the Level Ups come first, then the
        // landing (no card taken: the hero keeps the one die).
        var landed = towerAfterFight(
          on,
          data,
          won: true,
          healthLeft: on.health,
        );
        for (
          var g = 0;
          g < 40 &&
              landed.status == TowerStatus.choosing &&
              towerStoreKindOf(landed) == null;
          g++
        ) {
          final next = towerPick(landed, data, null);
          if (identical(next, landed)) break;
          landed = next;
        }
        // Without extra dice the hero has the one die (no die step).
        if (towerStoreKindOf(landed) == TowerEventKind.merchant &&
            towerSmithOffered(landed) &&
            (unlocks.isNotEmpty ||
                towerSmithDiceOf(towerHeroOf(landed, data)).length == 1)) {
          return landed;
        }
      }
    }
    throw StateError('no merchant landing with the smith');
  }

  testWidgets('goods are lines; each opens its own pop-in', (tester) async {
    final rich = storeAt(20).copyWith(coins: 200);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(rich.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 900));
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
    );
    await settleRounds(tester, rounds: 30, realMs: 20);
    await dismissPopins(tester);
    final c = ProviderScope.containerOf(
      tester.element(find.byType(TowerFloorScreen)),
    );
    expect(find.byKey(const Key('tower_store_menu')), findsOneWidget);
    for (final g in ['salve', 'potions', 'boon', 'smith']) {
      expect(find.byKey(Key('tower_good_$g')), findsOneWidget, reason: g);
    }
    expect(
      find.byKey(const Key('tower_stall_buy_salve')),
      findsNothing,
      reason: 'no Buy button on a line',
    );

    // A poor purse: the pop-in says so and its Buy is dead.
    final run = c.read(towerProvider).value!.run!;
    await c.read(towerProvider.notifier).setRun(run.copyWith(coins: 0));
    await settleRounds(tester, rounds: 8, realMs: 20);
    await tester.tap(find.byKey(const Key('tower_good_potions')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(find.textContaining('The stall wants more coin'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(find.byKey(const Key('tower_good_buy')))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Back'));
    await settleRounds(tester, rounds: 8, realMs: 20);
    await c.read(towerProvider.notifier).setRun(run.copyWith(coins: 200));
    await settleRounds(tester, rounds: 8, realMs: 20);

    // A potion bundle: pop-in, Buy; the line reads bought afterwards.
    await tester.tap(find.byKey(const Key('tower_good_potions')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    await tester.tap(find.byKey(const Key('tower_good_buy')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    var now = c.read(towerProvider).value!.run!;
    expect(now.bought[now.store], contains('potions'));
    expect(find.text('Bought'), findsOneWidget);

    // Recut a face: the faces of the one die (one die skips the die step),
    // one chosen; the hone is bought and the line is sold out for the stall.
    final coins = now.coins;
    await tester.ensureVisible(find.byKey(const Key('tower_good_smith')));
    await tester.tap(find.byKey(const Key('tower_good_smith')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(find.byKey(const Key('tower_smith_faces')), findsOneWidget);
    final faces = [
      for (var i = 0; i < 12; i++)
        if (find.byKey(Key('tower_smith_face_$i')).evaluate().isNotEmpty &&
            tester
                    .widget<FilledButton>(
                      find.byKey(Key('tower_smith_face_$i')),
                    )
                    .onPressed !=
                null)
          i,
    ];
    expect(faces, isNotEmpty);
    await tester.tap(find.byKey(Key('tower_smith_face_${faces.first}')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    now = c.read(towerProvider).value!.run!;
    expect(now.coins, lessThan(coins));
    expect(towerSmithUsedHere(now), isTrue);
    expect(find.text('sold out here'), findsOneWidget);
    expect(tester.takeException(), isNull);

    // Two dice: the die first, then its faces.
    TowerRun? two;
    for (final id in data.dice.keys) {
      final r = storeAt(20, unlocks: [id]);
      if (towerSmithDiceOf(towerHeroOf(r, data)).length >= 2) {
        two = r.copyWith(coins: 200);
        break;
      }
    }
    expect(two, isNotNull);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(two!.toJson()),
      'tutorial_enabled': false,
    });
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
    );
    await settleRounds(tester, rounds: 30, realMs: 20);
    await dismissPopins(tester);
    await tester.ensureVisible(find.byKey(const Key('tower_good_smith')));
    await tester.tap(find.byKey(const Key('tower_good_smith')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(find.byKey(const Key('tower_smith_dice')), findsOneWidget);
    expect(find.byKey(const Key('tower_smith_faces')), findsNothing);
    await tester.tap(find.byKey(const Key('tower_smith_die_1')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(find.byKey(const Key('tower_smith_faces')), findsOneWidget);
  });
}
