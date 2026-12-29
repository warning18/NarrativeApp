// The giants' page, the Green Descent's gated floors: the Edge and the Aim
// asleep say so in one quiet line (as on the other pages), and an awake Aim
// keeps the gauge's own line on the short phone.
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
  for (final (calling, sleeps) in [
    ('ranger', true),
    ('rogue', true),
    ('ranger', false),
  ]) {
    testWidgets('360x640 $calling, core ${sleeps ? 'asleep' : 'awake'}',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      final scene = await openStill(
          tester,
          Still('sleeps', (_) async {},
              calling: calling,
              floor: 18,
              descent: true,
              coreSleeps: sleeps,
              faces: [
                attack()
              ],
              foes: [
                (
                  'descent_waking_finger',
                  foe('descent_waking_finger', health: 90)
                )
              ]),
          AppLanguage.en,
          '',
          size: const Size(360, 640),
          bars: (24.0, 48.0));
      await scene.roll();
      final line = keyed((k) => k == 'fight_core_sleeps');
      final gauge = keyed((k) => k == 'compact_gauge');
      expect(line.evaluate().isNotEmpty, sleeps);
      expect(gauge.evaluate().isNotEmpty, !sleeps);
      // Never across the hero.
      final hero = tester.getRect(keyed((k) => k == 'colossus_hero').first);
      final shown = sleeps ? line : gauge;
      final over = tester.getRect(shown.first).intersect(hero);
      expect(over.width > 1 && over.height > 1, isFalse);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }
}
