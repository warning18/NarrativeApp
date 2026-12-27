// A die card of the Tower's offer reads in full on a long-press (v2.10.274,
// feedback note 4): its faces, each with the skill's name and one-line effect;
// a plain tap still holds the card. A card that is no die opens nothing.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets('long-press a die card: its faces open', (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = climb152(5).copyWith(
      status: TowerStatus.choosing,
      offer: const [
        TowerReward(TowerRewardKind.die, id: 'flame_die'),
        TowerReward(TowerRewardKind.die, id: 'void_die'),
        TowerReward(TowerRewardKind.die, id: 'iron_die'),
      ],
    );
    final rig = Rig152(tester, '/tmp/ux_die_sheet', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(384, 832), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    expect(find.byKey(const Key('tower_die_sheet')), findsNothing);
    await tester.longPress(find.byKey(const Key('tower_card_0')));
    await rig.settle(30);
    expect(find.byKey(const Key('tower_die_sheet')), findsOneWidget);
    expect(find.text('Flame Die'), findsWidgets);
    expect(find.byKey(const Key('tower_die_sheet_face_7')), findsOneWidget);
    expect(
      find.text('A blot of red ink that bursts into flame on the foe.'),
      findsOneWidget,
    );
    expect(find.byKey(const Key('tower_card_die_press_0')), findsOneWidget);
  });
}
