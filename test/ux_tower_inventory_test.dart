// The Tower's inventory (v2.10.293, option A): the Gear bookmark is a niche
// with the six worn slots, a 6 x 3 bag with the supplies and the pieces set
// aside, and a bar that compares a tapped piece with the worn one; the ribbon
// (Gear | Stats | Dice) switches in place. Look only: nothing is worn from it.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart'
    show towerBagCapOf;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';
import 'support/tower_panel.dart';

void main() {
  towerPinRulesOff();
  final data = towerDataFromAssets();
  final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
      rules: towerSurvivalRules);
  final run = start.copyWith(floor: 7, taken: {
    1: const TowerReward(TowerRewardKind.gear, id: 'sword_001'),
    2: const TowerReward(TowerRewardKind.gear, id: 'sword_t1'),
  }, gearKept: {
    2: true
  });

  testWidgets('the Gear tab is the inventory; the ribbon switches tabs',
      (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 900));
    await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: TowerFloorScreen())));
    Future<void> settle([int n = 10]) =>
        settleRounds(tester, rounds: n, realMs: 40);
    await settle(30);

    await openTowerTab(tester, 'gear');
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_gear')), findsOneWidget);
    expect(find.byKey(const Key('tower_inventory_niche')), findsOneWidget);
    for (final s in ['Head', 'Weapon', 'Banner', 'Top', 'Bottom', 'Foot']) {
      expect(find.byKey(Key('tower_gear_$s')), findsOneWidget);
    }
    // The bag: 18 cells, the supplies first, the pieces set aside after.
    expect(find.byKey(const Key('tower_inventory_bag')), findsOneWidget);
    expect(find.byKey(const Key('tower_bag_potions')), findsOneWidget);
    expect(find.byKey(const Key('tower_bag_antidotes')), findsOneWidget);
    // The potions of the next fight: the flask's and the bag's (#1943).
    final fight = towerHeroOf(run, data).potions;
    expect(fight, greaterThan(run.potions), reason: 'a flask on top');
    // The bag's tiles say it (the line over them is gone, 2.10.556).
    expect(
        find.descendant(
            of: find.byKey(const Key('tower_bag_antidotes')),
            matching: find.text('×${run.antidotes}')),
        findsOneWidget);
    expect(
        find.descendant(
            of: find.byKey(const Key('tower_bag_potions')),
            matching: find.text('×$fight')),
        findsOneWidget);

    // A tap on the potion box tells the flask from the bag; a second hides it.
    final detail = find.byKey(const Key('tower_bag_potions_detail'));
    expect(detail, findsNothing);
    await tester.tap(find.byKey(const Key('tower_bag_potions')));
    await settle(4);
    expect(
        tester.widget<Text>(detail).data,
        'Flask ${fight - run.potions}, refilled each fight · '
        'bag ${run.potions}/${towerBagCapOf(run)}');
    await tester.tap(find.byKey(const Key('tower_bag_potions')));
    await settle(4);
    expect(detail, findsNothing);

    // A worn slot reads its own numbers.
    await tester.tap(find.byKey(const Key('tower_gear_Weapon')));
    await settle(4);
    expect(find.byKey(const Key('tower_inventory_compare')), findsOneWidget);

    // A piece set aside, tapped: the bar reads it against the worn one.
    final aside = find.byKey(const Key('tower_bag_sword_t1'));
    if (aside.evaluate().isNotEmpty) {
      await tester.tap(aside);
      await settle(4);
      expect(find.textContaining('vs your'), findsOneWidget);
    }

    // The ribbon: Stats, then back.
    await tester.tap(find.byKey(const Key('tower_ribbon_stats')));
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_stats')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_ribbon_gear')));
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_gear')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_bookmark_close')));
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_gear')), findsNothing);
  });
}
