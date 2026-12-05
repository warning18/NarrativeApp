// QA guard for the user's feedback of 5 December 2026: "during the foes' turn
// the player can still roll their die" (a Tower fight). They must not be able
// to until the foes' turn is over. Fixed by UX in v2.10.191; before the fix a
// tap on Roll while "Foes' turn" was on the board landed the foes' dice at
// once and threw the player's (on an ambush floor the foes then struck with
// the player's dice already in the air).
//
// Real Tower fights are opened through the real app from a saved, seeded run
// (live rules, seeded fight dice, the normal dice speed, the automatic first
// roll off) and watched 50 ms at a time, on what the screen shows only:
//
// - the foes' turn is on while `foe_turn_banner` is on the board (the foes'
//   dice thrown as a round begins), while a foe's die wears
//   `foe_die_acting_<foe>` (its blow being played), or while a foe's die is
//   marked done (FoeDieChip.done: the beat between two foes);
// - a hand of the player's has begun when one of their dice (`die_cube_<id>`,
//   Die3D) is in the air or shows a face, or Reroll and Confirm are up.
//
// At every step of the foes' turn the test taps the Roll button and the
// player's dice, each only when the tap reaches it: the foes' own tray
// (`foe_dice_tray`) and the tap-skip layer (`foe_turn_skip`) lie over the
// board and are never tapped, so a tap that lands the foes' dice at once or
// skips a beat (the Tower's tap-skip rule) is not what is judged here. Each
// case is played twice from the same seed, untouched and tapped: no hand may
// begin from those taps, and the foes' turn must last as long as untouched.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_fast_rounds.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/die_3d.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// One step of the watch.
const _step = Duration(milliseconds: 50);

/// The run's seed: floor 2 is an ambush (one foe), floor 4 a plain fight of
/// two foes, so the beat between two foes is seen.
const _runSeed = 9;
const _ambushFloor = 2;
const _plainFloor = 4;

/// The seed of the fights' dice.
const _fightSeed = 7;

/// How long the board must stay the player's, untouched, after the foes'
/// turn for the watch to end (1 s): no roll was left waiting by a tap.
const _quietSteps = 20;

/// QA_FOES_TRACE=1 prints every run's picture, step by step.
final _printTrace = Platform.environment['QA_FOES_TRACE'] == '1';

/// What the screen shows at one step.
class _Look {
  const _Look({
    required this.banner,
    required this.acting,
    required this.between,
    required this.inAir,
    required this.faced,
    required this.decision,
    required this.roll,
    required this.rollEnabled,
    required this.fast,
  });

  /// "Foes' turn" over the board, a foe's blow being played, the beat
  /// between two foes.
  final bool banner, acting, between;

  /// The player's dice in the air, showing a face, Reroll and Confirm up.
  final bool inAir, faced, decision;

  /// The Roll button on screen, and taking a tap.
  final bool roll, rollEnabled;

  /// The fast rounds' banner (the rounds are playing themselves).
  final bool fast;

  bool get foesTurn => banner || acting || between;
  bool get hand => inAir || faced || decision;

  @override
  String toString() => '${banner ? 'B' : '.'}${acting ? 'A' : '.'}'
      '${between ? 'D' : '.'} ${inAir ? 'r' : '.'}${faced ? 'f' : '.'}'
      '${decision ? 'c' : '.'} ${roll ? (rollEnabled ? 'R' : 'x') : '.'}'
      '${fast ? 'F' : '.'}';
}

/// A fight on screen, watched step by step.
class _Fight {
  _Fight(this.tester);
  final WidgetTester tester;
  final trace = <_Look>[];
  int rollTaps = 0, dieTaps = 0;

  static bool _keyed(Widget w, String prefix) => switch (w.key) {
        ValueKey<String>(:final value) => value.startsWith(prefix),
        _ => false,
      };

  Finder _button<T extends ButtonStyleButton>(IconData icon) => find.ancestor(
      of: find.byIcon(icon), matching: find.byWidgetPredicate((w) => w is T));

  Finder get rollButton => _button<ElevatedButton>(Icons.casino);
  Finder get confirmButton => _button<ElevatedButton>(Icons.check);
  Finder get rerollButton => _button<OutlinedButton>(Icons.refresh);
  Finder get dieTiles => find.byWidgetPredicate((w) => _keyed(w, 'die_tile_'));

