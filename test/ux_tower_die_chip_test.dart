// The Tower fight's hero panel has no die chip (v2.10.309, the user: "for the
// player only, I don't need the die info below armour"; it was a chip under
// the bar since v2.10.279). The die's sheet opens from the die itself, and a
// tap on a face of its "Every face of this die" row turns the sheet to that
// face (name, what it does), the rolled face staying marked; a legend chip
// opens its glossary pop-in (v2.10.312).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

import 'support/any_sheet.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  testWidgets('no die chip under the hero; a tap on a face reads it',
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
    // The page before the fight, while there is one (gone in v2.10.522).
    final enter = find.text('Enter Battle');
    if (enter.evaluate().isNotEmpty) await tester.tap(enter);
    await rig.settle(40);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 1500)));
    await rig.settle(30);
    expect(find.byKey(const Key('tower_die_chip_player')), findsNothing,
        reason: 'the hero panel carries no die chip');
    expect(find.text('Lucky Die · d6'), findsNothing);
    await tester.tap(find.text('Roll Dice'));
    await rig.settle(40);
    await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2500)));
    await rig.settle(40);
    await tester.longPress(find.byKey(const Key('die_tile_player')));
    await rig.settle(30);
    expect(anySheet, findsWidgets);
    expect(find.text('Every face of this die'), findsOneWidget);
    final faces = find.byWidgetPredicate((w) =>
        w.key is ValueKey<String> &&
        (w.key! as ValueKey<String>).value.startsWith('die_sheet_face_'));
    expect(faces, findsWidgets);
    // Tap another face: the header turns to it.
    String header() => tester
        .widgetList<Text>(
            find.descendant(of: anySheet, matching: find.byType(Text)))
        .map((t) => t.data ?? '')
        .join('|');
    final before = header();
    final other = faces.at(faces.evaluate().length - 1);
    await tester.ensureVisible(other);
    await tester.tap(other);
    await rig.settle(10);
    expect(header(), isNot(before),
        reason: 'the sheet now reads the face that was tapped');
    // A legend chip opens the glossary pop-in: the effect's general rule.
    await tester.ensureVisible(find.byKey(const Key('face_legend_poison')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('face_legend_poison')));
    await rig.settle(10);
    expect(find.byKey(const Key('fight_effect_popin')), findsOneWidget);
    expect(find.textContaining('Loses health at the start'), findsOneWidget);
    expect(rig.errors, isEmpty);
  });
}
