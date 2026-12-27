// The Stranger's sealed bundle asks Worn / New like any found piece (#1743):
// bought, the question opens over the stall; Keep sets the piece aside.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_stall_gear.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_worn.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun stall() {
    for (var seed = 1; seed < 4000; seed++) {
      final run = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      for (var f = 2; f < 26; f++) {
        if (run.doorsOn && towerForkQuiet(f)) continue;
        if (towerStrangerAt(run, f) &&
            towerStrangerWaresOf(seed, f).contains(TowerStockKind.sealedGear)) {
          return towerAllWorn(
            run.copyWith(floor: f + 1, store: f, coins: 60),
            data,
          );
        }
      }
    }
    throw StateError('no sealed bundle');
  }

  testWidgets('bought, the bundle asks Worn / New on a small French phone', (
    tester,
  ) async {
    final run = stall();
    mockTts();
    usePhone(tester, const Size(360, 640));
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'app_language': 'fr',
    });
    late WidgetRef ref;
    late BuildContext context;
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (c, r, _) {
                ref = r;
                context = c;
                r.watch(towerProvider);
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 6, realMs: 20);
    TowerRun saved() => ref.read(towerProvider).value!.run!;
    final worn = towerHeroOf(run, data).equippedBySlot;

    for (final wear in [false, true]) {
      await ref.read(towerProvider.notifier).setRun(run);
      final done = towerBuyAsking(context, ref, run, data, 'sealed');
      await settleRounds(tester, rounds: 6, realMs: 20);
      expect(find.byKey(const Key('tower_gear_replace')), findsOneWidget);
      // Paid already; the phone's Back does not skip the question.
      expect(saved().coins, run.coins - towerStrangerSealedPrice);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byKey(const Key('tower_gear_replace')), findsOneWidget);
      await tester.tap(
        find.byKey(
          Key(wear ? 'tower_gear_replace_yes' : 'tower_gear_replace_keep'),
        ),
      );
      await settleRounds(tester, rounds: 6, realMs: 20);
      await done;
      expect(find.byKey(const Key('tower_gear_replace')), findsNothing);
      final gear = saved().stallExtra[run.store]!.last.id;
      final slot = data.items[gear]!['equipSlot'] as String;
      expect(
        towerHeroOf(saved(), data).equippedBySlot[slot],
        wear ? gear : worn[slot],
      );
      expect(tester.takeException(), isNull);
    }
  });
}
