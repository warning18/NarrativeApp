// The hero's health plate stands wholly above the die strip and no foe stands
// over the hero or his plate, on every background the ordinary page fights on
// (the user's phone, 25 Dec 2026: on the vault of floor 10 the plate sank
// behind the strip, the hero touched a foe). Each background keeps its own
// floor line; the page makes room, never the other way.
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
    (Size(360, 640), (24.0, 56.0)),
    (Size(384, 832), (24.0, 56.0)),
    (Size(412, 892), (40.0, 24.0)),
  ];
  // The plates in use: the band plates (1, 2, 3, 4), the wards and bosses
  // (5, 10, 20, 30), Art's 15 and 25, and the Descent's five.
  const floors = [
    (1, false),
    (5, false),
    (10, false),
    (15, false),
    (20, false),
    (25, false),
    (30, false),
    (1, true),
    (9, true),
    (13, true),
    (19, true),
    (24, true)
  ];
  final ids = ['harbor_rat', 'demon_imp', 'white_soldier'];
  for (final (size, bars) in phones) {
    for (final (floor, descent) in floors) {
      for (final (calling, count) in [('mage', 2), ('warrior', 3)]) {
        testWidgets(
            '${size.width.toInt()}x${size.height.toInt()} '
            '${descent ? "depth" : "floor"} $floor $calling vs $count',
            (tester) async {
          await tester.runAsync(loadAppFonts);
          rootBundle.clear();
          InkSprites.reset();
          final was = simpleFightPage;
          simpleFightPage = true;
          addTearDown(() => simpleFightPage = was);
          final scene = await openStill(
              tester,
              Still('plates', (_) async {},
                  calling: calling,
                  floor: floor,
                  descent: descent,
                  faces: [
                    attack()
                  ],
                  foes: [
                    for (var i = 0; i < count; i++)
                      (ids[i], foe(ids[i], health: 90)),
                  ]),
              AppLanguage.en,
              '',
              size: size,
              bars: bars);
          Future<void> check(String when) async {
            final strip =
                tester.getRect(keyed((k) => k == 'simple_strip').first);
            final heroPlate =
                tester.getRect(keyed((k) => k == 'party_slot_player').first);
            final hero = tester.getRect(keyed((k) => k == 'simple_hero').first);
            expect(heroPlate.bottom, lessThanOrEqualTo(strip.top + 0.5),
                reason: '$when: the hero\'s plate $heroPlate sinks into the '
                    'strip (top ${strip.top})');
            for (var i = 0; i < count; i++) {
              final f = tester
                  .getRect(keyed((k) => k == 'simple_foe_enemy_$i').first);
              // The hero stands in front: a foe's feet may reach his head
              // (Art's page plates do, 22 dp on a short room), never more.
              final over = hero.intersect(f);
              expect(over.width > 2 && over.height > 30, isFalse,
                  reason: '$when: foe $i $f stands over the hero $hero');
              expect(heroPlate.deflate(1).overlaps(f.deflate(2)), isFalse,
                  reason: '$when: the hero\'s plate $heroPlate covers foe '
                      '$i $f');
            }
          }

          await check('open');
          await scene.roll();
          await check('rolled');
          await scene.confirm();
          await scene.tick(40);
          await check('after a blow');
        }, timeout: const Timeout(Duration(minutes: 2)));
      }
    }
  }
}
