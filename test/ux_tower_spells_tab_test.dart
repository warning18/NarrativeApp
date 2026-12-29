// The Tower's Spells tab (v2.10.333): the spells the hero knows, one row each
// with its mana cost; a double tap opens the spell's pop-in; an empty state
// when none is known. Spell reward cards fly to this tab.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_bookmarks.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_panel.dart';

void main() {
  test('a spell reward goes to the Spells tab, a skill to Dice', () {
    expect(towerTabOf(TowerRewardKind.spell), TowerBookmark.spells);
    expect(towerTabOf(TowerRewardKind.skill), TowerBookmark.dice);
  });

  testWidgets('the Spells tab lists the known spells and opens their info',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    // A calling that starts with no spell and may learn some: the Carver
    // casts none from rules 27 (#1854), the mage starts with two.
    final run = climb152(5, calling: 'rogue').copyWith(floor: 5, taken: {
      1: const TowerReward(TowerRewardKind.spell, id: 'spell_arcane_bolt'),
      2: const TowerReward(TowerRewardKind.spell, id: 'spell_ember_wave'),
    });
    final rig = Rig152(tester, '/tmp/ux_spells_tab', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(412, 892), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await openTowerTab(tester, 'spells');
    await rig.settle(30);
    expect(
        find.byKey(const Key('tower_spell_spell_arcane_bolt')), findsOneWidget);
    expect(
        find.byKey(const Key('tower_spell_spell_ember_wave')), findsOneWidget);
    expect(find.byKey(const Key('tower_spells_list')), findsOneWidget);
    expect(find.byKey(const Key('tower_spell_mana_spell_arcane_bolt')),
        findsOneWidget);
    // The cost: its number and its word (the hero's book, 2.10.556).
    final cost = find.byKey(const Key('tower_spell_mana_spell_arcane_bolt'));
    expect(find.descendant(of: cost, matching: find.text('2')), findsOneWidget);
    expect(
        find.descendant(of: cost, matching: find.text('mana')), findsOneWidget);
    final row = find.byKey(const Key('tower_spell_spell_arcane_bolt'));
    await tester.tap(row);
    await tester.pump(const Duration(milliseconds: 40));
    await tester.tap(row);
    await rig.settle(20);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Electricity'), findsOneWidget);
    expect(rig.errors, isEmpty);
  });
}
