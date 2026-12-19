// QA guard for the user's feedback of 6 December 2026: in a Tower fight,
// while a foe's die rolled, a spell could still be cast. Every action of the
// player's must wait until the foes' turn is over. Fixed by UX.
//
// The Roll button and the player's dice are qa_tower_foes_turn_roll_test's
// (the feedback of 5 December, v2.10.191). This file holds the other actions
// the fight's screen offers during the foes' turn: a spell (and its "Choose
// a target" sheet), the potion and the antidote. The mage's second spell,
// Mana Ward, is the same button; at this width it lies past the bar's right
// edge, so it is tapped when a tap reaches it and judged by the mana alone.
//
// Real Tower fights of a mage (two spells and the mana for both as the fight
// begins, a flask and a bag) are opened through the real app and watched
// 50 ms at a time (support/tower_foes_turn.dart). Each case is played twice
// from the same seed: untouched, then with every one of those controls tapped
// at every step of the foes' turn (when the tap reaches it; a target sheet
// that opens is answered at once). It is judged on what the screen shows:
//
// - the mana (the meter's tooltip), the potions and the antidotes (their
//   buttons' counts) take the same values, in the same order, as untouched,
//   to the end of the watch, a second after the foes' turn. A tap whose
//   action is kept and played as the foes' turn ends fails like one played
//   at once;
// - no target sheet opens, and health ends as untouched;
// - a target sheet opened before the foes' turn (while the player's hand is
//   played) and answered during it casts nothing either (case 5);
// - the foes' turn lasts as long as untouched;
// - once the foes' turn is over, the same taps do go through (the finders
//   are the real controls, and the hero could cast);
// - untouched, the foes' turn is seen for long enough, each control is on
//   screen during it, and the hero has what the action costs.
//
// A control that is greyed out, covered or gone during the foes' turn passes:
// the guard judges what the taps did, not how the screen refuses them.
//
// Not tapped, as they change nothing of the fight: the long presses and the
// taps that open a sheet to read (a spell's, a die's face, a foe's or the
// hero's card, a foe's die, an effect's chip), and the FAST pill (a setting
// kept from fight to fight, the player's to flip at any time). The foes' tray
// and the tap-skip layer are the Tower's own tap-skip rule.
//
// QA_FOES_TRACE=1 prints each play; QA_FOES_ONLY=B, A or D taps only under
// the banner, while a foe acts or between two foes (to tell the phases apart
// when a case fails).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/drawer_core.dart'
    show ashWellDiscountFor;
import 'package:narrative_data_app/combat/profession_cores.dart'
    show ashWellSpellCost;

import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/tower_foes_turn.dart';

const _bolt = 'Sharp Stroke';
const _ward = 'Ink Ward';
const _potion = 'Potion';
const _antidote = 'Antidote';

/// The phase tapped alone (QA_FOES_ONLY), or every phase.
final _only = Platform.environment['QA_FOES_ONLY'];

/// What the screen shows of the player's means at one step.
class _Means {
  const _Means(this.mana, this.potions, this.antidotes, this.health);

  /// The mana, the potions and the antidotes left (null: not on screen).
  final int? mana, potions, antidotes;

  /// The health of the foes and of the hero, as written on their cards.
  final String health;

  int? of(String signal) => switch (signal) {
        'mana' => mana,
        'potions' => potions,
        _ => antidotes,
      };
}

/// The player's controls on the fight's bar, and what they show.
class _Bar {
  _Bar(this.fight) {
    fight.onStep = _note;
    fight.pokeWith = _poke;
  }
  final FoesFight fight;
  WidgetTester get tester => fight.tester;

  /// What was read at each step, beside [FoesFight.trace].
  final means = <_Means>[];

  /// By control: the steps of the foes' turn it was on screen, those it
  /// took a tap (not greyed out), and the taps that reached it.
  final shown = <String, int>{}, live = <String, int>{}, taps = <String, int>{};

  /// The steps of the foes' turn with a target sheet up, and the targets
  /// picked in it.
  int sheetSteps = 0, picks = 0;

  static final _manaTip = RegExp(r'^(?:Mana|Ink|Ash Well) (\d+) / \d+');
  static final _health = RegExp(r'^\d+ / \d+$');

  /// The first line of every tooltip on screen.
  Iterable<String> get _tips sync* {
    for (final e in find.byType(Tooltip).evaluate()) {
      yield ((e.widget as Tooltip).message ?? '').split('\n').first;
    }
  }

  static int? _count(Iterable<String> tips, RegExp pattern) {
    for (final tip in tips) {
      final m = pattern.firstMatch(tip);
      if (m != null) return int.parse(m.group(1)!);
    }
    return null;
  }

