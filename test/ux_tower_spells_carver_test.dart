// The Carver's Spells tab on rules 27 (#1854): it casts no spell, so the
// tab shows its empty state, even with spell cards in an old climb's taken
// (towerHeroOf keeps them off the hero). Its own file: two rigs in one file
// hang on teardown.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets(
    "a Carver's Spells tab is empty on rules 27, spells taken or not",
    (tester) async {
      await tester.runAsync(loadAppFonts);
      final run = climb152(5).copyWith(
        floor: 5,
        taken: {
          1: const TowerReward(TowerRewardKind.spell, id: 'spell_arcane_bolt'),
          2: const TowerReward(TowerRewardKind.spell, id: 'spell_ember_wave'),
        },
      );
      expect(run.professionId, 'warrior');
      expect(run.rules, greaterThanOrEqualTo(towerCarverNoSpellsRules));
      final rig = Rig152(tester, '/tmp/ux_spells_carver', AppLanguage.en);
      rig.listen();
      await rig.boot(
        runPrefs152(run),
        size: const Size(412, 892),
        fightSeed: 7,
      );
      await rig.openTower();
      await rig.settle(30);
      await tester.tap(find.byKey(const Key('tower_bookmark_spells')));
      await rig.settle(30);
      expect(find.byKey(const Key('tower_spells_empty')), findsOneWidget);
      expect(
        find.byKey(const Key('tower_spell_spell_arcane_bolt')),
        findsNothing,
      );
      expect(rig.errors, isEmpty);
    },
  );
}
