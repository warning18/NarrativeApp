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
  // QA's qa_fight_bars_test covers the hero and his plate over the strip on
  // every background and five phones. This adds what it does not: after a
  // blow, and no foe over the hero, on the older plates (the wards' and
  // bosses' 5, 10, 20, 30 and the Gardener's depth 24), on two phones.
  const phones = [
    (Size(384, 832), (24.0, 56.0)),
    (Size(360, 640), (24.0, 56.0)),
  ];
  const floors = [
    (5, false),
    (10, false),
    (20, false),
    (30, false),
    (24, true),
  ];
  final ids = ['harbor_rat', 'demon_imp', 'white_soldier'];
  for (final (size, bars) in phones) {
    for (final (floor, descent) in floors) {
      testWidgets('${size.width.toInt()}x${size.height.toInt()} '
          '${descent ? "depth" : "floor"} $floor after a blow', (tester) async {
        await tester.runAsync(loadAppFonts);
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        simpleFightPage = true;
        addTearDown(() => simpleFightPage = was);
        const count = 3;
        final scene = await openStill(
          tester,
          Still(
            'plates',
            (_) async {},
            floor: floor,
            descent: descent,
            faces: [attack()],
            foes: [
              for (var i = 0; i < count; i++) (ids[i], foe(ids[i], health: 90)),
            ],
          ),
          AppLanguage.en,
          '',
          size: size,
          bars: bars,
          dpr: 3,
        );
        await scene.roll();
        await scene.confirm();
        await scene.tick(40);
        final strip = tester.getRect(keyed((k) => k == 'simple_strip').first);
        final heroPlate = tester.getRect(
          keyed((k) => k == 'party_slot_player').first,
        );
        final hero = tester.getRect(keyed((k) => k == 'simple_hero').first);
        expect(
          heroPlate.bottom,
          lessThanOrEqualTo(strip.top + 0.5),
          reason:
              'the hero\'s plate $heroPlate sinks into the strip '
              '(top ${strip.top})',
        );
        for (var i = 0; i < count; i++) {
          final f = tester.getRect(
            keyed((k) => k == 'simple_foe_enemy_$i').first,
          );
          // The hero stands in front: a foe's feet may reach his head (Art's
          // page plates do, 22 dp on a short room), never more.
          final over = hero.intersect(f);
          expect(
            over.width > 2 && over.height > 30,
            isFalse,
            reason: 'foe $i $f stands over the hero $hero',
          );
          expect(
            heroPlate.deflate(1).overlaps(f.deflate(2)),
            isFalse,
            reason: 'the hero\'s plate $heroPlate covers foe $i $f',
          );
        }
      }, timeout: const Timeout(Duration(minutes: 2)));
    }
  }
}
