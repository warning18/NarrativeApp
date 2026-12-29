// On a short phone the calling's card sat under the fold on the hero page's
// second step: its line cut by the Choose button (seen at 360 x 640 on QA's
// 540 pages). The list now brings the card whole into sight each time another
// calling is shown. Tower and Descent.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  for (final (size, descent) in const [
    (Size(360, 640), true),
    (Size(360, 640), false),
    (Size(384, 832), true),
  ]) {
    testWidgets(
        '${size.width.toInt()}x${size.height.toInt()} '
        '${descent ? 'Descent' : 'Tower'}: the calling card stands whole',
        (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      await tester.runAsync(loadAppFonts);
      mockTts();
      SharedPreferences.setMockInitialValues(
          {'app_language': 'fr', 'tutorial_enabled': false});
      usePhone(tester, size);
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
              home: TowerNight(
                  child: RaceProfessionScreen(
                      descent: descent, onChosen: (r, p) async {})))));
      await settleRounds(tester, rounds: 25, realMs: 60);
      await tester.tap(find.byKey(const Key('rp_doll_choose')));
      await settleRounds(tester, rounds: 20, realMs: 60);
      for (final c in ['ranger', 'rogue', 'warrior']) {
        await tester.tap(find.byKey(Key('rp_calling_tile_$c')));
        await settleRounds(tester, rounds: 16, realMs: 40);
        final card = tester.getRect(find.byKey(Key('choice_card_$c')));
        final choose = tester.getRect(find.byKey(const Key('rp_doll_choose')));
        expect(card.bottom, lessThanOrEqualTo(choose.top + 0.5),
            reason: '$c: the card under the Choose button');
      }
    });
  }
}