  _Means read() {
    final tips = _tips.toList();
    return _Means(
      _count(tips, _manaTip),
      _count(tips, RegExp('^$_potion \\((\\d+)\\)')),
      _count(tips, RegExp('^$_antidote \\((\\d+)\\)')),
      [
        for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t
              when _health.hasMatch(t))
            t
      ].join(', '),
    );
  }

  /// The button of [control]: the spells' (one button now, "Spells n/m"), the
  /// potion's and the antidote's by their tooltips.
  Finder button(String control) {
    if (control == _bolt || control == _ward) {
      return find.descendant(
          of: find.byKey(const Key('spells_button')),
          matching: find.byType(InkWell));
    }
    return find.descendant(
        of: find.byWidgetPredicate(
            (w) => w is Tooltip && (w.message ?? '').startsWith('$control (')),
        matching: find.byType(InkWell));
  }

  bool enabled(String control) => button(control)
      .evaluate()
      .any((e) => (e.widget as InkWell).onTap != null);

  Finder get targetSheet => find.textContaining('Choose a target');
  Finder get targets => find.byType(ListTile);

  void _note(FoesLook now) {
    means.add(read());
    if (!now.foesTurn) return;
    for (final control in const [_bolt, _ward, _potion, _antidote]) {
      if (button(control).evaluate().isEmpty) continue;
      shown[control] = (shown[control] ?? 0) + 1;
      if (enabled(control)) live[control] = (live[control] ?? 0) + 1;
    }
    if (targetSheet.evaluate().isNotEmpty) sheetSteps++;
  }

  /// The player's taps during the foes' turn: a target when a spell asks
  /// for one, then every control a tap reaches.
  Future<void> _poke(FoesLook now) async {
    if (_only != null &&
        !(_only == 'B' && now.banner) &&
        !(_only == 'A' && now.acting) &&
        !(_only == 'D' && now.between && !now.acting)) {
      return;
    }
    if (targetSheet.evaluate().isNotEmpty) {
      if (await fight.tapIfReachable(targets)) picks++;
      return;
    }
    for (final control in const [_bolt, _ward, _potion, _antidote]) {
      if (await fight.tapIfReachable(button(control))) {
        taps[control] = (taps[control] ?? 0) + 1;
      }
    }
  }

  /// [signal]'s values from step [from] on, each change once, with the step
  /// it came at.
  List<({int at, int? value})> course(String signal, int from) {
    final out = <({int at, int? value})>[];
    for (var i = from; i < means.length; i++) {
      final value = means[i].of(signal);
      if (out.isEmpty || out.last.value != value) {
        out.add((at: i, value: value));
      }
    }
    return out;
  }

  /// Taps [control] now that the board is the player's, answers its target
  /// sheet, and returns what the screen shows a little later.
  Future<_Means> use(String control) async {
    expect(button(control), findsOneWidget,
        reason: '$control is not on the bar once the foes\' turn is over');
    expect(enabled(control), isTrue,
        reason: '$control takes no tap once the foes\' turn is over');
    expect(await fight.tapIfReachable(button(control)), isTrue,
        reason: 'a tap does not reach $control once the foes\' turn is over');
    if (control == _bolt || control == _ward) {
      // The list opened: pick the spell's row.
      final row = find.byKey(Key(
          'spell_row_${control == _bolt ? 'spell_arcane_bolt' : 'spell_mana_ward'}'));
      for (var i = 0; i < 6 && row.evaluate().isEmpty; i++) {
        await tester.pump(foesStep);
      }
      expect(await fight.tapIfReachable(row), isTrue,
          reason: '$control is not in the open list');
    }
    for (var i = 0; i < 12; i++) {
      await tester.pump(foesStep);
      if (targetSheet.evaluate().isNotEmpty &&
          await fight.tapIfReachable(targets)) {
        break;
      }
    }
    for (var i = 0; i < 12; i++) {
      await tester.pump(foesStep);
    }
    return read();
  }
}

/// One play of a case.
class _Played {
  _Played(this.bar, this.play);
  final _Bar bar;
  final FoesPlay play;
  int get from => play.from;
  List<FoesLook> get trace => bar.fight.trace;
  String get picture => foesPicture(trace, from);
}

