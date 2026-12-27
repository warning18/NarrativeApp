// A die card of the Tower's offer wears a small (i) at its corner (527, the
// user's rule: details open with a simple tap; where the tap already acts, a
// small (i) opens them): 44 dp to touch, and it opens the die's faces.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets('the small (i) of a die card opens its faces', (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(5).copyWith(
      status: TowerStatus.choosing,
      offer: const [
        TowerReward(TowerRewardKind.die, id: 'flame_die'),
        TowerReward(TowerRewardKind.die, id: 'void_die'),
        TowerReward(TowerRewardKind.die, id: 'iron_die'),
      ],
    );
    final rig = Rig152(tester, '/tmp/ux_die_info', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    final info = find.byKey(const Key('tower_card_die_info_0'));
    expect(info, findsOneWidget);
    expect(tester.getSize(info), const Size(44, 44));
    expect(find.byKey(const Key('tower_die_sheet')), findsNothing);
    await tester.tap(info);
    await rig.settle(30);
    expect(find.byKey(const Key('tower_die_sheet')), findsOneWidget);
    expect(find.text('Flame Die'), findsWidgets);
  });
}
