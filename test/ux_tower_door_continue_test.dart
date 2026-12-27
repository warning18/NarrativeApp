// On the Tower's door with a climb under way (#1764, #1851), with the phone's
// status and navigation bars and the app's own foot (main.dart: between the
// bars, 12 above the foot): Continue, the main button, and the new climb, the
// second choice, are both whole in the room and tappable, Continue above,
// with the Green Descent's card at the foot or without it.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  tearDown(() => descentOverride = null);
  final data = towerDataFromAssets();
  for (final size in const [Size(360, 640), Size(360, 780), Size(412, 892)]) {
    for (final card in [true, false]) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()}, card $card', (
        tester,
      ) async {
        await tester.runAsync(loadAppFonts);
        mockTts();
        descentOverride = card;
        final run = towerStart(
          seed: 3,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
        ).copyWith(floor: 7);
        SharedPreferences.setMockInitialValues({
          'app_language': 'fr',
          'tutorial_enabled': false,
          'tower_run_v1': jsonEncode(run.toJson()),
        });
        usePhone(tester, size, bars: (24, 48));
        final container = ProviderContainer();
        addTearDown(container.dispose);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light),
              ),
              builder: (context, child) => SafeArea(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: child,
                ),
              ),
              home: const TowerStartScreen(),
            ),
          ),
        );
        await settleRounds(tester, rounds: 12, realMs: 20);
        final foot = size.height - 48 - 12;
        final cont = find.byKey(const Key('tower_continue'));
        final enter = find.byKey(const Key('tower_climb'));
        for (final (name, f) in [('Continue', cont), ('new climb', enter)]) {
          final r = tester.getRect(f);
          expect(r.top, greaterThanOrEqualTo(24), reason: '$name $r');
          expect(r.bottom, lessThanOrEqualTo(foot), reason: '$name $r');
          expect(f.hitTestable(), findsOneWidget, reason: name);
        }
        expect(
          tester.getRect(cont).bottom,
          lessThanOrEqualTo(tester.getRect(enter).top),
        );
        // The floor is the button's own second line (the user's decision of
        // 26 December 2026: a short stack at the foot).
        expect(find.byKey(const Key('tower_continue_floor')), findsNothing);
        final floor = find.descendant(
          of: cont,
          matching: find.textContaining('Étage 7 sur 30'),
        );
        expect(floor, findsOneWidget);
        // Both lines fit: inside the button, none cut.
        final words = find.descendant(
          of: floor,
          matching: find.byType(RichText),
        );
        expect(
          tester.renderObject<RenderParagraph>(words).didExceedMaxLines,
          isFalse,
        );
        final button = tester.getRect(cont);
        final text = tester.getRect(words);
        expect(text.top, greaterThanOrEqualTo(button.top));
        expect(text.bottom, lessThanOrEqualTo(button.bottom));
        expect(text.left, greaterThanOrEqualTo(button.left));
        expect(text.right, lessThanOrEqualTo(button.right));
        if (card) {
          final c = tester.getRect(find.byKey(const Key('tower_descent_card')));
          expect(tester.getRect(enter).overlaps(c), isFalse);
          // The card is one line: its sentence is said on a tap of its name.
          expect(find.textContaining('24 profondeurs'), findsNothing);
          await tester.tap(find.byKey(const Key('tower_descent_about')));
          await settleRounds(tester, rounds: 6, realMs: 20);
          expect(find.textContaining('24 profondeurs'), findsOneWidget);
          // The notice leaves by itself.
          await tester.pump(const Duration(seconds: 8));
          await tester.pump(const Duration(seconds: 1));
        }
        await tester.pumpWidget(const SizedBox());
      });
    }
  }
}
