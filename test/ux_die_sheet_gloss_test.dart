// The die's sheet (v2.10.553): a tap on its result line opens the glossary
// entry of the effect it names ("stuns 1 turn" -> Stun), so no rule is lost
// with the colour legend.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  testWidgets('a tap on the result line opens the effect glossary',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
    final scene = await openStill(
        tester,
        Still('gloss', (_) async {},
            calling: 'warrior',
            floor: 4,
            sky: WeatherKind.rain,
            session: {
              'maxHealth': 900,
              'currentHealth': 900
            },
            faces: [
              skillFace('warrior_shield_bash')
            ],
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
    final line = find.byKey(const Key('die_sheet_result_gloss'));
    expect(line, findsOneWidget);
    await tester.tap(line);
    await scene.tick(10);
    expect(find.byKey(const Key('fight_effect_popin')), findsOneWidget);
  });
}
