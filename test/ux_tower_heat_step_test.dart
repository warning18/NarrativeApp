// The Heat step (v2.10.138, one choice a screen): a new climb asks its Heat
// on a screen of its own, not on the door. The door holds one card (Continue,
// or Climb), Marks in its corner; Climb opens the step once a Heat level is
// open; the step has the ladder and à la carte (2 or 3 of the five rules,
// locked until a win at Smoke), and its Climb answers the Heat. One test
// (a second leaks state).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_heat_carte.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_heat_step.dart';
import 'package:narrative_data_app/screens/tower/tower_heat_view.dart';
import 'package:narrative_data_app/screens/tower/tower_start_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';

TowerProgress _progress(
  int heatWon, {
  Map<String, int> best = const {},
  Set<String> won = const {},
}) => TowerProgress(
  marks: 120,
  bestFloor: 14,
  runs: 9,
  wins: heatWon < 0 ? 0 : 3,
  heatWon: heatWon,
  carteBest: best,
  carteWon: won,
);

void main() {
  testWidgets('the door asks the Heat on a step of its own', (t) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      towerMarksPrefsKey: jsonEncode(_progress(1).toJson()),
    });
    usePhone(t, const Size(360, 800));
    await t.pumpWidget(
      const ProviderScope(child: MaterialApp(home: TowerStartScreen())),
    );
    await settleRounds(t, rounds: 12, realMs: 30);
    // The door: one card with Climb, Marks in the corner, no picker.
    expect(find.byKey(const Key('tower_climb')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_button')), findsOneWidget);
    expect(find.byKey(const Key('tower_marks_total')), findsOneWidget);
    expect(find.byKey(const Key('tower_heat_1')), findsNothing);
    await t.tap(find.byKey(const Key('tower_climb')));
    await settleRounds(t, rounds: 12, realMs: 30);
    // The step: the ladder (open levels and the next locked).
    expect(find.byKey(const Key('tower_heat_climb')), findsOneWidget);
    expect(find.byKey(const Key('tower_heat_1')), findsOneWidget);
    await t.pumpWidget(const SizedBox());

    // The step answers the Heat: the ladder's pick.
    int? answer;
    Future<void> openStep(TowerProgress progress) async {
      answer = null;
      await t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Builder(
              builder: (context) => Scaffold(
                body: Center(
                  child: TextButton(
                    key: const Key('go'),
                    onPressed: () async => answer = await Navigator.of(context)
                        .push<int>(
                          MaterialPageRoute(
                            builder: (_) =>
                                TowerHeatStepScreen(progress: progress),
                          ),
                        ),
                    child: const Text('go'),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.tap(find.byKey(const Key('go')));
      await settleRounds(t, rounds: 12, realMs: 30);
    }

    await openStep(_progress(1));
    await t.tap(find.byKey(const Key('tower_heat_1')));
    await t.pump();
    await t.tap(find.byKey(const Key('tower_heat_climb')));
    await settleRounds(t, rounds: 12, realMs: 30);
    expect(answer, 1);

    // À la carte is locked until a win at Smoke.
    await openStep(_progress(1));
    await t.tap(find.byKey(const Key('tower_heat_tab_carte')));
    await t.pump();
    expect(find.byKey(const Key('tower_carte_locked')), findsOneWidget);
    expect(find.byKey(const Key('tower_carte_embers')), findsNothing);
    await t.pageBack();
    await settleRounds(t, rounds: 8, realMs: 30);

    // Open: pick 2 or 3; Climb waits for two; a fourth is off.
    await openStep(
      _progress(2, best: {'embers+smoke': 12}, won: {'embers+smoke'}),
    );
    await t.tap(find.byKey(const Key('tower_heat_tab_carte')));
    await t.pump();
    expect(find.text('Pick 2 or 3 rules.'), findsOneWidget);
    // One pick: Climb does nothing yet.
    await t.tap(find.byKey(const Key('tower_carte_embers')));
    await t.pump();
    await t.tap(find.byKey(const Key('tower_heat_climb')));
    await settleRounds(t, rounds: 6, realMs: 30);
    expect(find.byKey(const Key('tower_heat_climb')), findsOneWidget);
    expect(answer, isNull);
    // Two picks: the marks line and the set's record.
    await t.tap(find.byKey(const Key('tower_carte_smoke')));
    await t.pump();
    expect(find.text('Marks ×1.4'), findsOneWidget);
    expect(find.byKey(const Key('tower_carte_footer')), findsOneWidget);
    expect(find.text('Best floor 12 · won'), findsOneWidget);
    expect(find.byKey(const Key('tower_carte_record')), findsOneWidget);
    // Three picks, the fourth rule is off.
    await t.tap(find.byKey(const Key('tower_carte_flame')));
    await t.pump();
    await t.tap(find.byKey(const Key('tower_carte_ash')));
    await t.pump();
    expect(
      find.text('Marks ×1.65'),
      findsOneWidget,
      reason: 'embers, smoke and flame: 1 + .2 + .2 + .25',
    );
    // Un-pick flame; climb with embers + smoke.
    await t.tap(find.byKey(const Key('tower_carte_flame')));
    await t.pump();
    await t.tap(find.byKey(const Key('tower_heat_climb')));
    await settleRounds(t, rounds: 12, realMs: 30);
    expect(
      answer,
      towerCarteHeatOf({TowerHeatRule.embers, TowerHeatRule.smoke}),
    );
    expect(towerCartePicksOf(answer!), [
      TowerHeatRule.embers,
      TowerHeatRule.smoke,
    ]);
    expect(TowerHeatChip, isNotNull);
  });
}
