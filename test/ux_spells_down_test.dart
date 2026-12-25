// The spells list opens downward on the new pages (v2.10.499): its top edge
// under the mana row, over the die strip. The foes, their plates, the hero,
// his plate and the meter stay in sight; it scrolls past what fits with a fade
// on its foot; a visible Close, a tap outside or back shuts it; nothing under
// it answers a tap. UX_SHOTS=<folder> takes pictures.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Tooltip;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _ten = [
  'spell_arcane_bolt',
  'spell_frost_bind',
  'spell_ember_wave',
  'spell_mana_ward',
  'spell_mending_light',
  'spell_purge',
  'spell_venom_hex',
  'spell_hunters_mark',
  'spell_war_shout',
  'spell_smoke_veil',
];

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  for (final giant in [false, true]) {
    for (final (size, bars) in [
      (const Size(384, 832), (41.0, 48.0)),
      (const Size(360, 640), (24.0, 48.0)),
    ]) {
      for (final spells in giant ? [10] : [1, 2, 10]) {
        for (final foes in giant ? [1] : [1, 3]) {
          for (final lang in giant || spells == 2
              ? [AppLanguage.en]
              : [AppLanguage.en, AppLanguage.fr]) {
            final tag = '${giant ? "giant-" : ""}${size.width.toInt()}x'
                '${size.height.toInt()}-$spells-spells-$foes-foes-${lang.name}';
            testWidgets('$tag: the list opens under the mana row',
                (tester) async {
              await tester.runAsync(loadAppFonts);
              rootBundle.clear();
              InkSprites.reset();
              final was = simpleFightPage;
              simpleFightPage = true;
              addTearDown(() => simpleFightPage = was);
              if (shots != null) Directory(shots).createSync(recursive: true);
              final ids = giant
                  ? ['tower_lantern_giant']
                  : ['harbor_rat', 'street_bandit', 'white_soldier']
                      .take(foes)
                      .toList();
              final scene = await openStill(
                  tester,
                  Still('spelldown-$tag', (_) async {},
                      calling: 'mage',
                      floor: giant ? 15 : 4,
                      session: {'knownSpellIds': _ten.take(spells).toList()},
                      faces: [attack()],
                      foes: [for (final id in ids) (id, foe(id, health: 90))]),
                  lang,
                  shots ?? '',
                  size: size,
                  bars: bars);
              await scene.roll();
              Rect r(String k) => tester.getRect(keyed((x) => x == k).first);
              final confirm = tester.getCenter(
                  find.text(trFor(lang, 'confirm_roll_button')).first);
              final mana =
                  tester.getRect(find.byKey(const Key('spells_button')));
              await tester.tap(keyed((k) => k == 'spells_button').first);
              await scene.tick(12);
              if (shots != null) await scene.shot('open');
              final panel = r('spells_panel');
              // Under the mana row, over the strip: above it everything stays.
              final meter = tester.getRect(find.byWidgetPredicate((w) =>
                  w is Tooltip &&
                  RegExp(r'\d+ / \d+').hasMatch(w.message ?? '')));
              expect(panel.top, greaterThanOrEqualTo(meter.bottom - 1),
                  reason: 'the list $panel covers the mana meter $meter');
              expect(panel.bottom, greaterThan(mana.bottom - 1),
                  reason: 'it covers the spells button, which it replaces');
              // Nothing above it is covered: foes, plates, the hero.
              final seen = <String, Rect>{
                for (final f in find
                    .byWidgetPredicate((w) => w is FigureAnchorMark)
                    .evaluate())
                  'figure ${f.hashCode}':
                      tester.getRect(find.byElementPredicate((e) => e == f)),
                for (final k in [
                  for (var i = 0; i < foes; i++) 'enemy_slot_enemy_$i',
                  'party_slot_player',
                ])
                  if (keyed((x) => x == k).evaluate().isNotEmpty) k: r(k),
              };
              for (final MapEntry(:key, :value) in seen.entries) {
                expect(panel.top, greaterThanOrEqualTo(value.bottom - 2),
                    reason: 'the list $panel covers $key $value');
              }
              // Room: rows that fit whole.
              final rows = keyed((k) => k.startsWith('spell_row_'))
                  .evaluate()
                  .map((e) =>
                      tester.getRect(find.byElementPredicate((x) => x == e)))
                  .where((row) =>
                      row.top >= panel.top && row.bottom <= panel.bottom)
                  .length;
              if (shots != null) {
                debugPrint('ROOM $tag panel ${panel.height.round()} dp, '
                    '$rows whole rows');
              }
              expect(rows, greaterThanOrEqualTo(spells < 2 ? spells : 2),
                  reason: 'room for the rows: panel $panel');
              // More than fits: a fade says so.
              if (spells == 10) {
                expect(keyed((k) => k == 'spells_fade'), findsOneWidget,
                    reason: 'a fade on the foot says there is more');
              }
              // A tap in the scene (on a foe's place) only closes the list: it is
              // not also a foe aimed. Nothing under the list can be reached:
              // Confirm's place is inside it.
              expect(panel.contains(confirm), isTrue);
              await tester.tapAt(
                  tester.getRect(find.byType(FigureAnchorMark).first).center);
              await scene.tick(16);
              expect(keyed((k) => k == 'spells_panel'), findsNothing);
              expect(scene.page.canConfirm, isTrue,
                  reason: 'the tap did not confirm the roll');
              // The visible Close, too.
              await tester.tap(keyed((k) => k == 'spells_button').first);
              await scene.tick(8);
              await tester.tap(keyed((k) => k == 'spells_close').first);
              await scene.tick(6);
              expect(keyed((k) => k == 'spells_panel'), findsNothing);
              // Back.
              await tester.tap(keyed((k) => k == 'spells_button').first);
              await scene.tick(8);
              await tester.binding.handlePopRoute();
              await scene.tick(6);
              expect(keyed((k) => k == 'spells_panel'), findsNothing);
            });
          }
        }
      }
    }
  }
}
