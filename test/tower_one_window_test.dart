// One window at a time on a landing (#1942): while the arrival's window (the
// weather, the foes' traits) is up, the "sudden event" card and the event's
// sheet wait; they come one after the other as each is closed.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_popins.dart'
    show towerEventHeaded, towerEventOneSheet;

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() => towerArrivalWeatherStays = true);
  tearDown(() => towerArrivalWeatherStays = false);

  testWidgets('the arrival, then the event\'s card, then its choice',
      (tester) async {
    // The first landing of each kind that asks a choice, from the bot's climbs.
    final found = <TowerEventKind, TowerRun>{};
    for (var seed = 1; seed <= 60 && found.length < 4; seed++) {
      playTowerRun(
          seed: seed,
          data: data,
          professionId: 'warrior',
          onTable: (run, i) {
            final next = towerPick(run, data, i);
            final step = towerLandingStepOf(next, data);
            if (step != TowerLandingStep.event &&
                step != TowerLandingStep.store) {
              return;
            }
            // A floor with something to announce: a plain one shows no
            // arrival (2.10.551).
            if (towerArrivalEffectsOf(next, towerFloorEffectsOf(next, data))
                .isEmpty) {
              return;
            }
            found.putIfAbsent(towerEventOf(next, data)!.kind!, () => next);
          });
    }
    expect(found.keys.toSet(), {
      TowerEventKind.shortcut,
      TowerEventKind.parley,
      TowerEventKind.bargain,
      TowerEventKind.merchant,
    });

    mockTts();
    usePhone(tester, const Size(384, 832));
    final arrival = find.byType(TowerArrival);
    final card = find.byKey(const Key('tower_event_intro'));
    final sheet = find.byKey(const Key('tower_event_modal'));
    for (final MapEntry(key: kind, value: run) in found.entries) {
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      await tester.pumpWidget(ProviderScope(
          key: ValueKey(kind),
          child: const MaterialApp(home: TowerFloorScreen())));
      // From the very first frame, never two at once.
      for (var i = 0; i < 40 && arrival.evaluate().isEmpty; i++) {
        await settleRounds(tester, rounds: 1, realMs: 20);
        expect(card, findsNothing, reason: '${kind.name}: before the arrival');
      }
      expect(arrival, findsOneWidget, reason: kind.name);
      expect(card, findsNothing, reason: '${kind.name}: under the arrival');
      expect(sheet, findsNothing, reason: kind.name);

      tester.widget<TowerArrival>(arrival).onClose();
      await settleRounds(tester, rounds: 8, realMs: 20);
      expect(arrival, findsNothing);
      // The shortcut and the parley open at once in one sheet, headed by
      // their picture and title (less is more, round 2): no card first.
      if (towerEventOneSheet.contains(kind)) {
        expect(card, findsNothing, reason: '${kind.name}: one sheet');
        expect(sheet, findsOneWidget, reason: kind.name);
        // The event's picture and title head it; a Bargain's character heads
        // its own card.
        expect(find.byKey(const Key('tower_event_head')),
            towerEventHeaded.contains(kind) ? findsOneWidget : findsNothing,
            reason: '${kind.name}: the sheet says what it is');
        await tester.pumpWidget(const SizedBox());
        continue;
      }
      expect(card, findsOneWidget, reason: '${kind.name}: its turn');
      expect(sheet, findsNothing, reason: kind.name);

      await tester.tap(card);
      await settleRounds(tester, rounds: 12, realMs: 20);
      expect(card, findsNothing);
      if (kind != TowerEventKind.merchant) {
        expect(sheet, findsOneWidget, reason: kind.name);
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