  _Look look() {
    final dice = [
      for (final e in find.byType(Die3D).evaluate())
        if (_keyed(e.widget, 'die_cube_')) e.widget as Die3D,
    ];
    final roll = rollButton.evaluate();
    return _Look(
      banner: find.byKey(const Key('foe_turn_banner')).evaluate().isNotEmpty,
      acting: find
          .byWidgetPredicate((w) => _keyed(w, 'foe_die_acting_'))
          .evaluate()
          .isNotEmpty,
      between: find
          .byType(FoeDieChip)
          .evaluate()
          .any((e) => (e.widget as FoeDieChip).done),
      inAir: dice.any((d) => d.rolling),
      faced: dice.any((d) => !d.rolling && !d.dim),
      decision: confirmButton.evaluate().isNotEmpty ||
          rerollButton.evaluate().isNotEmpty,
      roll: roll.isNotEmpty,
      rollEnabled:
          roll.isNotEmpty && (roll.first.widget as ButtonStyleButton).enabled,
      fast: find.byKey(const Key('fight_fast_banner')).evaluate().isNotEmpty,
    );
  }

  /// Whether a tap at the middle of [target] reaches it: nothing opaque
  /// lies over it (the foes' tray, the tap-skip layer, a sheet) and nothing
  /// absorbs it.
  bool _reachable(Finder target) {
    final box = tester.renderObject(target);
    if (box is! RenderBox || !box.attached) return false;
    final at = box.localToGlobal(box.size.center(Offset.zero));
    return tester.hitTestOnBinding(at).path.any((e) => e.target == box);
  }

  Future<bool> _tapIfReachable(Finder target) async {
    if (target.evaluate().isEmpty || !_reachable(target.first)) return false;
    await tester.tap(target.first, warnIfMissed: false);
    return true;
  }

  /// The player's taps: Roll, and each of their dice on the board.
  Future<void> poke() async {
    if (await _tapIfReachable(rollButton)) rollTaps++;
    final dice = dieTiles.evaluate().length;
    for (var i = 0; i < dice; i++) {
      if (await _tapIfReachable(dieTiles.at(i))) dieTaps++;
    }
  }

  /// One step: the screen is read, tapped when [poking] and the foes' turn
  /// is on, then 50 ms go by. Returns what was read.
  Future<_Look> step({bool poking = false}) async {
    final now = look();
    trace.add(now);
    if (poking && now.foesTurn) await poke();
    await tester.pump(_step);
    return now;
  }

  /// Steps until the foes' turn has been seen and the board has then been
  /// quiet for [_quietSteps], or (with [stopAtHand]) a hand has begun.
  Future<void> watchFoesTurn(
      {required bool poking, bool stopAtHand = true, int turns = 1}) async {
    var seen = 0, quiet = 0;
    var on = false;
    for (var i = 0; i < 600; i++) {
      final now = await step(poking: poking);
      if (now.hand && stopAtHand) return;
      if (now.foesTurn) {
        if (!on) seen++;
        quiet = 0;
      } else if (seen >= turns && ++quiet >= _quietSteps) {
        return;
      }
      on = now.foesTurn;
    }
    fail('the foes\' turn never ended in 30 s. ${_picture(trace)}');
  }

  /// Steps until [test] is true of the screen.
  Future<void> stepUntil(bool Function(_Look) test, String what) async {
    for (var i = 0; i < 200; i++) {
      if (test(look())) return;
      await step();
    }
    fail('$what: not in 10 s. ${_picture(trace)}');
  }

  /// A hand rolled by the player once the board is theirs, then confirmed.
  Future<void> playHand() async {
    await stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
    await tester.tap(rollButton.first);
    await stepUntil((l) => l.decision, 'Reroll and Confirm');
    expect((tester.widget(confirmButton.first) as ButtonStyleButton).enabled,
        isTrue,
        reason: 'Confirm does not take a tap');
    await tester.tap(confirmButton.first);
    // The hand is played: its faces leave the board.
    await stepUntil((l) => !l.hand, 'the hand to be played');
  }
}

/// A trace as runs of the same picture ("step: picture xsteps").
String _picture(List<_Look> trace, [int from = 0]) {
  final out = StringBuffer(
      'Picture (B foes\' banner, A a foe acting, D between two foes; '
      'r dice in the air, f a face, c Reroll/Confirm; R Roll, x Roll off, '
      'F fast):');
  var start = from;
  for (var i = from; i <= trace.length; i++) {
    if (i == trace.length || '${trace[i]}' != '${trace[start]}') {
      if (i > start) out.write(' [$start: ${trace[start]} x${i - start}]');
      start = i;
    }
  }
  return '$out';
}

