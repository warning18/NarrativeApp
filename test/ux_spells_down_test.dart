// The spells list opens downward on the new pages (v2.10.499): its top edge
// under the mana row, over the die strip. The foes, their plates, the hero,
// his plate and the meter stay in sight; it scrolls past what fits with a fade
// on its foot; a visible Close, a tap outside or back shuts it; nothing under
// it answers a tap. UX_SHOTS=<folder> takes pictures.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' show Text;
import 'package:flutter/rendering.dart' show RenderParagraph;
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
          for (final lang
              in giant || spells == 2
                  ? [AppLanguage.en]
                  : [AppLanguage.en, AppLanguage.fr]) {
            final tag =
                '${giant ? "giant-" : ""}${size.width.toInt()}x'
                '${size.height.toInt()}-$spells-spells-$foes-foes-${lang.name}';
            testWidgets('$tag: the list opens under the mana row', (
              tester,
            ) async {
              await tester.runAsync(loadAppFonts);
              rootBundle.clear();
              InkSprites.reset();
              final was = simpleFightPage;
              simpleFightPage = true;
              addTearDown(() => simpleFightPage = was);
              if (shots != null) Directory(shots).createSync(recursive: true);
              final ids = giant
                  ? ['tower_lantern_giant']
                  : [
                      'harbor_rat',
                      'street_bandit',
                      'white_soldier',
                    ].take(foes).toList();
              final scene = await openStill(
                tester,
                Still(
                  'spelldown-$tag',
                  (_) async {},
                  calling: 'mage',
                  floor: giant ? 15 : 4,
                  session: {'knownSpellIds': _ten.take(spells).toList()},
                  faces: [attack()],
                  foes: [for (final id in ids) (id, foe(id, health: 90))],
                ),
                lang,
                shots ?? '',
                size: size,
                bars: bars,
              );
              await scene.roll();
              Rect r(String k) => tester.getRect(keyed((x) => x == k).first);
              final confirm = tester.getCenter(
                find.text(trFor(lang, 'confirm_roll_button')).first,
              );
              final mana = tester.getRect(
                find.byKey(const Key('spells_button')),
              );
              await tester.tap(keyed((k) => k == 'spells_button').first);
              await scene.tick(12);
              if (shots != null) await scene.shot('open');
              final panel = r('spells_panel');
              // Over the strip from its top (the strip is short): the mana
              // reads in the list's first line; above it everything stays.
              expect(
                find.byKey(const Key('spells_mana')),
                findsOneWidget,
                reason: 'the mana is told in the list',
              );
              expect(
                panel.bottom,
                greaterThan(mana.bottom - 1),
                reason: 'it covers the spells button, which it replaces',
              );
              // Nothing above it is covered: foes, plates, the hero.
              final seen = <String, Rect>{
                for (final f
                    in find
                        .byWidgetPredicate((w) => w is FigureAnchorMark)
                        .evaluate())
                  'figure ${f.hashCode}': tester.getRect(
                    find.byElementPredicate((e) => e == f),
                  ),
                for (final k in [
                  for (var i = 0; i < foes; i++) 'enemy_slot_enemy_$i',
                  'party_slot_player',
                ])
                  if (keyed((x) => x == k).evaluate().isNotEmpty) k: r(k),
              };
              for (final MapEntry(:key, :value) in seen.entries) {
                expect(
                  panel.top,
                  greaterThanOrEqualTo(value.bottom - 2),
                  reason: 'the list $panel covers $key $value',
                );
              }
              // Room: rows that fit whole.
              final rows = keyed((k) => k.startsWith('spell_row_'))
                  .evaluate()
                  .map(
                    (e) =>
                        tester.getRect(find.byElementPredicate((x) => x == e)),
                  )
                  .where(
                    (row) =>
                        row.top >= panel.top + 10 &&
                        row.bottom <= panel.bottom - 10,
                  )
                  .length;
              if (shots != null) {
                debugPrint(
                  'ROOM $tag panel ${panel.height.round()} dp, '
                  '$rows whole rows',
                );
              }
              expect(
                rows,
                greaterThanOrEqualTo(
                  spells < 4
                      ? spells
                      : giant
                      ? (size.height > 700 ? 3 : 2)
                      : 4,
                ),
                reason: 'room for the rows: panel $panel',
              );
              // The way out is outside the list's rows: 48 dp, never over an (i).
              final close = r('spells_close');
              expect(close.width, greaterThanOrEqualTo(48));
              expect(close.height, greaterThanOrEqualTo(48));
              for (final e in keyed(
                (k) => k.startsWith('spell_info_'),
              ).evaluate()) {
                final i = tester.getRect(
                  find.byElementPredicate((x) => x == e),
                );
                expect(
                  close.overlaps(i),
                  isFalse,
                  reason: 'the way out $close lies over an (i) $i',
                );
              }
              // More than fits: a fade says so.
              if (spells == 10) {
                expect(
                  keyed((k) => k == 'spells_fade'),
                  findsOneWidget,
                  reason: 'a fade on the foot says there is more',
                );
              }
              // A tap in the scene (on a foe's place) only closes the list: it is
              // not also a foe aimed. Nothing under the list can be reached:
              // Confirm's place is inside it.
              expect(panel.contains(confirm), isTrue);
              await tester.tapAt(
                tester.getRect(find.byType(FigureAnchorMark).first).center,
              );
              await scene.tick(16);
              expect(keyed((k) => k == 'spells_panel'), findsNothing);
              expect(
                scene.page.canConfirm,
                isTrue,
                reason: 'the tap did not confirm the roll',
              );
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

  // The longest French names of every calling's spells, in two columns: one
  // size, two lines at most, never cut; large text: one column.
  const longest = [
    'spell_sundering_roar', // Rugissement fracassant (warrior)
    'spell_smite_the_wicked', // Châtiment des impies (cleric)
    'spell_venom_hex', // Malédiction venimeuse (rogue)
    'spell_hunters_mark', // Marque du chasseur (ranger)
    'spell_ember_wave', // Balayage de cendre (mage)
    'spell_mending_light', // Lumière réparatrice (cleric)
  ];
  for (final (size, bars) in [
    (const Size(384, 832), (41.0, 48.0)),
    (const Size(360, 640), (24.0, 48.0)),
  ]) {
    for (final scale in [1.0, 1.6]) {
      testWidgets(
        'the longest French names, ${size.width.toInt()}x${size.height.toInt()}'
        ' text x$scale: ${scale > 1 ? "one column" : "two, uncut"}',
        (tester) async {
          await tester.runAsync(loadAppFonts);
          rootBundle.clear();
          InkSprites.reset();
          final was = simpleFightPage;
          simpleFightPage = true;
          addTearDown(() => simpleFightPage = was);
          if (shots != null) Directory(shots).createSync(recursive: true);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final scene = await openStill(
            tester,
            Still(
              'longest-$scale',
              (_) async {},
              calling: 'mage',
              floor: 4,
              session: {'knownSpellIds': longest},
              faces: [attack()],
              foes: [('harbor_rat', foe('harbor_rat', health: 90))],
            ),
            AppLanguage.fr,
            shots ?? '',
            size: size,
            bars: bars,
          );
          await scene.roll();
          await tester.tap(keyed((k) => k == 'spells_button').first);
          await scene.tick(12);
          if (shots != null) await scene.shot('longest');
          final rows = [
            for (final e in keyed((k) => k.startsWith('spell_row_')).evaluate())
              tester.getRect(find.byElementPredicate((x) => x == e)),
          ];
          final lefts = {for (final r in rows) r.left.round()};
          expect(
            lefts.length,
            scale > 1 ? 1 : 2,
            reason: 'columns: $lefts for the rows $rows',
          );
          // One size for every name, two lines at most, none cut.
          final sizes = <double>{};
          for (final name in [
            'Rugissement fracassant',
            'Malédiction venimeuse',
            'Châtiment des impies',
            'Marque du chasseur',
            'Lumière réparatrice',
          ]) {
            final text = find.text(name);
            if (text.evaluate().isEmpty) continue; // scrolled out
            final t = tester.getRect(text.first);
            expect(t.height, lessThan(40 * scale), reason: '$name wraps: $t');
            sizes.add(tester.widget<Text>(text.first).style!.fontSize!);
            final cell = rows.firstWhere(
              (r) => r.contains(t.center),
              orElse: () => Rect.zero,
            );
            expect(cell.width, greaterThan(0), reason: '$name is in no row');
            if (scale > 1) continue;
            expect(
              tester
                  .renderObject<RenderParagraph>(text.first)
                  .didExceedMaxLines,
              isFalse,
              reason: '$name is cut',
            );
            expect(
              t.right,
              lessThanOrEqualTo(cell.right + 0.5),
              reason: '$name $t is cut by its cell $cell',
            );
          }
          expect(
            sizes.length,
            lessThanOrEqualTo(1),
            reason: 'the names do not share one size: $sizes',
          );
        },
      );
    }
  }

  // The (i) of a two-column cell is a column of its own, 44 dp or more wide and
  // the cell's whole height: a tap 20 dp left of its right edge, at any height
  // of the cell, opens the sheet and never casts the spell beside it.
  testWidgets('two columns: a tap near the (i), at any height, only opens the '
      'sheet', (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
      tester,
      Still(
        'info-tap',
        (_) async {},
        calling: 'mage',
        floor: 4,
        session: {'knownSpellIds': _ten.take(6).toList()},
        faces: [attack()],
        foes: [('harbor_rat', foe('harbor_rat', health: 90))],
      ),
      AppLanguage.en,
      '',
      size: const Size(384, 832),
      bars: (41.0, 48.0),
      dpr: 3,
    );
    await scene.roll();
    for (final f in [0.5, 0.1, 0.9]) {
      await tester.tap(keyed((k) => k == 'spells_button').first);
      await scene.tick(12);
      final info = tester.getRect(
        keyed((k) => k == 'spell_info_spell_arcane_bolt').first,
      );
      expect(info.width, greaterThanOrEqualTo(44));
      expect(info.height, greaterThanOrEqualTo(44));
      await tester.tapAt(Offset(info.right - 20, info.top + info.height * f));
      await scene.tick(10);
      // The list steps aside for the sheet (one border at a time) and comes
      // back when it closes; the spell was not cast.
      expect(
        keyed((k) => k == 'strip_sheet'),
        findsOneWidget,
        reason: 'a tap at $f of the cell did not open the sheet',
      );
      expect(keyed((k) => k == 'spells_panel'), findsNothing);
      await tester.binding.handlePopRoute();
      await scene.tick(12);
      expect(
        keyed((k) => k == 'spells_panel'),
        findsOneWidget,
        reason: 'a tap at $f of the cell cast the spell (no list came back)',
      );
      await tester.binding.handlePopRoute();
      await scene.tick(10);
      expect(keyed((k) => k == 'spells_panel'), findsNothing);
    }
  });
}
