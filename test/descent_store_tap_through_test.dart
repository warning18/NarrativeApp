// A Green Descent's stop store, tapped through on the floor screen: the
// stop's choice opens its store by the fire (a trader's "Approcher", the
// camp's trade, the pool's bargain); a run saved there reopens on the store;
// Leave goes on to the way down, saved too; a way taken is the next depth.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun on(int seed, DescentNode node) {
    final map = descentMapOf(seed);
    final path = <String>[node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values.firstWhere(
        (p) => p.depth == up.depth - 1 && p.next.contains(up.id),
      );
      path.insert(0, up.id);
    }
    return descentStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: node.depth, path: path, status: TowerStatus.climbing);
  }

  TowerRun pick(bool Function(TowerRun) ok) {
    for (var seed = 1; seed < 40; seed++) {
      for (final n in descentMapOf(seed).nodes.values) {
        if (n.depth < 2 || n.depth > 10) continue;
        final run = on(seed, n);
        if (ok(run)) return run;
      }
    }
    throw StateError('no such stop');
  }

  Future<ProviderContainer> boot(WidgetTester tester, TowerRun run) async {
    // The game data an earlier test of the file loaded came in its own zone:
    // read again here.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 740));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await container
        .read(appLanguageProvider.notifier)
        .setLanguage(AppLanguage.en);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          key: UniqueKey(),
          theme: buildAppTheme(
            container.read(appPaletteProvider).schemeFor(Brightness.light),
          ),
          home: const TowerFloorScreen(),
        ),
      ),
    );
    await settleRounds(tester, rounds: 24, realMs: 30);
    return container;
  }

  Future<void> tap(WidgetTester tester, Key key) async {
    await tester.ensureVisible(find.byKey(key));
    await tester.tap(find.byKey(key));
    await settleRounds(tester, rounds: 24, realMs: 30);
  }

  // The stop's kind, the choice that opens its store, the card it opens and
  // the button that leaves it.
  final cases = <String, (bool Function(TowerRun), int, String, String)>{
    'trader': (
      (r) => descentStopOf(r)?.kind == DescentStopKind.shop,
      0,
      'tower_merchant',
      'tower_merchant_leave',
    ),
    'camp': (
      (r) => descentStopOf(r)?.event == DescentEvent.camp,
      0,
      'tower_merchant',
      'tower_merchant_leave',
    ),
    'pool': (
      (r) => descentStopOf(r)?.event == DescentEvent.pool,
      1,
      'tower_bargain',
      'tower_bargain_refuse',
    ),
  };

  for (final MapEntry(key: name, value: c) in cases.entries) {
    testWidgets('$name: stop, store, saved, Leave, saved, way, next depth', (
      tester,
    ) async {
      final start = pick(c.$1);
      var container = await boot(tester, start);
      TowerRun now() => container.read(towerProvider).value!.run!;

      // The stop's choice.
      await tap(tester, Key('tower_descent_stop_choice_${c.$2}'));
      if (find
          .byKey(const Key('tower_descent_stop_continue'))
          .evaluate()
          .isNotEmpty) {
        await tap(tester, const Key('tower_descent_stop_continue'));
      }
      expect(descentStoreWaiting(now()), isTrue, reason: '$name: it waits');
      expect(find.byKey(Key(c.$3)), findsOneWidget, reason: '$name: open');
      expect(
        find.byKey(const Key('tower_descent_route')),
        findsNothing,
        reason: '$name: no way down while the store waits',
      );

      // Saved there: the store again.
      final saved = now();
      await tester.pumpWidget(const SizedBox());
      container = await boot(tester, saved);
      expect(
        find.byKey(Key(c.$3)),
        findsOneWidget,
        reason: '$name: reopened on the store',
      );

      // Leave: the way down.
      await tap(tester, Key(c.$4));
      expect(descentStoreWaiting(now()), isFalse, reason: '$name: left');
      expect(
        find.byKey(const Key('tower_descent_route')),
        findsOneWidget,
        reason: '$name: the way down',
      );

      // Saved there: the way down again.
      final left = now();
      await tester.pumpWidget(const SizedBox());
      container = await boot(tester, left);
      expect(
        find.byKey(const Key('tower_descent_route')),
        findsOneWidget,
        reason: '$name: reopened on the way down',
      );

      // A way taken: the next depth.
      final way = find.byWidgetPredicate(
        (w) =>
            w.key is ValueKey<String> &&
            (w.key as ValueKey<String>).value.startsWith('descent_way_'),
      );
      expect(way, findsWidgets, reason: '$name: a way to pick');
      await tester.ensureVisible(way.first);
      await tester.tap(way.first);
      await settleRounds(tester, rounds: 6, realMs: 30);
      await tap(tester, const Key('descent_go'));
      expect(
        now().path.length,
        left.path.length + 1,
        reason: '$name: one node further down',
      );
      expect(descentNeedsRoute(now()), isFalse, reason: '$name: on its way');
      await tester.pumpWidget(const SizedBox());
    });
  }
}
