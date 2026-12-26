// QA guard (the Manager's ask, 25 December 2026): what the fight's page says is
// read whole at EVERY moment of a fight, not only while the die is up (#1933:
// the round's line lay on the gauge of four callings between two rounds, where
// no guard looked). The moments walked, by each of the five callings, against
// three foes and against a giant:
//   the opening, the die up, after a reroll, a sheet open, the foes' turn,
//   between two rounds, a sheet open there, a foe down, the last blow;
//   and an ambush, a spell in flight, the hero's fall.
// At each: no words on other words, on a figure or under the die; no figure
// or plate under another's plate, a button or the sheet.
// QA_MOMENTS_ALL=1: six phones; QA_MOMENTS_OUT=<folder>: pictures.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';

final _out = Platform.environment['QA_MOMENTS_OUT'];
final _all = Platform.environment['QA_MOMENTS_ALL'] != null;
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

/// Words meant to stand on a figure.
final _onTheScene = {
  for (final k in ['victory_prefix', 'foe_fled_tag', 'foe_flees_word'])
    trFor(AppLanguage.fr, k).toLowerCase(),
};

/// Known, on main since the giants' page (#1930): the Edge and the Aim lie on
/// the hero at 384x832, the Drawer's full mana on the first potion's count at
/// 360x780. To take out with its fix.
bool _known(String phone, String fault) =>
    phone == '384x832' &&
        (fault == '"FIL" on the hero' || fault == '"VISÉE" on the hero') ||
    phone == '360x780' && fault == '"2" on "PLEIN"';

Finder _key(String k) => keyed((x) => x == k);

/// Whether [e] is drawn: no ancestor faded out or off stage.
bool _drawn(Element e) {
  var seen = true;
  e.visitAncestorElements((a) {
    final w = a.widget;
    if ((w is Opacity && w.opacity < .15) ||
        (w is AnimatedOpacity && w.opacity < .15) ||
        (w is FadeTransition && w.opacity.value < .15) ||
        (w is Offstage && w.offstage) ||
        (w is Visibility && !w.visible)) {
      seen = false;
    }
    return seen;
  });
  return seen;
}

