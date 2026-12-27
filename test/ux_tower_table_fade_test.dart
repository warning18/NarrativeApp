// #1937: two card tables of the same size one after the other (the loot's
// three cards scrolled, then the Level Up's three) were the same page to the
// scroll's memory, so the Level Up opened faded under the tags though it
// stood at its top. The table is part of the page now.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';
import 'package:narrative_data_app/screens/tower/tower_discovery.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_tabs_clear.dart'
    show TowerTabsFade;

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() => towerDiscoveryOn = false);
  final data = towerDataFromAssets();

  testWidgets('a new table of the same size opens unfaded (320x640)', (
    tester,
  ) async {
    // The first floor won whose loot table holds three cards and whose
    // card taken opens a Level Up table of three (pouches opened).
    TowerRun open(TowerRun r) => towerOpenPouch(r, data, 0);
    final pairs = [
      for (var seed = 1; seed < 6; seed++)
        for (var floor = 2; floor < 16; floor++)
          () {
            final at = climb152(seed).copyWith(floor: floor, xp: const {1: 60});
            final run = at.copyWith(health: towerHeroOf(at, data).maxHealth);
            final loot = open(
              towerAfterFight(run, data, won: true, healthLeft: run.health),
            );
            return (loot, open(towerPick(loot, data, 0)));
          }(),
    ];
    final (loot, levelUp) = pairs.firstWhere(
      (p) =>
          p.$1.table == TowerTableKind.loot &&
          p.$1.offer.length == 3 &&
          p.$2.table == TowerTableKind.levelUp &&
          p.$2.offer.length == 3,
    );
    expect(loot.offer.length, 3, reason: 'the loot table holds three cards');
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tutorial_enabled': false,
      'app_language': 'fr',
      ...runPrefs152(loot),
      'tower_run_v1': jsonEncode(loot.toJson()),
    });
    usePhone(tester, const Size(320, 640));
    final c = ProviderContainer();
    addTearDown(c.dispose);
    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: c,
        child: const MaterialApp(home: TowerFloorScreen()),
      ),
    );
    await settleRounds(tester, rounds: 30, realMs: 30);
    final fade = find.byWidgetPredicate((w) => w is TowerTabsFade && w.on);
    for (var i = 0; i < 2; i++) {
      // Dragged by the hint under the cards, not a card (a card swiped up is taken).
      await tester.dragFrom(
        tester.getCenter(find.textContaining('Touchez une carte')),
        const Offset(0, -60),
      );
      await settleRounds(tester, rounds: 8, realMs: 30);
    }
    expect(fade, findsOneWidget, reason: 'the loot scrolled fades');

    await tester.runAsync(() => c.read(towerProvider.notifier).setRun(levelUp));
    await settleRounds(tester, rounds: 30, realMs: 30);
    expect(
      find.byWidgetPredicate((w) => w is TowerTabsFade && w.on),
      findsNothing,
      reason: 'the Level Up opens at its top, unfaded',
    );
  });
}
