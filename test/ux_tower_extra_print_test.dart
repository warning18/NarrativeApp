// The stat point, a rare rule and a fusion (v2.10.554) are print cards too:
// "+1" large for the stat, a rule with no shape (the ink circle is the
// weapon's) and a violet hairline, the fusion on the wave arc with its two
// skills' emblems.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_print_card.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('a stat point, a rule and a fusion on the print face',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = towerStart(
            seed: 1, raceId: 'human', professionId: 'warrior', data: data152)
        .copyWith(
            floor: 4,
            status: TowerStatus.choosing,
            table: TowerTableKind.levelUp,
            offer: [
          const TowerReward(TowerRewardKind.statPick),
          const TowerReward(TowerRewardKind.rare, id: 'grudge'),
          const TowerReward(TowerRewardKind.fuse, id: 'blazing_shadow'),
        ]);
    final rig = Rig152(tester, '/tmp/extra', AppLanguage.en);
    await rig.boot(runPrefs152(run), size: const Size(384, 832));
    await rig.settle(6);
    await rig.openTower();
    await rig.settle(16);
    for (var i = 0; i < 3; i++) {
      expect(
          find.descendant(
              of: find.byKey(Key('tower_card_$i')),
              matching: find.byType(TowerPrintCard)),
          findsOneWidget,
          reason: 'card $i is a print card');
    }
    // The stat point says "+1"; the rule has no shape (a violet hairline).
    final rule = tester.widget<TowerPrintCard>(find.descendant(
        of: find.byKey(const Key('tower_card_1')),
        matching: find.byType(TowerPrintCard)));
    expect(rule.shape, isNull);
    expect(rule.edgeTint, isNotNull);
    expect(find.text('+1'), findsWidgets);
    // The free stat point says the player picks it, not "?".
    expect(find.text('YOUR CHOICE'), findsWidgets);
    expect(find.text('?'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
