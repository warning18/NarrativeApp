// The Tower's calling card (2.10.548, the user's A3): the emblem, the name and
// how hard the calling is, one plain sentence (the Descent's own for the
// Inker and the Tracker), and the paths and clans behind a tap. Every card
// is as tall as the next, one-line sentence or two, so the page does not
// jump from a calling to another.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/race_profession_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_calling_card.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

void main() {
  const callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];

  for (final descent in [true, false]) {
    testWidgets(
        '${descent ? 'a Descent' : 'the Tower'} at 360: one height, the '
        'sentence, the level, the paths', (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      await tester.runAsync(loadAppFonts);
      mockTts();
      SharedPreferences.setMockInitialValues(
          {'app_language': 'en', 'tutorial_enabled': false});
      usePhone(tester, const Size(360, 640));
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
              home: TowerNight(
                  child: RaceProfessionScreen(
                      descent: descent, onChosen: (r, p) async {})))));
      await settleRounds(tester, rounds: 25, realMs: 60);
      await tester.tap(find.byKey(const Key('rp_doll_choose')));
      await settleRounds(tester, rounds: 20, realMs: 60);
      final heights = <String, double>{};
      for (final c in callings) {
        await tester.tap(find.byKey(Key('rp_calling_tile_$c')));
        await settleRounds(tester, rounds: 12, realMs: 40);
        heights[c] = tester.getSize(find.byKey(Key('choice_card_$c'))).height;
        expect(find.byKey(Key('tower_calling_line_$c')), findsOneWidget);
        expect(find.byKey(Key('tower_calling_level_${towerCallingLevel[c]}')),
            findsOneWidget);
      }
      expect(heights.values.toSet(), hasLength(1),
          reason: 'one height for every calling: $heights');
      // The Inker's sentence: the Descent's promises no sure hit.
      await tester.tap(find.byKey(const Key('rp_calling_tile_rogue')));
      await settleRounds(tester, rounds: 12, realMs: 40);
      expect(find.text('Every blow hits twice.'),
          descent ? findsOneWidget : findsNothing);
      // The paths and clans behind the tap.
      expect(find.byKey(const Key('choice_branches_rogue')), findsNothing);
      await tester.tap(find.byKey(const Key('tower_calling_paths_rogue')));
      await settleRounds(tester, rounds: 12, realMs: 40);
      expect(
          find.byKey(const Key('tower_calling_paths_sheet')), findsOneWidget);
      expect(find.byKey(const Key('choice_branches_rogue')), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
