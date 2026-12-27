// The Tower's entry (the user's note 24): one question and Enter over Art's
// door; a saved climb adds Continue under it; Enter opens the door, zooms onto
// the doorway and goes on to the hero's choice. The marks sit in the bar and
// the record line at the top of the Marks screen.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_entry_door.dart';
import 'package:narrative_data_app/screens/tower/tower_marks_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';
import 'package:narrative_data_app/widgets/ink_button.dart';

import 'package:narrative_data_app/widgets/tower_lights.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerEntryPlays = false);

  Future<void> boot(
    WidgetTester tester, {
    bool saved = false,
    Size size = const Size(384, 832),
    (double, double) bars = (0, 0),
  }) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final run = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'mage',
      rules: 7,
      data: data,
    ).copyWith(floor: 7);
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      if (saved) 'tower_run_v1': jsonEncode(run.toJson()),
    });
    usePhone(tester, size, bars: bars);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          // The app's own foot (main.dart): between the bars.
          builder: (context, child) => SafeArea(top: false, child: child!),
          home: const TowerStartScreen(),
        ),
      ),
    );
    await settleRounds(tester, rounds: 12, realMs: 20);
  }

  /// The thirty windows where the page draws them.
  List<Rect> windows(WidgetTester tester) {
    final plate = tester.getRect(find.byKey(const Key('tower_lights_plate')));
    final s = plate.width / towerLightsSize.width;
    return [
      for (final w in towerLightsWindows)
        Rect.fromLTRB(
          plate.left + w.left * s,
          plate.top + w.top * s,
          plate.left + w.right * s,
          plate.top + w.bottom * s,
        ),
    ];
  }

  for (final size in const [Size(384, 832), Size(360, 640)]) {
    for (final saved in [false, true]) {
      testWidgets(
          'no window lies behind a button, with the phone\'s bars: '
          '${size.width.toInt()}x${size.height.toInt()}, '
          '${saved ? 'a climb saved' : 'no climb'}', (tester) async {
        await boot(tester, saved: saved, size: size, bars: (41, 48));
        final all = windows(tester);
        expect(all, hasLength(30));
        for (final k in ['tower_climb', if (saved) 'tower_continue']) {
          final button = tester.getRect(find.byKey(Key(k)));
          expect(
            button.bottom,
            lessThanOrEqualTo(size.height - 48),
            reason: '$k is above the phone\'s bar',
          );
          for (var i = 0; i < all.length; i++) {
            expect(
              button.overlaps(all[i]),
              isFalse,
              reason: '$k lies on the window of floor ${i + 1}',
            );
          }
        }
        // A whole row under the title bar, or none.
        final bar = tester.getRect(find.byType(AppBar)).bottom;
        for (var i = 0; i < all.length; i++) {
          expect(
            all[i].top >= bar - 0.5 || all[i].bottom <= bar + 0.5,
            isTrue,
            reason: 'the bar cuts the window of floor ${i + 1}: ${all[i]}',
          );
        }
      });
    }
  }

  testWidgets(
      'the page: the tower\'s front and Enter; no Continue without a '
      'climb', (tester) async {
    await boot(tester);
    // The tower's thirty windows say what the question and the goal said
    // (the user's decision of 26 December 2026).
    expect(find.byKey(const Key('tower_enter_question')), findsNothing);
    expect(find.byKey(const Key('tower_lights')), findsOneWidget);
    expect(find.byKey(const Key('tower_climb')), findsOneWidget);
    expect(find.byKey(const Key('tower_continue')), findsNothing);
    expect(find.byKey(const Key('tower_entry_scene')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_button')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_total')), findsOneWidget);
    // Enter sits at the page's foot, on the path under the tower's door:
    // no window is behind it.
    final enter = tester.getRect(find.byKey(const Key('tower_climb')));
    expect(enter.top, greaterThan(832 * 0.75));
    expect(enter.bottom, lessThanOrEqualTo(832));
  });

  testWidgets('a saved climb: Continue is the main button, a new climb below', (
    tester,
  ) async {
    await boot(tester, saved: true);
    final cont = tester.getRect(find.byKey(const Key('tower_continue')));
    final enter = tester.getRect(find.byKey(const Key('tower_climb')));
    // Continue stands in Enter's place under the question; the new climb is
    // the second choice, lower down.
    expect(cont.bottom, lessThanOrEqualTo(enter.top));
    InkButton button(String k) => tester.widget<InkButton>(
          find
              .ancestor(
                  of: find.byKey(Key(k)), matching: find.byType(InkButton))
              .first,
        );
    expect(button('tower_continue').primary, isTrue);
    expect(button('tower_climb').primary, isFalse);
  });

  testWidgets('the record is quiet at the foot of the Marks screen (round 2)', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('tower_marks_button')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(find.byType(TowerMarksScreen), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_balance')), findsOneWidget);
    final line = find.byKey(const Key('tower_record_line'));
    // Below the balance: at the foot, not the head of the page.
    expect(
      tester.getTopLeft(line).dy,
      greaterThan(
        tester.getTopLeft(find.byKey(const Key('tower_marks_balance'))).dy,
      ),
    );
    expect(find.textContaining('Best floor 0'), findsOneWidget);
  });

  test('the zoom grows evenly and never shrinks', () {
    var last = 0.0;
    for (var i = 0; i <= 20; i++) {
      final z = towerEntryZoomScale(i / 20);
      expect(z, greaterThanOrEqualTo(last));
      last = z;
    }
    expect(towerEntryZoomScale(0), 1);
    expect(towerEntryZoomScale(1), greaterThanOrEqualTo(9));
  });

  testWidgets('Enter plays the door and the zoom, then the hero choice', (
    tester,
  ) async {
    towerEntryPlays = true;
    await boot(tester);
    await tester.tap(find.byKey(const Key('tower_climb')));
    await tester.pump(const Duration(milliseconds: 100));
    // The door is opening: the words have gone, no choice yet.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Choose'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(
      find.byKey(const Key('tower_climb')),
      findsNothing,
      reason: 'the hero choice has taken the screen',
    );
  });

  testWidgets('a tap skips the door and the zoom: the hero choice at once', (
    tester,
  ) async {
    towerEntryPlays = true;
    await boot(tester);
    await tester.tap(find.byKey(const Key('tower_climb')));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 400));
    expect(
      find.byKey(const Key('tower_climb')),
      findsOneWidget,
      reason: 'the door is still opening',
    );
    // One tap, then well under the 2.85 s: the choice has the screen.
    await tester.tap(find.byKey(const Key('tower_entry_skip')));
    await tester.pump(const Duration(milliseconds: 100));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(
      find.byKey(const Key('tower_climb')),
      findsNothing,
      reason: 'the hero choice has taken the screen',
    );
  });
}
