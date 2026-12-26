// The rest of a cleared floor with nothing to choose (v2.10.391, the user's
// note of 19 December): the hero by the fire, no Continue button, the flag's
// plate away on arrival; the flag names the floor above and goes on to its
// fight.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() => towerBonfireOn = true);
  tearDown(() => towerBonfireOn = false);

  /// A cleared ordinary floor with an empty table, its rest by the fire.
  TowerRun rest() {
    for (var seed = 1; seed < 60; seed++) {
      final start = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          events: 0,
          rules: 2,
          data: data);
      final r = start
          .copyWith(statPicks: List.filled(8, 0))
          .copyWith(floor: 2, status: TowerStatus.choosing, offer: const []);
      final above = towerPick(r, data, null);
      if (towerBonfireFloor(r, data) &&
          !r.checkPending &&
          towerPendingPicks(r) == 0 &&
          !r.atPouchStep &&
          towerLandingStepOf(above, data) == TowerLandingStep.fight) {
        return r;
      }
    }
    throw StateError('no resting floor');
  }

  testWidgets('no Continue; the flag shows on a tap and climbs on to fight',
      (tester) async {
    mockTts();
    final run = rest();
    TowerRun? fought;
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
    });
    usePhone(tester, const Size(384, 832));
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

    // By the fire the page says nothing more (QA's fire guard: no title).
    expect(find.byKey(const Key('tower_cleared')), findsNothing);
    expect(find.byKey(const Key('tower_bonfire')), findsOneWidget);
    expect(find.byKey(const Key('tower_refuse')), findsNothing,
        reason: 'no Continue: the flag goes on');
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing,
        reason: 'the plate is away on arrival');

    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await settleRounds(tester, rounds: 4, realMs: 20);
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsOneWidget);
    expect(fought, isNull);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(fought, isNotNull, reason: 'the second tap fights');
    expect(fought!.floor, run.floor + 1, reason: 'the floor above, not again');
    // Turned back before the first roll: by the fire again, the plate away.
    expect(find.byKey(const Key('tower_foe_banner_caption')), findsNothing);
  });
}
