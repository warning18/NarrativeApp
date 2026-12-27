// The scene's size steps (2.10.502): the hero and the foes are drawn smaller
// by whole device pixels, and the hero's box never touches a foe's, whatever
// the screen's pixel ratio; opening the spells list moves nothing.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage, simpleSceneStep;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  const ids = ['harbor_rat', 'street_bandit', 'white_soldier'];
  for (final step in [2]) {
    for (final (size, bars) in [
      (const Size(384, 832), (41.0, 48.0)),
      (const Size(360, 640), (24.0, 48.0)),
    ]) {
      for (final dpr in [2.0, 2.625, 3.0, 3.5]) {
        for (final foes in [1, 2, 3]) {
          testWidgets(
            'step $step, ${size.width.toInt()}x${size.height.toInt()}, '
            'dpr $dpr, $foes foes: the hero clears every foe, list open or not',
            (tester) async {
              await tester.runAsync(loadAppFonts);
              rootBundle.clear();
              InkSprites.reset();
              final was = simpleFightPage;
              final wasStep = simpleSceneStep;
              simpleFightPage = true;
              simpleSceneStep = step;
              addTearDown(() {
                simpleFightPage = was;
                simpleSceneStep = wasStep;
              });
              final scene = await openStill(
                tester,
                Still(
                  'sizes',
                  (_) async {},
                  calling: 'mage',
                  floor: 4,
                  session: {
                    'knownSpellIds': [
                      'spell_arcane_bolt',
                      'spell_frost_bind',
                      'spell_ember_wave',
                      'spell_mana_ward',
                      'spell_mending_light',
                    ],
                  },
                  faces: [attack()],
                  foes: [
                    for (final id in ids.take(foes)) (id, foe(id, health: 90)),
                  ],
                ),
                AppLanguage.en,
                '',
                size: size,
                bars: bars,
                dpr: dpr,
              );
              await scene.roll();
              Map<String, Rect> figures() => {
                for (final (i, e)
                    in find
                        .byWidgetPredicate((w) => w is FigureAnchorMark)
                        .evaluate()
                        .indexed)
                  '${(e.widget as FigureAnchorMark).ally ? "hero" : "foe"}$i':
                      tester.getRect(find.byElementPredicate((x) => x == e)),
              };
              void clear(Map<String, Rect> f, String when) {
                final hero = f.entries.firstWhere(
                  (e) => e.key.startsWith('hero'),
                );
                for (final foe in f.entries.where(
                  (e) => e.key.startsWith('foe'),
                )) {
                  expect(
                    hero.value.overlaps(foe.value),
                    isFalse,
                    reason:
                        '$when: the hero ${hero.value} touches '
                        '${foe.key} ${foe.value}',
                  );
                }
                expect(f.length, foes + 1);
              }

              final closed = figures();
              clear(closed, 'closed');
              await tester.tap(keyed((k) => k == 'spells_button').first);
              await scene.tick(12);
              final open = figures();
              clear(open, 'open');
              for (final k in closed.keys) {
                expect(open[k], closed[k], reason: 'opening the list moved $k');
              }
            },
          );
        }
      }
    }
  }

  // Below 2 device pixels per dp (a tablet at 1x, an old phone) a whole device
  // pixel per image pixel would draw the figures at half size: no step there.
  for (final dpr in [1.0, 1.5]) {
    testWidgets('dpr $dpr: the figures keep the base sizes, step 2 or not', (
      tester,
    ) async {
      await tester.runAsync(loadAppFonts);
      Future<Map<String, double>> heights(int step) async {
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        final wasStep = simpleSceneStep;
        simpleFightPage = true;
        simpleSceneStep = step;
        addTearDown(() {
          simpleFightPage = was;
          simpleSceneStep = wasStep;
        });
        await openStill(
          tester,
          Still(
            'floor-dpr',
            (_) async {},
            calling: 'mage',
            floor: 4,
            faces: [attack()],
            foes: [('street_bandit', foe('street_bandit', health: 90))],
          ),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
          bars: (41.0, 48.0),
          dpr: dpr,
        );
        return {
          for (final e
              in find
                  .byWidgetPredicate((w) => w is FigureAnchorMark)
                  .evaluate())
            (e.widget as FigureAnchorMark).ally ? 'hero' : 'foe': tester
                .getRect(find.byElementPredicate((x) => x == e))
                .height,
        };
      }

      final base = await heights(0);
      final two = await heights(2);
      expect(two, base, reason: 'step 2 drew other sizes at ratio $dpr');
    });
  }
}