/// What the hero (a mage) pays for the spell of control [c]: its cost in
/// spells.json, less the Ash Well's 1 unless the mage is the Drawer (whose
/// pour replaces the Ash Well's discount: drawer_core.dart).
int _manaCostOf(String c) {
  final spells =
      jsonDecode(File('assets/gamedata/spells.json').readAsStringSync())
          as Map<String, dynamic>;
  final id = {_bolt: 'spell_arcane_bolt', _ward: 'spell_mana_ward'}[c]!;
  final cost =
      ((spells[id] as Map<String, dynamic>)['manaCost'] as num).toInt();
  return ashWellDiscountFor('mage') ? ashWellSpellCost(cost) : cost;
}

/// The signal each control spends, and its name in a message.
const _signalOf = {
  _bolt: 'mana',
  _ward: 'mana',
  _potion: 'potions',
  _antidote: 'antidotes',
};

String _courseText(List<({int at, int? value})> course) =>
    [for (final c in course) '${c.value ?? 'none'} (step ${c.at})'].join(', ');

String _phase(FoesLook l) => l.banner
    ? 'the foes\' dice rolling ("Foes\' turn")'
    : l.acting
        ? 'a foe acting'
        : l.between
            ? 'the beat between two foes'
            : 'the foes\' turn just over';

/// The untouched plays kept for the cases that share one (the same floor,
/// the same seed, the same scene): played once in a run of the whole file.
final _untouched = <String, _Played>{};

