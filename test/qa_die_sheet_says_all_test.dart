// QA guard (2.10.553, the short die sheet): held, a die still says all a
// player chooses by. The first short sheet kept the damage and dropped what
// the face gives the hero ("you recover 4 HP", 59 skills), a ward's block, and
// what a keyword does (Pain costs 8% of the max health).
// Read on the sheet, or in the pop-in a tap on the keyword opens.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

Map<String, dynamic> _keyword(String name) => {
      'faceName': 'Slash',
      'type': 'Attack',
      'value': 4,
      'keywords': [name],
    };

/// A face, the calling who throws it, and what its sheet must say: a number
/// the resolved face gives, whatever the words around it.
final _cases = <(String, String, Map<String, dynamic>, RegExp)>[
  (
    'a hit that heals',
    'warrior',
    skillFace('unbreakable_will'),
    RegExp(r'\b8\b')
  ),
  (
    'a hit that gives Ink',
    'mage',
    skillFace('mage_static_charge'),
    RegExp(r'\b3\b.*Ink|Ink.*\b3\b')
  ),
  ('a ward', 'mage', skillFace('mage_glacial_ward'), RegExp(r'\b2\b')),
  ('Pain', 'warrior', _keyword('pain'), RegExp('8%')),
  ('Cleave', 'warrior', _keyword('cleave'), RegExp('half')),
];

void main() {
  testWidgets('the held die says what the face gives, blocks and costs',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final missing = <String>[];
    for (final (name, calling, face, fact) in _cases) {
      final scene = await openStill(
          tester,
          Still('sheet', (_) async {}, calling: calling, floor: 4, session: {
            'maxHealth': 90,
            'currentHealth': 50
          }, faces: [
            face
          ], foes: [
            for (final id in ['harbor_rat', 'street_bandit'])
              (id, foe(id, health: 90))
          ]),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
          bars: (41.0, 48.0));
      await scene.roll();
      final under = find.byType(RichText).evaluate().toSet();
      String said() => [
            for (final e in find.byType(RichText).evaluate())
              if (!under.contains(e)) (e.widget as RichText).text.toPlainText(),
          ].join(' | ');
      await tester.longPress(keyed((k) => k.startsWith('die_tile_')).first);
      await scene.tick(14);
      var words = said();
      expect(words, isNotEmpty, reason: '$name: the sheet did not open');
      final label = face['keywords'] == null ? null : find.text(name);
      if (label != null && label.hitTestable().evaluate().isNotEmpty) {
        await tester.tap(label.hitTestable().first);
        await scene.tick(10);
        words = '$words | ${said()}';
      }
      if (!fact.hasMatch(words)) missing.add('$name: "$words"');
    }
    expect(missing, isEmpty, reason: missing.join('\n'));
  });
}
