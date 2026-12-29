// The die's short sheet (v2.10.553) keeps every fact of the long one on its
// line or one tap away: what the face gives the hero beside its blow (a heal,
// a guard, ink), a keyword's rules (a tap), Pain's cost in full.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/effect_word.dart'
    show effectWordZoneFor;
import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  test('the bigger hit words stand on the Tower and Descent pages only', () {
    expect(effectWordZoneFor(inZone: true, wide: false), isTrue);
    expect(effectWordZoneFor(inZone: false, wide: false), isFalse,
        reason: 'the story fight keeps its old words');
    expect(effectWordZoneFor(inZone: true, wide: true), isFalse);
  });

  test(
      'the fight page passes the page to its words: the Tower\'s and the '
      'Descent\'s (the simple and the giants\' pages), never the story board',
      () {
    final src = File('lib/screens/fight/fight_effects.dart').readAsStringSync();
    expect(src, contains('inZone: _simple || _colossus != null'));
  });

  Future<Scene> open(WidgetTester tester, String calling,
      List<Map<String, dynamic>> faces) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
        tester,
        Still('facts', (_) async {},
            calling: calling,
            floor: 4,
            sky: WeatherKind.rain,
            session: {'maxHealth': 900, 'currentHealth': 900},
            faces: faces,
            foes: [
              for (final id in ['harbor_rat', 'street_bandit'])
                (id, foe(id, health: 90))
            ]),
        AppLanguage.en,
        '/tmp/pr/fight',
        size: const Size(384, 832),
        bars: (41.0, 48.0),
        dpr: 2);
    await scene.roll();
    await scene.tick(8);
    await tester.longPress(keyed((k) => k.startsWith('die_tile_')).first);
    await scene.tick(14);
    return scene;
  }

  String sheetText(WidgetTester tester) => tester
      .widgetList<RichText>(find.byType(RichText))
      .map((t) => t.text.toPlainText())
      .join(' | ');

  testWidgets('a blow that also heals says the heal', (tester) async {
    await open(tester, 'warrior', [skillFace('warrior_rally_cry')]);
    final text = sheetText(tester);
    expect(text, contains('Heal'), reason: text);
  });

  testWidgets('a ward says the amount it blocks', (tester) async {
    await open(tester, 'mage', [skillFace('mage_glacial_ward')]);
    final text = sheetText(tester);
    expect(RegExp(r'Guard \d+').hasMatch(text), isTrue, reason: text);
  });

  testWidgets('a mage\'s mana is Ink on the line', (tester) async {
    await open(tester, 'mage', [skillFace('mage_static_charge')]);
    final text = sheetText(tester);
    expect(text, contains('Ink +'), reason: text);
  });

  testWidgets('a Pain face says its cost, a tap opens the rules',
      (tester) async {
    await open(tester, 'warrior', [
      {
        'faceName': 'Bloodletter',
        'type': 'Attack',
        'value': 4,
        'keywords': ['Pain'],
      }
    ]);
    final text = sheetText(tester);
    expect(text, contains('costs 72 health (8% of your max)'), reason: text);
    expect(text, isNot(contains('Pain\u00a0:')),
        reason: 'English has no space');
    expect(text, isNot(contains('Pain\u00a0:')),
        reason: 'English has no space');
    await tester.tap(find.byKey(const Key('die_sheet_keyword_pain')));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('fight_effect_popin')), findsOneWidget);
  });
}
