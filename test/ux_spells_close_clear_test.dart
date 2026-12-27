// #1966: the spells list's Close keeps clear of the potion and antidote rings
// at 320 and 360 wide, on the plain page and the giant's, short and tall (on
// the giant's page a poisoned hero's two rings reached under the Close).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  for (final giant in [false, true]) {
    for (final (size, bars) in [
      (const Size(320, 640), (24.0, 48.0)),
      (const Size(320, 720), (24.0, 48.0)),
      (const Size(360, 640), (24.0, 48.0)),
      (const Size(360, 800), (41.0, 48.0)),
    ]) {
      final tag =
          '${giant ? 'giant' : 'plain'} '
          '${size.width.toInt()}x${size.height.toInt()}';
      testWidgets('$tag: Close stands clear of the rings', (tester) async {
        await tester.runAsync(loadAppFonts);
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        simpleFightPage = true;
        addTearDown(() => simpleFightPage = was);
        final id = giant ? 'tower_lantern_giant' : 'harbor_rat';
        final scene = await openStill(
          tester,
          Still(
            'spells-close-$tag',
            (_) async {},
            calling: 'cleric',
            floor: giant ? 15 : 4,
            session: {
              'maxHealth': 900,
              'currentHealth': 900,
              'knownSpellIds': ['spell_arcane_bolt', 'spell_frost_bind'],
            },
            faces: [attack()],
            // Its bite poisons: the antidote's ring joins the potion's.
            foes: [(id, foe(id, health: 400, move: 'plague_bite'))],
          ),
          AppLanguage.en,
          '',
          size: size,
          bars: bars,
        );
        await scene.round();
        await tester.tap(keyed((k) => k == 'spells_button').first);
        await scene.tick(12);
        final page = giant ? 'colossus' : 'simple';
        expect(
          keyed((k) => k == '${page}_antidote'),
          findsOneWidget,
          reason: 'poisoned, the hero shows the antidote too',
        );
        final potion = tester
            .getRect(keyed((k) => k == '${page}_potion').first)
            .expandToInclude(
              tester.getRect(keyed((k) => k == '${page}_antidote').first),
            );
        final close = tester.getRect(keyed((k) => k == 'spells_close').first);
        expect(
          close.overlaps(potion.deflate(1)),
          isFalse,
          reason: 'Close $close on the rings $potion',
        );
        expect(close.left, greaterThanOrEqualTo(0));
      });
    }
  }
}