/// One play of a case: its picture from [from] on (the part judged).
class _Play {
  _Play(this.fight, this.from);
  final _Fight fight;
  final int from;
  List<_Look> get watched => fight.trace.sublist(from);

  /// Each foes' turn watched: its first step and how many steps it lasted.
  List<({int at, int steps})> get turns {
    final out = <({int at, int steps})>[];
    final t = fight.trace;
    for (var i = from; i < t.length; i++) {
      if (!t[i].foesTurn) continue;
      var j = i;
      while (j < t.length && t[j].foesTurn) {
        j++;
      }
      out.add((at: i, steps: j - i));
      i = j;
    }
    return out;
  }

  int count(bool Function(_Look) test) => watched.where(test).length;
}

/// Opens [floor]'s fight of the seeded run through the real app (menu, the
/// Tower, the floor, Enter Battle) and returns as the fight begins.
Future<_Fight> _openFight(WidgetTester tester,
    {required int floor, required bool ambush, bool fast = false}) async {
  mockTts();
  final data = towerDataFromAssets();
  final run = towerStart(
          seed: _runSeed,
          raceId: 'human',
          professionId: 'warrior',
          data: data,
          // No floor event between the floor's screen and its fight.
          events: 0)
      .copyWith(floor: floor);
  final plan = towerFloorOf(run, data);
  // What the case stands on: the floor's kind, the foes' dice, no automatic
  // first roll (a roll that began by itself would read as the player's).
  expect(plan.ambush, ambush, reason: 'floor $floor: ambush');
  expect(plan.kind, TowerFloorKind.fight);
  expect(plan.enemyIds.length, ambush ? 1 : 2);
  expect(run.autoFirstRoll, isFalse);
  expect(towerFastRoundsOffered(plan.kind, run.heat), isTrue);
  final foes =
      jsonDecode(File('assets/gamedata/enemies.json').readAsStringSync())
          as Map<String, dynamic>;
  SharedPreferences.setMockInitialValues({
    towerRunPrefsKey: jsonEncode(run.toJson()),
    'tutorial_enabled': false,
    'tower_auto_first_roll': false,
    'tower_fast_rounds': fast,
    // The normal dice speed: the foes' throw lasts about 2 s, each foe's
    // blow about 1.5 s.
    'combat_dice_speed': 'normal',
    // No foe falls in the rounds watched.
    'gamedb_enemies': jsonEncode({
      for (final e in foes.entries)
        e.key: {...(e.value as Map<String, dynamic>), 'maxHealth': 400},
    }),
  });
  usePhone(tester, const Size(412, 860));
  await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        fightRandomProvider.overrideWithValue(() => Random(_fightSeed)),
      ],
      child: const MyApp()));
  Future<void> settle([int n = 6]) =>
      settleRounds(tester, rounds: n, realMs: 40);
  Future<void> tapFirst(Finder target) async {
    await tester.ensureVisible(target.first);
    await tester.pump();
    await tester.tap(target.first);
    await settle();
  }

  await settle(10);
  await tapFirst(find.byKey(const Key('menu_tower')));
  await tapFirst(find.byKey(const Key('tower_continue')));
  final enter = find.text('Enter Battle');
  final fightButton = find.byWidgetPredicate((w) => switch (w.key) {
        ValueKey<String>(:final value) => value == 'tower_fight' ||
            (value.startsWith('tower_fight_') &&
                !value.startsWith('tower_fight_faces_')),
        _ => false,
      });
  for (var i = 0; i < 20 && enter.evaluate().isEmpty; i++) {
    if (fightButton.evaluate().isNotEmpty) {
      await tapFirst(fightButton);
    } else {
      await settle(4);
    }
  }
  expect(enter, findsOneWidget,
      reason: 'the fight\'s first screen did not open. On screen: ${[
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t when t.isNotEmpty) t
      ].take(40).join(' | ')}');
  await tester.ensureVisible(enter);
  await tester.pump();
  // The fight begins on this tap: every 50 ms from here is watched.
  await tester.tap(enter);
  await tester.pump();
  return _Fight(tester);
}

/// Leaves the app (its timers end) before the same case is opened again.
Future<void> _closeApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

