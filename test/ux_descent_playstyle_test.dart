// The hero page of a Green Descent (#1756): the Inker and the Tracker play
// the story's old cores there (Flurry, the Trail), so their lines say so; the
// Tower's own page keeps the Tower's lines.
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
  Future<void> boot(WidgetTester tester, {required bool descent}) async {
    rootBundle.clear();
    InkSprites.reset();
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: TowerNight(
            child: RaceProfessionScreen(
              descent: descent,
              onChosen: (r, p) async {},
            ),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 25, realMs: 60);
    await tester.tap(find.byKey(const Key('rp_doll_choose')));
    await settleRounds(tester, rounds: 20, realMs: 60);
  }

  Future<bool> says(WidgetTester tester, String calling, String words) async {
    await tester.tap(find.byKey(Key('rp_calling_tile_$calling')));
    await settleRounds(tester, rounds: 12, realMs: 40);
    return find.textContaining(words, findRichText: true).evaluate().isNotEmpty;
  }

  testWidgets(
    'a Descent: the Tracker reads the trail, the Inker strikes twice',
    (tester) async {
      await boot(tester, descent: true);
      expect(await says(tester, 'ranger', 'Reads the trail'), isTrue);
      expect(await says(tester, 'rogue', 'each blow strikes twice'), isTrue);
    },
  );

  testWidgets('the Tower keeps its own lines', (tester) async {
    await boot(tester, descent: false);
    expect(await says(tester, 'ranger', 'Reads the trail'), isFalse);
    expect(await says(tester, 'rogue', 'each blow strikes twice'), isFalse);
  });
}
