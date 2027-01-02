// UX (2.10.571): the fight page's top-left marks at a large text size in a
// Tower fight (the user, 2 January 2027, x1.3 at 360x640): "Floor 8", the
// weather and "Foes strike first" keep their size and touch no foe's plate, and
// "Tap a foe to aim" stands under the ambush tag, never over it, with three foes.
import 'package:flutter/material.dart';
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
  setUpAll(loadAppFonts);

  for (final scale in [1.0, 1.3]) {
    testWidgets('the corner marks clear of the plates, x$scale, three foes',
        (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      addTearDown(() => simpleFightPage = was);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final scene = await openStill(
          tester,
          Still('header', (_) async {},
              ambush: true,
              sky: WeatherKind.fog,
              floor: 8,
              runRules: 39,
              faces: [
                attack()
              ],
              foes: [
                for (final id in ['street_bandit', 'demon_imp', 'harbor_rat'])
                  (id, foe(id, health: 60)),
              ]),
          AppLanguage.fr,
          '',
          size: const Size(360, 640));
      await scene.roll();
      await scene.tick(10);
      Rect? rect(String key) {
        final f = find.byKey(Key(key));
        return f.evaluate().isEmpty ? null : tester.getRect(f.first);
      }

      final plates = [
        for (final e in keyed((k) => k.startsWith('enemy_slot_')).evaluate())
          tester.getRect(find.byWidget(e.widget)),
      ];
      expect(plates, hasLength(3));
      final wrong = <String>[];
      for (final key in [
        'fight_first_tag',
        'simple_floor_tag',
        'simple_sky_tag',
        'simple_aim_hint',
      ]) {
        final r = rect(key);
        if (r == null) continue;
        for (final (i, p) in plates.indexed) {
          final over = r.intersect(p);
          if (over.width > 1 && over.height > 1) {
            wrong.add(
                '$key lies on the plate of foe $i (${over.height.round()} dp)');
          }
        }
      }
      final tag = rect('fight_first_tag');
      final aim = rect('simple_aim_hint');
      expect(tag, isNotNull, reason: 'the ambush tag shows');
      if (tag != null && aim != null && tag.overlaps(aim)) {
        wrong.add('the aim hint lies on the ambush tag');
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    });
  }
}
