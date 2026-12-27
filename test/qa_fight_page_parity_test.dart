// QA tool, for the new page of the Tower's and the Descent's fights (UX-2):
// the same fights on today's page and on the new one keep the same diary
// (docs/qa/fight-page-cases.md, A and C). Not played in CI.
//
// On main (or the commit the new page starts from):
//   QA_PAGE_RECORD=<folder> flutter test test/qa_fight_page_parity_test.dart
// On the new page's branch:
//   QA_PAGE_COMPARE=<folder> flutter test test/qa_fight_page_parity_test.dart
//
// RECORD climbs with the bot, saves each case's run, plays its fight with a
// fixed set of presses and writes its diary: every round's dice, every blow,
// tick and status in order, the health and mana left, the end. COMPARE plays
// the saved runs with the same presses and shows the first line that differs.
// Both also note what happened with nothing on the screen for it (`unseen`):
// the new page must not have more of it than today's.
//
// QA_PAGE_ONLY=<text>   only the cases whose name holds it
// QA_PAGE_SIZE=360x640  QA_PAGE_LANG=fr  QA_PAGE_TEXT=1.3
// QA_PAGE_TAPS=1        a tap on the scene every 0.8 s while the foes play:
//                       the diary must be the same (A7)
// QA_PAGE_STILL=1       Reduce Motion (A9)
// QA_PAGE_SHOTS=<dir>   a picture at the first roll, the first Confirm and
//                       the end of each case
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_gear_choice.dart'
    show towerBotGear;
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_one_choice.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/providers/fight_events_provider.dart';
import 'package:narrative_data_app/providers/fight_snapshot_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

final Map<String, String> _env = Platform.environment;

/// The cases, by name: the first run of the bot whose next step is that
/// fight. A calling's own three, then the guardians, an Elite, an ambush.
Map<String, TowerRun> _climbs() {
  final kept = <String, TowerRun>{};
  const callings = ['warrior', 'mage', 'rogue', 'cleric', 'ranger'];
  for (final descent in [false, true]) {
    final mode = descent ? 'descent' : 'tower';
    for (final (c, calling) in callings.indexed) {
      void look(TowerRun at) {
        var run = at;
        if (descent && descentNeedsRoute(run)) {
          run = descentStep(run, towerBotWayOf(run, data152).id);
        }
        if (run.status != TowerStatus.climbing ||
            run.pendingGear != null ||
            descentStopPending(run)) {
          return;
        }
        if (towerLandingStepOf(run, data152) != TowerLandingStep.fight) return;
        final floor = towerFloorOf(run, data152);
        void keep(String name) => kept.putIfAbsent(name, () => run);
        if (floor.kind != TowerFloorKind.fight) {
          // Each guardian once, the callings taking turns.
          if (run.floor ~/ 5 % callings.length == c || run.floor > 20) {
            keep('$mode-guardian-${run.floor}');
          }
        } else if (floor.elite || floor.elitePack) {
          keep('$mode-elite${floor.enemyIds.length > 1 ? '-pack' : ''}');
        } else if (run.floor > 6) {
          keep('$mode-$calling-${floor.enemyIds.length}foes');
        }
      }

      for (var seed = 1; seed <= 40; seed++) {
        playTowerRun(
          seed: seed,
          data: data152,
          professionId: calling,
          progress: towerAllUnlocked,
          descent: descent,
          pouchChoice: sweepPouchChoice,
          onTable: (run, i) =>
              look(towerBotGear(towerPick(run, data152, i), data152)),
          onFight: (run, _) => look(run),
        );
      }
    }
  }
  return kept;
}

/// One case's diary, and what it left unseen.
class _Diary {
  final lines = <String>[];
  final unseen = <String>[];
  final errors = <String>[];
  Map<String, Object> toJson() => {
        'lines': lines,
        'unseen': unseen,
        'errors': errors,
      };
}

/// Something that happened, and the words that would tell it.
class _Happened {
  _Happened(this.what, this.at, this.words, this.hurt);
  final String what;
  final int at;
  final List<RegExp> words;
  final FightTarget? hurt;
  bool seen = false;
}

