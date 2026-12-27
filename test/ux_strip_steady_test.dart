// The die strip holds still: the Spells button stands in the same place
// before the roll, with the die up, and while the foes act (it once jumped
// from the middle to the left edge and back each round, the strip's column
// taking its children's width).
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
  for (final (size, bars) in [
    (const Size(384, 832), (41.0, 48.0)),
    (const Size(360, 640), (24.0, 48.0)),
  ]) {
    testWidgets(
        '${size.width.toInt()}x${size.height.toInt()}: the Spells '
        'button does not move between the turns', (tester) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final scene = await openStill(
        tester,
        Still(
          'steady',
          (_) async {},
          calling: 'mage',
          floor: 4,
          session: {
            'maxHealth': 900,
            'currentHealth': 900,
            'knownSpellIds': ['spell_venom_hex', 'spell_arcane_bolt'],
          },
          faces: [attack()],
          foes: [
            for (final id in ['harbor_rat', 'street_bandit'])
              (id, foe(id, health: 300)),
          ],
        ),
        AppLanguage.fr,
        '',
        size: size,
        bars: bars,
        dpr: 3,
      );
      double x() =>
          tester.getCenter(keyed((k) => k == 'spells_button').first).dx;
      final home = x();
      final seen = <String, double>{'before the roll': home};
      await scene.roll();
      seen['the die up'] = x();
      await scene.confirm();
      for (var i = 0; i < 40; i++) {
        await scene.tick(2);
        if (keyed((k) => k == 'spells_button').evaluate().isNotEmpty) {
          seen['the foes act $i'] = x();
        }
      }
      for (final e in seen.entries) {
        expect(
          (e.value - home).abs(),
          lessThan(1.5),
          reason: '${e.key}: the button stands at ${e.value}, not $home',
        );
      }
    });
  }
}
