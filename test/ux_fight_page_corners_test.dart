// What stands in the page's corners never stands on a plate (Core-2, 25 Dec
// 2026, 360x640 with bars, French): "À votre tour" crossed the first foe's
// plate and the anomaly's sign covered the end of the second's. The turn word
// gives way to a plate that needs its place; the anomaly's sign stands in the
// top corner, above the plates.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  const ids = ['catacomb_ghoul', 'harbor_rat', 'cultist_acolyte'];
  for (final floor in [13, 23]) {
    for (final count in [1, 2, 3]) {
      testWidgets(
          'floor $floor, $count foes, 360x640 with bars, French: '
          'nothing stands on a plate', (tester) async {
        await tester.runAsync(loadAppFonts);
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        simpleFightPage = true;
        addTearDown(() => simpleFightPage = was);
        final scene = await openStill(
            tester,
            Still('corners', (_) async {},
                floor: floor,
                // A tag and an affix line make a plate taller: its top is what
                // meets the corners.
                elite: true,
                affixes: const [
                  EnemyAffix.armored,
                  EnemyAffix.frenzied
                ],
                faces: [
                  attack()
                ],
                foes: [
                  for (var i = 0; i < count; i++)
                    (ids[i], foe(ids[i], health: 90)),
                ]),
            AppLanguage.fr,
            '',
            size: const Size(360, 640),
            bars: (24.0, 48.0));
        Future<void> check(String when) async {
          final plates = [
            for (var i = 0; i < count; i++)
              tester.getRect(keyed((k) => k == 'enemy_slot_enemy_$i').first),
          ];
          for (final name in [
            'simple_your_turn',
            'simple_foe_turn',
            'fight_anomaly_chip',
            'simple_rule_tags',
            'simple_floor_tag',
            'simple_sky_tag',
          ]) {
            final f = keyed((k) => k == name);
            if (f.evaluate().isEmpty) continue;
            final r = tester.getRect(f.first);
            for (final (i, p) in plates.indexed) {
              final over = r.intersect(p);
              expect(over.width > 1 && over.height > 1, isFalse,
                  reason: '$when: $name $r lies on the plate of foe $i $p');
            }
          }
        }

        await check('open');
        await scene.roll();
        await check('rolled');
      });
    }
  }
}