Future<_Diary> _play(
  WidgetTester tester,
  String name,
  TowerRun saved,
  AppLanguage lang,
) async {
  final diary = _Diary();
  final size = (_env['QA_PAGE_SIZE'] ?? '412x860').split('x');
  final shots = _env['QA_PAGE_SHOTS'];
  final run = saved.copyWith(
    health: towerHeroOf(saved, data152).maxHealth,
    potions: 2,
  );
  final onError = FlutterError.onError;
  final rig = Rig152(tester, shots ?? Directory.systemTemp.path, lang)
    ..screen = name;
  rig.listen();
  await rig.boot(
    runPrefs152(run),
    size: Size(double.parse(size[0]), double.parse(size[1])),
  );
  if (_env['QA_PAGE_TEXT'] case final scale?) {
    tester.platformDispatcher.textScaleFactorTestValue = double.parse(scale);
  }
  if (_env['QA_PAGE_STILL'] == '1') {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  }
  FightPageDriver hand() => FightPageDriver.of(tester, lang);
  await rig.openTower();
  await rig.settle(14);

  final happened = <_Happened>[];
  var step = 0;
  var said = <String>{};
  Map<String, String> now() =>
      rig.container.read(fightSnapshotProvider).read() ?? const {};
  // The health of [target] as the page would write it: "29 / 81", or with the
  // blow to come, "29 » 14 / 81". (The flying numbers are painted: no test
  // reads them, the hand check does.)
  RegExp health(FightTarget target) {
    final all = target.isFoe
        ? [for (final f in now()['foes']!.split(', ')) f.split(' ').last]
        : [now()['hero']!];
    final [left, max] =
        all[target.isFoe ? target.index : 0].split('/').toList();
    return RegExp('(^|\\D)$left(\\D[^/]*)?/ ?$max(\\D|\$)');
  }

  RegExp label(String key) =>
      RegExp(RegExp.escape(trFor(lang, key)), caseSensitive: false);
  void note(String line, {List<RegExp> words = const [], FightTarget? hurt}) {
    diary.lines.add(line);
    if (words.isEmpty && hurt == null) return;
    happened.add(_Happened(line, step, words, hurt));
  }

  bool? won;
  final events = rig.container.read(fightEventsProvider);
  final subs = [
    events.rolled.listen((e) => note('foes elite ${e.elite} ${e.affixes}')),
    events.hits.listen(
      (e) => note(
        'r${e.round} ${e.source ?? '-'} ${e.kind.name} ${e.target} '
        '-${e.amount}${e.crit ? ' crit' : ''}${e.dodged ? ' dodged' : ''} '
        '${e.skillId ?? '-'} ${e.element} x${e.blows}',
        hurt: e.amount > 0 ? e.target : null,
      ),
    ),
    events.ticks.listen(
      (e) => note(
        'r${e.round} tick ${e.statusId} ${e.target} -${e.amount}',
        hurt: e.amount > 0 ? e.target : null,
      ),
    ),
    events.statuses.listen(
      (e) => note(
        'r${e.round} ${e.kind.name} ${e.target} ${e.power}x${e.turns}',
        words: switch (e.kind) {
          FightStatusKind.burned => [label('status_burn_label')],
          FightStatusKind.chilled => [
              label('status_chill_label'),
              label('frost_label'),
            ],
          FightStatusKind.frozen => [label('status_frozen_label')],
          FightStatusKind.charged => [label('status_shock_label')],
          FightStatusKind.shocked => [label('status_shocked_label')],
          _ => const [],
        },
      ),
    ),
    events.douses.listen(
      (e) => note('r${e.round} doused ${e.target} ${e.cause}'),
    ),
    events.ended.listen((e) {
      won = e.won;
      note('end won ${e.won} foes ${e.foeHealth}');
    }),
  ];
  addTearDown(() {
    for (final s in subs) {
      s.cancel();
    }
  });

  bool fallen(FightTarget foe) =>
      now()['foes']!.split(', ')[foe.index].split(' ').last.startsWith('0/');
  void state(String when) {
    final s = now();
    diary.lines.add(
      '$when round ${s['round']} | dice ${s['dice']} | hero '
      '${s['hero']} mana ${s['mana']} | ${s['foes']}',
    );
  }

  // 50 ms go by; the page is read for what has just happened. An event has
  // three seconds to show.
  final taps = _env['QA_PAGE_TAPS'] == '1';
  Future<void> tick({bool foes = false}) async {
    if (taps && foes && step % 16 == 0) await hand().hurry();
    await tester.pump(const Duration(milliseconds: 50));
    if (step % 10 == 0) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 2)),
      );
    }
    step++;
    final waiting = now().isEmpty
        ? const <_Happened>[]
        : happened.where((h) => !h.seen && step - h.at <= 60);
    if (won ?? false) {
      for (final h in happened) {
        if (step - h.at <= 60 && (h.hurt?.isFoe ?? false)) h.seen = true;
      }
    }
    if (waiting.isEmpty && step % 5 != 0) return;
    said = hand().said();
    for (final h in waiting) {
      // A status by its name (a word, a tooltip, a spoken label), a loss by
      // the health its target shows.
      final words = [...h.words, if (h.hurt case final t?) health(t)];
      h.seen = said.any((s) => words.any((w) => w.hasMatch(s))) ||
          // A foe that falls may leave the page: its going is seen.
          (h.hurt != null && h.hurt!.isFoe && fallen(h.hurt!)) ||
          // So is the blow that wins: the fight closes itself, at once with
          // Reduce Motion.
          ((won ?? false) && h.hurt != null && h.hurt!.isFoe);
    }
  }

  Future<bool> until(bool Function() test, {bool foes = false}) async {
    for (var i = 0; i < 500; i++) {
      if (test() || won != null) return won == null;
      await tick(foes: foes);
    }
    return false;
  }

  // Into the fight: the floor's own button, then the page before it.
  for (final k in ['tower_event_intro', 'tower_ambush_banner']) {
    if (!rig.has(k)) continue;
    await tester.tap(find.byKey(Key(k)).first, warnIfMissed: false);
    await rig.settle(12);
  }
  if (now().isEmpty) {
    final with_ = find.byWidgetPredicate(
      (w) => switch (w.key) {
        ValueKey<String>(:final value) =>
          value.startsWith('tower_fight') && !value.contains('faces'),
        _ => false,
      },
    );
    if (with_.evaluate().isNotEmpty) {
      await tester.ensureVisible(with_.first);
      await tester.pump();
      await tester.tap(with_.first, warnIfMissed: false);
      await rig.settle(12);
    }
  }
  await hand().enter();
  for (var i = 0; i < 40 && now().isEmpty; i++) {
    await tick();
  }
  // A guardian's page is revealed first and takes no press meanwhile.
  for (var i = 0; i < 160 && now()['round'] == '0' && !hand().canRoll; i++) {
    if (i % 20 == 19) await hand().enter();
    await tick();
  }
  if (now().isEmpty || (now()['round'] == '0' && !hand().canRoll)) {
    diary.errors.add('the fight never began: ${hand().said().take(30)}');
    await tester.pumpWidget(const SizedBox());
    FlutterError.onError = onError;
    return diary;
  }

  Future<void> press(String what, Future<bool> Function() act) async {
    diary.lines.add(
      'press $what: ${await act() ? 'done' : 'nothing to press'}',
    );
    for (var i = 0; i < 12; i++) {
      await tick();
    }
  }

  // The same presses by round, whatever the page: 1 plain; 2 a potion and a
  // reroll; 3 the die kept, then a reroll; 4 another foe aimed at; 5 a spell
  // or an art first. Then again from 1.
  for (var round = 1; round <= 30 && won == null; round++) {
    if (!await until(() => hand().canRoll, foes: true)) break;
    // The potion and the spells wake a moment after Roll does.
    for (var i = 0; i < 16; i++) {
      await tick();
    }
    state('before the roll,');
    final turn = (round - 1) % 5;
    if (turn == 1) await press('potion', () => hand().potion());
    if (turn == 4) await press('spell', () => hand().spell());
    if (turn == 4) await press('art', () => hand().art());
    if (won != null || !await until(() => hand().canRoll)) break;
    await hand().roll();
    if (!await until(() => hand().canConfirm)) break;
    state('rolled,');
    if (round == 1 && shots != null) await rig.shot('$name-1roll');
    if (turn == 2) await press('keep the die', () => hand().keepDie());
    if ((turn == 1 || turn == 2) && hand().canReroll) {
      await press('reroll', () => hand().reroll());
      if (!await until(() => hand().canConfirm || !hand().canReroll)) break;
      state('rerolled,');
    }
    if (turn == 3) {
      // The second of the foes still standing.
      final standing = [
        for (final (i, f) in now()['foes']!.split(', ').indexed)
          if (!f.split(' ').last.startsWith('0/')) i,
      ];
      if (standing.length > 1) {
        await press(
          'aim at foe ${standing[1]}',
          () => hand().aimAt(standing[1]),
        );
      }
    }
    if (hand().canConfirm) await hand().confirm();
    for (var i = 0; i < 8; i++) {
      await tick();
    }
    if (round == 1 && shots != null) await rig.shot('$name-2foes');
  }
  for (var i = 0; i < 70; i++) {
    await tick();
  }
  if (shots != null) await rig.shot('$name-3end');
  if (won == null) diary.errors.add('no end after 30 rounds');
  state('at the end,');
  diary.unseen.addAll([
    for (final h in happened)
      if (!h.seen) h.what,
  ]);
  // The effects layer asks where a figure just gone stands
  // (figure_anchors.dart, _boxOf): only a debug build minds.
  diary.errors.addAll(
    rig.errors.where((e) => !e.contains('renderObject of inactive element')),
  );
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
  // The framework's own again: a failure would wait on it for ever.
  FlutterError.onError = onError;
  return diary;
}

