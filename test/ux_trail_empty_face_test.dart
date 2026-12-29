// #1982: the Tracker's next-face tile drew the blank skill's sparkles when
// the face coming was the Empty Face; it shows the empty face's own mark,
// the dashed inset of the die.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  testWidgets('the Tracker sees an Empty Face coming as empty', (tester) async {
    await tester.runAsync(loadAppFonts);
    rootBundle.clear();
    InkSprites.reset();
    // Every face of the die is the Empty Face: whatever comes next is one.
    final scene = await openStill(
        tester,
        Still('trail_empty', (_) async {}, calling: 'ranger', faces: [
          for (var i = 0; i < 4; i++) Map<String, dynamic>.from(towerEmptyFace)
        ], foes: [
          ('harbor_rat', foe('harbor_rat', health: 90))
        ]),
        AppLanguage.en,
        '',
        size: const Size(360, 800));
    await scene.roll();
    final tile = find.byKey(const Key('trail_next_face'));
    expect(tile, findsOneWidget);
    expect(
        find.descendant(
            of: tile, matching: find.byKey(const Key('empty_face_mark'))),
        findsOneWidget);
  }, timeout: const Timeout(Duration(minutes: 2)));
}
