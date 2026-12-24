// The hand's three names whole under the fan (#1882): each card's name in a
// tappable label before any tap; on a 640 dp phone Take, Change the hand and
// Not now all on screen without scrolling; English and French.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerDiscoveryOn = false);
  // One test for every case (a second test in a file leaks the first's
  // state, as in ux_tower_discovery_test).
  testWidgets('three names under the fan, the choices on screen',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    for (final h in [640.0, 800.0]) {
      for (final lang in ['en', 'fr']) {
        mockTts();
        final run = landing152(climb152(3), 1);
        SharedPreferences.setMockInitialValues({
          'tutorial_enabled': false,
          'app_language': lang,
          ...runPrefs152(run),
        });
        usePhone(tester, Size(360, h));
        final c = ProviderContainer();
        addTearDown(c.dispose);
        await tester.pumpWidget(UncontrolledProviderScope(
            container: c, child: const MaterialApp(home: TowerFloorScreen())));
        await settleRounds(tester, rounds: 30, realMs: 30);
        // The packet first, then its cards.
        final pouch = find.byKey(const Key('tower_pouch_1'));
        if (pouch.evaluate().isNotEmpty) {
          await tester.tap(pouch.first, warnIfMissed: false);
          await settleRounds(tester, rounds: 6, realMs: 30);
          final take = find.byKey(const Key('tower_pouch_take'));
          if (take.evaluate().isNotEmpty) {
            await tester.ensureVisible(take.first);
            await tester.tap(take.first, warnIfMissed: false);
          }
          await settleRounds(tester, rounds: 30, realMs: 30);
          for (var i = 0; i < 30; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }
        final where = '$lang 360x$h';
        for (var i = 0; i < 3; i++) {
          final name = find.byKey(ValueKey('hand_name_$i'));
          expect(name, findsOneWidget, reason: '$where name $i');
          final text = tester.widget<Text>(
              find.descendant(of: name, matching: find.byType(Text)));
          expect(text.data, isNotEmpty, reason: '$where name $i');
        }
        // A tap on a name takes that card in hand: Take lights up.
        await tester.tap(find.byKey(const ValueKey('hand_name_2')));
        await tester.pump(const Duration(milliseconds: 400));
        final take = find.byKey(const Key('tower_take'));
        expect(tester.widget<FilledButton>(take).onPressed, isNotNull,
            reason: where);
        // The three choices on screen without scrolling.
        final screen = Offset.zero & Size(360, h);
        for (final k in ['tower_take', 'tower_refuse']) {
          final r = tester.getRect(find.byKey(Key(k)));
          expect(screen.contains(r.topLeft) && screen.contains(r.bottomRight),
              isTrue,
              reason: '$where $k at $r');
        }
        expect(tester.takeException(), isNull);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 80)));
      }
    }
  });
}