void main() {
  final record = _env['QA_PAGE_RECORD'], compare = _env['QA_PAGE_COMPARE'];
  final folder = record ?? compare;
  if (folder == null) {
    test(
      'the fight page is compared only with QA_PAGE_RECORD or '
      'QA_PAGE_COMPARE',
      () {},
    );
    return;
  }
  final lang = _env['QA_PAGE_LANG'] == 'fr' ? AppLanguage.fr : AppLanguage.en;
  final runs = File('$folder/runs.json');
  if (record != null && !runs.existsSync()) {
    runs
      ..createSync(recursive: true)
      ..writeAsStringSync(
        jsonEncode(_climbs().map((k, v) => MapEntry(k, v.toJson()))),
      );
  }
  final cases = (jsonDecode(runs.readAsStringSync()) as Map<String, dynamic>)
      .map((k, v) => MapEntry(k, TowerRun.fromJson(v as Map<String, dynamic>)));
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  for (final MapEntry(key: name, value: run) in cases.entries) {
    if (!name.contains(_env['QA_PAGE_ONLY'] ?? '')) continue;
    testWidgets(name, (tester) async {
      final diary = await _play(tester, name, run, lang);
      final file = File('$folder/$name.json');
      if (record != null) {
        file.writeAsStringSync(
          const JsonEncoder.withIndent(' ').convert(diary.toJson()),
        );
        expect(
          diary.lines.any((l) => l.startsWith('end won')),
          isTrue,
          reason: '$name: ${diary.errors}',
        );
        return;
      }
      final was = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      final lines = (was['lines'] as List).cast<String>();
      for (var i = 0; i < lines.length || i < diary.lines.length; i++) {
        final a = i < lines.length ? lines[i] : '(nothing)';
        final b = i < diary.lines.length ? diary.lines[i] : '(nothing)';
        if (a == b) continue;
        fail(
          '$name: the fight is not the same from line ${i + 1} on.\n'
          '  today:    $a\n  new page: $b\n  just before: '
          '${i == 0 ? '-' : lines[i - 1]}',
        );
      }
      final before = (was['unseen'] as List).cast<String>().toSet();
      expect(
        diary.unseen.where((u) => !before.contains(u)),
        isEmpty,
        reason: '$name: happened with nothing on the screen for it',
      );
      final known = (was['errors'] as List).cast<String>().toSet();
      expect(
        diary.errors.where((e) => !known.contains(e)),
        isEmpty,
        reason: '$name: errors today\'s page does not have',
      );
    }, timeout: const Timeout(Duration(minutes: 6)));
  }
}
