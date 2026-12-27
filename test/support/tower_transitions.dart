// QA: the Tower's transitions, measured in the real app (docs/qa/
// tower-transitions-2.10.113.md). A seeded climb is driven tap by tap; every
// tap is logged with what kind of tap it was (a CHOICE between options, or a
// MOVE that only goes on), the screens the player sees until the picture is
// steady, and how long that takes on the animation clock (the virtual time the
// pumps advance, 50 ms a step). Test-only: it never edits lib/.
//
// "Steady" is measured, not declared: after a tap the screen is fingerprinted
// every 50 ms (the keyed widgets of the screen and their rectangles, the
// texts, the floor number on the rail, the health numbers); it is steady once
// the fingerprint has not changed for four samples (200 ms). Ambient motion
// that carries no key (the leaves, the snow) is not seen; so a slide of an
// unkeyed layer would count as steady early. Dice speed is the app's default.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/theme_mode_provider.dart';
import 'package:narrative_data_app/screens/level_up_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart';

import 'fonts.dart';
import 'mocks.dart';
import 'pump.dart';
import 'tower_data.dart';
import 'tower_sweep.dart';

/// The log of one climb.
class TransitionLog {
  final rows = <Map<String, dynamic>>[];
  final notes = <String>[];
  int floorsPlayed = 0;
  String ended = '';
  void write(String path) {
    File(path).writeAsStringSync(
      '${[for (final r in rows) jsonEncode(r)].join('\n')}\n',
    );
  }
}

