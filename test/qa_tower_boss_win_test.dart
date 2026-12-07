// QA guard for #949 (found by the Tower playthrough of main 1.906): winning a
// warden or boss floor of the Tower, through the REAL fight launcher, lets the
// player leave the fight. Before the fix the story's clans' offer ("A boss
// beaten: the clans come to you with an offer") spun in a dialog for ever and
// "Victory! Return" stayed disabled, so no run could pass floor 5.
//
// Every foe has 1 health so the climb to floor 5 is quick: floors 1 to 4 are
// played through the screens as a player does, then the warden of floor 5
// falls and Return must work. The climb is on rules 2 (a rules-1 climb is
// retired on load since v2.10.179): between two fights the Tower's own table
// deals the loot, the Level Up cards and the oaths (tower_card_N, Take or
// Not now, Confirm), a piece of gear taken asks to be put on, a new skill
// asks for its face (a rule since v2.10.200, tower_skill_face.dart: "Place
// it here" on the face the screen has in hand), and a second die turns the
// Fight button into one for each die.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// The seed of every fight's dice (env QA_BOSS_SEED to try others).
final fightSeed = int.tryParse(Platform.environment['QA_BOSS_SEED'] ?? '') ?? 7;

void main() {
  testWidgets('a Tower warden won through the real launcher lets you leave',
      (tester) async {
    mockTts();
    final foes =
        jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
            as Map<String, dynamic>;
    // A saved run of a fixed seed (the creation screen deals a random one):
    // the same floors, foes and cards every time.
    final run = towerStart(
        seed: 5,
        raceId: 'human',
        professionId: 'warrior',
        data: towerDataFromAssets(),
        events: 0,
        rules: 2);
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
    // The fights' dice are seeded: an unseeded fight let a foe's lucky hit
    // beat the hero on floor 1 once on CI (a lost floor is not what this
    // guard is about), and the same seed rolls the same dice on every runner.
    await tester.pumpWidget(ProviderScope(overrides: [
      fightRandomProvider.overrideWithValue(() => Random(fightSeed)),
    ], child: const MyApp()));

    Future<void> settle([int n = 6]) =>
        settleRounds(tester, rounds: n, realMs: 40);

    bool has(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;
    Future<void> tapKey(String key) async {
      final f = find.byKey(Key(key));
      for (var i = 0; i < 30 && f.evaluate().isEmpty; i++) {
        final vertical = find.byWidgetPredicate(
            (w) => w is Scrollable && w.axisDirection == AxisDirection.down);
        if (vertical.evaluate().isEmpty) break;
        await tester.drag(vertical.first, const Offset(0, -200));
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(f, findsWidgets, reason: 'no "$key" on the screen');
      await tester.ensureVisible(f.first);
      // A list estimates what it has not laid out yet: the first scroll can
      // stop short of the real end, so it is asked once more.
      await tester.pump();
      await tester.ensureVisible(f.first);
      await tester.tap(f.first);
      await settle();
    }

    await settle(10);
    await tester.ensureVisible(find.byKey(const Key('menu_tower')));
    await tapKey('menu_tower');
    await tapKey('tower_continue');
    await settle(10);

    var floor = 0;
    var wardenWon = false;
    var skillsPlaced = 0;
    for (var step = 0; step < 300 && !wardenWon; step++) {
      // The Fight button: one for each die once the hero owns two
      // ("Fight with <die>", tower_fight_<id>); the die in play comes first.
      final fight = find.byWidgetPredicate((w) => switch (w.key) {
            ValueKey<String>(:final value) => value == 'tower_fight' ||
                (value.startsWith('tower_fight_') &&
                    !value.startsWith('tower_fight_faces_')),
            _ => false,
          });
      if (fight.evaluate().isNotEmpty) {
        floor++;
        // The fifth fight is the warden's: no floor was skipped on the way.
        expect(find.text('Floor $floor of 30'), findsOneWidget,
            reason: 'fight $floor is not on floor $floor');
        final key =
            (fight.evaluate().first.widget.key! as ValueKey<String>).value;
        await tapKey(key);
        await settle(10);
        final enter = find.text('Enter Battle');
        if (enter.evaluate().isNotEmpty) {
          await tester.ensureVisible(enter);
          await tester.pump();
          await tester.tap(enter);
          await settle(10);
        }
        String onScreen() => [
              for (final e in find.byType(Text).evaluate())
                if ((e.widget as Text).data case final String t
                    when t.isNotEmpty)
                  t
            ].take(40).join(' | ');
        for (var i = 0; i < 300; i++) {
          final back = find.text('Victory! Return');
          if (back.evaluate().isNotEmpty) break;
          // The fight's screen loads its foes in the background: on a slow
          // runner "Enter Battle" can come after the first look, so it is
          // answered whenever it is on the screen, not only once.
          final enter = find.text('Enter Battle');
          final confirm = find.text('Confirm');
          final roll = find.textContaining('Roll Dice');
          if (enter.evaluate().isNotEmpty) {
            await tester.ensureVisible(enter);
            await tester.pump();
            await tester.tap(enter);
          } else if (confirm.evaluate().isNotEmpty) {
            await tester.tap(confirm.first);
          } else if (roll.evaluate().isNotEmpty) {
            await tester.tap(roll.first);
          }
          await tester.pump(const Duration(milliseconds: 400));
          // Real time for what loads in the background (not the fake clock).
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 40)));
        }
        // The Return button must come, and must work, within a few seconds.
        final back = find.text('Victory! Return');
        expect(back, findsOneWidget,
            reason: 'floor $floor: no Return button after 300 rounds'
                '${find.text('Face what comes').evaluate().isNotEmpty ? ' (the hero was beaten)' : ''}'
                '. On screen: ${onScreen()}');
        final button = find.ancestor(
            of: back,
            matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));
        var ready = false;
        for (var i = 0; i < 60 && !ready; i++) {
          // A hunter among the foes asks the story's question first (spare
          // it or finish it): answer, as a player does.
          if (has('mercy_finish')) {
            await tester.tap(find.byKey(const Key('mercy_finish')));
            await settle(8);
          }
          ready = (tester.widget(button.first) as ButtonStyleButton).enabled;
          if (!ready) {
            await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 250)));
            await tester.pump(const Duration(milliseconds: 250));
          }
        }
        expect(ready, isTrue,
            reason: 'floor $floor: "Victory! Return" never became enabled: '
                'the fight cannot be left (#949). Dialogs: ${{
              for (final e in find
                  .byWidgetPredicate((w) =>
                      '${w.runtimeType}'.contains('Dialog') ||
                      '${w.runtimeType}'.contains('Sheet') ||
                      '${w.runtimeType}'.contains('Loading'))
                  .evaluate())
                '${e.widget.runtimeType}'
            }}. On screen: ${[
              for (final e in find.byType(Text).evaluate())
                if ((e.widget as Text).data case final String t
                    when t.isNotEmpty)
                  t
            ].take(40).join(' | ')}');
        await tester.tap(back.first);
        for (var i = 0;
            i < 60 && find.text('Victory! Return').evaluate().isNotEmpty;
            i++) {
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 250)));
          await tester.pump(const Duration(milliseconds: 250));
        }
        expect(find.text('Victory! Return'), findsNothing,
            reason:
                'floor $floor: the fight is still on screen after Return (#949)');
        await settle(6);
        if (floor == 5) wardenWon = true;
        continue;
      }
      // Rules 2: a piece of gear taken off the loot table asks to be put on.
      if (has('tower_gear_replace_yes')) {
        await tapKey('tower_gear_replace_yes');
        continue;
      }
      // A skill card taken waits for its face: the one in hand is confirmed,
      // and the step must close.
      if (has('tower_place_confirm')) {
        await tapKey('tower_place_confirm');
        await settle(10);
        expect(has('tower_place_confirm'), isFalse,
            reason: 'floor $floor: the new skill is still waiting for its '
                'face after "Place it here"');
        skillsPlaced++;
        continue;
      }
      if (has('tower_take') || has('tower_refuse')) {
        // None is in hand until a card is tapped.
        if (has('tower_take') && has('tower_card_0')) {
          await tapKey('tower_card_0');
        }
        await tapKey(has('tower_take') ? 'tower_take' : 'tower_refuse');
        // The pick counts at Confirm.
        if (has('tower_confirm')) await tapKey('tower_confirm');
        continue;
      }
      fail('stuck on an unknown screen at step $step (floor $floor). Keys: ${[
        for (final e in find.byWidgetPredicate((w) => w.key != null).evaluate())
          '${e.widget.key}'
      ].where((k) => k.contains('tower_')).join(' ')}');
    }
    expect(wardenWon, isTrue, reason: 'floor 5 was never won');
    // The climb played the rules: every skill card it took (the first on
    // floor 1's Level Up) was set on a face on the way.
    expect(skillsPlaced, greaterThan(0),
        reason: 'no skill was set on a face in five floors');
  }, timeout: const Timeout(Duration(minutes: 5)));
}