/// Plays [scene] untouched, then with [controls] tapped all through the
/// foes' turn, and judges the two.
Future<void> _guard(
  WidgetTester tester, {
  required String name,
  required int floor,
  bool ambush = false,
  bool fast = false,
  required int minBanner,
  required int minActing,
  bool between = false,
  required List<String> controls,
  bool sheetFirst = false,
  String? untouchedAs,
  required Future<FoesPlay> Function(FoesFight fight, bool poking) scene,
}) async {
  Future<_Played> play(bool poking) async {
    final fight = await openFoesFight(tester,
        floor: floor,
        ambush: ambush,
        fast: fast,
        professionId: 'mage',
        // The bag: two potions beside the flask's, two antidotes.
        prepare: (run) => run.copyWith(potions: 2, antidotes: 2));
    final bar = _Bar(fight);
    final played = _Played(bar, await scene(fight, poking));
    if (foesPrintTrace) {
      debugPrint('$name, ${poking ? 'tapped (${bar.taps}, targets picked '
              '${bar.picks})' : 'untouched'}: '
          '${foesPicture(fight.trace)}; mana '
          '${_courseText(bar.course('mana', 0))}; potions '
          '${_courseText(bar.course('potions', 0))}; antidotes '
          '${_courseText(bar.course('antidotes', 0))}; health at the end '
          '${bar.means.last.health}');
    }
    return played;
  }

  addTearDown(() => closeFoesApp(tester));

  // Untouched: the foes' turn is really seen, each control is on screen
  // during it and the hero has what it costs.
  final kept = untouchedAs == null ? null : _untouched[untouchedAs];
  final control = kept ?? await play(false);
  if (untouchedAs != null) _untouched[untouchedAs] = control;
  final seen = control.picture;
  expect(control.play.count((l) => l.banner), greaterThanOrEqualTo(minBanner),
      reason: '$name, untouched: "Foes\' turn" was not seen for $minBanner '
          'steps: the guard would check nothing. $seen');
  expect(control.play.count((l) => l.acting), greaterThanOrEqualTo(minActing),
      reason: '$name, untouched: no foe was seen acting for $minActing '
          'steps: the guard would check nothing. $seen');
  if (between) {
    expect(control.play.count((l) => l.between && !l.acting), greaterThan(0),
        reason: '$name, untouched: the beat between two foes was not seen. '
            '$seen');
  }
  for (final c in controls) {
    expect(control.bar.shown[c] ?? 0, greaterThanOrEqualTo(20),
        reason: '$name, untouched: $c was not on the bar for 20 steps of the '
            'foes\' turn (${control.bar.shown[c] ?? 0}): the guard would '
            'check nothing of it. $seen');
  }
  // What each action costs is there all through the foes' turn: a tap that
  // did nothing was refused, not unaffordable.
  for (var i = control.from; i < control.trace.length; i++) {
    if (!control.trace[i].foesTurn) continue;
    final m = control.bar.means[i];
    if (controls.contains(_bolt) || controls.contains(_ward)) {
      expect(m.mana, greaterThanOrEqualTo(1),
          reason: '$name, untouched: no mana for a spell at step $i');
    }
    if (controls.contains(_potion)) {
      expect(m.potions, greaterThanOrEqualTo(1),
          reason: '$name, untouched: no potion at step $i');
    }
  }
  if (controls.contains(_antidote)) {
    expect(control.bar.means.last.antidotes, greaterThanOrEqualTo(1),
        reason: '$name, untouched: no antidote to drink');
  }
  if (kept == null) await closeFoesApp(tester);

  // Every control tapped at every step of the foes' turn.
  final tapped = await play(true);
  final bar = tapped.bar;
  final got = tapped.picture;
  final wrong = <String>[];
  for (final signal in const ['mana', 'potions', 'antidotes']) {
    final wanted = control.bar.course(signal, control.from);
    final had = bar.course(signal, tapped.from);
    if (_courseText(wanted.map((c) => (at: 0, value: c.value)).toList()) ==
        _courseText(had.map((c) => (at: 0, value: c.value)).toList())) {
      continue;
    }
    // The first value that is not the untouched play's.
    var k = 0;
    while (k < had.length &&
        k < wanted.length &&
        had[k].value == wanted[k].value) {
      k++;
    }
    final at = k < had.length ? had[k].at : tapped.trace.length - 1;
    final by = [
      for (final c in _signalOf.keys)
        if (_signalOf[c] == signal && bar.shown[c] != null)
          '$c tapped ${bar.taps[c] ?? 0} time(s), not greyed out for '
              '${bar.live[c] ?? 0} of its ${bar.shown[c] ?? 0} steps on the bar'
    ].join('; ');
    wrong.add('the $signal changed with ${_phase(tapped.trace[at])} (step '
        '$at): ${_courseText(had)}; untouched: ${_courseText(wanted)}. '
        '$by');
  }
  if (sheetFirst) {
    // The sheet was opened before the foes' turn: its answer is what counts.
    expect(bar.sheetSteps, greaterThan(0),
        reason: '$name: the target sheet was not up during the foes\' turn: '
            'the case checked nothing. $got');
  } else if (bar.sheetSteps > 0) {
    wrong.add('a spell\'s "Choose a target" sheet was up for ${bar.sheetSteps} '
        'step(s) of the foes\' turn (${bar.picks} target(s) picked in it)');
  }
  if (bar.means.last.health != control.bar.means.last.health) {
    wrong.add('health at the end of the watch is ${bar.means.last.health}; '
        'untouched it is ${control.bar.means.last.health}');
  }
  final wantedTurns = control.play.turns;
  final turns = tapped.play.turns;
  for (var k = 0; k < wantedTurns.length; k++) {
    if (k < turns.length && turns[k].steps >= wantedTurns[k].steps) continue;
    wrong.add('foes\' turn ${k + 1} of the watch was cut short: on for '
        '${k < turns.length ? turns[k].steps : 0} step(s) of 50 ms, '
        '${wantedTurns[k].steps} untouched');
  }
  if (wrong.isNotEmpty) {
    fail('$name: the player acted during the foes\' turn. Tapped only while '
        'the foes\' turn was on screen '
        '(${_only == null ? 'every phase' : 'phase $_only only'}): '
        '${wrong.join(' | ')}. $got');
  }

  // The board is the player's again: the same taps go through, so the taps
  // above were on the real controls and the hero could act.
  final fight = bar.fight;
  if (fast) {
    // The fast rounds are turned off first if they still play: the board is
    // the player's when they have stopped and no foe is acting.
    if (fight.look().fast) {
      await fight.tapIfReachable(find.byKey(const Key('fight_fast_pill')));
    }
    await fight.stepUntil(
        (l) => !l.fast && !l.foesTurn && !l.inAir && (l.rollEnabled || l.hand),
        'the fast rounds to stop');
  } else {
    await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
  }
  for (final c in controls) {
    final before = bar.read();
    final signal = _signalOf[c]!;
    final after = await bar.use(c);
    // The antidote cures the hero: its button leaves the bar with the
    // affliction.
    // A spell takes exactly its cost from the mana (_manaCostOf: the Ash
    // Well's 1 off only for a mage that is not the Drawer, v2.10.352); a
    // potion or the antidote takes one.
    expect(
        after.of(signal),
        c == _antidote
            ? isNull
            : before.of(signal)! - (signal == 'mana' ? _manaCostOf(c) : 1),
        reason: '$name: once the foes\' turn is over, $c is used on a tap '
            '($signal ${before.of(signal)} before, '
            '${after.of(signal) ?? 'off the bar'} after)');
  }
}

/// The cases of this file run with the foes of the move lists (the climbs
/// saved before v2.10.393); the file named `*_real_dice_test.dart` runs them
/// with the foes' own dice (the Tower's default since), in a process of its
/// own: the two modes share the app's statics.
void main() => runCases(real: false);