Future<TransitionLog> playTransitions(
  WidgetTester tester, {
  required String calling,
  int? seed,
  bool veteran = true,
  int startFloor = 1,
  bool resumeChecks = true,
  bool resumeFight = false,
  bool autoRoll = false,
  String race = 'human',
  int maxFloors = 30,
  int maxSteps = 1500,
  Size size = const Size(412, 860),
}) async {
  const lang = AppLanguage.en;
  String t(String key) => trFor(lang, key);
  mockTts();
  await tester.runAsync(loadAppFonts);
  // [seed]: the climb is begun in advance on the live rules (the same
  // floors, foes and events every pass), the creation skipped; null plays
  // the creation screens too.
  final initial = <String, Object>{
    'tutorial_enabled': false,
    if (seed != null)
      towerRunPrefsKey: jsonEncode(
        towerStart(
          seed: seed,
          raceId: race,
          professionId: calling,
          data: towerDataFromAssets(),
          events: towerEventsLive,
          rules: towerRulesLive,
          clanPool: towerAllUnlocked.clans,
          startUnlocks: veteran ? towerAllUnlocked.startUnlocks : const [],
          unlocksOwned: veteran ? towerAllUnlocked.unlocksOwned : 0,
        ).copyWith(floor: startFloor, autoFirstRoll: autoRoll).toJson(),
      ),
    if (seed != null && veteran)
      towerMarksPrefsKey: jsonEncode(towerAllUnlocked.toJson()),
  };
  SharedPreferences.setMockInitialValues(initial);
  await tester.runAsync(() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    for (final e in initial.entries) {
      final v = e.value;
      if (v is bool) await prefs.setBool(e.key, v);
      if (v is String) await prefs.setString(e.key, v);
    }
  });
  usePhone(tester, size);
  final log = TransitionLog();
  void note(String text) {
    log.notes.add(text);
    debugPrint('TRANS $text');
  }

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        fightRandomProvider.overrideWithValue(() => Random((seed ?? 1) * 31)),
      ],
      child: const MyApp(),
    ),
  );
  Future<void> settle([int n = 6]) =>
      settleRounds(tester, rounds: n, realMs: 40);
  await settle(10);
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  await tester.runAsync(
    () => container.read(appLanguageProvider.notifier).setLanguage(lang),
  );
  await tester.runAsync(
    () =>
        container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark),
  );
  await settle(10);

  bool has(String key) => find.byKey(Key(key)).evaluate().isNotEmpty;
  bool hasText(String key) => find.text(t(key)).evaluate().isNotEmpty;

  // The screen the player is on.
  String kind() {
    if (has('tower_end_floor')) return 'end';
    if (hasText('victory_return_button')) return 'victory';
    if (hasText('defeat_continue_button')) return 'defeat';
    if (hasText('fight_auto_rolling')) return 'fight:autoroll';
    if (hasText('confirm_roll_button')) return 'fight:rolled';
    if (find.textContaining(t('roll_dice_button')).evaluate().isNotEmpty) {
      return 'fight:roll';
    }
    if (has('tower_climb')) return 'start';
    // The floor's event card (a modal over the floor, or a step of its own).
    for (final k in const [
      'tower_event_face',
      'tower_parley_talk',
      'tower_bargain_refuse',
      'tower_shortcut_decline',
      'tower_merchant_leave',
      'tower_continue',
    ]) {
      if (has(k)) return 'event:${k.replaceFirst('tower_', '')}';
    }
    if (has('tower_fight')) return 'floor';
    if (hasText('enter_battle_button')) return 'prebattle';
    if (find.byType(LevelUpScreen).evaluate().isNotEmpty) return 'levelup';
    if (hasText('loot_sheet_changes')) return 'spoils';
    if (has('tower_gear_replace_yes')) return 'gear';
    if (has('tower_pouch_0')) return 'pouch';
    if (has('tower_door_step')) return 'door';
    if (has('tower_take') || has('tower_refuse') || has('tower_card_0')) {
      return has('tower_pouch_opened') ? 'offer:pouch' : 'offer';
    }
    if (has('tower_confirm')) return 'confirm';
    return 'other';
  }

  // The floor on the rail and the hero's health numbers, for the jump checks.
  int? railFloor() {
    // The rail's current floor: the floor card's "Floor N of 30".
    for (final e
        in find.textContaining(RegExp(r'^\w+ \d+ \w+ 30$')).evaluate()) {
      final m = RegExp(r'(\d+)').firstMatch((e.widget as Text).data ?? '');
      if (m != null) return int.parse(m.group(1)!);
    }
    return null;
  }

  final hpRe = RegExp(r'^(\d+) ?/ ?(\d+)$');
  List<String> hpTexts() => [
        for (final e in find.byType(Text).evaluate())
          if (hpRe.hasMatch((e.widget as Text).data ?? ''))
            (e.widget as Text).data!,
      ];

  String fingerprint() {
    final b = StringBuffer(kind());
    for (final e in find.byType(Text).evaluate()) {
      final d = (e.widget as Text).data;
      if (d != null && d.isNotEmpty) b.write('|$d');
    }
    // Keyed widgets and where they are (a slide or a fade-in moves them).
    for (final e in find.byWidgetPredicate((w) => w.key != null).evaluate()) {
      final k = '${e.widget.key}';
      if (!k.contains('tower_') &&
          !k.contains('party_') &&
          !k.contains('choice_')) {
        continue;
      }
      final ro = e.renderObject;
      if (ro is RenderBox && ro.hasSize && ro.attached) {
        final p = ro.localToGlobal(Offset.zero);
        b.write('#$k@${p.dx.round()},${p.dy.round()},${ro.size.width.round()}');
      }
    }
    for (final e in find.byType(FadeTransition).evaluate()) {
      b.write(
        '~${(e.widget as FadeTransition).opacity.value.toStringAsFixed(2)}',
      );
    }
    return b.toString();
  }

  TowerRun? run() => container.read(towerProvider).value?.run;
  // (rolls used, round) read off the fight screen: "<n>/3" then the round.
  (int, int)? fightState() {
    final texts = [
      for (final e in find.byType(Text).evaluate())
        if ((e.widget as Text).data case final String d when d.isNotEmpty) d,
    ];
    for (var i = 0; i + 1 < texts.length; i++) {
      final m = RegExp(r'^(\d)/3$').firstMatch(texts[i]);
      final r = int.tryParse(texts[i + 1]);
      if (m != null && r != null) return (int.parse(m.group(1)!), r);
    }
    return null;
  }

  final sampled = <String>{};
  var tapNo = 0;
  var clock = 0; // virtual ms since the climb began
  var floor = 0;

  /// Taps [target] and follows the screen until it is steady.
  Future<Map<String, dynamic>> tap(
    Finder target,
    String label, {
    required bool choice,
    String? note,
    bool Function()? until,
  }) async {
    final from = kind();
    fightState();
    final labelsBefore = [
      for (final e in find.byType(Text).evaluate())
        if ((e.widget as Text).data case final String d
            when RegExp('Roll|Reroll|Confirm|Rolling').hasMatch(d))
          d,
    ].join(' / ');
    floor = run()?.floor ?? floor;
    final floorBefore = railFloor();
    final hpBefore = hpTexts();
    final startClock = clock;
    final tapsKind = choice ? 'choice' : 'move';
    await tester.ensureVisible(target.first);
    await tester.pump(const Duration(milliseconds: 50));
    clock += 50;
    await tester.tap(target.first);
    String? otherTexts;
    final screens = <String>[from];
    final floors = <int?>[floorBefore];
    final hps = <String>[hpBefore.join(',')];
    var last = '';
    var steady = 0;
    var firstChange = -1;
    var settledAt = -1;
    final before = fingerprint();
    var step = 0;
    for (; step < 240; step++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 6)),
      );
      await tester.pump(const Duration(milliseconds: 50));
      clock += 50;
      final fp = fingerprint();
      final k = kind();
      if (screens.last != k) screens.add(k);
      if (k == 'other' && otherTexts == null) {
        otherTexts = [
          for (final e in find.byType(Text).evaluate())
            if ((e.widget as Text).data case final String d when d.isNotEmpty)
              d,
        ].take(8).join(' | ');
      }
      final f = railFloor();
      if (floors.last != f) floors.add(f);
      final h = hpTexts().join(',');
      if (hps.last != h) hps.add(h);
      if (firstChange < 0 && fp != before) firstChange = (step + 1) * 50;
      if (fp == last) {
        steady++;
      } else {
        steady = 0;
        last = fp;
      }
      if (steady >= 4 && fp != before && (until == null || until())) {
        settledAt = (step + 1 - 4) * 50;
        break;
      }
      if (steady >= 12 && fp == before) {
        settledAt = 0; // nothing happened
        break;
      }
    }
    if (settledAt < 0) settledAt = step * 50;
    final to = kind();
    // Effective: the tap moved the game on (a die rolled, a round played, the
    // fight ended, another screen). A tap on a button not ready yet is dead.
    final fa = fightState();
    final inFight = from.startsWith('fight');
    final effective = !inFight ||
        !to.startsWith('fight') ||
        (label == 'roll_dice' && to == 'fight:rolled') ||
        (label == 'confirm_roll' && to != 'fight:rolled') ||
        (label != 'roll_dice' && label != 'confirm_roll');
    // A screen the player sees between the two that is neither: a flash; the
    // source seen again after it was left: a double move.
    final middle = screens.length > 2
        ? screens.sublist(1, screens.length - 1)
        : <String>[];
    final flags = <String>[];
    if (middle.isNotEmpty) flags.add('via ${middle.join(' > ')}');
    if (screens.length > 2 && screens.sublist(1).contains(from)) {
      flags.add('source seen again');
    }
    final realFloors = floors.whereType<int>().toList();
    if (realFloors.length > 2) {
      flags.add(
        'floor number changed ${realFloors.length - 1} times: '
        '${realFloors.join('>')}',
      );
    }
    if (hps.length > 3) {
      flags.add('health text changed ${hps.length - 1} times');
    }
    // The words of a screen no step name covers, the first time.
    if ((to == 'other' || to == 'door') && sampled.add(to)) {
      log.notes.add(
        'SAMPLE $to: ${[
          for (final e in find.byType(Text).evaluate())
            if ((e.widget as Text).data case final String d when d.isNotEmpty) d
        ].take(14).join(' | ')}',
      );
    }
    final row = <String, dynamic>{
      'n': ++tapNo,
      'at': startClock,
      'floor': floor,
      'tap': label,
      'kind': effective ? tapsKind : 'dead',
      if (fa != null) 'fight': [fa.$1, fa.$2],
      'from': from,
      'to': to,
      'labels': labelsBefore,
      'firstChangeMs': firstChange,
      'settleMs': settledAt,
      'screens': screens,
      if (note != null) 'note': note,
      if (flags.isNotEmpty) 'flags': flags,
      if (otherTexts != null) 'otherTexts': otherTexts,
    };
    log.rows.add(row);
    return row;
  }

  /// A wait the player sits through (a disabled button): virtual ms until
  /// [ready] is true, in 250 ms steps.
  Future<int> waitFor(
    bool Function() ready, {
    int limit = 160,
    int stepMs = 250,
  }) async {
    var n = 0;
    while (!ready() && n < limit) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump(Duration(milliseconds: stepMs));
      clock += stepMs;
      n++;
    }
    return n * stepMs;
  }

  bool buttonEnabled(Finder f) {
    if (f.evaluate().isEmpty) return false;
    final w = f.evaluate().first.widget;
    if (w is ButtonStyleButton) return w.enabled;
    final b = find.ancestor(
      of: f,
      matching: find.byWidgetPredicate((w) => w is ButtonStyleButton),
    );
    return b.evaluate().isNotEmpty &&
        (b.evaluate().first.widget as ButtonStyleButton).enabled;
  }

  // --- back and resume: leave the climb on this screen by the system back,
  // come back by Continue, and see whether it is the same screen ---
  final resumed = <String>{};
  Future<void> resumeCheck(String at) async {
    final k0 = kind();
    final f0 = railFloor();
    final hp0 = hpTexts().join(',');
    final path = <String>[];
    var dialog = '';
    for (var i = 0; i < 4; i++) {
      if (has('menu_tower') || has('tower_climb')) break;
      await tester.binding.handlePopRoute();
      await settle(8);
      if (find.byType(AlertDialog).evaluate().isNotEmpty ||
          find.byType(Dialog).evaluate().isNotEmpty) {
        dialog = [
          for (final e in find.byType(Text).evaluate())
            if ((e.widget as Text).data case final String d when d.isNotEmpty)
              d,
        ].take(6).join(' | ');
        await tester.tapAt(const Offset(4, 4));
        await settle(6);
        if (find.byType(Dialog).evaluate().isNotEmpty) {
          path.add('dialog stays');
          final back = find.byIcon(Icons.arrow_back);
          if (back.evaluate().isNotEmpty) {
            await tester.tap(back.first);
            await settle(8);
          }
        }
      }
      path.add(kind());
    }
    if (has('menu_tower') && !has('tower_climb')) {
      await tester.tap(find.byKey(const Key('menu_tower')));
      await settle(8);
    }
    String result;
    if (has('tower_continue') && has('tower_climb') || kind() == 'start') {
      // The start screen: Continue climb.
      if (has('tower_continue')) {
        await tester.tap(find.byKey(const Key('tower_continue')).first);
        await settle(12);
        await tester.pump(const Duration(milliseconds: 1500));
      }
      result =
          'back at ${kind()}, floor ${railFloor()}, health ${hpTexts().join(',')}';
    } else {
      result = 'not on the start screen: ${kind()}';
    }
    final k1 = kind();
    final same = k1 == k0 && railFloor() == f0 && hpTexts().join(',') == hp0;
    log.rows.add({
      'n': ++tapNo,
      'at': clock,
      'floor': floor,
      'tap': '(resume check)',
      'kind': 'resume',
      'from': k0,
      'to': k1,
      'settleMs': 0,
      'note': 'back path ${path.join(' > ')}'
          '${dialog.isEmpty ? '' : '; dialog: $dialog'}; $result',
      'same': same,
      if (!same)
        'flags': [
          'resumed on $k1 (floor ${railFloor()}, health ${hpTexts().join(',')}), '
              'left on $k0 (floor $f0, health $hp0)',
        ],
    });
  }

  // --- the door and the creation ---
  await tester.ensureVisible(find.byKey(const Key('menu_tower')));
  await tap(find.byKey(const Key('menu_tower')), 'menu_tower', choice: false);
  if (seed != null) {
    await tap(
      find.byKey(const Key('tower_continue')),
      'tower_continue',
      choice: false,
      note: 'Continue climb',
    );
  } else {
    await tap(
      find.byKey(const Key('tower_climb')),
      'tower_climb',
      choice: false,
    );
    await tap(
      find.byKey(Key('choice_card_$race')),
      'choice_card_$race',
      choice: true,
      note: 'creation: people',
    );
    await tap(find.byKey(const Key('rp_next')), 'rp_next', choice: false);
    await tap(
      find.byKey(Key('choice_card_$calling')),
      'choice_card_$calling',
      choice: true,
      note: 'creation: calling',
    );
    await tap(find.byKey(const Key('rp_start')), 'rp_start', choice: false);
  }
  await settle(10);

  // --- the floors ---
  var patient = 0;
  for (var step = 0; step < maxSteps; step++) {
    final k = kind();
    if (resumeChecks &&
        seed != null &&
        k != 'end' &&
        k != 'other' &&
        k != 'start' &&
        (resumeFight
            ? k == 'fight:roll'
            : !k.startsWith('fight') && k != 'victory' && k != 'defeat') &&
        resumed.add(k.startsWith('event:') ? 'event' : k)) {
      await resumeCheck(k);
      continue;
    }
    if (k == 'end') {
      log.ended = 'end screen at floor ${run()?.floorReached}';
      break;
    }
    if (k == 'floor') {
      if (log.floorsPlayed >= maxFloors) {
        log.ended = 'stopped at the floor limit';
        break;
      }
      log.floorsPlayed++;
      floor = log.floorsPlayed;
      final fight = find.byKey(const Key('tower_fight'));
      final waited = await waitFor(() => buttonEnabled(fight));
      if (waited > 0) {
        log.rows.add({
          'n': ++tapNo,
          'at': clock,
          'floor': floor,
          'tap': '(wait)',
          'kind': 'wait',
          'from': 'floor',
          'to': 'floor',
          'settleMs': waited,
          'note': 'the Fight button disabled while the last floor is put away',
        });
      }
      await tap(fight, 'tower_fight', choice: false);
      continue;
    }
    if (k == 'prebattle') {
      await tap(
        find.text(t('enter_battle_button')),
        'enter_battle',
        choice: false,
      );
      continue;
    }
    if (k == 'fight:autoroll') {
      // "Roll for me": the dice roll themselves after a beat; the player
      // waits. Measure how long (a hang is a finding).
      final waited = await waitFor(() => kind() != 'fight:autoroll', limit: 80);
      log.rows.add({
        'n': ++tapNo,
        'at': clock,
        'floor': floor,
        'tap': '(wait)',
        'kind': 'wait',
        'from': 'fight:autoroll',
        'to': kind(),
        'settleMs': waited,
        'note': 'the dice roll themselves (Roll for me)',
        if (kind() == 'fight:autoroll')
          'flags': [
            'FINDING the dice never rolled in 20 s: the fight hangs on "Rolling…"',
          ],
      });
      if (kind() == 'fight:autoroll') {
        log.ended = 'HANG: the fight stays on "Rolling…" after $waited ms';
        break;
      }
      continue;
    }
    if (k == 'fight:rolled') {
      // Confirm, once it is enabled (a player does not tap a dead button):
      // the wait is a wait row, a tap is a tap.
      final confirm = find.text(t('confirm_roll_button'));
      final waited = await waitFor(
        () => buttonEnabled(confirm) || kind() != 'fight:rolled',
        limit: 400,
        stepMs: 50,
      );
      if (waited > 0) {
        log.rows.add({
          'n': ++tapNo,
          'at': clock,
          'floor': floor,
          'tap': '(wait)',
          'kind': 'wait',
          'from': 'fight:rolled',
          'to': kind(),
          'settleMs': waited,
          'note': 'Confirm not enabled yet',
        });
      }
      if (kind() == 'fight:rolled' && buttonEnabled(confirm)) {
        await tap(
          confirm,
          'confirm_roll',
          choice: false,
          until: () => kind() != 'fight:rolled',
        );
      } else if (kind() == 'fight:rolled') {
        log.ended = 'STUCK: Confirm stays disabled for 20 s';
        break;
      }
      continue;
    }
    if (k == 'fight:roll') {
      final hp = RegExp(r'^(\d+) ?/ ?(\d{2,})$');
      for (final e in find.byType(Text).evaluate()) {
        final m = hp.firstMatch((e.widget as Text).data ?? '');
        if (m != null && int.parse(m.group(1)!) * 2 < int.parse(m.group(2)!)) {
          final potion = find.byIcon(Icons.local_drink);
          if (potion.evaluate().isNotEmpty) {
            await tap(
              potion,
              'potion',
              choice: true,
              note: 'a potion when hurt',
            );
          }
          break;
        }
      }
      final roll = find.textContaining(t('roll_dice_button'));
      if (roll.evaluate().isNotEmpty) {
        final waited = await waitFor(
          () => buttonEnabled(roll) || kind() != 'fight:roll',
          limit: 400,
          stepMs: 50,
        );
        if (waited > 0) {
          log.rows.add({
            'n': ++tapNo,
            'at': clock,
            'floor': floor,
            'tap': '(wait)',
            'kind': 'wait',
            'from': 'fight:roll',
            'to': kind(),
            'settleMs': waited,
            'note': 'Roll Dice not enabled yet (the round opening)',
          });
        }
        if (kind() == 'fight:roll' && buttonEnabled(roll)) {
          await tap(
            roll,
            'roll_dice',
            choice: false,
            until: () => kind() != 'fight:roll',
          );
        } else if (kind() == 'fight:roll') {
          log.ended = 'STUCK: Roll Dice stays disabled for 20 s';
          break;
        }
      }
      continue;
    }
    if (k == 'victory') {
      final back = find.text(t('victory_return_button'));
      final waited = await waitFor(() => buttonEnabled(back));
      if (waited > 0) {
        log.rows.add({
          'n': ++tapNo,
          'at': clock,
          'floor': floor,
          'tap': '(wait)',
          'kind': 'wait',
          'from': 'victory',
          'to': 'victory',
          'settleMs': waited,
          'note': 'the Return button disabled after the victory',
        });
      }
      await tap(back, 'victory_return', choice: false);
      // The fight screen leaves: follow it out.
      var left = 0;
      while (hasText('victory_return_button') && left < 160) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 250));
        clock += 250;
        left++;
      }
      if (left > 0) log.rows.last['leaveMs'] = left * 250;
      continue;
    }
    if (k == 'defeat') {
      await tap(
        find.text(t('defeat_continue_button')),
        'defeat_continue',
        choice: false,
      );
      continue;
    }
    if (k == 'levelup') {
      final take = find.text(t('stat_pick_take'));
      if (take.evaluate().isNotEmpty) {
        final card = find.byKey(const Key('stat_pick_offer_0'));
        if (card.evaluate().isNotEmpty) {
          await tap(
            card,
            'stat_pick_offer_0',
            choice: true,
            note: 'level up: a stat',
          );
        }
        await tap(take, 'stat_pick_take', choice: false);
      }
      if (kind() == 'levelup') {
        await tap(
          find.byIcon(Icons.arrow_back).first,
          'level_up_back',
          choice: false,
          note: 'level up has no Continue: the back arrow',
        );
      }
      continue;
    }
    if (k == 'spoils') {
      await tap(find.text(t('chest_take_button')), 'chest_take', choice: false);
      continue;
    }
    if (k == 'gear') {
      await tap(
        find.byKey(const Key('tower_gear_replace_yes')),
        'gear_replace_yes',
        choice: true,
        note: 'put the piece on?',
      );
      continue;
    }
    if (k == 'pouch') {
      await tap(
        find.byKey(const Key('tower_pouch_0')),
        'tower_pouch_0',
        choice: true,
        note: 'which pouch',
      );
      if (find.byKey(const Key('tower_pantheon_open')).evaluate().isNotEmpty) {
        await tap(
          find.byKey(const Key('tower_pantheon_open')),
          'tower_pantheon_open',
          choice: true,
          note: 'open the clan',
        );
      }
      continue;
    }
    if (k == 'door') {
      await tap(
        find.byKey(const Key('tower_door_0')),
        'tower_door_0',
        choice: true,
        note: 'which door',
      );
      await tap(
        find.byKey(const Key('tower_door_take')),
        'tower_door_take',
        choice: false,
      );
      continue;
    }
    if (k == 'offer' || k == 'offer:pouch') {
      final r = run();
      int? idx;
      if (r != null && r.offer.isNotEmpty) {
        final hero = towerHeroOf(r, towerDataFromAssets());
        idx = sweepBotIndex(r, hero, towerDataFromAssets());
      }
      if (has('tower_card_0') && idx != null) {
        var pick = idx;
        String? why;
        if (find
            .byKey(Key('tower_card_$pick'))
            .hitTestable()
            .evaluate()
            .isEmpty) {
          why = 'FINDING card $pick not hit-testable (covered or off screen)';
          for (var i = 0; i < 6; i++) {
            if (find
                .byKey(Key('tower_card_$i'))
                .hitTestable()
                .evaluate()
                .isNotEmpty) {
              pick = i;
              break;
            }
          }
        }
        await tap(
          find.byKey(Key('tower_card_$pick')),
          'tower_card_$pick',
          choice: true,
          note: why ?? 'a card',
        );
        if (has('tower_take')) {
          await tap(
            find.byKey(const Key('tower_take')),
            'tower_take',
            choice: false,
          );
        }
      } else if (has('tower_refuse') || has('tower_take')) {
        await tap(
          find.byKey(const Key('tower_refuse')),
          'tower_refuse',
          choice: true,
          note: 'refuse',
        );
      } else {
        patient++;
        await tester.pump(const Duration(milliseconds: 250));
        clock += 250;
        if (patient > 40) {
          log.ended = 'STUCK in an offer with no card to pick';
          break;
        }
      }
      if (has('tower_confirm')) {
        await tap(
          find.byKey(const Key('tower_confirm')),
          'tower_confirm',
          choice: false,
        );
      }
      continue;
    }
    if (k == 'confirm') {
      await tap(
        find.byKey(const Key('tower_confirm')),
        'tower_confirm',
        choice: false,
      );
      continue;
    }
    if (k.startsWith('event:')) {
      final key = 'tower_${k.substring(6)}';
      // An event is a choice when it offers a refusal; a continue is a move.
      await tap(
        find.byKey(Key(key)),
        key,
        choice: key != 'tower_continue' && key != 'tower_event_face',
        note: 'an event card',
      );
      continue;
    }
    // Unknown: a screen still moving in; give it time, once in a while.
    if (patient < 8) {
      patient++;
      for (var i = 0; i < 20; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pump(const Duration(milliseconds: 250));
        clock += 250;
      }
      continue;
    }
    log.ended = 'STUCK on an unknown screen at step $step: ${[
      for (final e in find.byType(Text).evaluate())
        if ((e.widget as Text).data case final String d when d.isNotEmpty) d
    ].take(24).join(' | ')} || keys ${[
      for (final e in find.byWidgetPredicate((w) => w.key != null).evaluate())
        '${e.widget.key}'
    ].where((k) => k.contains('tower_')).skip(10).take(60).join(' ')}';
    break;
  }
  if (log.ended.isEmpty) log.ended = 'step limit';
  note(
    '${log.floorsPlayed} floors, ${log.rows.length} rows, ended: ${log.ended}',
  );
  return log;
}
