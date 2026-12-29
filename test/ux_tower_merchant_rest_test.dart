// The merchant's landing by the fire (v2.10.406, the user's note of 20
// December): it arrives as a rest (the hero seated, the panel closed, the
// merchant seated across the fire with a "tap the merchant" plate); a tap on
// him opens his panel, Back to the stair closes it (the store stays open),
// and the flag leaves the store and fights.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_merchant_keeper.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_guard_runs.dart';

void main() {
  setUp(() => towerBonfireOn = true);
  tearDown(() {
    towerBonfireOn = false;
    towerKeeperWalksInOverride = null;
  });

  /// A merchant's landing: the merchant door of a fork taken.
  TowerRun merchant() {
    for (var seed = 1; seed < 80; seed++) {
      final fork = towerDealDoors(
          guardClimb(seed).copyWith(
              floor: towerForkFloors[2] + 1,
              crest: towerForkFloors[2],
              doors: const ['rest', 'parley'],
              doorOffer: const ['merchant', 'cache', 'shrine'],
              health: 15,
              coins: 60),
          data: guardData);
      final run = towerTakeDoor(fork, guardData, 0);
      final event = towerEventOf(run, guardData);
      if (event?.kind == TowerEventKind.merchant &&
          (event?.storeOpen ?? false)) {
        return run;
      }
    }
    throw StateError('no merchant landing');
  }

  testWidgets('a tap opens his panel, Back closes it, the flag fights',
      (tester) async {
    mockTts();
    towerKeeperWalksInOverride = false;
    final run = merchant();
    TowerRun? fought;
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
      // Vica's one-time hint is read: her line takes the first tap.
      'tower_inventory_hint_seen': true,
    });
    usePhone(tester, const Size(412, 892));
    final container = ProviderContainer(overrides: [
      towerFightLauncherProvider.overrideWithValue((context, r, d) async {
        fought = r;
        return null;
      }),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: MaterialApp(home: TowerFloorScreen()))));
    await settleRounds(tester, rounds: 30, realMs: 20);

    // Arrival: a rest by the fire, the panel closed, the plate on him.
    expect(find.byKey(const Key('tower_bonfire')), findsOneWidget);
    expect(find.byKey(const Key('tower_merchant_leave')), findsNothing);
    expect(find.byKey(const Key('tower_merchant_hint')), findsOneWidget);
    expect(find.byKey(const Key('tower_fight')), findsNothing);
    expect(find.byKey(const Key('tower_foe_banner')), findsOneWidget);

    // A tap on him: his panel, straight away.
    await tester.tap(find.byKey(const Key('tower_merchant_figure')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(find.byKey(const Key('tower_merchant_leave')), findsOneWidget);

    // Back to the stair: the scene again, the store still open, no plate.
    await tester.ensureVisible(find.byKey(const Key('tower_merchant_leave')));
    await tester.tap(find.byKey(const Key('tower_merchant_leave')));
    await settleRounds(tester, rounds: 8, realMs: 20);
    expect(find.byKey(const Key('tower_merchant_leave')), findsNothing);
    expect(find.byKey(const Key('tower_merchant_hint')), findsNothing);
    final now = container.read(towerProvider).value!.run!;
    expect(towerEventOf(now, guardData)?.storeOpen, isTrue);

    // The flag: the store left, then the fight.
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await settleRounds(tester, rounds: 4, realMs: 20);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(fought, isNotNull, reason: 'the flag fights');
    expect(towerEventOf(fought!, guardData)?.storeOpen ?? false, isFalse,
        reason: 'the store is left first');
    expect(fought!.floor, run.floor);
  });
}
