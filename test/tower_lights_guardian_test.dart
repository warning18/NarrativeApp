// The second after a guardian's win, on the real floor page (the Manager's
// read of 2.10.529): the win is saved while the tower is on screen, not
// after it, and the phone's Back during the second closes the view only.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/widgets/tower_lights.dart';

import 'support/bundle.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  freshBundlePerTest();
  final data = towerDataFromAssets();
  setUp(() => towerBonfireOn = true);
  tearDown(() => towerBonfireOn = false);

  /// Floor 4 cleared with nothing to choose: its rest by the fire, the
  /// warden of floor 5 above. Each test takes a climb of its own ([nth]):
  /// the page remembers a fire it has shown.
  TowerRun underTheWarden(int nth) {
    for (var seed = 1, found = 0; seed < 400; seed++) {
      final start = towerStart(
          seed: seed,
          raceId: 'human',
          professionId: 'warrior',
          events: 0,
          rules: 2,
          data: data);
      final r = start
          .copyWith(statPicks: List.filled(8, 0))
          .copyWith(floor: 4, status: TowerStatus.choosing, offer: const []);
      final above = towerPick(r, data, null);
      if (towerBonfireFloor(r, data) &&
          !r.checkPending &&
          towerPendingPicks(r) == 0 &&
          !r.atPouchStep &&
          above.floor == 5 &&
          towerLandingStepOf(above, data) == TowerLandingStep.fight &&
          found++ == nth) {
        return r;
      }
    }
    throw StateError('no rest under the warden');
  }

  Future<void> winTheWarden(WidgetTester tester, int nth) async {
    mockTts();
    final run = underTheWarden(nth);
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_arrival_seen': '${run.seed}:${run.floor}',
      // Vica's one-time hint is read: her line takes the first tap.
      'tower_inventory_hint_seen': true,
    });
    usePhone(tester, const Size(384, 832));
    final container = ProviderContainer(overrides: [
      towerFightLauncherProvider.overrideWithValue((context, r, d) async =>
          TowerFightResult(won: true, healthLeft: r.health)),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: MaterialApp(home: TowerFloorScreen()))));
    await settleRounds(tester, rounds: 30, realMs: 20);
    await tester.tap(find.byKey(const Key('tower_foe_banner')));
    // The fight is won at once; a few short frames for the save, well
    // inside the second.
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  testWidgets('the win is saved while the tower is on screen', (tester) async {
    await winTheWarden(tester, 0);
    expect(find.byKey(const Key('tower_lights_moment')), findsOneWidget);
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    final saved = TowerRun.fromJson(
        jsonDecode(prefs!.getString(towerRunPrefsKey)!)
            as Map<String, dynamic>);
    expect(saved.floor, 5);
    expect(saved.floorsCleared, 5,
        reason: 'closed now, the warden stays beaten');
    // The picture shows that floor lit.
    expect(tester.widget<TowerLights>(find.byType(TowerLights)).won, 5);
    await tester.pump(towerLightsMoment);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_lights_moment')), findsNothing);
    expect(find.byType(TowerFloorScreen), findsOneWidget);
  });

  testWidgets('Back near the end of the second closes the view only',
      (tester) async {
    await winTheWarden(tester, 1);
    expect(find.byKey(const Key('tower_lights_moment')), findsOneWidget);
    // About 950 ms into the second (300 are gone).
    await tester.pump(const Duration(milliseconds: 650));
    expect(find.byKey(const Key('tower_lights_moment')), findsOneWidget);
    await tester.binding.handlePopRoute();
    // The clock ends while the view is leaving.
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 60));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_lights_moment')), findsNothing);
    expect(find.byType(TowerFloorScreen), findsOneWidget,
        reason: 'the floor page is still there');
  });

  testWidgets('a tap skips the second and nothing under it', (tester) async {
    await winTheWarden(tester, 2);
    await tester.tap(find.byKey(const Key('tower_lights_moment')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_lights_moment')), findsNothing);
    expect(find.byType(TowerFloorScreen), findsOneWidget);
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    final saved = TowerRun.fromJson(
        jsonDecode(prefs!.getString(towerRunPrefsKey)!)
            as Map<String, dynamic>);
    expect(saved.floor, 5, reason: 'the tap chose nothing on the next page');
    expect(saved.status, TowerStatus.choosing);
  });
}
