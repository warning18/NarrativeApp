// QA guard (the roguelike checklist's "restart in one tap"): how many taps
// the player needs from the end of a climb to the first floor of the next. Today
// it is six: Climb again (the door), Climb, the people, Next, the calling,
// Start. This test walks exactly those six on the real screens, once from a
// lost climb and once from a left fight, and fails if the path changes: a
// step added (a seventh tap) is a loss to "one more run" and fails here; a
// shorter way (a same-hero button) must update this test, and the number
// above, with it.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';

import 'support/bundle.dart';
import 'support/mocks.dart';
import 'support/pump.dart';

const _taps = [
  'tower_end_again',
  'tower_climb',
  'choice_card_human',
  'rp_next',
  'choice_card_warrior',
  'rp_start',
];

void main() {
  freshBundlePerTest();
  for (final (name, fightLeft) in const [
    ('a lost climb', false),
    ('a fight left', true),
  ]) {
    testWidgets('$name: six taps from its end to the next first floor',
        (tester) async {
      mockTts();
      SharedPreferences.setMockInitialValues(
          {'app_language': 'en', 'tutorial_enabled': false});
      usePhone(tester, const Size(412, 860));
      final data = towerDataFromAssets();
      final run = towerStart(
              seed: 3, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(floor: 2, status: TowerStatus.dead);
      await tester.pumpWidget(ProviderScope(
          child: MaterialApp(
              home: TowerEndScreen(
                  run: run,
                  progress:
                      const TowerProgress(marks: 1, bestFloor: 2, runs: 1),
                  fightLeft: fightLeft))));
      Future<void> settle() async {
        for (var i = 0; i < 8; i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 30)));
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      var taps = 0;
      for (final key in _taps) {
        final f = find.byKey(Key(key));
        expect(f, findsOneWidget,
            reason: 'tap ${taps + 1}: no "$key" on the screen (the path '
                'changed: update this test and its header)');
        await tester.ensureVisible(f);
        await tester.tap(f, warnIfMissed: false);
        taps++;
        await settle();
      }
      expect(taps, 6);
      expect(find.byKey(const Key('tower_end_floor')), findsNothing);
      expect(find.textContaining('Floor 1'), findsWidgets,
          reason: 'the sixth tap starts the next climb on its first floor');
    });
  }
}
