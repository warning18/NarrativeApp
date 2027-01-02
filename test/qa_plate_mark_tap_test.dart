// QA: one tap anywhere on the hero's plate opens what acts on them now (the
// user's choice, 30 December 2026). A mark that has no notice of its own (the
// shield, a burn to come) lets the tap through: 2.10.567 first answered it
// with the mark's name alone, and the panel stayed shut.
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
  testWidgets('a tap on a mark with no notice opens the effects panel',
      (tester) async {
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
        tester,
        Still('marks', (_) async {}, floor: 7, runRules: 38, session: const {
          'equippedItemIds': ['void_banner']
        }, faces: [
          attack()
        ], foes: [
          ('street_bandit', foe('street_bandit', health: 90))
        ]),
        AppLanguage.fr,
        '',
        size: const Size(384, 832));
    await scene.roll();
    final marks = find.descendant(
        of: find.byType(FightHeroPlate), matching: find.byType(FightIronTip));
    final panel = find.byKey(const Key('fight_effects_panel'));
    var tried = 0;
    for (var i = 0; i < marks.evaluate().length; i++) {
      // A mark with its notice answers the tap itself: its nearest detector.
      var own = false;
      marks.evaluate().elementAt(i).visitAncestorElements((e) {
        if (e.widget case final GestureDetector g) {
          own = g.onTap != null && g.onLongPress == null;
          return false;
        }
        return e.widget is! FightHeroPlate;
      });
      if (own) continue;
      tried++;
      final name = tester.widget<FightIronTip>(marks.at(i)).message;
      await tester.tap(marks.at(i), warnIfMissed: false);
      await scene.tick(10);
      expect(panel, findsOneWidget,
          reason: 'a tap on the mark "$name" does not open the panel');
      await tester.tap(find.byKey(const Key('strip_sheet_close')));
      await scene.tick(10);
      expect(panel, findsNothing);
    }
    expect(tried, greaterThan(0), reason: 'the plate shows such a mark');
  });
}