/// Plays [scene] untouched, then tapped, and judges the two.
Future<void> _guard(
  WidgetTester tester, {
  required String name,
  required int floor,
  bool ambush = false,
  bool fast = false,
  required int minBanner,
  required int minActing,
  bool between = false,
  required Future<_Play> Function(_Fight fight, bool poking) scene,
}) async {
  Future<_Play> play(bool poking) async {
    final fight =
        await _openFight(tester, floor: floor, ambush: ambush, fast: fast);
    final played = await scene(fight, poking);
    if (_printTrace) {
      debugPrint('$name, ${poking ? 'tapped' : 'untouched'} '
          '(Roll taps ${fight.rollTaps}, dice taps ${fight.dieTaps}): '
          '${_picture(fight.trace)}');
    }
    return played;
  }

  // The app is left whatever the verdict: a fight left open by a failure
  // kept the next case's from opening.
  addTearDown(() => _closeApp(tester));

  // Untouched: the foes' turn is really seen, for long enough, and the
  // board is then the player's (a roll by itself would spoil the reading).
  final control = await play(false);
  final seen = _picture(control.fight.trace, control.from);
  expect(control.count((l) => l.banner), greaterThanOrEqualTo(minBanner),
      reason: '$name, untouched: "Foes\' turn" was not seen for $minBanner '
          'steps: the guard would check nothing. $seen');
  expect(control.count((l) => l.acting), greaterThanOrEqualTo(minActing),
      reason: '$name, untouched: no foe was seen acting for $minActing '
          'steps: the guard would check nothing. $seen');
  if (between) {
    expect(control.count((l) => l.between && !l.acting), greaterThan(0),
        reason: '$name, untouched: the beat between two foes was not seen. '
            '$seen');
  }
  expect(control.count((l) => l.foesTurn && l.hand), 0,
      reason: '$name, untouched: the player\'s dice and the foes\' turn '
          'are on screen together: the signs no longer tell them apart. '
          '$seen');
  if (fast) {
    expect(control.count((l) => l.fast && l.inAir), greaterThan(0),
        reason: '$name, untouched: the fast rounds never rolled. $seen');
  } else {
    expect(control.count((l) => l.hand), 0,
        reason: '$name, untouched: a hand began by itself. $seen');
  }
  await _closeApp(tester);

  // Tapped at every step of the foes' turn.
  final tapped = await play(true);
  final trace = tapped.fight.trace;
  final got = _picture(trace, tapped.from);
  final wanted = control.turns;
  final turns = tapped.turns;
  String lasted(int k) => 'the foes\' turn was on for '
      '${k < turns.length ? turns[k].steps : 0} step(s) of 50 ms; untouched '
      'it lasts ${k < wanted.length ? wanted[k].steps : 0}';
  // Both on screen at once: the dice thrown under the foes' turn.
  final both = trace.indexWhere((l) => l.foesTurn && l.hand, tapped.from);
  // A hand begun by a tap made during the foes' turn.
  final hand = fast ? -1 : trace.indexWhere((l) => l.hand, tapped.from);
  if (hand >= 0) {
    final k = turns.lastIndexWhere((t) => t.at < hand);
    fail('$name: the player rolled during the foes\' turn. Tapped only '
        'while the foes\' turn was on screen (Roll ${tapped.fight.rollTaps} '
        'time(s), their dice ${tapped.fight.dieTaps}), the player\'s dice '
        'were ${trace[hand].inAir ? 'in the air' : 'showing a face'} at step '
        '$hand${trace[hand].foesTurn ? ', the foes\' turn still on' : ''}; '
        '${lasted(max(k, 0))}. $got');
  }
  expect(both, -1,
      reason: '$name: the player\'s dice are in the air or showing a face '
          'while the foes\' turn is on screen (step $both). $got');
  // The taps did not cut the foes' turn short (nor end it by a roll).
  for (var k = 0; k < wanted.length; k++) {
    if (k < turns.length && turns[k].steps >= wanted[k].steps) continue;
    fail('$name: a tap on Roll or on the player\'s dice cut the foes\' turn '
        'short: foes\' turn ${k + 1} of the watch, ${lasted(k)}'
        '${fast ? ', and the fast rounds rolled as it ended' : ''} '
        '(Roll tapped ${tapped.fight.rollTaps} time(s), the dice '
        '${tapped.fight.dieTaps}). $got');
  }
  if (!fast) {
    // The board is the player's again: Roll is found and rolls, so the taps
    // above were on the real button.
    final fight = tapped.fight;
    await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
    await tester.tap(fight.rollButton.first);
    await tester.pump(_step);
    expect(fight.look().hand, isTrue,
        reason: '$name: once the foes\' turn is over, Roll rolls');
  }
}

