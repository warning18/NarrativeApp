// QA guard (the user's order, 25 December 2026): whatever a player opens in a
// fight, a list, a short explanation, the spell's target chooser, the hero,
// each foe and each health plate stay in sight. Everything that takes a tap on
// the page is tapped, on phones with their bars, and the place of what opens
// is held against every fighter and plate. (First catch, #1929: the Carver has
// no mana row, and every explanation opened at mid-screen over the hero.)
// Since 2.10.510 the full sheets too (a foe's, the hero's and its log, a
// spell's, the die's), and the round's line: nobody and nothing covers it.
// Two sheets are apart (the user's choice of 30 December 2026, the tall
// version): the effects panel may lie on the hero, his plate and the round's
// line, never on a foe nor its plate; the glossary, a page to read, on anyone.
// Both keep their way out in sight.
// QA_SHEETS_ALL=1: six phones, every calling;
// QA_SHEETS_OUT=<folder>: pictures; QA_SHEETS_DPR, QA_SHEETS_TEXT: another
// pixel ratio, another size of text.
import 'dart:io';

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
import 'support/pump.dart';

final _phones = [
  (const Size(320, 640), (24.0, 48.0)),
  (const Size(384, 832), (41.0, 48.0)),
  if (_all) ...[
    (const Size(360, 640), (24.0, 48.0)),
    (const Size(360, 780), (41.0, 48.0)),
    (const Size(412, 732), (24.0, 48.0)),
    (const Size(412, 915), (48.0, 24.0)),
  ],
];

const _spells = [
  'spell_venom_hex',
  'spell_arcane_bolt',
  'spell_frost_bind',
  'spell_ember_wave',
  'spell_mana_ward',
  'spell_mending_light',
  'spell_purge',
  'spell_hunters_mark',
];

/// The fights CI plays; the others on demand.
const _quick = ['mage-3', 'descent-ranger-3', 'warrior-3'];

final _out = Platform.environment['QA_SHEETS_OUT'];
final _dpr = double.parse(Platform.environment['QA_SHEETS_DPR'] ?? '3');
final _text = double.parse(Platform.environment['QA_SHEETS_TEXT'] ?? '1');
final _all = Platform.environment['QA_SHEETS_ALL'] != null;

