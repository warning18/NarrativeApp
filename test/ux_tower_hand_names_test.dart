// The hand's three names whole under the fan (#1882): each card's name in a
// tappable label before any tap. Take, Change the hand and Not now stay
// fixed at the foot, whole on screen, with no card held and with one held,
// measured once the hand has settled: 320 wide in French at 1.3x, 360x640
// and 360x800, English and French.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/widgets/fit_words_text.dart';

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
    for (final (w, h, scale) in [
      (360.0, 640.0, 1.0),
      (360.0, 800.0, 1.0),
      (320.0, 640.0, 1.3),
    ]) {
      for (final lang in ['en', 'fr']) {
        if (scale != 1.0 && lang == 'en') continue;
        mockTts();
        final run = landing152(climb152(3), 1);
        SharedPreferences.setMockInitialValues({
          'tutorial_enabled': false,
          'app_language': lang,
          ...runPrefs152(run),
        });
        usePhone(tester, Size(w, h));
        tester.platformDispatcher.textScaleFactorTestValue = scale;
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
        final where = '$lang ${w.round()}x${h.round()} x$scale';
        final screen = Offset.zero & Size(w, h);
        Future<void> settled() async {
          for (var i = 0; i < 20; i++) {
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        void whole(String when) {
          expect(find.byKey(const Key('tower_pinned_actions')), findsOneWidget,
              reason: '$where $when: the buttons fixed at the foot');
          for (final k in ['tower_take', 'tower_hand_change', 'tower_refuse']) {
            final f = find.byKey(Key(k));
            expect(f, findsOneWidget, reason: '$where $when $k');
            final r = tester.getRect(f);
            expect(screen.contains(r.topLeft) && screen.contains(r.bottomRight),
                isTrue,
                reason: '$where $when $k at $r');
          }
        }

        for (var i = 0; i < 3; i++) {
          final name = find.byKey(ValueKey('hand_name_$i'));
          expect(name, findsOneWidget, reason: '$where name $i');
          final text = tester.widget<FitWordsText>(
              find.descendant(of: name, matching: find.byType(FitWordsText)));
          expect(text.text, isNotEmpty, reason: '$where name $i');
        }
        await settled();
        whole('none held');
        // A tap on a name takes that card in hand: Take lights up.
        await tester.tap(find.byKey(const ValueKey('hand_name_2')),
            warnIfMissed: false);
        await settled();
        final take = find.byKey(const Key('tower_take'));
        expect(tester.widget<FilledButton>(take).onPressed, isNotNull,
            reason: where);
        whole('a card held');
        expect(tester.takeException(), isNull);
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 80)));
      }
    }
  });
}
