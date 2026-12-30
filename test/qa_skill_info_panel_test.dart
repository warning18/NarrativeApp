// QA guard (the user, 30 December 2026: "Skill info in the fight is too
// small", docs/feedback/2026-12-30-skill-info-too-small.jpg): what a player
// opens to read a skill in the fight shows whole on a plain phone, with
// nothing to scroll and nothing cut. On a small phone with large text, and on
// a giant's page, it may scroll (the manager's decision of the same day: the
// hero stays in sight first); then it opens at its top, its first row whole,
// takes all the room under the hero and shows that there is more. Nowhere does
// it lie on the hero or a plate. The number said of a status is the skill's
// own. One shadow under each foe.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/drawer_rime.dart';
import 'package:narrative_data_app/combat/spells.dart';
import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

/// The mage's four spells of the Tower; the Rime's come with the floor.
const _spells = [
  'spell_arcane_bolt',
  'spell_frost_bind',
  'spell_ember_wave',
  'spell_mana_ward',
];

const _phones = [
  (AppLanguage.en, Size(384, 832), 1.0, (41.0, 48.0)),
  (AppLanguage.fr, Size(360, 640), 1.3, (24.0, 48.0)),
];

const _giant = 'tower_lantern_giant';

/// The page or box opened last, over the fight.
Finder _panel() {
  for (final f in [
    find.byKey(const Key('strip_sheet')),
    find.byWidgetPredicate((w) => w is Dialog || w is BottomSheet),
  ]) {
    if (f.evaluate().isNotEmpty) return f.last;
  }
  return find.byKey(const Key('strip_sheet'));
}

Iterable<String> _words(Finder panel) => [
      for (final e in find
          .descendant(of: panel, matching: find.byType(RichText))
          .evaluate())
        (e.widget as RichText).text.toPlainText()
    ];

