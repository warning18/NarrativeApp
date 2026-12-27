// "Next loot: floor N" (the user's OK, with Core's loot every three floors,
// rules 17): a chip on the floors between the loot tables, none on the floor
// that deals it, and none on a climb that deals it every floor.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerLootEveryRules;
import 'package:narrative_data_app/screens/tower/tower_coin_view.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun at(int floor, {int rules = 7}) => towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'mage',
        rules: rules,
        data: data,
      ).copyWith(floor: floor);

  Future<void> chip(WidgetTester t, TowerRun run) => t.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            home: Scaffold(body: TowerNextLootChip(run: run)),
          ),
        ),
      );

  testWidgets('the chip names the next loot floor, between the tables only', (
    t,
  ) async {
    await chip(t, at(2, rules: towerLootEveryRules));
    await t.pump();
    expect(find.byKey(const Key('tower_next_loot_chip')), findsOneWidget);
    expect(find.text('Next loot: floor 4'), findsOneWidget);
    // The floor that deals the loot says nothing.
    await chip(t, at(4, rules: towerLootEveryRules));
    expect(find.byKey(const Key('tower_next_loot_chip')), findsNothing);
    // After the last table, nothing.
    await chip(t, at(29, rules: towerLootEveryRules));
    expect(find.byKey(const Key('tower_next_loot_chip')), findsNothing);
    // A climb that deals the loot every floor never shows it.
    await chip(t, at(2, rules: 7));
    expect(find.byKey(const Key('tower_next_loot_chip')), findsNothing);
    expect(towerNextLootFloor(at(2, rules: towerLootEveryRules)), 4);
  });
}
