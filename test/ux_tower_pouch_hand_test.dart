// The pouch step as a held hand (the user's answers of 7 December 2026): the
// backs lean and overlap, the name is no longer drawn on a plate (it stays for
// screen readers), the hint stays under each, and the hand fits 320 px in
// French.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() => towerPouchOverride = true);
  tearDown(() => towerPouchOverride = null);

  Future<List<int>> boot(
    WidgetTester tester,
    double width,
    AppLanguage lang,
    List<TowerPouch> pouches,
  ) async {
    final opened = <int>[];
    SharedPreferences.setMockInitialValues({'app_language': lang.name});
    usePhone(tester, Size(width, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(stitchedInkScheme(Brightness.dark)),
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.only(left: 76, right: 16),
              child: TowerPouchStep(pouches: pouches, onOpen: opened.add),
            ),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 8, realMs: 30);
    return opened;
  }

  testWidgets(
    'a hand of backs: no name plate, a name for readers, 320 FR fits',
    (tester) async {
      await tester.runAsync(loadAppFonts);
      final handle = tester.ensureSemantics();
      final start = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        rules: 7,
        data: data,
      );
      final run = towerAfterFight(
        start.copyWith(floor: 3),
        data,
        won: true,
        healthLeft: start.health,
      );
      final pouches = towerPouchesOf(run, data);
      expect(pouches.length, 3);

      final opened = await boot(tester, 320, AppLanguage.fr, pouches);
      expect(tester.takeException(), isNull, reason: 'the hand fits 320 px');
      for (var i = 0; i < 3; i++) {
        expect(find.byKey(Key('tower_pouch_$i')), findsOneWidget);
        // The hand stays inside the window.
        final r = tester.getRect(find.byKey(Key('tower_pouch_$i')));
        expect(r.left, greaterThanOrEqualTo(0), reason: 'pouch $i left');
        expect(r.right, lessThanOrEqualTo(320), reason: 'pouch $i right');
      }
      // The three names are not drawn, yet a reader still hears them.
      for (final p in pouches) {
        final name = pouchNameFor(p);
        expect(find.text(name), findsNothing, reason: '$name is not drawn');
        expect(
          find.bySemanticsLabel(name),
          findsOneWidget,
          reason: '$name stays for screen readers',
        );
      }
      // A tap on a back opens that pouch.
      await tester.tap(find.byKey(const Key('tower_pouch_1')));
      await settleRounds(tester, rounds: 4, realMs: 20);
      expect(opened, [1]);
      handle.dispose();
    },
  );
}

String pouchNameFor(TowerPouch p) =>
    const {
      'gear': 'Équipement',
      'supplies': 'Provisions',
      'purse': 'Bourse',
    }[p.id] ??
    p.id;
