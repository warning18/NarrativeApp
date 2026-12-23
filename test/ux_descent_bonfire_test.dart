// The Green Descent's stops in the Tower's bonfire scene (v2.10.452): an
// ordinary fight node, a trader's stop and a rest each stand on the fire (the
// hero seated, the trader across it), not on the old Fight button page.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun on(int seed, DescentNode node) {
    final map = descentMapOf(seed);
    final path = <String>[node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values
          .firstWhere((p) => p.depth == up.depth - 1 && p.next.contains(up.id));
      path.insert(0, up.id);
    }
    final start = descentStart(
        seed: seed, raceId: 'human', professionId: 'warrior', data: data);
    return start.copyWith(
        floor: node.depth, path: path, status: TowerStatus.climbing);
  }

  (int, DescentNode) pickNode(bool Function(int, DescentNode) ok) {
    for (var seed = 1; seed < 40; seed++) {
      for (final n in descentMapOf(seed).nodes.values) {
        if (n.depth >= 2 && n.depth <= 10 && ok(seed, n)) return (seed, n);
      }
    }
    throw StateError('no such node');
  }

  testWidgets('a fight node, a trader and a rest stand on the bonfire',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final was = towerBonfireOn;
    towerBonfireOn = true;
    addTearDown(() => towerBonfireOn = was);
    final cases = <String, (int, DescentNode)>{
      'fight': pickNode((s, n) {
        if (descentStopKindOf(n) != null || n.kind != DescentNodeKind.fight) {
          return false;
        }
        final f = towerFloorOf(on(s, n), data);
        return !f.ambush && !f.elite && !f.elitePack;
      }),
      'shop': pickNode((s, n) => descentStopKindOf(n) == DescentStopKind.shop),
      'rest': pickNode((s, n) => descentStopKindOf(n) == DescentStopKind.rest),
      // The trader's store after "Approcher": open at the stop, on the fire.
      'store': pickNode((s, n) => descentStopKindOf(n) == DescentStopKind.shop),
    };
    for (final entry in cases.entries) {
      final base = on(entry.value.$1, entry.value.$2);
      final run =
          entry.key == 'store' ? descentChooseStop(base, data, 0) : base;
      SharedPreferences.setMockInitialValues({
        'app_language': 'fr',
        'tower_run_v1': jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      usePhone(tester, const Size(360, 740));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container
          .read(appLanguageProvider.notifier)
          .setLanguage(AppLanguage.fr);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: buildAppTheme(
              container.read(appPaletteProvider).schemeFor(Brightness.light)),
          home: const TowerFloorScreen(),
        ),
      ));
      await settleRounds(tester, rounds: 24, realMs: 30);
      expect(find.byType(TowerBonfireStage), findsOneWidget,
          reason: '${entry.key}: the bonfire scene');
      if (entry.key == 'store') {
        expect(descentStoreWaiting(run), isTrue);
        expect(find.byKey(const Key('tower_merchant')), findsOneWidget,
            reason: 'the trader\'s stall');
        await tester
            .ensureVisible(find.byKey(const Key('tower_merchant_leave')));
        await tester.tap(find.byKey(const Key('tower_merchant_leave')));
        await settleRounds(tester, rounds: 24, realMs: 30);
        expect(find.byKey(const Key('tower_merchant')), findsNothing);
        expect(descentStoreWaiting(container.read(towerProvider).value!.run!),
            isFalse,
            reason: 'Leave closes the store');
        await tester.pumpWidget(const SizedBox());
        continue;
      }
      expect(
          find.byWidgetPredicate((w) =>
              w is Text && (w.data ?? '').toLowerCase().contains('profondeur')),
          findsWidgets,
          reason: '${entry.key}: the depth');
      expect(find.text('Entrer au combat'), findsNothing,
          reason: '${entry.key}: no old Fight button');
      // A trader's or rest stop shows the hero's health under the depth, and
      // Vica sits by him.
      if (entry.key == 'shop' || entry.key == 'rest') {
        expect(find.byKey(const Key('tower_descent_health')), findsOneWidget,
            reason: '${entry.key}: the health band');
        expect(
            tester
                .widget<TowerBonfireStage>(find.byType(TowerBonfireStage))
                .dog,
            isTrue,
            reason: '${entry.key}: Vica by the fire');
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