void runCases({required bool real}) {
  setUp(() => foesRealDice = real);
  // What a test loaded stays in these caches as futures of its own zone: the
  // next test's floor screen would wait on them for ever.
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  testWidgets(
      '1. a plain floor: no spell, no potion while the foes throw their dice',
      (tester) async {
    await _guard(
      tester,
      name: 'Plain floor, the foes\' dice as the fight begins',
      floor: foesPlainFloor,
      minBanner: 20,
      minActing: 0,
      // Two foes: the Bolt asks for its target.
      controls: const [_potion, _bolt],
      scene: (fight, poking) async {
        await fight.watchFoesTurn(poking: poking);
        return FoesPlay(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      '2. a plain floor: no spell, no potion, no antidote while the foes act '
      'one by one, nor while they throw the next round\'s dice',
      (tester) async {
    await _guard(
      tester,
      name: 'Plain floor, after Confirm (the foes act, then throw again)',
      floor: foesPlainFloor,
      minBanner: 20,
      minActing: 20,
      between: true,
      untouchedAs: 'after Confirm',
      // The second foe poisons the hero: the antidote comes on the bar as
      // it acts. With their own dice the poison comes on a Skill face, at
      // the foe's odds: no seed in 24 gave it in the round watched, so the
      // antidote is judged by the move-list run alone.
      controls:
          real ? const [_potion, _bolt] : const [_potion, _antidote, _bolt],
      scene: (fight, poking) async {
        // Round 1 is played untouched: its throw is case 1's.
        await fight.playHand();
        final from = fight.trace.length;
        await fight.watchFoesTurn(poking: poking);
        return FoesPlay(fight, from);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      '3. an ambush floor: no spell, no potion while the foes strike first',
      (tester) async {
    await _guard(
      tester,
      name: 'Ambush floor, the foes before the first hand',
      floor: foesAmbushFloor,
      ambush: true,
      minBanner: 20,
      minActing: 20,
      // One foe: the Bolt is cast on the tap.
      controls: const [_potion, _bolt],
      scene: (fight, poking) async {
        await fight.watchFoesTurn(poking: poking);
        return FoesPlay(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets('4. fast rounds: no spell is cast during the foes\' turn',
      (tester) async {
    await _guard(
      tester,
      name: 'Plain floor, fast rounds on',
      floor: foesPlainFloor,
      fast: true,
      minBanner: 20,
      minActing: 5,
      controls: const [_bolt],
      scene: (fight, poking) async {
        // The first throw, then the round the fast rounds play before the
        // mage's health stops them: the foes act and throw again.
        await fight.watchFoesTurn(poking: poking, stopAtHand: false, turns: 2);
        return FoesPlay(fight, 0);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));

  testWidgets(
      '5. a target asked before the foes\' turn and picked during it: the '
      'spell is not cast', (tester) async {
    await _guard(
      tester,
      name: 'Plain floor, the Bolt\'s target sheet opened as the hand is '
          'played, answered during the foes\' turn',
      floor: foesPlainFloor,
      minBanner: 20,
      minActing: 20,
      between: true,
      sheetFirst: true,
      // Untouched, this is case 2's play.
      untouchedAs: 'after Confirm',
      controls: const [_bolt],
      scene: (fight, poking) async {
        await fight.playHand();
        final from = fight.trace.length;
        if (poking) {
          // The hand is being played, no foe has moved yet: the Bolt asks
          // for its target (two foes) and the sheet stays up.
          // The spells sit behind one button: open the list, pick the Bolt.
          final spells = find.descendant(
              of: find.byKey(const Key('spells_button')),
              matching: find.byType(InkWell));
          final bolt = find.byKey(const Key('spell_row_spell_arcane_bolt'));
          final sheet = find.textContaining('Choose a target');
          expect(fight.look().foesTurn, isFalse);
          await fight.tapIfReachable(spells);
          for (var i = 0; i < 6 && bolt.evaluate().isEmpty; i++) {
            await fight.step();
          }
          await fight.tapIfReachable(bolt);
          for (var i = 0; i < 12 && sheet.evaluate().isEmpty; i++) {
            await fight.step();
          }
          expect(sheet.evaluate().isNotEmpty && !fight.look().foesTurn, isTrue,
              reason: 'the Bolt\'s target sheet did not open while the hand '
                  'was played, before the foes\' turn. If spells are now '
                  'refused there too, this case has nothing left to check: '
                  'open the sheet at another moment of the player\'s, or '
                  'drop the case. ${foesPicture(fight.trace, from)}');
        }
        await fight.watchFoesTurn(poking: poking);
        return FoesPlay(fight, from);
      },
    );
  }, timeout: const Timeout(Duration(minutes: 3)));
}
