// The spells list covers the hero's plate, so it carries his health: one slim
// line over the rows (bar and number as on the plate, the blow coming "90 → 87
// −3"), fixed while the rows scroll under it. The foe stays in sight.
// UX_SHOTS=<folder> takes pictures.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart' show Element;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _all = [
  'spell_arcane_bolt',
  'spell_frost_bind',
  'spell_ember_wave',
  'spell_mana_ward',
  'spell_mending_light',
  'spell_purge',
  'spell_venom_hex',
  'spell_hunters_mark',
];

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  for (final (size, bars) in [
    (const Size(384, 832), (41.0, 48.0)),
    (const Size(360, 640), (24.0, 48.0)),
  ]) {
    for (final spells in [1, 2, 8]) {
      for (final foes in [1, 3]) {
        for (final lang in [AppLanguage.en, AppLanguage.fr]) {
          final tag = '${size.width.toInt()}x${size.height.toInt()}-'
              '$spells-spells-$foes-foes-${lang.name}';
          testWidgets('$tag: the hero\'s health stands on the list',
              (tester) async {
            await tester.runAsync(loadAppFonts);
            rootBundle.clear();
            InkSprites.reset();
            final was = simpleFightPage;
            simpleFightPage = true;
            addTearDown(() => simpleFightPage = was);
            if (shots != null) Directory(shots).createSync(recursive: true);
            final scene = await openStill(
                tester,
                Still('spellhp-$tag', (_) async {},
                    calling: 'mage',
                    floor: 4,
                    session: {
                      'knownSpellIds': _all.take(spells).toList()
                    },
                    faces: [
                      attack()
                    ],
                    foes: [
                      for (final id in [
                        'harbor_rat',
                        'street_bandit',
                        'white_soldier'
                      ].take(foes))
                        (id, foe(id, health: 60))
                    ]),
                lang,
                shots ?? '',
                size: size,
                bars: bars);
            await scene.roll();
            await tester.tap(keyed((k) => k == 'spells_button').first);
            await scene.tick(12);
            if (shots != null) await scene.shot('open');
            Rect r(String k) => tester.getRect(keyed((x) => x == k).first);
            final panel = r('spells_panel');
            final line = r('spells_health');
            expect(line.top, greaterThanOrEqualTo(panel.top),
                reason: 'the health line is in the list');
            expect(line.height, lessThan(36), reason: 'one slim line');
            final row = r('spell_row_${_all.first}');
            expect(row.bottom, lessThanOrEqualTo(panel.bottom),
                reason: 'the first row is in the list');
            // The rows scroll under it: it is above the first row.
            expect(
                line.bottom,
                lessThanOrEqualTo(tester
                        .getRect(keyed((k) => k.startsWith('spell_row_')).first)
                        .top +
                    1));
            // The foes stay in sight: the list stands under their drawn feet.
            final sprites =
                find.byWidgetPredicate((w) => w is FigureAnchorMark && !w.ally);
            expect(sprites, findsNWidgets(foes));
            // A short screen has no room for both: there the list keeps a
            // row, and may touch the feet.
            for (final f
                in size.height < 700 ? <Element>[] : sprites.evaluate()) {
              final box =
                  tester.getRect(find.byElementPredicate((e) => e == f));
              expect(panel.top, greaterThanOrEqualTo(box.bottom - 2),
                  reason: 'the list $panel covers a foe $box');
            }
          });
        }
      }
    }
  }
}
