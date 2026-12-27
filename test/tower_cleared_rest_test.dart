// The user's "No bonfire ?" of 26 December 2026: a bare page on a
// cleared floor 2, with only Continue the climb: a cleared floor with nothing
// to choose always rests by the fire, whatever it held. A test is asked on the
// way up, so the fire comes before it; a check already waiting is not covered.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_foe_banner.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() {
    towerBonfireOn = true;
    towerAmbushSkipsFire = true;
  });
  tearDown(() {
    towerBonfireOn = false;
    towerAmbushSkipsFire = false;
  });

  /// What a cleared floor held.
  String heldBy(TowerRun run) {
    final event = towerEventOf(run, data);
    if (event?.kind case final kind?) {
      return kind == TowerEventKind.shortcut
          ? 'shortcut ${event!.accepted! ? 'taken' : 'refused'}'
          : kind.name;
    }
    final floor = towerFloorOf(run, data);
    return floor.elite || floor.elitePack ? 'elite' : floor.kind.name;
  }

  testWidgets('every cleared floor with nothing to choose has its fire', (
    tester,
  ) async {
    // The bot's climbs, on today's rules: the first bare landing of each kind.
    final found = <String, TowerRun>{};
    for (var seed = 1; seed <= 40 && found.length < 9; seed++) {
      playTowerRun(
        seed: seed,
        data: data,
        professionId: 'warrior',
        onTable: (run, _) {
          if (run.offer.isEmpty &&
              !run.checkPending &&
              towerPendingPicks(run) == 0 &&
              !run.atPouchStep &&
              run.pendingGear == null &&
              run.stallOffer.isEmpty) {
            found.putIfAbsent(heldBy(run), () => run);
          }
        },
      );
    }
    expect(found.keys.toSet(), {
      'fight',
      'elite',
      'warden',
      'boss',
      'test',
      'rival',
      'parley',
      'shortcut taken',
      'shortcut refused',
    });

    mockTts();
    usePhone(tester, const Size(384, 832));
    for (final MapEntry(key: held, value: run) in found.entries) {
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
        'tower_arrival_seen': '${run.seed}:${run.floor}',
      });
      final container = ProviderContainer(
        overrides: [
          towerFightLauncherProvider.overrideWithValue(
            (_, __, ___) async => null,
          ),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: ValueKey(held),
          container: container,
          child: const MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: MaterialApp(home: TowerFloorScreen()),
          ),
        ),
      );
      await settleRounds(tester, rounds: 30, realMs: 20);
      expect(
        find.byKey(const Key('tower_bonfire')),
        findsOneWidget,
        reason: held,
      );
      expect(
        find.byKey(const Key('tower_refuse')),
        findsNothing,
        reason: '$held: the flag goes on, no Continue',
      );
      if (held == 'shortcut taken') {
        expect(
          find.byKey(const Key('tower_event_shortcut_won')),
          findsOneWidget,
          reason: 'where the stair leads is still told',
        );
      }

      // The flag names the floor the climb lands on, not the one just won.
      final to = towerPick(run, data, null);
      final above = to.status == TowerStatus.choosing ? to.floor + 1 : to.floor;
      final banner = tester.widget<TowerFoeBanner>(find.byType(TowerFoeBanner));
      expect(
        [for (final foe in banner.foes) foe.id],
        towerFloorOf(to.copyWith(floor: above), data).enemyIds,
        reason: held,
      );

      if (held == 'test') {
        // One tap on the flag goes on (2.10.523).
        await tester.tap(find.byKey(const Key('tower_foe_banner')));
        await settleRounds(tester, rounds: 12, realMs: 20);
        expect(
          container.read(towerProvider).value!.run!.checkPending,
          isTrue,
          reason: 'the flag leads to the check',
        );
        // The check's sheet comes up over the fire, not the old floor page.
        expect(
          find.byKey(const Key('tower_bonfire')),
          findsOneWidget,
          reason: 'the check to roll shows over the fire',
        );
        expect(
          find.byKey(const Key('tower_foe_banner')).hitTestable(),
          findsNothing,
          reason:
              'under the sheet the flag is away: it would give the '
              'result away (QA, 523)',
        );
      }
      await tester.pumpWidget(const SizedBox());
      container.dispose();
    }
  });
}
