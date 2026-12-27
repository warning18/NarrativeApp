// The hand with no row of names under the fan (the user's less-is-more
// review, 2.10.519: the card in hand says its name): Take, Change the hand
// and Not now stay fixed at the foot, whole on screen, with no card held and
// with one held (a tap on the card); the swipe hint only until a first
// card is taken; measured once the hand has settled: 320
// wide in French at 1.3x, 360x640 and 360x800, English and French.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_ladder.dart'
    show TowerLadder;
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerCardTakenId;

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerDiscoveryOn = false);
  // One test for every case (a second test in a file leaks the first's
  // state, as in ux_tower_discovery_test).
  testWidgets('no names under the fan, the choices on screen', (tester) async {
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
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: c,
            child: const MaterialApp(home: TowerFloorScreen()),
          ),
        );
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
          expect(
            find.byKey(const Key('tower_pinned_actions')),
            findsOneWidget,
            reason: '$where $when: the buttons fixed at the foot',
          );
          for (final k in ['tower_take', 'tower_hand_change', 'tower_refuse']) {
            final f = find.byKey(Key(k));
            expect(f, findsOneWidget, reason: '$where $when $k');
            final r = tester.getRect(f);
            expect(
              screen.contains(r.topLeft) && screen.contains(r.bottomRight),
              isTrue,
              reason: '$where $when $k at $r',
            );
          }
        }

        // No row of names under the fan any more.
        expect(
          find.byKey(const ValueKey('hand_name_0')),
          findsNothing,
          reason: where,
        );
        // No rail on a card table: the hand takes the whole width, the
        // floor's number sits small before the health (as by the fire).
        expect(find.byType(TowerLadder), findsNothing, reason: where);
        expect(
          find.byKey(const Key('tower_health_band_floor')),
          findsOneWidget,
          reason: where,
        );
        await settled();
        // The side cards show enough to be told apart and tapped: 48 dp of
        // their own width beside the front one; each is named for a screen
        // reader.
        final cards = [
          for (var i = 0; i < 3; i++) find.byKey(Key('tower_card_$i')).first,
        ];
        final r = [for (final c in cards) tester.getRect(c)];
        expect(
          r[1].left - r[0].left,
          greaterThanOrEqualTo(48),
          reason: '$where: the left card ${r[0]} under ${r[1]}',
        );
        expect(
          r[2].right - r[1].right,
          greaterThanOrEqualTo(48),
          reason: '$where: the right card ${r[2]} under ${r[1]}',
        );
        final handle = tester.ensureSemantics();
        for (var i = 0; i < 3; i++) {
          expect(
            tester.getSemantics(cards[i]).label,
            isNotEmpty,
            reason: '$where: card $i named for a screen reader',
          );
        }
        handle.dispose();
        await settled();
        whole('none held');
        // The swipe hint is told until the first card taken, never after.
        expect(
          find.byKey(const Key('tower_card_hint')),
          findsOneWidget,
          reason: '$where: the hint before any card taken',
        );
        c
            .read(towerDiscoveryProvider.notifier)
            .reach(towerCardTakenId, tell: false);
        await settled();
        expect(
          find.byKey(const Key('tower_card_hint')),
          findsNothing,
          reason: '$where: no hint once a card was taken',
        );
        // A tap on a card takes it in hand: Take lights up.
        await tester.tap(
          find.byKey(const Key('tower_card_2')).first,
          warnIfMissed: false,
        );
        await settled();
        final take = find.byKey(const Key('tower_take'));
        expect(
          tester.widget<FilledButton>(take).onPressed,
          isNotNull,
          reason: where,
        );
        whole('a card held');
        // With a card in hand, each other card keeps its own strip beside it,
        // to be seen and tapped (no name under the fan reaches a hidden one).
        for (final h in [0, 1, 2]) {
          await tester.tap(
            find.byKey(Key('tower_card_$h')).first,
            warnIfMissed: false,
          );
          await settled();
          final q = [
            for (var i = 0; i < 3; i++)
              tester.getRect(find.byKey(Key('tower_card_$i')).first),
          ];
          for (var i = 0; i < h; i++) {
            expect(
              q[i + 1].left - q[i].left,
              greaterThanOrEqualTo(48),
              reason: '$where held $h: card $i ${q[i]} under ${q[i + 1]}',
            );
          }
          for (var i = h + 1; i < 3; i++) {
            expect(
              q[i].right - q[i - 1].right,
              greaterThanOrEqualTo(48),
              reason: '$where held $h: card $i ${q[i]} under ${q[i - 1]}',
            );
          }
        }
        expect(tester.takeException(), isNull);
        tester.platformDispatcher.clearTextScaleFactorTestValue();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 80)),
        );
      }
    }
  });
}
