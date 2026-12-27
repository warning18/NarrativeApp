// The giants' page: every calling's gauge (Fury, Ink, Edge, Aim, Fire) stands
// clear of the hero, never across his legs or his plate (the user, 25 Dec
// 2026: it read worse than before). On the phones QA's bars guard uses, and
// the user's own.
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
  const phones = [
    (Size(384, 832), (24.0, 56.0)),
    (Size(360, 640), (24.0, 48.0)),
    (Size(412, 892), (40.0, 24.0)),
  ];
  const gauges = [
    'fury_meter',
    'compact_gauge',
    'compact_mana',
    'compact_fury',
    'simple_gauge_tap',
    'simple_old_core',
  ];
  for (final (size, bars) in phones) {
    for (final calling in ['warrior', 'rogue', 'ranger', 'cleric', 'mage']) {
      testWidgets(
        '${size.width.toInt()}x${size.height.toInt()} $calling: the gauge '
        'clears the hero',
        (tester) async {
          await tester.runAsync(loadAppFonts);
          rootBundle.clear();
          InkSprites.reset();
          final was = simpleFightPage;
          simpleFightPage = true;
          addTearDown(() => simpleFightPage = was);
          final scene = await openStill(
            tester,
            Still(
              'gauge',
              (_) async {},
              calling: calling,
              floor: 15,
              faces: [attack()],
              foes: [
                ('tower_lantern_giant', foe('tower_lantern_giant', health: 90)),
              ],
            ),
            AppLanguage.en,
            '',
            size: size,
            bars: bars,
          );
          await scene.roll();
          final hero = tester.getRect(keyed((k) => k == 'colossus_hero').first);
          var seen = 0;
          for (final name in gauges) {
            final f = keyed((k) => k == name);
            if (f.evaluate().isEmpty) continue;
            seen++;
            final g = tester.getRect(f.first);
            final over = g.intersect(hero);
            expect(
              over.width > 1 && over.height > 1,
              isFalse,
              reason: '$name $g lies across the hero $hero',
            );
          }
          // (The cleric's Fire and the mage's Ink have no gauge line here.)
          if (const ['warrior', 'rogue', 'ranger'].contains(calling)) {
            expect(seen, greaterThan(0), reason: 'a gauge was found');
          }
        },
        timeout: const Timeout(Duration(minutes: 2)),
      );
    }
  }
}
