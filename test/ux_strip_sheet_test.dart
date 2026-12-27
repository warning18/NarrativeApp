// What a tap on a mark, a tag or a sign says, and the spell's target chooser,
// open over the die strip on the new pages (ordinary and giants'): in the
// spells list's place, the scene untouched (every figure stays where it was
// and in sight), a ✕ or a tap outside closes, a long text scrolls. In the
// chooser a tap on the foe in the scene chooses it.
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
  for (final calling in ['mage', 'warrior']) {
    for (final giant in [false, true]) {
      for (final (size, bars, lang) in [
        (const Size(384, 832), (41.0, 48.0), AppLanguage.en),
        (const Size(360, 640), (24.0, 48.0), AppLanguage.fr),
      ]) {
        testWidgets(
          '$calling ${giant ? "giant " : ""}${size.width.toInt()}x${size.height.toInt()}'
          ' ${lang.name}: the sky\'s words open over the strip, the scene '
          'untouched, and close',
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
                'strip-sheet',
                (_) async {},
                calling: calling,
                floor: giant ? 15 : 4,
                sky: WeatherKind.rain,
                faces: [attack()],
                foes: giant
                    ? [
                        (
                          'tower_lantern_giant',
                          foe('tower_lantern_giant', health: 90),
                        ),
                      ]
                    : [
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
            Map<int, Rect> figures() => {
                  for (final e in find
                      .byWidgetPredicate((w) => w is FigureAnchorMark)
                      .evaluate())
                    e.hashCode: tester.getRect(
                      find.byElementPredicate((x) => x == e),
                    ),
                };
            final before = figures();
            await tester.tap(
              keyed((k) => k == (giant ? 'colossus_sky_tag' : 'simple_sky_tag'))
                  .first,
            );
            await scene.tick(12);
            final sheet = tester.getRect(
              keyed((k) => k == 'strip_sheet').first,
            );
            expect(figures(), before, reason: 'opening it moved a figure');
            for (final r in before.values) {
              expect(
                sheet.top,
                greaterThanOrEqualTo(r.bottom - 2),
                reason: 'the sheet $sheet covers a figure $r',
              );
            }
            final close = tester.getRect(
              keyed((k) => k == 'strip_sheet_close').first,
            );
            expect(close.width, greaterThanOrEqualTo(48));
            // The ✕ closes.
            await tester.tap(keyed((k) => k == 'strip_sheet_close').first);
            await scene.tick(8);
            expect(keyed((k) => k == 'strip_sheet'), findsNothing);
            // A tap outside closes (and aims nothing).
            await tester.tap(
              keyed((k) => k == (giant ? 'colossus_sky_tag' : 'simple_sky_tag'))
                  .first,
            );
            await scene.tick(8);
            await tester.tapAt(const Offset(20, 300));
            await scene.tick(8);
            expect(keyed((k) => k == 'strip_sheet'), findsNothing);
            expect(figures(), before);
          },
        );
      }
    }
  }

  testWidgets(
      'the target chooser opens over the strip and a tap on the foe '
      'in the scene chooses it', (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
      tester,
      Still(
        'chooser',
        (_) async {},
        calling: 'mage',
        floor: 4,
        session: {
          'knownSpellIds': ['spell_venom_hex', 'spell_arcane_bolt'],
        },
        faces: [attack()],
        foes: [
          for (final id in ['harbor_rat', 'street_bandit', 'white_soldier'])
            (id, foe(id, health: 90)),
        ],
      ),
      AppLanguage.en,
      '',
      size: const Size(384, 832),
      bars: (41.0, 48.0),
      dpr: 3,
    );
    await scene.roll();
    await tester.tap(keyed((k) => k == 'spells_button').first);
    await scene.tick(10);
    await tester.tap(keyed((k) => k == 'spell_row_spell_venom_hex').first);
    await scene.tick(20);
    expect(keyed((k) => k == 'strip_sheet'), findsOneWidget);
    // The second foe's figure, in the scene.
    final foes = find
        .byWidgetPredicate((w) => w is FigureAnchorMark && !w.ally)
        .evaluate()
        .toList();
    final second = tester.getRect(find.byElementPredicate((e) => e == foes[1]));
    await tester.tapAt(second.center);
    await scene.tick(30);
    expect(keyed((k) => k == 'strip_sheet'), findsNothing);
    // The spell landed on that foe: its plate shows the poison.
    expect(
      find.descendant(
        of: keyed((k) => k == 'enemy_slot_enemy_1'),
        matching: find.byIcon(Icons.science_outlined),
      ),
      findsWidgets,
    );
  });
}
