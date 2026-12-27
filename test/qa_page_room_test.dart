// QA guard (the hero hidden behind the die's strip, 25 December 2026): every
// page is told the room it really has. The app is drawn between the phone's
// bars (main.dart), while MediaQuery told the whole screen, so whatever was
// counted from its size stood too low or grew too tall on a real phone. Here
// a page, a dialog, a sheet and an overlay each read MediaQuery.sizeOf, and it
// must be the very box they are drawn in, with bars, without, and on wide
// windows with side margins.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/main.dart';

import 'support/mocks.dart';
import 'support/pump.dart';

/// The windows: their size, then left, top, right and bottom bars.
const _windows = [
  (Size(360, 800), EdgeInsets.zero),
  (Size(360, 640), EdgeInsets.fromLTRB(0, 24, 0, 48)),
  (Size(384, 832), EdgeInsets.fromLTRB(0, 41, 0, 48)),
  (Size(412, 915), EdgeInsets.fromLTRB(0, 48, 0, 24)),
  // A phone on its side, its camera and its buttons at the sides.
  (Size(844, 390), EdgeInsets.fromLTRB(41, 0, 48, 0)),
  // Wider than the app's readable width: it keeps margins.
  (Size(1600, 900), EdgeInsets.zero),
  (Size(1600, 900), EdgeInsets.fromLTRB(0, 24, 0, 48)),
];

void main() {
  setUp(rootBundle.clear);

  // At 2.5 pixels to the dp too: the bars come in pixels, the room in dp.
  for (final ratio in [1.0, 2.5]) {
    testWidgets('every page is told the room it has (ratio $ratio)', (
      tester,
    ) async {
      mockTts();
      final wrong = <String>[];
      for (final (window, bars) in _windows) {
        SharedPreferences.setMockInitialValues({'tutorial_enabled': false});
        usePhone(tester, window * ratio, pixelRatio: ratio);
        final inset = FakeViewPadding(
          left: bars.left * ratio,
          top: bars.top * ratio,
          right: bars.right * ratio,
          bottom: bars.bottom * ratio,
        );
        tester.view.padding = inset;
        tester.view.viewPadding = inset;
        await tester.pumpWidget(
          ProviderScope(key: UniqueKey(), child: const MyApp()),
        );
        await settleRounds(tester, rounds: 4, realMs: 20);
        final where =
            '${window.width.round()}x${window.height.round()} '
            '(bars ${bars.left.round()}, ${bars.top.round()}, '
            '${bars.right.round()}, ${bars.bottom.round()})';

        // The box the pages are drawn in: never under a bar.
        final navigator = find.byType(Navigator).first;
        final room = tester.getRect(navigator);
        final free = bars.deflateRect(Offset.zero & window);
        if (room.left < free.left - .5 ||
            room.top < free.top - .5 ||
            room.right > free.right + .5 ||
            room.bottom > free.bottom + .5) {
          wrong.add('$where: the pages ($room) go under the bars ($free)');
        }

        void check(String what, BuildContext context) {
          final told = MediaQuery.sizeOf(context);
          if ((told.width - room.width).abs() > .5 ||
              (told.height - room.height).abs() > .5) {
            wrong.add('$where: $what is told $told, its room is ${room.size}');
          }
        }

        const page = Key('qa_room_page'), pop = Key('qa_room_pop');
        final nav = tester.state<NavigatorState>(navigator);
        check('the first screen', nav.context);
        unawaited(
          nav.push(
            MaterialPageRoute<void>(
              builder: (_) => const Scaffold(body: SizedBox.expand(key: page)),
            ),
          ),
        );
        await settleRounds(tester, rounds: 6, realMs: 5);
        final on = tester.element(find.byKey(page));
        check('a page', on);
        final drawn = tester.getSize(find.byKey(page));
        if ((drawn.height - room.height).abs() > .5) {
          wrong.add('$where: a page is $drawn, its room ${room.size}');
        }

        unawaited(
          showDialog<void>(
            context: on,
            builder: (_) => const SizedBox(key: pop),
          ),
        );
        await settleRounds(tester, rounds: 4, realMs: 5);
        check('a dialog', tester.element(find.byKey(pop)));
        nav.pop();
        await settleRounds(tester, rounds: 4, realMs: 5);

        unawaited(
          showModalBottomSheet<void>(
            context: on,
            builder: (_) => const SizedBox(key: pop, height: 80),
          ),
        );
        await settleRounds(tester, rounds: 4, realMs: 5);
        check('a sheet', tester.element(find.byKey(pop)));
        nav.pop();
        await settleRounds(tester, rounds: 4, realMs: 5);

        final entry = OverlayEntry(builder: (_) => const SizedBox(key: pop));
        Overlay.of(on).insert(entry);
        await tester.pump();
        check('an overlay', tester.element(find.byKey(pop)));
        entry.remove();
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 2));
      }
      expect(wrong, isEmpty, reason: '\n${wrong.join('\n')}');
    });
  }
}
