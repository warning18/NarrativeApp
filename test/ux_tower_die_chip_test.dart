// The Tower fight's chosen die as a chip under the hero's bar, like the
// foe's (v2.10.279, the user's pick): "?" before the roll, what the face on
// the table does after it, and the die's name and size; the tag under the
// dice is gone, and a long press on the chip opens the face's sheet.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets('the die is a chip under the hero, not a tag under the dice',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/ux_die_chip', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(climb152(5)),
        size: const Size(412, 892), fightSeed: 7);
    await rig.openTower();
    await rig.settle(30);
    await tester.tap(find.byKey(const Key('tower_fight')));
    await rig.settle(40);
    await tester.tap(find.text('Enter Battle'));
    await rig.settle(40);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1500)));
    await rig.settle(30);
    final chip = find.byKey(const Key('tower_die_chip_player'));
    expect(chip, findsOneWidget);
    expect(find.descendant(of: chip, matching: find.text('?')), findsOneWidget,
        reason: 'before the roll');
    expect(find.text('Lucky Die · d6'), findsOneWidget);
    // The chip sits in the hero's panel, above the dice board.
    expect(
        tester.getRect(chip).bottom,
        lessThan(
            tester.getCenter(find.byKey(const Key('die_tile_player'))).dy));
    await tester.tap(find.text('Roll Dice'));
    await rig.settle(40);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2500)));
    await rig.settle(40);
    expect(find.descendant(of: chip, matching: find.text('?')), findsNothing,
        reason: 'the face on the table shows its value');
    await tester.longPress(chip);
    await rig.settle(30);
    expect(find.byType(BottomSheet), findsWidgets);
    expect(rig.errors, isEmpty);
  });
}
