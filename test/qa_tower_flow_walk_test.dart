// QA L3 tool (not run in CI unless QA_FLOW_OUT is set): plays the Tower
// through the REAL app on the live rules, as a player does, and looks for
// breaks in the flow of screens. Every foe has 1 health so a climb to the top
// is quick; each step the screen's keys are read and the saved run beside
// them, and the walk fails (or notes, in the trace) when
//   - two pop-ins cover each other (banner, arrival, check, pedlar, event),
//   - the fight or the ambush's banner is up while a skill waits for its face,
//   - the screen's floor and the saved run's floor differ,
//   - the same screen stays for 12 steps (stuck), or a floor is skipped.
// QA_FLOW_OUT=<file> gets one line a step; QA_FLOW_CALLING (warrior), QA_FLOW_SEED
// (5), QA_FLOW_HEAT (0), QA_FLOW_RESUME (a count: the app is closed and
// opened again from its save every N steps), QA_FLOW_BACK (1: the system back
// button is pressed at each new screen once, and the screen must be the same
// or a menu that Continue resumes).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:flutter/services.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

String env(String k, String d) => Platform.environment[k] ?? d;

void main() {
  final outPath = Platform.environment['QA_FLOW_OUT'];
  if (outPath == null || outPath.isEmpty) {
    test('the flow walk runs only with QA_FLOW_OUT', () {});
    return;
  }
  final calling = env('QA_FLOW_CALLING', 'warrior');
  final seed = int.parse(env('QA_FLOW_SEED', '5'));
  final heat = int.parse(env('QA_FLOW_HEAT', '0'));
  final resumeEvery = int.parse(env('QA_FLOW_RESUME', '0'));
  final backOnce = env('QA_FLOW_BACK', '0') == '1';
  final oneHp = env('QA_FLOW_ONEHP', '1') == '1';
  final fightLog = env('QA_FLOW_FIGHT', '0') == '1';
  final heroHp = int.parse(env('QA_FLOW_HEROHP', '0'));
  final startFloor = int.parse(env('QA_FLOW_FLOOR', '1'));
  final maxSteps = int.parse(env('QA_FLOW_STEPS', '900'));
  final data = towerDataFromAssets();
  final out = File(outPath)..writeAsStringSync('');
  void trace(String s) => out.writeAsStringSync('$s\n', mode: FileMode.append);

  testWidgets('flow walk $calling seed $seed heat $heat', (tester) async {
    mockTts();
    final foes =
        jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
            as Map<String, dynamic>;
    var run = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: calling,
        data: data,
        heat: heat,
        events: towerEventsLive);
    if (startFloor > 1) run = run.copyWith(floor: startFloor);
    if (env('QA_FLOW_WON', '0') == '1') {
      run = run.copyWith(floor: 30, status: TowerStatus.won);
    }
    if (heroHp > 0) run = run.copyWith(health: heroHp);
    Map<String, Object> prefs() => {
          towerRunPrefsKey: jsonEncode(run.toJson()),
          'tutorial_enabled': false,
          'combat_dice_speed': 'quad',
          if (oneHp)
            'gamedb_enemies': jsonEncode({
              for (final e in foes.entries)
                e.key: {...(e.value as Map<String, dynamic>), 'maxHealth': 1},
            }),
        };
    SharedPreferences.setMockInitialValues(prefs());
    usePhone(tester, const Size(412, 860));
    Future<void> boot() async {
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(ProviderScope(
          key: UniqueKey(),
          overrides: [
            fightRandomProvider.overrideWithValue(() => Random(7)),
          ],
          child: const MyApp()));
    }

    await boot();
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
      if (f.evaluate().isEmpty) return;
      await tester.ensureVisible(f.first);
      await tester.pump();
      await tester.ensureVisible(f.first);
      await tester.tap(f.first);
      await settle();
    }

    Future<TowerRun?> saved() async {
      final raw = await tester.runAsync(() async =>
          (await SharedPreferences.getInstance()).getString(towerRunPrefsKey));
      if (raw == null) return null;
      return TowerRun.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    }

    List<String> keys() => [
          for (final e
              in find.byWidgetPredicate((w) => w.key is ValueKey).evaluate())
            if ('${(e.widget.key as ValueKey).value}'.startsWith('tower_') ||
                '${(e.widget.key as ValueKey).value}'.startsWith('menu_'))
              '${(e.widget.key as ValueKey).value}'
        ]..sort();

    const covers = [
      'tower_ambush_banner',
      'tower_arrival',
      'tower_check_roll',
      'tower_pedlar_dialog',
      'tower_event_modal',
    ];
    final problems = <String>[];
    void problem(String s) {
      problems.add(s);
      trace('PROBLEM $s');
    }

    await settle(10);
    await tester.ensureVisible(find.byKey(const Key('menu_tower')));
    await tapKey('menu_tower');
    await tapKey('tower_continue');
    await settle(10);

    // QA_FLOW_FIGHT=1: each round before Confirm the walk logs the pool, the
    // spells on the bar and the foes' stack chips, and casts one Ice spell of
    // Rime (the Drawer) when it can pay it, as a player holding Rime would.
    // The spells sit behind one Spells button (v2.10.368): open it, read the
    // rows, tap the Ice spell wanted, close the list.
    const castOrder = [
      'spell_drawer_still_air',
      'spell_drawer_cold_snap',
      'spell_drawer_ice_lance',
      'spell_drawer_glacier',
    ];
    Future<void> logAndCast(int? floor) async {
      final all = [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t when t.isNotEmpty) t
      ];
      final pools = all.where((t) => RegExp(r'^\d+/\d+$').hasMatch(t)).toList();
      final frozen = all.where((t) => t == 'Frozen').length;
      var cast = '-';
      var spells = <String>[];
      final button = find.byKey(const Key('spells_button'));
      if (button.evaluate().isNotEmpty) {
        await tester.tap(button);
        await settle(4);
        spells = [
          for (final e in find
              .byWidgetPredicate((w) =>
                  w.key is ValueKey &&
                  '${(w.key as ValueKey).value}'.startsWith('spell_row_'))
              .evaluate())
            '${(e.widget.key as ValueKey).value}'.substring(10)
        ];
        if (env('QA_FLOW_NOCAST', '0') != '1') {
          for (final id in castOrder) {
            final row = find.byKey(Key('spell_row_$id'));
            if (row.evaluate().isEmpty) continue;
            await tester.tap(row);
            await settle(4);
            cast = id;
            break;
          }
        }
        // Close the list if it is still open (a cast may close it).
        if (find
            .byKey(const Key('spell_row_spell_arcane_bolt'))
            .evaluate()
            .isNotEmpty) {
          await tester.tapAt(const Offset(4, 4));
          await settle(4);
        }
      }
      final after = [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t when t.isNotEmpty) t
      ].where((t) => RegExp(r'^\d+/\d+$').hasMatch(t)).toList();
      if (env('QA_FLOW_TEXTS', '0') == '1') {
        trace('FIGHT-TEXTS ${all.toSet().join(' | ')}');
      }
      trace(
          'FIGHT f$floor pools $pools spells $spells frozen $frozen cast $cast after $after');
    }

    var fights = 0, floorSeen = 0, same = 0, backed = 0;
    String? last;
    final backDone = <String>{};
    for (var step = 0; step < maxSteps; step++) {
      final k = keys();
      final inFight = find.byType(FightScreen).evaluate().isNotEmpty;
      final sig = '${inFight ? 'FIGHT ' : ''}${k.join(' ')}';
      same = sig == last ? same + 1 : 0;
      last = sig;
      final s = await saved();
      trace(
          '$step f${s?.floor} ${s?.status.name} pick:${s != null && towerPendingSkillOf(s, data) != null ? 'skill' : '-'} | $sig');
      if (s != null) {
        final up = covers.where(has).toList();
        if (up.length > 1) problem('step $step: two pop-ins up: $up');
        if (towerPendingSkillOf(s, data) != null &&
            (inFight || has('tower_ambush_banner'))) {
          problem('step $step: ambush/fight while a skill waits for its face');
        }
        if (s.floor > floorSeen + 1 && floorSeen > 0) {
          // A shortcut (or a rift) legitimately skips floors.
          trace('NOTE step $step: floor jumped $floorSeen -> ${s.floor}');
        }
        floorSeen = max(floorSeen, s.floor);
        final shown = RegExp(r'Floor (\d+) of 30');
        for (final e in find.byType(Text).evaluate()) {
          final t = (e.widget as Text).data;
          final m = t == null ? null : shown.firstMatch(t);
          if (m != null && int.parse(m.group(1)!) != s.floor && !inFight) {
            problem(
                'step $step: screen says floor ${m.group(1)}, run ${s.floor}');
          }
        }
      }
      if (same >= 12) {
        problem('step $step: stuck on: $sig');
        break;
      }
      // Quit and resume.
      if (resumeEvery > 0 && step > 0 && step % resumeEvery == 0 && !inFight) {
        trace('-- close and reopen');
        final r = await saved();
        if (r != null) run = r;
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 50)));
        rootBundleClear();
        await boot();
        await settle(10);
        await tapKey('menu_tower');
        await tapKey('tower_continue');
        await settle(10);
        final again = keys();
        trace('-- after resume: ${again.join(' ')}');
        continue;
      }
      // The system back button once at each new screen.
      if (backOnce && !inFight && backDone.add(sig) && backed < 60) {
        backed++;
        final before = sig;
        await tester.binding.handlePopRoute();
        await settle(6);
        final after = keys().join(' ');
        trace(
            '-- back: ${after == before.replaceFirst('FIGHT ', '') ? 'same screen' : 'now: $after'}');
        if (has('menu_tower') ||
            !has('tower_floor') &&
                find.byType(FightScreen).evaluate().isEmpty &&
                !k.any((e) => e.startsWith('tower_'))) {
          await tapKey('menu_tower');
          await tapKey('tower_continue');
          await settle(10);
          final back = keys().join(' ');
          trace('-- resumed after back: $back');
        }
        continue;
      }
      if (inFight) {
        fights++;
        for (var i = 0; i < 300; i++) {
          if (find.text('Victory! Return').evaluate().isNotEmpty) break;
          final enter = find.text('Enter Battle');
          final confirm = find.text('Confirm');
          final roll = find.textContaining('Roll Dice');
          if (enter.evaluate().isNotEmpty) {
            await tester.ensureVisible(enter);
            await tester.pump();
            await tester.tap(enter);
          } else if (confirm.evaluate().isNotEmpty) {
            if (fightLog) await logAndCast(s?.floor);
            await tester.tap(confirm.first);
          } else if (roll.evaluate().isNotEmpty) {
            await tester.tap(roll.first);
          }
          await tester.pump(const Duration(milliseconds: 400));
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 40)));
          if (find.byKey(const Key('mercy_finish')).evaluate().isNotEmpty) {
            await tester.tap(find.byKey(const Key('mercy_finish')));
          }
          if (has('tower_death_continue')) {
            trace('-- the fight ended in a defeat (death moment)');
            await tester.tap(find.byKey(const Key('tower_death_continue')));
            await settle(10);
            break;
          }
        }
        final back = find.text('Victory! Return');
        if (back.evaluate().isNotEmpty) {
          for (var i = 0; i < 40; i++) {
            if (find.byKey(const Key('mercy_finish')).evaluate().isNotEmpty) {
              await tester.tap(find.byKey(const Key('mercy_finish')));
              await settle(6);
            }
            final b = tester.widget(find
                .ancestor(
                    of: back,
                    matching:
                        find.byWidgetPredicate((w) => w is ButtonStyleButton))
                .first) as ButtonStyleButton;
            if (b.enabled) break;
            await tester.runAsync(
                () => Future<void>.delayed(const Duration(milliseconds: 200)));
            await tester.pump(const Duration(milliseconds: 250));
          }
          await tester.tap(back.first);
          await settle(10);
        } else {
          await settle(10);
        }
        continue;
      }
      // Pop-ins first.
      if (has('tower_ambush_banner')) {
        await tester.tap(find.byKey(const Key('tower_ambush_banner')));
        await settle(8);
        continue;
      }
      if (has('tower_check_tap')) {
        await tester.tap(find.byKey(const Key('tower_check_roll')));
        await settle(8);
        continue;
      }
      if (has('tower_check_roll')) {
        await tester.pump(const Duration(milliseconds: 500));
        await settle(4);
        continue;
      }
      if (has('tower_arrival_ok')) {
        await tapKey('tower_arrival_ok');
        continue;
      }
      if (has('tower_arrival')) {
        await tester.tapAt(const Offset(5, 500));
        await settle(8);
        continue;
      }
      if (has('tower_event_intro')) {
        await tapKey('tower_event_intro');
        continue;
      }
      // Ended: the start screen with no run to continue.
      if (has('tower_climb') && !has('tower_continue')) {
        trace('-- back at the start screen, no run');
        break;
      }
      // Ended.
      if (has('tower_end_back') || has('tower_end_floor')) {
        trace('-- END screen: ${k.join(' ')}');
        final endKey = env('QA_FLOW_END', '');
        if (endKey.isNotEmpty && has('tower_end_$endKey')) {
          await tapKey('tower_end_$endKey');
          await settle(12);
          trace('-- after end $endKey: ${keys().join(' ')}');
          final s2 = await saved();
          trace(
              '-- saved run after end $endKey: ${s2 == null ? 'none' : 'floor ${s2.floor} ${s2.status.name}'}');
          await tester.binding.handlePopRoute();
          await settle(8);
          trace('-- back then: ${keys().join(' ')}');
        }
        break;
      }
      if (has('tower_pedlar_no')) {
        await tapKey('tower_pedlar_no');
        continue;
      }
      if (has('tower_continue')) {
        await tapKey('tower_continue');
        await settle(10);
        continue;
      }
      if (has('menu_tower')) {
        await tapKey('menu_tower');
        continue;
      }
      var acted = false;
      for (final key in [
        'tower_place_confirm',
        'tower_gear_replace_yes',
        'tower_event_face',
        'tower_bargain_refuse',
        'tower_shortcut_decline',
        'tower_parley_fight',
        'tower_oath_not_now',
        'tower_market_leave',
        'tower_merchant_leave',
        'tower_pantheon_open',
        'tower_pouch_take',
      ]) {
        if (has(key)) {
          await tapKey(key);
          acted = true;
          break;
        }
      }
      if (acted) continue;
      if (has('tower_door_0')) {
        await tapKey('tower_door_0');
        await tapKey('tower_door_take');
        continue;
      }
      if (has('tower_pouch_0')) {
        await tester.tap(find.byKey(const Key('tower_pouch_0')));
        await tester.pump(const Duration(milliseconds: 60));
        if (has('tower_pouch_0') &&
            !has('tower_pouch_take') &&
            !has('tower_pantheon_open')) {
          await tester.tap(find.byKey(const Key('tower_pouch_0')));
        }
        await settle(8);
        continue;
      }
      if (has('tower_take') || has('tower_refuse')) {
        if (has('tower_take') && has('tower_card_0')) {
          await tapKey('tower_card_0');
        }
        await tapKey(has('tower_take') ? 'tower_take' : 'tower_refuse');
        if (has('tower_confirm')) await tapKey('tower_confirm');
        continue;
      }
      final fight = find.byWidgetPredicate((w) => switch (w.key) {
            ValueKey<String>(:final value) => value == 'tower_fight' ||
                (value.startsWith('tower_fight_') &&
                    !value.startsWith('tower_fight_faces_')),
            _ => false,
          });
      if (fight.evaluate().isNotEmpty) {
        final key =
            (fight.evaluate().first.widget.key! as ValueKey<String>).value;
        await tapKey(key);
        await settle(10);
        continue;
      }
      problem('step $step: nothing to do on: $sig');
      break;
    }
    trace('DONE fights=$fights floor=$floorSeen problems=${problems.length}');
    expect(problems, isEmpty, reason: problems.join('\n'));
    await tester.pumpWidget(const SizedBox());
  }, timeout: const Timeout(Duration(minutes: 30)));
}

void rootBundleClear() {
  rootBundle.clear();
  InkSprites.reset();
}
