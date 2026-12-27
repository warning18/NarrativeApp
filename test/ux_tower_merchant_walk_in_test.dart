// A merchant who walks in to his landing by the fire (v2.10.405): his "tap
// the merchant" plate waits until he stands at his place (its own file: a
// second floor test in a file sees the first one's state).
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
          coins: 60,
        ),
        data: guardData,
      );
      final run = towerTakeDoor(fork, guardData, 0);
      final event = towerEventOf(run, guardData);
      if (event?.kind == TowerEventKind.merchant &&
          (event?.storeOpen ?? false)) {
        return run;
      }
    }
    throw StateError('no merchant landing');
  }

  testWidgets('a keeper who walks in gets his plate only once he is there', (
    tester,
  ) async {
    mockTts();
    towerKeeperWalksInOverride = true;
    final run = merchant();
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    usePhone(tester, const Size(412, 892));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: TowerFloorScreen()),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 20);
    expect(find.byKey(const Key('tower_merchant_figure')), findsOneWidget);
    expect(
      find.byKey(const Key('tower_merchant_hint')),
      findsNothing,
      reason: 'he is still on his way',
    );
    expect(towerGuestArrivalMs(const Size(412, 892)), greaterThan(3000));
    await tester.pumpWidget(const SizedBox());
  });
}
