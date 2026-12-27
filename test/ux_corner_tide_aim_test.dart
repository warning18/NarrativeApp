// #1919 on 360x640 with bars: the Tide's tag stands under the weather and
// never on a foe's name; the Tracker's Aim gauge is never squeezed by its
// note (in French "relancer disperse votre visée" beside it).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  for (final foes in [1, 3]) {
    for (final lang in [AppLanguage.en, AppLanguage.fr]) {
      testWidgets(
        'Tide under a weather, $foes foes, ${lang.name}: the tag stays off '
        'every plate',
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
              'tide',
              (_) async {},
              calling: 'mage',
              floor: 8,
              descent: true,
              sky: WeatherKind.rain,
              skyPairs: true,
              faces: [attack()],
              foes: [
                for (final id in [
                  'harbor_rat',
                  'street_bandit',
                  'white_soldier',
                ].take(foes))
                  (id, foe(id, health: 900)),
              ],
            ),
            lang,
            '',
            size: const Size(360, 640),
            bars: (24.0, 48.0),
            dpr: 3,
          );
          var seen = false;
          for (var i = 0; i < 8 && !seen; i++) {
            await scene.round();
            seen = keyed((k) => k == 'simple_rule_tags').evaluate().isNotEmpty;
          }
          expect(seen, isTrue, reason: 'the Tide never showed its tag');
          final tag = tester.getRect(
            keyed((k) => k == 'simple_rule_tags').first,
          );
          for (var f = 0; f < foes; f++) {
            final plate = tester.getRect(
              keyed((k) => k == 'enemy_slot_enemy_$f').first,
            );
            expect(
              tag.overlaps(plate),
              isFalse,
              reason: 'the Tide tag $tag lies on the plate of foe $f $plate',
            );
          }
          // The turn word never lies on a plate either.
          for (final name in ['simple_your_turn', 'simple_foe_turn']) {
            final w = keyed((k) => k == name);
            if (w.evaluate().isEmpty) continue;
            for (var f = 0; f < foes; f++) {
              final plate = tester.getRect(
                keyed((k) => k == 'enemy_slot_enemy_$f').first,
              );
              expect(
                tester.getRect(w.first).overlaps(plate),
                isFalse,
                reason: '$name lies on the plate of foe $f',
              );
            }
          }
        },
      );
    }
  }

  testWidgets(
      'the Tracker\'s Aim, French: the gauge keeps its size beside its '
      'note', (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
      tester,
      Still(
        'aim',
        (_) async {},
        calling: 'ranger',
        floor: 4,
        faces: [attack()],
        foes: [('harbor_rat', foe('harbor_rat', health: 900))],
      ),
      AppLanguage.fr,
      '',
      size: const Size(360, 640),
      bars: (24.0, 48.0),
      dpr: 3,
    );
    for (var i = 0; i < 8; i++) {
      await scene.roll();
      final note = keyed((k) => k == 'simple_gauge_note');
      if (note.evaluate().isNotEmpty) {
        final n = tester.getRect(note.first);
        expect(n.width, greaterThan(80), reason: 'the note is squeezed: $n');
        expect(n.height, lessThan(30), reason: 'the note is too tall: $n');
        final tap = tester.getRect(keyed((k) => k == 'simple_gauge_tap').first);
        expect(tap.height, lessThan(46));
        return;
      }
      await scene.confirm();
      await scene.until(() => scene.page.canRoll);
    }
    fail('the Aim note never showed');
  });
}
