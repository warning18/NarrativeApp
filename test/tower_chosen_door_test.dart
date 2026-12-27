// A door the player has just chosen opens its card at once: the "sudden event"
// window is for the events nobody chose (the merchant's card stays, the user's
// call of 7 December 2026). One case in the file: a second one finds the
// first one's state.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_arrival.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(() => towerArrivalWeatherStays = true);
  tearDown(() => towerArrivalWeatherStays = false);

  testWidgets('a door just chosen opens its choice at once', (tester) async {
    // A landing behind each door whose event or bargain asks a choice.
    final chosen = <TowerEventKind, TowerRun>{};
    for (var seed = 1; seed <= 400 && chosen.length < 3; seed++) {
      final start = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
      );
      for (final fork in towerForkFloors) {
        final run = towerDealDoors(
          start.copyWith(
            floor: fork + 1,
            crest: fork,
            health: towerHeroOf(start, data).maxHealth ~/ 2,
            status: TowerStatus.climbing,
          ),
          data: data,
        );
        if (!towerDoorPending(run)) continue;
        for (final (i, id) in towerDoorOfferOf(run).indexed) {
          if (!const {'parley', 'shortcut', 'bargain'}.contains(id)) continue;
          final taken = towerTakeDoor(run, data, i);
          final kind = towerEventOf(taken, data)!.kind!;
          expect(kind.name, id);
          chosen.putIfAbsent(kind, () => taken);
        }
      }
    }
    expect(chosen, hasLength(3));

    mockTts();
    usePhone(tester, const Size(384, 832));
    final arrival = find.byType(TowerArrival);
    for (final MapEntry(key: kind, value: run) in chosen.entries) {
      expect(towerDoorChose(run, kind), isTrue);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
      });
      await tester.pumpWidget(
        ProviderScope(
          key: ValueKey('door ${kind.name}'),
          child: const MaterialApp(home: TowerFloorScreen()),
        ),
      );
      for (var i = 0; i < 40 && arrival.evaluate().isEmpty; i++) {
        await settleRounds(tester, rounds: 1, realMs: 20);
      }
      if (arrival.evaluate().isNotEmpty) {
        tester.widget<TowerArrival>(arrival).onClose();
      }
      await settleRounds(tester, rounds: 12, realMs: 20);
      expect(
        find.byKey(const Key('tower_event_intro')),
        findsNothing,
        reason: '${kind.name}: the player chose it, nothing sudden',
      );
      expect(
        find.byKey(const Key('tower_event_modal')),
        findsOneWidget,
        reason: kind.name,
      );
      await tester.pumpWidget(const SizedBox());
    }
  });
}
