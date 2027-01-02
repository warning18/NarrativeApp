// The fight page's plates: a long press anywhere on the hero's plate opens
// the hero's sheet, a mark included (QA's read of 2.10.566: a long press on a
// mark opened its tip instead); a mark still names itself on a tap.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightHeroPlate, FightIronTip;
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  setUpAll(loadAppFonts);
  testWidgets('a long press on a mark of the hero plate opens the hero sheet',
      (tester) async {
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
        tester,
        Still('marks', (_) async {},
            floor: 7,
            runRules: 38,
            // A banner's armour: the plate shows its shield mark.
            session: const {
              'equippedItemIds': ['void_banner']
            },
            faces: [
              attack()
            ],
            foes: [
              ('street_bandit', foe('street_bandit', health: 90))
            ]),
        AppLanguage.fr,
        '',
        size: const Size(384, 832));
    await scene.roll();
    final plate = find.byType(FightHeroPlate);
    // ignore: avoid_print
    print(
        'plates ${plate.evaluate().length} tips ${find.byType(FightIronTip).evaluate().length}');
    final marks =
        find.descendant(of: plate, matching: find.byType(FightIronTip));
    expect(marks, findsWidgets, reason: 'the hero plate shows a mark');
    for (final e in marks.evaluate()) {
      expect((e.widget as FightIronTip).trigger,
          isNot(TooltipTriggerMode.longPress));
    }
    await tester.longPress(marks.first, warnIfMissed: false);
    await scene.tick(10);
    expect(find.byKey(const Key('tower_hero_sheet_hp')), findsWidgets,
        reason: 'the hero sheet opened');
  });
}