/// What is wrong with the panel now open; [scrolls]: it may scroll.
Future<List<String>> _cuts(WidgetTester tester, {required bool scrolls}) async {
  final panel = _panel();
  if (panel.evaluate().isEmpty) return ['nothing opened'];
  final out = <String>[];
  Rect rectOf(Element e) =>
      tester.getRect(find.byElementPredicate((x) => x == e));
  final box = tester.getRect(panel);

  // Never on the hero nor on a plate (2 dp of a foot under the frame's edge
  // hide nobody), its close button either (drawn 9 dp inside its box).
  final hero = tester
      .getRect(keyed((k) => k == 'simple_hero' || k == 'colossus_hero').first);
  final close = find.byKey(const Key('strip_sheet_close'));
  for (final (what, r) in [
    ('the hero', hero),
    (
      'the hero\'s plate',
      tester.getRect(keyed((k) => k == 'party_slot_player').first)
    ),
    (
      'the foe\'s plate',
      tester.getRect(keyed((k) => k == 'enemy_slot_enemy_0').first)
    ),
  ]) {
    for (final over in [
      box,
      if (close.evaluate().isNotEmpty) tester.getRect(close.first).deflate(9),
    ]) {
      final i = over.intersect(r);
      if (i.width > 0 && i.height > 3) {
        out.add('lies ${i.height.round()} dp on $what');
      }
    }
  }

  final texts = find.descendant(of: panel, matching: find.byType(RichText));
  for (final e in texts.evaluate()) {
    final said = (e.widget as RichText).text.toPlainText();
    if (said.contains('…') ||
        (e.renderObject! as RenderParagraph).didExceedMaxLines) {
      out.add('words cut: "$said"');
    }
  }

  var seen = box;
  ScrollPosition? long;
  for (final e in find
      .descendant(of: panel, matching: find.byType(Scrollable))
      .evaluate()) {
    final p = ((e as StatefulElement).state as ScrollableState).position;
    if (p.axis != Axis.vertical) continue;
    seen = seen.intersect(rectOf(e));
    if (p.pixels > .5) out.add('opens scrolled');
    if (p.maxScrollExtent > .5) long = p;
  }
  bool whole(Element e) {
    final r = rectOf(e);
    return r.top >= seen.top - 1 && r.bottom <= seen.bottom + 1;
  }

  String words(Element e) => (e.widget as RichText).text.toPlainText();
  if (long == null || !scrolls) {
    if (long != null) out.add('${long.maxScrollExtent.round()} dp to scroll');
    for (final e in texts.evaluate()) {
      if (!whole(e)) out.add('cut: "${words(e)}"');
    }
    return out;
  }
  // It scrolls: the row of its name (the symbol, the name, the cost) whole.
  final name = rectOf(texts.evaluate().first);
  for (final e in texts.evaluate()) {
    final r = rectOf(e);
    if (r.top < name.bottom && r.bottom > name.top && !whole(e)) {
      out.add('its first row is cut: "${words(e)}"');
    }
  }
  if (keyed((k) => k == 'sheet_more').evaluate().isEmpty) {
    out.add('nothing says there is more');
  }
  if (box.top > hero.bottom + 4) {
    out.add('${(box.top - hero.bottom).round()} dp unused under the hero');
  }
  // And its last words come up whole.
  long.jumpTo(long.maxScrollExtent);
  await tester.pump();
  final last = texts.evaluate().last;
  if (!whole(last)) out.add('its end stays cut: "${words(last)}"');
  return out;
}

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  Finder key(String k) => find.byKey(Key(k));

  for (final (lang, size, text, bars) in _phones) {
    final phone = '${lang.name} ${size.width.round()}x${size.height.round()}';
    for (final (calling, skill, foeId) in [
      ('mage', 'mage_rime_lance', 'demon_imp'),
      ('warrior', 'power_strike', 'demon_imp'),
      ('mage', 'mage_rime_lance', _giant),
    ]) {
      final scrolls = size.width < 384 || foeId == _giant;
      testWidgets(
          '$phone, $calling, $foeId: a skill read in the fight '
          '${scrolls ? 'opens at its top, off the hero' : 'shows whole'}',
          (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = text;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final s = await openStill(
            tester,
            Still('info', (_) async {},
                calling: calling,
                floor: foeId == _giant ? 15 : 24,
                faces: [
                  skillFace(skill)
                ],
                foes: [
                  (foeId, foe(foeId, health: 90))
                ],
                session: {
                  'maxHealth': 90,
                  'currentHealth': 60,
                  if (calling == 'mage') 'knownSpellIds': _spells,
                }),
            lang,
            '',
            size: size,
            bars: bars);
        expect(keyed((k) => k == 'colossus_hero').evaluate().isNotEmpty,
            foeId == _giant,
            reason: 'the page of $foeId');
        final faults = <String>[];
        await s.roll();

        Future<void> shut() async {
          tester.state<NavigatorState>(find.byType(Navigator).first).pop();
          await s.tick(14);
        }

        await tester.longPress(key('die_tile_player').first);
        await s.tick(14);
        faults.addAll([
          for (final c in await _cuts(tester, scrolls: scrolls))
            'the die\'s skill: $c'
        ]);
        await shut();

        if (calling == 'warrior') {
          await tester.tap(key('fury_info_shoulderIn'));
          await s.tick(14);
          faults.addAll([
            for (final c in await _cuts(tester, scrolls: scrolls))
              'Shoulder In: $c'
          ]);
          await shut();
        } else {
          final button = keyed((k) => k == 'spells_button').first;
          await tester.tap(button);
          await s.tick(14);
          final rows = keyed((k) => k.startsWith('spell_info_'));
          final ids = {
            for (final e in rows.evaluate())
              (e.widget.key! as ValueKey<String>)
                  .value
                  .replaceFirst('spell_info_', '')
          };
          // Not a guard that read nothing: the mage's own and the Rime's.
          expect(ids, containsAll(_spells));
          expect(ids, containsAll(rimeSpellsAt(foeId == _giant ? 15 : 24)));
          final specs = {
            for (final MapEntry(:key, :value) in gameData('spells').entries)
              key: SpellSpec.fromJson(key, value as Map<String, dynamic>),
            ...rimeSpells,
          };
          for (final id in ids) {
            if (key('spell_info_$id').evaluate().isEmpty) {
              await tester.tap(button);
              await s.tick(14);
            }
            await tester.ensureVisible(key('spell_info_$id'));
            await s.tick(2);
            await tester.tap(key('spell_info_$id'));
            await s.tick(14);
            faults.addAll([
              for (final c in await _cuts(tester, scrolls: scrolls)) '$id: $c'
            ]);
            // The Chill said is the Chill laid.
            final status = specs[id]!.status;
            if (status?.type == StatusEffectType.chill) {
              final said = [
                for (final w in _words(_panel()))
                  if (RegExp('chill|froid|transi', caseSensitive: false)
                      .hasMatch(w))
                    for (final n in RegExp(r'\d+').allMatches(w)) n.group(0)
              ];
              if (said.any((n) => n != '${status!.magnitude}')) {
                faults.add('$id lays ${status!.magnitude} Chill, says $said');
              }
            }
            await shut();
          }
        }
        expect(faults, isEmpty, reason: '\n${faults.join('\n')}');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      });
    }
  }

  // The Pit Wretch, a wisp, a winged foe: each beside one on the floor.
  for (final flyer in ['demon_imp', 'void_wisp', 'angel_sentinel']) {
    testWidgets('one shadow under each foe: $flyer', (tester) async {
      await openStill(
          tester,
          Still('shadows', (_) async {}, floor: 4, faces: [
            attack()
          ], foes: [
            for (final id in [flyer, 'street_bandit']) (id, foe(id, health: 90))
          ]),
          AppLanguage.en,
          '',
          size: const Size(384, 832));
      // A shadow: a flat dark ellipse. The hero's is one of them.
      final shadows = find.byWidgetPredicate((w) =>
          w is DecoratedBox &&
          switch (w.decoration) {
            BoxDecoration(
              :final Color color,
              borderRadius: BorderRadius(:final topLeft)
            ) =>
              color.a < .6 &&
                  color.r + color.g + color.b < .1 &&
                  topLeft.x > topLeft.y,
            _ => false,
          });
      expect(shadows.evaluate().length, 3, reason: 'the hero and two foes');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }
}
