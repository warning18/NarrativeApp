// The die's short sheet (v2.10.553) with a die of 8 or 12 faces: two rows,
// every tile square, nothing overflows, the last face can be tapped.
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

List<Map<String, dynamic>> _die(int n) => [
      for (var i = 0; i < n; i++)
        switch (i % 3) {
          0 => attack('Fire', 2 + i),
          1 => {'faceName': 'Guard', 'type': 'Defend', 'value': 3 + i},
          _ => {'faceName': 'Mend', 'type': 'Heal', 'value': 2 + i},
        },
    ];

void main() {
  for (final n in const [8, 12]) {
    testWidgets('a $n-face die: square tiles in two rows, the last one taps',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      final was = simpleFightPage;
      simpleFightPage = true;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(() {
        simpleFightPage = was;
        tester.platformDispatcher.clearAllTestValues();
      });
      final scene = await openStill(
          tester,
          Still('many', (_) async {},
              calling: 'warrior',
              floor: 4,
              sky: WeatherKind.rain,
              session: {'maxHealth': 900, 'currentHealth': 900},
              faces: _die(n),
              foes: [
                for (final id in ['harbor_rat', 'street_bandit'])
                  (id, foe(id, health: 90))
              ]),
          AppLanguage.en,
          '/tmp/pr/fight',
          size: const Size(360, 640),
          bars: (24.0, 48.0),
          dpr: 2);
      await scene.roll();
      await scene.tick(8);
      await tester.longPress(keyed((k) => k.startsWith('die_tile_')).first);
      await scene.tick(14);
      Rect tile(int i) => tester.getRect(find
          .descendant(
              of: find.byKey(Key('die_sheet_face_$i')),
              matching: find.byType(Container))
          .first);
      for (var i = 0; i < n; i++) {
        final r = tile(i);
        expect((r.width - r.height).abs(), lessThan(0.5),
            reason: 'tile $i is square');
        expect(r.width, greaterThan(30), reason: 'tile $i is not squeezed');
      }
      // Two rows: the first and the last tiles stand on different lines.
      expect(tile(n - 1).top, greaterThan(tile(0).bottom - 1));
      await tester.tap(find.byKey(Key('die_sheet_face_${n - 1}')));
      await scene.tick(6);
      expect(tester.takeException(), isNull);
    });
  }
}
