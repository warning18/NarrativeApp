// The Tower's bookmarks (v2.10.31): three tabs at the top right of the floor,
// each opening a read-only view (stats, gear, dice) over it; the nudges read
// the rules' caps, never a typed 4 or 10.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart'
    show towerNudgeClimbCapOf;
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_book_kit.dart';
import 'package:narrative_data_app/screens/tower/tower_book_dice.dart';
import 'package:narrative_data_app/screens/tower/tower_ink_tabs.dart'
    show InkAlcove;
import 'package:narrative_data_app/widgets/level_up_art.dart'
    show LevelUpStatsArea;
import 'support/pump.dart';
import 'support/mocks.dart';
import 'support/tower_data.dart';
import 'support/tower_old_rules.dart';
import 'support/tower_panel.dart';

void main() {
  // Written with the rules of v2.10.200 off (test/support/tower_old_rules.dart).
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
    5: const TowerReward(TowerRewardKind.die, id: 'flame_die'),
  }, levelUps: {
    2: const [TowerReward(TowerRewardKind.skill, id: 'fireball')],
  });

  testWidgets('the bookmarks open the stats, the gear and the dice',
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
    // One way in (2.10.555): the hero's portrait, no tab banners.
    expect(find.byKey(const Key('tower_hero_portrait')), findsOneWidget);
    expect(find.byKey(const Key('tower_bookmark_panel_stats')), findsNothing);

    // Stats: HP and level, the radar, the nudges against the climb's cap.
    await openTowerPanel(tester);
    for (final b in ['stats', 'gear', 'dice', 'spells']) {
      expect(find.byKey(Key('tower_ribbon_$b')), findsOneWidget);
    }
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_stats')), findsOneWidget);
    expect(
        find.text(
            'Level Up nudges: +1 of +${towerNudgeClimbCapOf(run.rules)} this climb'),
        findsOneWidget);

    // Armour and Damage beside HP and level.
    expect(find.byKey(const Key('tower_bm_hp')), findsOneWidget);
    expect(find.byKey(const Key('tower_bm_armour')), findsOneWidget);
    expect(find.byKey(const Key('tower_bm_damage')), findsOneWidget);
    // The hero's book (2.10.556): the vellum page, its four index tabs, the
    // star of the abilities on it.
    expect(find.byType(TowerBookPage), findsOneWidget);
    expect(find.byType(TowerBookTab), findsNWidgets(4));
    expect(find.byType(LevelUpStatsArea), findsOneWidget);

    // Gear: the weapon worn, and a tile for every slot.
    await openTowerTab(tester, 'gear');
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_gear')), findsOneWidget);
    expect(find.byKey(const Key('tower_bookmark_panel_stats')), findsNothing);
    for (final s in ['Head', 'Weapon', 'Banner', 'Top', 'Bottom', 'Foot']) {
      expect(find.byKey(Key('tower_gear_$s')), findsOneWidget);
    }
    expect(find.text('Iron Sword'), findsWidgets);
    // The worn pieces on their print shapes (the hero's book).
    expect(find.byType(TowerBookOnShape), findsWidgets);
    expect(find.byKey(const Key('tower_inventory_niche')), findsOneWidget);

    // Dice: the die in play and the one won; a tap turns to the other.
    await openTowerTab(tester, 'dice');
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsOneWidget);
    expect(find.byKey(const Key('tower_die_starter_die')), findsOneWidget);
    expect(find.byKey(const Key('tower_die_flame_die')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_die_flame_die')));
    await settle(4);
    expect(find.byKey(const Key('tower_die_face_0')), findsOneWidget);
    // The die floats in its alcove, and every face has its row (v2.10.270).
    expect(find.byType(InkAlcove), findsOneWidget);
    expect(find.byType(TowerBookFaceRow), findsWidgets,
        reason: "a row each face");
    // "Play this die": the die in play changes, the button gives way to "In play".
    expect(find.byKey(const Key('tower_die_play')), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_die_play')));
    await settle(6);
    expect(find.byKey(const Key('tower_die_play')), findsNothing);
    expect(find.text('In play'), findsOneWidget);

    // Closing: the floor is back.
    await tester.tap(find.byKey(const Key('tower_bookmark_close')));
    await settle();
    expect(find.byKey(const Key('tower_bookmark_panel_dice')), findsNothing);
  });
}
