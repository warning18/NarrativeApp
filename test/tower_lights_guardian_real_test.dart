// The second after a guardian's win through the REAL fight launcher (the
// Manager's read of 2.10.529): while the tower is on screen, the saved run
// already has the warden's floor cleared, so the app closed during that
// second loses nothing. Every foe has 1 health: the warden falls at once.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';

import 'support/fight_page_driver.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  testWidgets(
    'the warden\'s floor is saved as won while the tower is on screen',
    (tester) async {
      mockTts();
      final data = towerDataFromAssets();
      final foes = jsonDecode(
        File('assets/gamedata/enemies.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      // Climbed to the first warden's floor, its fight still to come.
      var run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: data,
        events: 0,
        rules: 2,
      );
      while (towerFloorOf(run, data).kind != TowerFloorKind.warden) {
        run = towerPick(
          towerAfterFight(run, data, won: true, healthLeft: run.health),
          data,
          null,
        );
      }
      expect(run.floor, 5);
      expect(run.floorsCleared, 4);
      SharedPreferences.setMockInitialValues({
        towerRunPrefsKey: jsonEncode(run.toJson()),
        'tutorial_enabled': false,
        'combat_dice_speed': 'quad',
        'gamedb_enemies': jsonEncode({
          for (final e in foes.entries)
            e.key: {...(e.value as Map<String, dynamic>), 'maxHealth': 1},
        }),
      });
      usePhone(tester, const Size(412, 860));
      await tester.pumpWidget(
        ProviderScope(
          overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
          child: const MyApp(),
        ),
      );
      Future<void> settle([int n = 6]) =>
          settleRounds(tester, rounds: n, realMs: 40);
      bool has(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;
      Future<void> tapKey(String key) async {
        final f = find.byKey(Key(key));
        expect(f, findsWidgets, reason: 'no "$key" on the screen');
        await tester.ensureVisible(f.first);
        await tester.pump();
        await tester.tap(f.first);
        await settle();
      }

      await settle(10);
      await tester.ensureVisible(find.byKey(const Key('menu_tower')));
      await tapKey('menu_tower');
      await tapKey('tower_continue');
      await settle(10);

      // Into the warden's fight: the flag by the fire, or the Fight button.
      final fight = find.byWidgetPredicate(
        (w) => switch (w.key) {
          ValueKey<String>(:final value) =>
            value == 'tower_foe_banner' ||
                value == 'tower_fight' ||
                (value.startsWith('tower_fight_') &&
                    !value.startsWith('tower_fight_faces_')),
          _ => false,
        },
      );
      expect(fight, findsWidgets, reason: 'no way into the fight of floor 5');
      await tapKey(
        (fight.evaluate().first.widget.key! as ValueKey<String>).value,
      );
      await settle(10);
      final end = FightEnd(tester);
      if (await FightPageDriver.of(tester).enter()) await settle(10);
      for (var i = 0; i < 300 && end.won == null; i++) {
        await FightPageDriver.of(tester).playOn();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 40)),
        );
      }
      expect(end.won, isTrue, reason: 'the warden was not beaten');
      // One tap on the win ("Victory!" and its loot): it may skip that beat,
      // never the tower's second that follows.
      await tester.tapAt(const Offset(206, 300));
      await tester.pump(const Duration(milliseconds: 50));
      expect(
        await end.leave(
          meanwhile: () async {
            if (!has('mercy_finish')) return;
            await tester.tap(find.byKey(const Key('mercy_finish')));
            await settle(8);
          },
        ),
        isTrue,
        reason: 'the won fight cannot be left',
      );

      // The fight's page leaves, then the tower shows for a second: looked
      // for in short frames, so the second is not over before it is seen.
      final moment = find.byKey(const Key('tower_lights_moment'));
      for (var i = 0; i < 200 && moment.evaluate().isEmpty; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 40));
      }
      expect(
        moment,
        findsOneWidget,
        reason: 'no tower after the warden\'s win',
      );
      final prefs = await tester.runAsync(SharedPreferences.getInstance);
      final saved = TowerRun.fromJson(
        jsonDecode(prefs!.getString(towerRunPrefsKey)!) as Map<String, dynamic>,
      );
      expect(saved.floor, 5);
      expect(
        saved.floorsCleared,
        5,
        reason: 'closed during the second, the warden would be fought again',
      );

      // One tap skips the second, and lands on nothing of the page under it.
      await tester.tapAt(const Offset(206, 430));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await settle(6);
      expect(moment, findsNothing);
      expect(find.byType(FightScreen), findsNothing);
      final after = TowerRun.fromJson(
        jsonDecode(prefs.getString(towerRunPrefsKey)!) as Map<String, dynamic>,
      );
      expect(after.floor, 5);
      expect(after.held, isNull, reason: 'the tap took no card');
      expect(after.offer, saved.offer, reason: 'the tap chose nothing');
    },
    timeout: const Timeout(Duration(minutes: 3)),
  );
}