void main() {
  // What a test loaded stays in these caches as futures of its own zone: the
  // next test's floor screen would wait on them for ever.
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets('1. a plain floor: no roll while the foes throw their dice',
      (tester) async {
    await _guard(
      tester,
      name: 'Plain floor, the foes\' dice as the fight begins',
      floor: _plainFloor,
      minBanner: 20,
      minActing: 0,
      scene: (fight, poking) async {
        await fight.watchFoesTurn(poking: poking);
        return _Play(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      '2. a plain floor: no roll while the foes act one by one, nor '
      'while they throw the next round\'s dice', (tester) async {
    await _guard(
      tester,
      name: 'Plain floor, after Confirm (the foes act, then throw again)',
      floor: _plainFloor,
      minBanner: 20,
      minActing: 20,
      between: true,
      scene: (fight, poking) async {
        // Round 1 is played untouched: its throw is case 1's.
        await fight.playHand();
        final from = fight.trace.length;
        await fight.watchFoesTurn(poking: poking);
        return _Play(fight, from);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('3. an ambush floor: no roll while the foes strike first',
      (tester) async {
    await _guard(
      tester,
      name: 'Ambush floor, the foes before the first hand',
      floor: _ambushFloor,
      ambush: true,
      minBanner: 20,
      minActing: 20,
      scene: (fight, poking) async {
        await fight.watchFoesTurn(poking: poking);
        return _Play(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('4. fast rounds: a tap during the foes\' turn rolls nothing',
      (tester) async {
    await _guard(
      tester,
      name: 'Plain floor, fast rounds on',
      floor: _plainFloor,
      fast: true,
      minBanner: 20,
      minActing: 5,
      scene: (fight, poking) async {
        // The first throw, then two rounds the fast rounds play: the foes
        // act and throw again after each.
        await fight.watchFoesTurn(poking: poking, stopAtHand: false, turns: 3);
        return _Play(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  // Seen while writing the cases above, fixed with them (v2.10.191): in the
  // beat between the dice landing and Reroll/Confirm coming up, the Roll
  // button still took a tap and that tap spent a reroll without a word.
  testWidgets(
      '5. the landing beat: Roll takes no tap as the dice land, and no reroll is spent',
      (tester) async {
    addTearDown(() => _closeApp(tester));
    String rerollLabel(_Fight fight) => [
          for (final e in find
              .descendant(
                  of: fight.rerollButton.first, matching: find.byType(Text))
              .evaluate())
            (e.widget as Text).data ?? ''
        ].join();
    Future<({String label, int beat, int taps})> hand(bool poking) async {
      final fight = await _openFight(tester, floor: _plainFloor, ambush: false);
      await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
      await tester.tap(fight.rollButton.first);
      var beat = 0, taps = 0;
      for (var i = 0; i < 200 && !fight.look().decision; i++) {
        final now = fight.look();
        // The dice are down, the choice not yet up: the landing beat.
        if (now.faced && !now.inAir) {
          beat++;
          if (poking &&
              now.rollEnabled &&
              await fight._tapIfReachable(fight.rollButton)) {
            taps++;
          }
        }
        await fight.step();
      }
      expect(fight.look().decision, isTrue,
          reason: 'Reroll and Confirm never came. ${_picture(fight.trace)}');
      final label = rerollLabel(fight);
      await _closeApp(tester);
      return (label: label, beat: beat, taps: taps);
    }

    final control = await hand(false);
    expect(control.beat, greaterThanOrEqualTo(3),
        reason: 'the landing beat was not seen for 3 steps: the case would '
            'check nothing');
    final tapped = await hand(true);
    expect(tapped.taps, 0,
        reason: 'Roll took ${tapped.taps} tap(s) while the dice landed, before '
            'Reroll and Confirm came up');
    expect(tapped.label, control.label,
        reason: 'a tap on Roll while the dice landed changed the rerolls '
            'left (${tapped.taps} tap(s) went through): "${tapped.label}" '
            'against "${control.label}" untouched');
  }, timeout: const Timeout(Duration(minutes: 3)));
}
