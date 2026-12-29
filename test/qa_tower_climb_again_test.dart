// QA guard (the roguelike checklist's "restart in one tap"): the taps the
// player needs from the end of a climb to the first floor of the next, on the
// real screens, from a lost climb and from a left fight:
//  - the same hero and Heat: ONE tap ("Climb again, same hero"); the new run
//    is saved with the people, the calling and the Heat that ended;
//  - another hero: "Climb again" (the door), "Change hero" (2.10.555: the
//    door keeps the last hero), the people, Next, the calling, Start, then
//    Climb and the Heat step's Climb (v2.10.138: the Heat is asked on a step
//    of its own once a level is open): ten.
// A step added to either is a loss to "one more run" and fails here; a shorter
// way must update this test, and the numbers above, with it.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/tower_end_screen.dart';

import 'support/bundle.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

const _otherHero = [
  'tower_end_again',
  'tower_change_hero',
  // The doll: dwarf, elf, human; then the callings, one arrow back from the
  // first (cleric) is the last (warrior).
  'rp_doll_next',
  'rp_doll_next',
  'rp_doll_choose',
  'rp_doll_prev',
  'rp_doll_choose',
  'rp_start',
  'tower_climb',
  'tower_heat_climb',
];

void main() {
  freshBundlePerTest();
  for (final (name, fightLeft) in const [
    ('a lost climb', false),
    ('a fight left', true),
  ]) {
    for (final (way, taps) in const [
      ('the same hero', ['tower_end_again_same']),
      ('another hero', _otherHero),
    ]) {
      testWidgets('$name, $way: ${taps.length} tap(s) to the next first floor',
          (tester) async {
        mockTts();
        final progress = const TowerProgress()
            .copyWith(marks: 1, bestFloor: 2, runs: 1, wins: 1, heatWon: 1);
        SharedPreferences.setMockInitialValues({
          'app_language': 'en',
          'tutorial_enabled': false,
          towerMarksPrefsKey: jsonEncode(progress.toJson()),
          // The ended climb's hero, kept as the last one (2.10.555).
          'tower_last_race': 'orc',
          'tower_last_calling': 'rogue',
        });
        usePhone(tester, const Size(412, 860));
        final data = towerDataFromAssets();
        final start = towerStart(
                seed: 3, raceId: 'orc', professionId: 'rogue', data: data)
            .copyWith(floor: 2, status: TowerStatus.dead);
        final run = TowerRun.fromJson({...start.toJson(), 'heat': 2});
        await tester.pumpWidget(ProviderScope(
            child: MaterialApp(
                home: TowerEndScreen(
                    run: run, progress: progress, fightLeft: fightLeft))));
        Future<void> settle() async {
          for (var i = 0; i < 20; i++) {
            await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 30)));
            await tester.pump(const Duration(milliseconds: 100));
          }
        }

        await settle();
        final same = taps.length == 1;
        var n = 0;
        for (var key in taps) {
          // "Change hero" opens on the last hero (orc rogue), so the same
          // arrows give the dwarf ranger; the same hero's run
          // is the orc rogue of the ended one.
          final f = find.byKey(Key(key));
          expect(f, findsOneWidget,
              reason: 'tap ${n + 1}: no "$key" on the screen (the path '
                  'changed: update this test and its header)');
          await tester.ensureVisible(f);
          await tester.tap(f, warnIfMissed: false);
          n++;
          await settle();
        }
        expect(find.byKey(const Key('tower_end_floor')), findsNothing);
        final prefs = await SharedPreferences.getInstance();
        for (var i = 0;
            i < 40 && prefs.getString(towerRunPrefsKey) == null;
            i++) {
          await settle();
        }
        final saved = jsonDecode(prefs.getString(towerRunPrefsKey)!)
            as Map<String, dynamic>;
        expect(saved['floor'], 1,
            reason: 'the last tap starts the next climb on its first floor');
        expect(saved['race'], same ? 'orc' : 'dwarf');
        expect(saved['profession'], same ? 'rogue' : 'ranger');
        // The Heat: the ended climb's for the same hero; the door's pick (the
        // highest open, 2 after a win at 1) for another.
        expect(saved['heat'], 2);
      });
    }
  }
}