/// What takes a tap on the page, but for what plays the round.
List<(String, Offset, bool)> _taps(WidgetTester tester) {
  final out = <(String, Offset, bool)>[];
  final f = find
      .byWidgetPredicate((w) =>
          (w is GestureDetector &&
              (w.onTap != null || w.onLongPress != null)) ||
          (w is InkResponse && w.onTap != null))
      .hitTestable();
  for (final e in f.evaluate()) {
    var name = '';
    var skip = false;
    void read(Widget w) {
      if (w.key case ValueKey<String>(:final value)) {
        if (name.length < 60) name = name.isEmpty ? value : '$name < $value';
      }
      if (w is ButtonStyleButton) skip = true;
    }

    read(e.widget);
    e.visitAncestorElements((a) {
      read(a.widget);
      return a.widget is! Scaffold;
    });
    if (skip) continue;
    final at = tester.getRect(find.byElementPredicate((x) => x == e)).center;
    final w = e.widget;
    for (final long in [false, true]) {
      final takes = w is GestureDetector
          ? (long ? w.onLongPress : w.onTap) != null
          : !long;
      if (!takes || out.any((o) => o.$3 == long && (o.$2 - at).distance < 2)) {
        continue;
      }
      out.add((long ? 'held $name' : name, at, long));
    }
  }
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

  Finder key(String k) => keyed((x) => x == k);
  bool up(String k) => key(k).evaluate().isNotEmpty;

  /// Every fighter and plate the page shows now, by name.
  Map<String, Rect> cast(WidgetTester tester, int foes) {
    final out = <String, Rect>{
      'the hero\'s plate': tester.getRect(key('party_slot_player').first)
    };
    for (var i = 0; i < foes; i++) {
      final k = key('enemy_slot_enemy_$i');
      if (k.evaluate().isNotEmpty) {
        out['plate ${i + 1}'] = tester.getRect(k.first);
      }
    }
    final told = keyed((k) => k.startsWith('simple_struck_line_'));
    for (var i = 0; i < told.evaluate().length; i++) {
      out['the round\'s line ${i + 1}'] = tester.getRect(told.at(i));
    }
    var n = 0;
    for (final e
        in find.byWidgetPredicate((w) => w is FigureAnchorMark).evaluate()) {
      final hero = (e.widget as FigureAnchorMark).ally;
      out[hero ? 'the hero' : 'foe ${++n}'] =
          tester.getRect(find.byElementPredicate((x) => x == e));
    }
    return out;
  }

  Future<void> replay(WidgetTester tester, Still still,
      {int rounds = 0, AppLanguage lang = AppLanguage.fr}) async {
    final faults = <String>[];
    final opened = <String>{};
    tester.platformDispatcher.textScaleFactorTestValue = _text;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final s = await openStill(tester, still, lang, _out ?? '',
        size: _phones.last.$1, bars: _phones.last.$2, dpr: _dpr);
    for (var r = 0; r < rounds; r++) {
      await s.round();
    }

    /// The round's line at [phone]: over nobody and no word, under no die.
    void lineClear(String phone, Map<String, Rect> figures) {
      // The round's line is read whole: not under the die.
      final die = key('die_tile_player');
      if (die.evaluate().isNotEmpty) {
        // The drawn die, inside the tile's own ring.
        final box = tester.getRect(die.first);
        final drawn = box.deflate(box.shortestSide * .2);
        for (final line
            in figures.entries.where((e) => e.key.contains('line'))) {
          if (line.value.overlaps(drawn)) {
            faults.add('$phone: the die lies on ${line.key}');
          }
        }
      }
      // Nor over another word: the gauge's, a plate's (#1933: "Blow: 7" over
      // "Fury", and over the Kindler's Watchfire).
      final told = keyed((k) => k.startsWith('simple_struck_line_'));
      if (told.evaluate().isNotEmpty) {
        final own =
            find.descendant(of: told, matching: find.byType(Text)).evaluate();
        final line = tester.getRect(told.first).deflate(2);
        for (final e in find.byType(Text).hitTestable().evaluate()) {
          final said = (e.widget as Text).data ?? '';
          if (own.contains(e) ||
              told.evaluate().contains(e) ||
              said.trim().isEmpty) {
            continue;
          }
          final at = tester.getRect(find.byElementPredicate((x) => x == e));
          final i = at.intersect(line);
          if (i.width > 2 && i.height > 2) {
            faults.add('$phone: the round\'s line lies on "$said"');
          }
        }
      }
      // The round's line stands clear of everyone, before anything opens.
      for (final line in figures.entries.where((e) => e.key.contains('line'))) {
        // (A giant fills the page: its line stands on its robe.)
        for (final who in figures.entries.where((e) =>
            !e.key.contains('line') &&
            !(up('colossus_hero') && e.key == 'foe 1'))) {
          final i = line.value.intersect(who.value);
          if (i.width > 2 && i.height > 3) {
            faults.add('$phone: ${line.key} lies ${i.height.round()} dp on '
                '${who.key}');
          }
        }
      }
    }

    // Between two rounds, before the die is rolled: the line is there, and
    // it stays until the roll (#1933: it lay on the gauge of four callings).
    var lines = 0;
    for (final (screen, bars) in _phones) {
      final phone = '${screen.width.round()}x${screen.height.round()}';
      usePhone(tester, screen * _dpr, pixelRatio: _dpr, bars: bars);
      await s.tick(6);
      if (_out != null) await s.shot('$phone-before', ratio: 1);
      final figures = cast(tester, still.foes.length);
      lines += figures.keys.where((k) => k.contains('line')).length;
      lineClear('$phone, before the roll', figures);
    }
    expect(lines, greaterThan(0), reason: 'the round told no line');
    await s.roll();
    for (final (screen, bars) in _phones) {
      final phone = '${screen.width.round()}x${screen.height.round()}';
      usePhone(tester, screen * _dpr, pixelRatio: _dpr, bars: bars);
      await s.until(() => s.page.canRoll || s.page.canConfirm);
      if (!s.page.canConfirm) await s.roll();
      await s.tick(12);
      var figures = cast(tester, still.foes.length);

      /// What [what] (open now) covers.
      Future<void> check(String what) async {
        opened.add(what);
        if (_out != null) {
          await s.shot('$phone-${what.replaceAll(RegExp('[^a-z0-9]+'), '-')}',
              ratio: 1);
        }
        // Where the panel and its way out stand; a full sheet, by its own box.
        final over = [
          for (final k in ['spells_panel', 'strip_sheet'])
            if (up(k)) tester.getRect(key(k).first),
          for (final k in ['spells_close', 'strip_sheet_close'])
            // The drawn round in the 48 dp that take the tap.
            if (up(k)) tester.getRect(key(k).first).deflate(9),
          for (final e in find
              .byWidgetPredicate((w) => w is BottomSheet || w is Dialog)
              .evaluate())
            tester.getRect(find.byElementPredicate((x) => x == e)),
        ];
        final reads = up('fight_glossary');
        final acts = up('fight_effects_panel');
        if ((reads || acts) &&
            key('strip_sheet_close').hitTestable().evaluate().isEmpty) {
          faults.add('$phone, $what: no way out in sight');
        }
        for (final MapEntry(key: who, value: r) in figures.entries) {
          // The two tall sheets (see the top).
          if (reads || acts && (who.contains('hero') || who.contains('line'))) {
            continue;
          }
          for (final o in over) {
            final i = o.intersect(r);
            if (i.width > 0 && i.height > 0) {
              // Two dp of a foot under the frame's edge hide nobody.
              if (i.height > 3) {
                faults
                    .add('$phone, $what: lies ${i.height.round()} dp on $who');
              }
            }
          }
        }
        final now = cast(tester, still.foes.length);
        for (final who in figures.keys) {
          final d =
              ((now[who]?.topLeft ?? Offset.infinite) - figures[who]!.topLeft)
                  .distance;
          if (d > 1) {
            faults.add('$phone, $what: $who moved ${d.round()}');
          }
        }
      }

      if (_out != null) await s.shot('$phone-page', ratio: 1);
      lineClear(phone, figures);
      final barriers = find.byType(ModalBarrier).evaluate().length;

      Future<void> closeAll() async {
        for (var i = 0; i < 4; i++) {
          final n = tester.state<NavigatorState>(find.byType(Navigator).first);
          if (find.byType(ModalBarrier).evaluate().length <= barriers) break;
          n.pop();
          await s.tick(10);
        }
      }

      for (final (name, at, long) in _taps(tester)) {
        // The potions, what plays the round, the app's own feedback.
        if (RegExp(
                'potion|feedback|antidote|fight_grey_row|_reroll|_keep|_roll')
            .hasMatch(name)) {
          continue;
        }
        // The hero's sheet by one way, not four, but on demand.
        if (!_all &&
            RegExp('^held (party|simple_hero|coloss)').hasMatch(name)) {
          continue;
        }
        if (!s.page.canConfirm) {
          faults.add('$phone: the round went by itself before $name');
          break;
        }
        // Anew: a tap on a foe moves its aim, and its plate grows a line.
        figures = cast(tester, still.foes.length);
        await (long ? tester.longPressAt(at) : tester.tapAt(at));
        await s.tick(10);
        if (!s.page.canConfirm &&
            find.byType(ModalBarrier).evaluate().length <= barriers) {
          debugPrint('  $phone: "$name" at $at played the round');
          break;
        }
        final routes = find.byType(ModalBarrier).evaluate().length;
        if (routes <= barriers) continue;
        await check(name);
        // The hero's sheet leads to the fight's log.
        final log = key('hero_sheet_log').hitTestable();
        if (log.evaluate().isNotEmpty && !opened.contains('$phone log')) {
          opened.add('$phone log');
          await tester.tap(log.first);
          await s.tick(14);
          await check('the log');
        }
        if (up('spells_panel')) {
          // Each spell's own words, then the target chooser.
          final info = keyed((k) => k.startsWith('spell_info_')).hitTestable();
          if (info.evaluate().isNotEmpty) {
            await tester.tap(info.first);
            await s.tick(12);
            await check('a spell\'s sheet');
            tester.state<NavigatorState>(find.byType(Navigator).first).pop();
            await s.tick(10);
          }
          if (still.foes.length > 1 && up('spell_row_spell_venom_hex')) {
            await tester.tap(key('spell_row_spell_venom_hex').first);
            await s.tick(16);
            if (up('strip_sheet')) {
              await check('the target chooser');
            }
          }
        }
        await closeAll();
        await s.tick(2);
      }
    }
    debugPrint('SHEETS ${still.name}: opened ${opened.join(' | ')}');
    debugPrint('  FAULTS ${faults.length}\n  ${faults.join('\n  ')}');
    // Not a guard that opened nothing.
    expect(opened.join(' '), contains('sky_tag'));
    if ((still.session['knownSpellIds'] as List).isNotEmpty &&
        still.calling != 'warrior') {
      expect(opened.join(' '), contains('spells_button'));
      if (still.foes.length > 1) expect(opened, contains('the target chooser'));
    }
    expect(faults, isEmpty, reason: '\n${faults.join('\n')}');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  List<(String, Map<String, dynamic>)> pack(int n) => [
        for (final id
            in ['harbor_rat', 'street_bandit', 'white_soldier'].take(n))
          (id, foe(id, health: 400, move: _venom)),
      ];
  const life = {'maxHealth': 900, 'currentHealth': 900};
  const limit = Timeout(Duration(minutes: 9));

  for (final (name, calling, foes, spells, rounds, floor, descent, sky, anomaly)
      in [
    ('mage-3', 'mage', 3, 8, 6, 4, false, WeatherKind.rain, null),
    ('mage-1', 'mage', 1, 2, 1, 4, false, WeatherKind.rain, null),
    ('mage-2', 'mage', 2, 4, 1, 23, false, WeatherKind.fog, 'fog_bank'),
    ('descent-ranger-3', 'ranger', 3, 2, 1, 12, true, WeatherKind.snow, null),
    ('rogue-2', 'rogue', 2, 3, 1, 8, false, WeatherKind.ash, null),
    ('cleric-3', 'cleric', 3, 5, 1, 14, false, WeatherKind.rain, null),
    ('warrior-3', 'warrior', 3, 1, 1, 27, false, WeatherKind.rain, null),
    ('warrior-1', 'warrior', 1, 0, 1, 2, false, WeatherKind.rain, null),
    ('rogue-0', 'rogue', 2, 0, 1, 8, false, WeatherKind.rain, null),
    ('ranger-0', 'ranger', 2, 0, 1, 8, false, WeatherKind.rain, null),
    ('cleric-0', 'cleric', 2, 0, 1, 8, false, WeatherKind.rain, null),
    ('mage-0', 'mage', 2, 0, 1, 8, false, WeatherKind.rain, null),
  ]) {
    if (!_all && !_quick.contains(name)) continue;
    testWidgets('$name: nothing opened hides a fighter or a plate',
        (tester) async {
      await replay(
          tester,
          Still(name, (_) async {},
              calling: calling,
              floor: floor,
              descent: descent,
              sky: sky,
              anomaly: anomaly,
              session: {
                ...life,
                'knownSpellIds': _spells.take(spells).toList()
              },
              faces: [attack()],
              foes: pack(foes)),
          rounds: rounds);
    }, timeout: limit);
  }

  for (final calling in _all
      ? ['mage', 'ranger', 'warrior', 'rogue', 'cleric']
      : ['mage', 'warrior', 'cleric']) {
    testWidgets('a giant, $calling: nothing opened hides a fighter or a plate',
        (tester) async {
      await replay(
          tester,
          Still('giant-$calling', (_) async {},
              calling: calling,
              floor: 15,
              sky: WeatherKind.rain,
              session: {
                ...life,
                'knownSpellIds': _spells
              },
              faces: [
                attack()
              ],
              foes: [
                (
                  'tower_lantern_giant',
                  foe('tower_lantern_giant', health: 400, move: _venom)
                ),
              ]),
          rounds: 1);
    }, timeout: limit);
  }
}

const _venom = 'plague_bite';
