// The hero's, the foe's and the die's sheets open over the die strip on the
// new page and read well in the little room there is: nobody in the scene is
// covered, the hero's health is in view, the die shows its six faces without
// scrolling, a long sheet says it scrolls.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  for (final what in ['hero', 'foe', 'die']) {
    for (final (size, bars, lang) in [
      (const Size(384, 832), (41.0, 48.0), AppLanguage.en),
      (const Size(360, 640), (24.0, 48.0), AppLanguage.fr),
    ]) {
      testWidgets('$what ${size.width.toInt()}x${size.height.toInt()}: '
          'over the strip, nobody covered', (tester) async {
        await tester.runAsync(loadAppFonts);
        rootBundle.clear();
        InkSprites.reset();
        final was = simpleFightPage;
        simpleFightPage = true;
        addTearDown(() => simpleFightPage = was);
        final scene = await openStill(
          tester,
          Still(
            'sheets-v2',
            (_) async {},
            calling: 'mage',
            floor: 4,
            sky: WeatherKind.rain,
            session: {'maxHealth': 900, 'currentHealth': 900},
            faces: [attack()],
            foes: [
              for (final id in ['harbor_rat', 'street_bandit'])
                (id, foe(id, health: 90)),
            ],
          ),
          lang,
          '',
          size: size,
          bars: bars,
          dpr: 3,
        );
        if (what == 'die') await scene.roll();
        await scene.tick(8);
        final figures = [
          for (final e
              in find
                  .byWidgetPredicate((w) => w is FigureAnchorMark)
                  .evaluate())
            tester.getRect(find.byElementPredicate((x) => x == e)),
        ];
        await tester.tap(switch (what) {
          'hero' => keyed((k) => k.startsWith('party_slot_')).first,
          'foe' => keyed((k) => k.startsWith('simple_foe_')).first,
          _ => keyed((k) => k.startsWith('die_tile_')).first,
        }, warnIfMissed: false);
        if (what == 'die') {
          await tester.longPress(keyed((k) => k.startsWith('die_tile_')).first);
        }
        await scene.tick(14);
        final sheet = tester.getRect(keyed((k) => k == 'strip_sheet').first);
        for (final r in figures) {
          expect(
            sheet.top,
            greaterThanOrEqualTo(r.bottom - 2),
            reason: 'the sheet $sheet covers a figure $r',
          );
        }
        if (what == 'hero') {
          final hp = tester.getRect(
            keyed((k) => k == 'tower_hero_sheet_hp').first,
          );
          expect(
            sheet.contains(hp.topLeft) && sheet.contains(hp.bottomRight),
            isTrue,
            reason: 'the hero\'s health is not in view: $hp in $sheet',
          );
        }
        if (what == 'hero') {
          expect(
            keyed((k) => k == 'hero_sheet_hits'),
            findsOneWidget,
            reason: 'the hero\'s sheet does not say what the next hits do',
          );
        }
        if (what == 'die') {
          final faces = keyed((k) => k.startsWith('die_sheet_face_'));
          for (final e in faces.evaluate()) {
            final r = tester.getRect(find.byElementPredicate((x) => x == e));
            expect(
              sheet.contains(r.center),
              isTrue,
              reason: 'a face is out of view: $r in $sheet',
            );
          }
        }
        // Every long sheet says it scrolls.
        final more = keyed((k) => k == 'sheet_more');
        final scrolls = find
            .descendant(
              of: keyed((k) => k == 'strip_sheet'),
              matching: find.byType(Scrollbar),
            )
            .evaluate()
            .isNotEmpty;
        expect(scrolls, isTrue, reason: 'no scrollbar on the sheet');
        expect(more.evaluate().length, lessThanOrEqualTo(1));
        await tester.tap(keyed((k) => k == 'strip_sheet_close').first);
        await scene.tick(8);
      });
    }
  }

  // The round's summary ("Soldat Blanc 4 · Rat des quais 2 / 3 ennemis : 8")
  // stands left of the die, under the gauge row, between rounds: never over a
  // foe, a plate, the hero or a calling's gauge.
  for (final calling in ['mage', 'warrior', 'rogue', 'ranger', 'cleric']) {
    for (final (size, bars, lang) in [
      (const Size(384, 832), (41.0, 48.0), AppLanguage.en),
      (const Size(320, 640), (24.0, 48.0), AppLanguage.fr),
    ]) {
      testWidgets(
        '$calling ${size.width.toInt()}x${size.height.toInt()}: the round\'s '
        'summary covers nobody',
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
              'round-summary',
              (_) async {},
              calling: calling,
              floor: 4,
              session: {'maxHealth': 900, 'currentHealth': 900},
              faces: [attack()],
              foes: [
                for (final id in [
                  'harbor_rat',
                  'street_bandit',
                  'white_soldier',
                ])
                  (id, foe(id, health: 90)),
              ],
            ),
            lang,
            '',
            size: size,
            bars: bars,
            dpr: 3,
          );
          await scene.roll();
          await scene.confirm();
          await scene.until(() => scene.page.canRoll || scene.page.canConfirm);
          await scene.tick(30);
          final line = keyed((k) => k == 'simple_struck_line_0');
          expect(
            line,
            findsOneWidget,
            reason: 'no summary after the foes\' turn',
          );
          // Opaque and drawn over the strip, not under it (a veil made it a ghost).
          expect(tester.widget<Text>(line.first).style!.color!.a, 1.0);
          expect(
            find.ancestor(
              of: line.first,
              matching: find.byWidgetPredicate(
                (w) =>
                    (w is Opacity && w.opacity < 1) ||
                    (w is AnimatedOpacity && w.opacity < 1) ||
                    (w is FadeTransition && w.opacity.value < 1),
              ),
            ),
            findsNothing,
            reason: 'the summary is faded',
          );
          final stripBox = tester.getRect(
            keyed((k) => k == 'simple_strip').first,
          );
          final order = <String>[];
          tester
              .element(keyed((k) => k == 'simple_strip').first)
              .visitAncestorElements((a) {
                if (a.widget is Stack) {
                  a.visitChildElements((c) {
                    if (c.widget.key == const Key('simple_strip') ||
                        find
                            .descendant(
                              of: find.byElementPredicate((x) => x == c),
                              matching: line,
                            )
                            .evaluate()
                            .isNotEmpty) {
                      order.add(
                        c.widget.key == const Key('simple_strip')
                            ? 'strip'
                            : 'line',
                      );
                    }
                  });
                  return false;
                }
                return true;
              });
          expect(order, [
            'strip',
            'line',
          ], reason: 'the summary is under the strip: $order');
          expect(stripBox.overlaps(tester.getRect(line.first)), isTrue);
          final box = tester.getRect(line.first).inflate(2);
          final others = [
            for (final e
                in find
                    .byWidgetPredicate((w) => w is FigureAnchorMark)
                    .evaluate())
              tester.getRect(find.byElementPredicate((x) => x == e)),
            for (final k in ['party_slot_player', 'enemy_slot_enemy_0'])
              if (keyed((x) => x == k).evaluate().isNotEmpty)
                tester.getRect(keyed((x) => x == k).first),
          ];
          for (final r in others) {
            expect(
              box.overlaps(r),
              isFalse,
              reason: 'the summary $box covers $r',
            );
          }
          // Under the gauge row and left of the die: every calling's gauge is
          // in that row, the die waits to its right.
          final strip = tester.getRect(keyed((k) => k == 'simple_strip').first);
          expect(
            box.top,
            greaterThanOrEqualTo(strip.top + 44),
            reason: 'the summary $box is in the gauge row of $strip',
          );
          final die = keyed((k) => k.startsWith('die_cube_'));
          if (die.evaluate().isNotEmpty) {
            expect(
              box.right,
              lessThanOrEqualTo(tester.getRect(die.first).left + 2),
              reason: 'the summary $box is over the die',
            );
          }
        },
      );
    }
  }
}
