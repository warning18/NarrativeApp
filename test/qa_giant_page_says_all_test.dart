// QA guard (the user's note of 29 December 2026 on 2.10.548): the giants' page
// says everything the other floors' page says about the two fighters. The
// Blank Judge's floor lost a Kindler's Fire gauge ("Fire 9/31" and its "i"
// became the old "Watchfire 9"), the burn or poison before the hero's coming
// loss, and the heal of a healing face.
// The same foe, with the same moves and the same dice, is fought twice: under
// a giant's id (the giants' page) and under a rat's (the ordinary page). At
// every roll, every icon and word on the ordinary page's plates must be on the
// giants' ones.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _giant = 'tower_lantern_giant';

/// The rolls read on each page.
const _rounds = 3;

const _heal = {'faceName': 'Heal', 'type': 'Heal', 'value': 4};

typedef _Case = ({
  String calling,
  List<Map<String, dynamic>> faces,
  List<String> moves,
});

final _cases = <String, _Case>{
  'the Inker, the foe poisoned': (
    calling: 'rogue',
    faces: [skillFace('rogue_viper_kiss')],
    moves: [],
  ),
  'the Tracker, the foe weakened': (
    calling: 'ranger',
    faces: [skillFace('rogue_backstab')],
    moves: [],
  ),
  'the Carver, the foe burning': (
    calling: 'warrior',
    faces: [attack('Fire')],
    moves: [],
  ),
  'the Carver poisoned and weakened, his guard up': (
    calling: 'warrior',
    faces: [guard],
    moves: ['plague_bite', 'orc_savage_cleave'],
  ),
  'the Kindler poisoned, a healing face': (
    calling: 'cleric',
    faces: [_heal],
    moves: ['plague_bite'],
  ),
  'the Drawer': (calling: 'mage', faces: [attack()], moves: []),
};

/// The callings with a gauge over the die: its line, and its "i".
const _gauges = {'cleric', 'rogue', 'ranger'};

/// The icons and the words drawn under the first widget whose key starts with
/// [prefix].
List<String> _said(WidgetTester tester, String prefix) {
  final out = <String>[];
  void walk(Element e) {
    final w = e.widget;
    if (w is Icon && w.icon != null) {
      out.add('icon ${w.icon!.codePoint.toRadixString(16)}');
    } else if (w is RichText) {
      final s = w.text.toPlainText();
      // An icon is a word of its own font: told above.
      if (s.runes.any((r) => r < 0xE000 || r > 0xF8FF)) out.add(s);
      return;
    }
    e.visitChildren(walk);
  }

  walk(keyed((k) => k.startsWith(prefix)).evaluate().first);
  return out;
}

/// What [all] says that [some] does not, counted (two shields are two).
List<String> _missing(List<String> all, List<String> some) {
  final left = [...some];
  return [
    for (final s in all)
      if (!left.remove(s)) s,
  ];
}

void main() {
  Future<Scene> open(WidgetTester tester, _Case c, String id) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    return openStill(
        tester,
        Still('giant', (_) async {},
            calling: c.calling,
            faces: c.faces,
            floor: 20,
            runRules: 36,
            armourMeter: true,
            foes: [
              (
                id,
                foe(_giant, health: 400, also: {
                  if (c.moves.isNotEmpty)
                    'skillMoves': [
                      for (final (i, m) in c.moves.indexed)
                        {
                          'skillID': m,
                          'condition': 'Chance',
                          'requiredElement': 'None',
                          // The last one always; the ones before, half the time.
                          'chance': i == c.moves.length - 1 ? 100 : 50,
                          'healthThreshold': 0,
                          'priority': 9 - i,
                        },
                    ],
                })
              ),
            ]),
        AppLanguage.en,
        '',
        size: const Size(384, 832));
  }

  /// The plates and the gauge at each of the first rolls.
  Future<List<({List<String> foe, List<String> hero, Set<String> gauge})>>
      played(WidgetTester tester, _Case c, String id) async {
    final scene = await open(tester, c, id);
    final giant = keyed((k) => k.startsWith('colossus_scene_'));
    expect(giant.evaluate().isNotEmpty, id == _giant,
        reason: 'the page of $id');
    final out = <({List<String> foe, List<String> hero, Set<String> gauge})>[];
    for (var r = 0; r < _rounds; r++) {
      await scene.roll();
      out.add((
        foe: _said(tester, 'enemy_slot_'),
        hero: _said(tester, 'party_slot_'),
        gauge: {
          for (final k in ['simple_gauge_tap', 'simple_core_info'])
            if (find.byKey(Key(k)).evaluate().isNotEmpty) k,
        },
      ));
      await scene.confirm();
      await scene.until(() => scene.won != null || scene.page.canRoll);
      expect(scene.won, isNull, reason: 'the fight lasts');
      await scene.tick(10);
    }
    return out;
  }

  for (final MapEntry(key: name, value: c) in _cases.entries) {
    testWidgets('$name: the giants\' page says all of it', (tester) async {
      final plain = await played(tester, c, 'harbor_rat');
      final giant = await played(tester, c, _giant);
      final wrong = <String>[];
      for (var r = 0; r < plain.length; r++) {
        for (final (who, all, some) in [
          ('the foe', plain[r].foe, giant[r].foe),
          ('the hero', plain[r].hero, giant[r].hero),
        ]) {
          final gone = _missing(all, some);
          if (gone.isNotEmpty) {
            wrong.add('round ${r + 1}, $who: $gone not in $some');
          }
        }
      }
      if (_gauges.contains(c.calling)) {
        expect(plain.first.gauge, hasLength(2), reason: 'the ordinary page');
        final gone = plain.first.gauge.difference(giant.first.gauge);
        if (gone.isNotEmpty) wrong.add('the calling\'s gauge: no $gone');
      }
      expect(wrong, isEmpty);
    }, timeout: const Timeout(Duration(minutes: 3)));
  }
}
