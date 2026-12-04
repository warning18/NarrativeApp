// The landing, one choice a screen (v2.10.139): the pedlar is a pop-in of its
// own before the landing, the Fight button is the die choice when the hero
// owns two dice or more ("Fight with <die>", one tap), and the store stands
// alone on its step. One test (a second leaks state).
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_dice.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart'
    show towerPedlarPrice;
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  setUp(() => towerPouchOverride = false);
  tearDown(() => towerPouchOverride = null);
  final data = towerDataFromAssets();

  /// A Purse climb on floor 3 with two dice and coins for the pedlar.
  TowerRun purseRun() {
    for (final id in data.dice.keys) {
      final r = towerStart(
              seed: 3,
              raceId: 'human',
              professionId: 'warrior',
              events: towerEventsLive,
              rules: 4,
              perks: [towerPerkPurse],
              startUnlocks: [id],
              unlocksOwned: 1,
              data: data)
          .copyWith(floor: 3, coins: 9);
      if (towerDiceOf(r, data).length >= 2) return r;
    }
    throw StateError('no two-dice start');
  }

  Future<ProviderContainer> open(WidgetTester t, TowerRun run,
      {TowerFightLauncher? fight}) async {
    SharedPreferences.setMockInitialValues({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(t, const Size(360, 900));
    await t.pumpWidget(const SizedBox());
    final container = ProviderContainer(overrides: [
      if (fight != null) towerFightLauncherProvider.overrideWithValue(fight),
    ]);
    addTearDown(container.dispose);
    await t.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: TowerFloorScreen())));
    await settleRounds(t, rounds: 30, realMs: 20);
    return container;
  }

  testWidgets('the pedlar first, then one tap fights with a die',
      (tester) async {
    final run = purseRun();
    final dice = towerDiceOf(run, data);
    String? fought;
    Future<TowerFightResult?> launcher(
        BuildContext context, TowerRun r, TowerData d) async {
      fought = r.dieChoice ?? towerHeroOf(r, d).diceId;
      return null;
    }

    // "Go on": declined once, the landing's Fight buttons are the dice.
    var c = await open(tester, run, fight: launcher);
    expect(find.byKey(const Key('tower_pedlar_dialog')), findsOneWidget);
    expect(find.text('Buy a potion for 4 coins?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_pedlar_no')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    var now = c.read(towerProvider).value!.run!;
    expect(now.pedlarAsked, contains(3));
    expect(now.potions, run.potions);
    expect(find.byKey(const Key('tower_pedlar_dialog')), findsNothing);
    expect(find.byKey(const Key('tower_fight')), findsNothing);
    for (final d in dice) {
      expect(find.byKey(Key('tower_fight_${d.id}')), findsOneWidget);
    }
    // The die that is not in play: one tap, the die chosen, the fight on.
    final other = dice.firstWhere((d) => !d.inPlay);
    await tester.ensureVisible(find.byKey(Key('tower_fight_${other.id}')));
    await tester.tap(find.byKey(Key('tower_fight_${other.id}')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    expect(fought, other.id);
    now = c.read(towerProvider).value!.run!;
    expect(now.dieChoice, other.id);

    // "Yes": a potion bought, four coins paid.
    c = await open(tester, run, fight: launcher);
    await tester.tap(find.byKey(const Key('tower_buy_potion')));
    await settleRounds(tester, rounds: 12, realMs: 20);
    now = c.read(towerProvider).value!.run!;
    expect(now.potions, run.potions + 1);
    expect(now.coins, run.coins - towerPedlarPrice);
    expect(find.byKey(const Key('tower_pedlar_dialog')), findsNothing);
  });
}