/// What is wrong on the page as it stands.
Set<String> _wrong(WidgetTester tester) {
  final out = <String>{};
  Rect at(Element e) => tester.getRect(find.byElementPredicate((x) => x == e));
  final giant = _key('colossus_hero').evaluate().isNotEmpty;
  final page = find.byKey(const Key('strip_sheet')).evaluate();

  bool inside(Element e, bool Function(Widget w) test) {
    var found = test(e.widget);
    e.visitAncestorElements((a) {
      found = found || test(a.widget);
      return !found;
    });
    return found;
  }

  // The words drawn, those of an open sheet apart.
  final words = <(String, Rect, bool)>[];
  for (final e in find.byType(Text).evaluate()) {
    final said = ((e.widget as Text).data ??
            (e.widget as Text).textSpan?.toPlainText() ??
            '')
        .trim();
    if (said.isEmpty || !_drawn(e)) continue;
    // A blow's flying number passes over everything, on purpose.
    if (inside(
        e,
        (w) =>
            w.runtimeType.toString().contains('Float') ||
            w.runtimeType.toString().contains('CorePop') ||
            (w.key == const Key('feedback_button')))) {
      continue;
    }
    // The victory's banner stands over the scene, and a foe that runs wears
    // its own word.
    if (_onTheScene.contains(said.toLowerCase())) continue;
    final r = at(e);
    if (r.isEmpty) continue;
    words.add((said, r, inside(e, (w) => w.key == const Key('strip_sheet'))));
  }
  for (var i = 0; i < words.length; i++) {
    for (var j = i + 1; j < words.length; j++) {
      final (a, ra, sa) = words[i];
      final (b, rb, sb) = words[j];
      if (sa || sb) continue;
      final o = ra.deflate(1).intersect(rb.deflate(1));
      if (o.width > 2 && o.height > 3) out.add('"$a" on "$b"');
    }
  }

  final figures = <String, Rect>{};
  var n = 0;
  for (final e
      in find.byWidgetPredicate((w) => w is FigureAnchorMark).evaluate()) {
    if (!_drawn(e)) continue;
    final ally = (e.widget as FigureAnchorMark).ally;
    if (!ally) n++;
    // A giant fills its page: words stand on its robe.
    if (!ally && giant) continue;
    figures[ally ? 'the hero' : 'foe $n'] = at(e);
  }
  final plates = <String, Rect>{
    for (final e in keyed((k) =>
            k == 'party_slot_player' || k.startsWith('enemy_slot_enemy_'))
        .evaluate())
      if (_drawn(e)) (e.widget.key! as ValueKey<String>).value: at(e),
  };
  for (final f in figures.entries) {
    for (final p in plates.entries) {
      final o = f.value.intersect(p.value);
      if (o.width > 3 && o.height > 4) out.add('${p.key} on ${f.key}');
    }
    for (final (said, r, inSheet) in words) {
      if (inSheet || plates.values.any((p) => p.contains(r.center))) continue;
      final o = f.value.intersect(r);
      if (o.width > 3 && o.height > 4) out.add('"$said" on ${f.key}');
    }
  }
  final die = _key('die_tile_player').evaluate();
  if (die.isNotEmpty) {
    final box = at(die.first);
    final drawn = box.deflate(box.shortestSide * .2);
    for (final (said, r, inSheet) in words) {
      final own =
          inside(die.first, (w) => w is Text && (w.data ?? '').trim() == said);
      if (inSheet ||
          own ||
          box.contains(r.topLeft) && box.contains(r.bottomRight)) {
        continue;
      }
      if (r.overlaps(drawn)) out.add('"$said" under the die');
    }
  }
  if (page.isNotEmpty) {
    final s = at(page.first);
    for (final e in {...figures, ...plates}.entries) {
      final o = s.intersect(e.value);
      if (o.width > 0 && o.height > 3) out.add('the sheet on ${e.key}');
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

  for (final giant in [false, true]) {
    for (final calling in ['warrior', 'mage', 'rogue', 'cleric', 'ranger']) {
      testWidgets(
          '$calling against ${giant ? 'a giant' : 'three foes'}: every moment '
          'is read whole', (tester) async {
        final faults = <String>[];
        final walked = <String>[];
        final ids = giant
            ? ['tower_lantern_giant']
            : ['harbor_rat', 'street_bandit', 'white_soldier'];
        final s = await openStill(
            tester,
            Still('$calling-${giant ? 'giant' : 'three'}', (_) async {},
                calling: calling,
                floor: giant ? 15 : 4,
                sky: WeatherKind.rain,
                session: {
                  'maxHealth': 900,
                  'currentHealth': 900,
                  'knownSpellIds': calling == 'warrior' ? <String>[] : _spells,
                },
                faces: [
                  attack('None', 6)
                ],
                foes: [
                  for (final (i, id) in ids.indexed)
                    (
                      id,
                      foe(id,
                          health: giant ? 24 : (i == 0 ? 8 : 24),
                          move: i == 0 ? 'plague_bite' : null)
                    ),
                ]),
            AppLanguage.fr,
            _out ?? '',
            size: _phones.first.$1,
            bars: _phones.first.$2,
            dpr: 3);

        Future<void> moment(String name) async {
          walked.add(name);
          for (final (screen, bars) in _phones) {
            usePhone(tester, screen * 3, pixelRatio: 3, bars: bars);
            await s.tick(1);
            final phone = '${screen.width.round()}x${screen.height.round()}';
            if (_out != null) {
              await s.shot('$phone-${name.replaceAll(' ', '-')}', ratio: 1);
            }
            for (final w in _wrong(tester)) {
              if (!_known(phone, w)) faults.add('$phone, $name: $w');
            }
          }
        }

        Future<void> withSheet(String name) async {
          final tag = _key(giant ? 'colossus_sky_tag' : 'simple_sky_tag');
          await tester.tap(tag.first, warnIfMissed: false);
          await s.tick(8);
          if (_key('strip_sheet').evaluate().isEmpty) return;
          await moment('$name, a sheet open');
          await tester.binding.handlePopRoute();
          await s.tick(8);
        }

        await moment('the opening');
        await withSheet('the opening');
        await s.roll();
        await moment('the die up');
        await withSheet('the die up');
        if (s.page.canReroll) {
          await s.page.reroll();
          await s.tick(6);
          await s.until(() => s.page.canConfirm || s.page.canRoll);
          await s.tick(4);
          await moment('after a reroll');
        }
        if (s.page.canConfirm) await s.confirm();
        // The hero's blow, then the foes' one after the other.
        for (var i = 0; i < 60 && !s.page.canRoll && s.won == null; i++) {
          await s.tick(6);
          if (i % 4 == 0 && walked.where((w) => w == 'the turn').length < 4) {
            await moment('the turn');
          }
        }
        await s.tick(6);
        await moment('between two rounds');
        await withSheet('between two rounds');
        // To a foe down, then to the last blow.
        var down = false;
        for (var r = 0; r < 14 && s.won == null; r++) {
          if (!s.page.canConfirm) await s.roll();
          if (s.page.canConfirm) await s.confirm();
          await s.until(() => s.won != null || s.page.canRoll);
          await s.tick(6);
          if (s.won == null && !down && !giant && r >= 1) {
            down = true;
            await moment('a foe down');
            await withSheet('a foe down');
          }
        }
        await s.tick(10);
        await moment('the end');
        debugPrint('MOMENTS ${s.name}: ${walked.toSet().join(' | ')}, '
            'won ${s.won}');
        debugPrint('  FAULTS ${faults.toSet().length}\n  '
            '${faults.toSet().join('\n  ')}');
        expect(
            walked,
            containsAll([
              'the opening',
              'the die up',
              'the turn',
              'between two rounds',
              'between two rounds, a sheet open',
              'the end',
            ]));
        expect(faults, isEmpty, reason: '\n${faults.toSet().join('\n')}');
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 5));
      }, timeout: const Timeout(Duration(minutes: 5)));
    }
  }

  // Three moments a fight does not always have.
  for (final giant in [false, true]) {
    testWidgets(
        'an ambush, a spell in flight, the hero\'s fall, against '
        '${giant ? 'a giant' : 'three foes'}', (tester) async {
      final faults = <String>{};
      final walked = <String>{};
      final ids = giant
          ? ['tower_lantern_giant']
          : ['harbor_rat', 'street_bandit', 'white_soldier'];
      Still still(String name, String calling,
              {bool ambush = false, int life = 900, int hits = 1}) =>
          Still(name, (_) async {},
              calling: calling,
              floor: giant ? 15 : 4,
              ambush: ambush,
              session: {
                'maxHealth': 900,
                'currentHealth': life,
                'potionCount': 0,
                'knownSpellIds': calling == 'warrior' ? <String>[] : _spells,
              },
              faces: [
                attack()
              ],
              foes: [
                for (final id in ids)
                  (id, foe(id, health: 400, also: {'damage': hits})),
              ]);
      late Scene s;
      Future<void> moment(String name) async {
        walked.add(name);
        for (final (screen, bars) in _phones) {
          usePhone(tester, screen * 3, pixelRatio: 3, bars: bars);
          await s.tick(1);
          final phone = '${screen.width.round()}x${screen.height.round()}';
          if (_out != null) {
            await s.shot('$phone-${name.replaceAll(' ', '-')}', ratio: 1);
          }
          for (final w in _wrong(tester)) {
            if (!_known(phone, w)) faults.add('$phone, $name: $w');
          }
        }
      }

      Future<void> next(Still still) async {
        tester
            .state<NavigatorState>(find.byType(Navigator).first)
            .popUntil((r) => r.isFirst);
        await s.tick(20);
        await pushStill(s, still);
      }

      s = await openStill(
          tester,
          still('${giant ? 'giant' : 'three'}-rare', 'mage'),
          AppLanguage.fr,
          _out ?? '',
          size: _phones.first.$1,
          bars: _phones.first.$2,
          dpr: 3);
      await s.roll();
      await s.page.press(_key('spells_button'));
      await s.tick(8);
      await s.page.press(_key('spell_row_spell_arcane_bolt'));
      await s.tick(6);
      if (_key('strip_sheet').evaluate().isNotEmpty) {
        await s.page.press(find.descendant(
            of: _key('strip_sheet'), matching: find.byType(ListTile)));
      }
      for (var i = 0; i < 4; i++) {
        await s.tick(3);
        await moment('a spell in flight');
      }
      for (final calling in ['warrior', 'rogue', 'cleric', 'ranger', 'mage']) {
        var struck = 0;
        final before = s.hits.length;
        await next(still('ambush-$calling', calling, ambush: true));
        struck = s.hits.length - before;
        expect(struck, greaterThan(0),
            reason: '$calling: the foes did not strike first');
        await moment('after an ambush, $calling');
      }
      for (final calling in ['warrior', 'cleric']) {
        s.won = null;
        await next(still('fall-$calling', calling, life: 2, hits: 90));
        for (var r = 0; r < 6 && s.won == null; r++) {
          if (!s.page.canConfirm) await s.roll();
          if (s.page.canConfirm) await s.confirm();
          for (var i = 0; i < 40 && s.won == null && !s.page.canRoll; i++) {
            await s.tick(4);
          }
        }
        expect(s.won, isFalse, reason: '$calling did not fall');
        await moment('the hero\'s fall, $calling');
        await s.tick(20);
        await moment('after the fall, $calling');
      }
      debugPrint('MOMENTS ${walked.join(' | ')}\n  FAULTS ${faults.length}\n  '
          '${faults.join('\n  ')}');
      expect(faults, isEmpty, reason: '\n${faults.join('\n')}');
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    }, timeout: const Timeout(Duration(minutes: 5)));
  }
}

const _spells = ['spell_arcane_bolt', 'spell_venom_hex'];
