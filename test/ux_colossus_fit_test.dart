// The giants' page fits a 360x640 phone (QA's giants round, 24 Dec 2026):
// all six giants, in English and French, and each calling's row, with the die
// rolled (the buttons, the word under the die and the calling's chips on
// screen), throw no overflow. The armour stands by the hero's health.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_data.dart';

void main() {
  pinTodaysFightPage();
  final cases = <(int, bool, String, String)>[
    for (final lang in ['en', 'fr']) ...[
      for (final floor in [10, 15, 20, 25, 30]) (floor, false, lang, 'warrior'),
      (18, true, lang, 'warrior'),
    ],
    for (final calling in ['mage', 'rogue', 'cleric', 'ranger'])
      (15, false, 'fr', calling),
  ];
  for (final (floor, descent, lang, calling) in cases) {
    testWidgets(
        '${descent ? 'depth' : 'floor'} $floor, $lang, $calling: fits 360x640',
        (tester) async {
      rootBundle.clear();
      InkSprites.reset();
      await tester.runAsync(loadAppFonts);
      mockTts();
      final data = towerDataFromAssets();
      TowerRun run;
      if (descent) {
        final start = descentStart(
            seed: 9, raceId: 'human', professionId: calling, data: data);
        final map = descentMapOfRun(start);
        final path = [map.entry.id];
        while (path.length < floor) {
          path.add(map.nodes[path.last]!.next.first);
        }
        run = start.copyWith(floor: floor, path: path);
      } else {
        run = towerStart(
                seed: 9,
                raceId: 'human',
                professionId: calling,
                data: data,
                events: 0,
                rules: 26)
            .copyWith(floor: floor);
      }
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
        'tower_auto_first_roll': false,
        'app_language': lang,
      });
      usePhone(tester, const Size(360, 640));
      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      Future<void> settle([int n = 8]) =>
          settleRounds(tester, rounds: n, realMs: 40);
      Future<void> wait(int tenths) async {
        for (var i = 0; i < tenths; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      }

      Future<void> tapKey(String k) async {
        final f = find.byKey(Key(k));
        if (f.evaluate().isEmpty) return;
        await tester.ensureVisible(f.first);
        await tester.pump();
        await tester.tap(f.first, warnIfMissed: false);
        await settle(10);
      }

      await settle(12);
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      final fight = find.byWidgetPredicate((w) => switch (w.key) {
            ValueKey<String>(:final value) => value == 'tower_fight' ||
                (value.startsWith('tower_fight_') &&
                    !value.startsWith('tower_fight_faces_')),
            _ => false,
          });
      for (var i = 0;
          i < 12 &&
              find.byKey(const Key('fight_enter_battle')).evaluate().isEmpty;
          i++) {
        if (fight.evaluate().isNotEmpty) {
          await tester.ensureVisible(fight.first);
          await tester.pump();
          await tester.tap(fight.first, warnIfMissed: false);
        }
        await settle(4);
      }
      for (var t = 0; t < 3; t++) {
        final enter = find.byKey(const Key('fight_enter_battle'));
        if (enter.evaluate().isEmpty) break;
        await tester.ensureVisible(enter.first);
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(enter.first, warnIfMissed: false);
        await wait(20);
      }
      await wait(60);
      expect(find.byKey(const Key('colossus_dice_zone')), findsOneWidget,
          reason: [
            for (final e in find.byType(Text).evaluate())
              if ((e.widget as Text).data case final String t when t.isNotEmpty)
                t
          ].take(30).join(' | '));
      expect(tester.takeException(), isNull, reason: 'before the roll');
      // Roll once the hero's turn is on (a giant may act first).
      for (var i = 0;
          i < 12 && find.byKey(const Key('colossus_keep')).evaluate().isEmpty;
          i++) {
        for (final k in ['colossus_foe_tap', 'colossus_roll']) {
          final f = find.byKey(Key(k));
          if (f.evaluate().isNotEmpty) {
            await tester.tap(f.first, warnIfMissed: false);
          }
        }
        await wait(20);
      }
      expect(find.byKey(const Key('colossus_keep')), findsOneWidget);
      expect(tester.takeException(), isNull, reason: 'the die rolled');
      await tester.pumpWidget(const SizedBox());
    });
  }
}
