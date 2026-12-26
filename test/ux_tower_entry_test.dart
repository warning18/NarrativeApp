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

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerEntryPlays = false);

  Future<void> boot(WidgetTester tester, {bool saved = false}) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    final run = towerStart(
            seed: 5,
            raceId: 'human',
            professionId: 'mage',
            rules: 7,
            data: data)
        .copyWith(floor: 7);
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      if (saved) 'tower_run_v1': jsonEncode(run.toJson()),
    });
    usePhone(tester, const Size(384, 832));
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: TowerStartScreen())));
    await settleRounds(tester, rounds: 12, realMs: 20);
  }

  testWidgets('the page: a question and Enter; no Continue without a climb',
      (tester) async {
    await boot(tester);
    expect(find.byKey(const Key('tower_enter_question')), findsOneWidget);
    expect(find.byKey(const Key('tower_climb')), findsOneWidget);
    expect(find.byKey(const Key('tower_continue')), findsNothing);
    expect(find.byKey(const Key('tower_entry_scene')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_button')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_total')), findsOneWidget);
    // Enter sits above the door, in the wall (door at 130..250 of 320).
    final enter = tester.getRect(find.byKey(const Key('tower_climb')));
    final scene = tester.getRect(find.byKey(const Key('tower_entry_scene')));
    expect(enter.bottom, lessThan(scene.top + scene.height * 130 / 320));
  });

  testWidgets('a saved climb: Continue is the main button, a new climb below',
      (tester) async {
    await boot(tester, saved: true);
    final cont = tester.getRect(find.byKey(const Key('tower_continue')));
    final enter = tester.getRect(find.byKey(const Key('tower_climb')));
    // Continue stands in Enter's place under the question; the new climb is
    // the second choice, lower down.
    expect(cont.bottom, lessThanOrEqualTo(enter.top));
    InkButton button(String k) => tester.widget<InkButton>(find
        .ancestor(of: find.byKey(Key(k)), matching: find.byType(InkButton))
        .first);
    expect(button('tower_continue').primary, isTrue);
    expect(button('tower_climb').primary, isFalse);
  });

  testWidgets('the record is quiet at the foot of the Marks screen (round 2)',
      (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('tower_marks_button')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(find.byType(TowerMarksScreen), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_balance')), findsOneWidget);
    final line = find.byKey(const Key('tower_record_line'));
    // Below the balance: at the foot, not the head of the page.
    expect(
        tester.getTopLeft(line).dy,
        greaterThan(tester
            .getTopLeft(find.byKey(const Key('tower_marks_balance')))
            .dy));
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

  testWidgets('Enter plays the door and the zoom, then the hero choice',
      (tester) async {
    towerEntryPlays = true;
    await boot(tester);
    await tester.tap(find.byKey(const Key('tower_climb')));
    await tester.pump(const Duration(milliseconds: 100));
    // The door is opening: the words have gone, no choice yet.
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Choose'), findsNothing);
    await tester.pump(const Duration(seconds: 4));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(find.byKey(const Key('tower_climb')), findsNothing,
        reason: 'the hero choice has taken the screen');
  });
}
