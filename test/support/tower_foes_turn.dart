// The watch of a Tower fight's foes' turn, shared by QA's guards
// (qa_tower_foes_turn_roll_test.dart, qa_tower_foes_turn_actions_test.dart).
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
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart'
    show FightFoePlate;
import 'package:narrative_data_app/widgets/die_3d.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';

import 'fight_page_driver.dart'
    show FightPageDriver, SceneFightPage, SwipeFightPage;
import 'fonts.dart';
import 'mocks.dart';
import 'pump.dart';
import 'tower_data.dart';

/// One step of the watch.
const foesStep = Duration(milliseconds: 50);

/// The run's seed: floor 2 is an ambush (one foe), floor 4 a plain fight of
/// two foes, so the beat between two foes is seen.
const foesRunSeed = 9;
const foesAmbushFloor = 2;
const foesPlainFloor = 4;

/// The seed of the fights' dice.
const foesFightSeed = 7;

/// How long the board must stay the player's, untouched, after the foes'
/// turn for the watch to end (1 s): no roll was left waiting by a tap.
const foesQuietSteps = 20;

/// QA_REAL_DICE=1 plays the foes with their own dice (v2.10.393, the Tower's
/// default for a new climb); otherwise the cases stand on the move lists.
bool foesRealDice = Platform.environment['QA_REAL_DICE'] == '1';

/// The seed of the fights' random when the foes throw their own dice: the
/// dice are drawn from it as well, and seed 7's throws did not give most of
/// the cases the blows they need (a case that needs another names its own).
const foesRealSeed = 1;

/// With the foes' own dice, every foe throws this die (Attack and Skill
/// faces only: each throw is a blow, a plain one or one of its special
/// moves), so the cases that need "both foes strike" and scripted moves
/// stand as they were; QA_FOES_NATURAL_DICE=1 leaves each foe its own die.
const foesRealDieId = 'stone_die';
final foesNaturalDice = Platform.environment['QA_FOES_NATURAL_DICE'] == '1';

/// The saved settings of a watched fight: with the foes' own dice, each
/// foe's record names [foesRealDieId] (unless [foesNaturalDice]).
Map<String, Object> _withFoeDie(Map<String, Object> prefs) {
  if (!foesRealDice || foesNaturalDice) return prefs;
  final raw = prefs['gamedb_enemies'];
  if (raw is! String) return prefs;
  final rows = jsonDecode(raw) as Map<String, dynamic>;
  return {
    ...prefs,
    'gamedb_enemies': jsonEncode({
      for (final e in rows.entries)
        e.key: {...(e.value as Map<String, dynamic>), 'dieId': foesRealDieId},
    }),
  };
}

/// QA_FOES_TRACE=1 prints every run's picture, step by step.
final foesPrintTrace = Platform.environment['QA_FOES_TRACE'] == '1';

/// What the screen shows at one step.
class FoesLook {
  const FoesLook({
    required this.banner,
    required this.acting,
    required this.between,
    required this.inAir,
    required this.faced,
    required this.decision,
    required this.roll,
    required this.rollEnabled,
    this.actor,
  });

  /// "Foes' turn" over the board, a foe's blow being played, the beat
  /// between two foes.
  final bool banner, acting, between;

  /// The player's dice in the air, showing a face, Reroll and Confirm up.
  final bool inAir, faced, decision;

  /// The Roll button on screen, and taking a tap.
  final bool roll, rollEnabled;

  /// The foe whose blow is being played (its die's key), if one is.
  final String? actor;

  bool get foesTurn => banner || acting || between;
  bool get hand => inAir || faced || decision;

  @override
  String toString() =>
      '${banner ? 'B' : '.'}${acting ? 'A' : '.'}'
      '${between ? 'D' : '.'} ${inAir ? 'r' : '.'}${faced ? 'f' : '.'}'
      '${decision ? 'c' : '.'} ${roll ? (rollEnabled ? 'R' : 'x') : '.'}';
}

/// A fight on screen, watched step by step.
class FoesFight {
  FoesFight(this.tester);
  final WidgetTester tester;
  final trace = <FoesLook>[];
  int rollTaps = 0, dieTaps = 0;

  /// Called at every step, after the screen is read (what a guard notes of
  /// its own), and the taps made in place of [poke] when set.
  void Function(FoesLook now)? onStep;
  Future<void> Function(FoesLook now)? pokeWith;

  static bool keyed(Widget w, String prefix) => switch (w.key) {
    ValueKey<String>(:final value) => value.startsWith(prefix),
    _ => false,
  };

  Finder button<T extends ButtonStyleButton>(IconData icon) => find.ancestor(
    of: find.byIcon(icon),
    matching: find.byWidgetPredicate((w) => w is T),
  );

  /// The page's hands (support/fight_page_driver.dart).
  FightPageDriver get page => FightPageDriver.of(tester);

  Finder get rollButton => page is SwipeFightPage
      ? find.byKey(const Key('colossus_roll'))
      : button<ElevatedButton>(Icons.casino);
  Finder get confirmButton => button<ElevatedButton>(Icons.check);
  Finder get rerollButton => page is SwipeFightPage
      ? find.byKey(const Key('colossus_reroll'))
      : button<OutlinedButton>(Icons.refresh);

  /// Whether the control found takes a tap (not greyed out), whatever lies
  /// over it.
  static bool enabled(Finder control) => control.evaluate().any(
    (e) => switch (e.widget) {
      ButtonStyleButton(:final enabled) => enabled,
      InkWell(:final onTap) => onTap != null,
      GestureDetector(:final onTap) => onTap != null,
      _ => false,
    },
  );

  /// Confirm, as the page has it.
  Future<void> confirm() async {
    expect(page.canConfirm, isTrue, reason: 'Confirm does not take a press');
    await page.confirm();
  }

  Finder get dieTiles => find.byWidgetPredicate((w) => keyed(w, 'die_tile_'));

  /// On a page where the foes' dice are not laid out: "Foes' turn" is said,
  /// nobody throws or strikes, and a foe has struck since the turn began.
  bool _betweenFoes() {
    bool up(String prefix) =>
        find.byWidgetPredicate((w) => keyed(w, prefix)).evaluate().isNotEmpty;
    if (!up('simple_foe_turn') ||
        up('foe_die_acting_') ||
        up('colossus_foe_tap')) {
      return false;
    }
    for (final l in trace.reversed) {
      if (l.acting) return true;
      if (!l.foesTurn) return false;
    }
    return false;
  }

  FoesLook look() {
    final dice = [
      for (final e in find.byType(Die3D).evaluate())
        if (keyed(e.widget, 'die_cube_')) e.widget as Die3D,
    ];
    final roll = rollButton.evaluate();
    final swipe = page is SwipeFightPage;
    // Neither lays the foes' dice out: the throw has its own tap layer.
    final scene = swipe || page is SceneFightPage;
    final acting = find
        .byWidgetPredicate((w) => keyed(w, 'foe_die_acting_'))
        .evaluate()
        .firstOrNull;
    final actor = (acting?.widget.key as ValueKey<String>?)?.value;
    return FoesLook(
      banner: find
          .byKey(Key(scene ? 'colossus_foe_tap' : 'foe_turn_banner'))
          .evaluate()
          .isNotEmpty,
      acting: actor != null,
      actor: actor,
      between: scene
          ? _betweenFoes()
          : find
                .byType(FoeDieChip)
                .evaluate()
                .any((e) => (e.widget as FoeDieChip).done),
      inAir: dice.any((d) => d.rolling),
      faced: dice.any((d) => !d.rolling && !d.dim),
      // A page without words keeps Reroll's sign up, greyed, as the die
      // tumbles: the choice is there once it takes a press.
      decision: scene
          ? page.canConfirm || enabled(rerollButton)
          : confirmButton.evaluate().isNotEmpty ||
                rerollButton.evaluate().isNotEmpty,
      roll: roll.isNotEmpty,
      rollEnabled: enabled(rollButton),
    );
  }

  /// Whether a tap at the middle of [target] reaches it: nothing opaque
  /// lies over it (the foes' tray, the tap-skip layer, a sheet) and nothing
  /// absorbs it.
  bool reachable(Finder target) {
    final box = tester.renderObject(target);
    if (box is! RenderBox || !box.attached) return false;
    final at = box.localToGlobal(box.size.center(Offset.zero));
    return tester.hitTestOnBinding(at).path.any((e) => e.target == box);
  }

  Future<bool> tapIfReachable(Finder target) async {
    if (target.evaluate().isEmpty || !reachable(target.first)) return false;
    await tester.tap(target.first, warnIfMissed: false);
    return true;
  }

  /// The player's taps: Roll, and each of their dice on the board.
  Future<void> poke() async {
    if (await tapIfReachable(rollButton)) rollTaps++;
    final dice = dieTiles.evaluate().length;
    for (var i = 0; i < dice; i++) {
      if (await tapIfReachable(dieTiles.at(i))) dieTaps++;
    }
  }

  /// One step: the screen is read, tapped when [poking] and the foes' turn
  /// is on, then 50 ms go by. Returns what was read.
  Future<FoesLook> step({bool poking = false}) async {
    final now = look();
    trace.add(now);
    onStep?.call(now);
    if (poking && now.foesTurn) {
      await (pokeWith == null ? poke() : pokeWith!(now));
    }
    await tester.pump(foesStep);
    return now;
  }

  /// Steps until the foes' turn has been seen and the board has then been
  /// quiet for [foesQuietSteps], or (with [stopAtHand]) a hand has begun.
  Future<void> watchFoesTurn({
    required bool poking,
    bool stopAtHand = true,
    int turns = 1,
  }) async {
    var seen = 0, quiet = 0;
    var on = false;
    for (var i = 0; i < 600; i++) {
      final now = await step(poking: poking);
      if (now.hand && stopAtHand) return;
      if (now.foesTurn) {
        if (!on) seen++;
        quiet = 0;
      } else if (seen >= turns && ++quiet >= foesQuietSteps) {
        return;
      }
      on = now.foesTurn;
    }
    fail('the foes\' turn never ended in 30 s. ${foesPicture(trace)}');
  }

  /// Steps until [test] is true of the screen.
  Future<void> stepUntil(bool Function(FoesLook) test, String what) async {
    for (var i = 0; i < 200; i++) {
      if (test(look())) return;
      await step();
    }
    fail('$what: not in 10 s. ${foesPicture(trace)}');
  }

  /// A hand rolled by the player once the board is theirs, then confirmed.
  Future<void> playHand() async {
    await stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
    await tester.tap(rollButton.first);
    await stepUntil((l) => l.decision, 'Reroll and Confirm');
    await confirm();
    // The hand is played: its faces leave the board.
    await stepUntil((l) => !l.hand, 'the hand to be played');
  }
}

/// A trace as runs of the same picture ("step: picture xsteps").
String foesPicture(List<FoesLook> trace, [int from = 0]) {
  final out = StringBuffer(
    'Picture (B foes\' banner, A a foe acting, D between two foes; '
    'r dice in the air, f a face, c Reroll/Confirm; R Roll, x Roll off):',
  );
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
class FoesPlay {
  FoesPlay(this.fight, this.from);
  final FoesFight fight;
  final int from;
  List<FoesLook> get watched => fight.trace.sublist(from);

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

  /// Each foe's blow watched: whose, and how many steps it was on screen.
  List<({String foe, int steps})> get blows {
    final out = <({String foe, int steps})>[];
    String? last;
    for (final l in watched) {
      if (l.actor case final foe?) {
        if (foe == last) {
          out.add((foe: foe, steps: out.removeLast().steps + 1));
        } else {
          out.add((foe: foe, steps: 1));
        }
      }
      last = l.actor;
    }
    return out;
  }

  int count(bool Function(FoesLook) test) => watched.where(test).length;
}

/// How long a foe's blow stays on screen when taps hurry the turn (2.10.460,
/// the user's "tapping makes waiting short"): 0.6 s, long enough to read.
const foesBlowSteps = 12;

/// What the taps of [tapped] took from the foes' turn of [control], in words;
/// empty when nothing. Since 2.10.460 a tap may shorten the turn: its glows
/// and pauses go, never a blow. The same foes strike, in the same order, and
/// each blow stays for [foesBlowSteps] (or as long as untouched, if that is
/// less).
List<String> foesBlowsLost(FoesPlay control, FoesPlay tapped) {
  final wanted = control.blows, had = tapped.blows;
  String names(List<({String foe, int steps})> l) =>
      '[${l.map((b) => '${b.foe} x${b.steps}').join(', ')}]';
  if (wanted.map((b) => b.foe).join(',') != had.map((b) => b.foe).join(',')) {
    return [
      'the foes\' blows shown are not those of the untouched turn: '
          '${names(had)}, untouched ${names(wanted)}',
    ];
  }
  return [
    for (var k = 0; k < wanted.length; k++)
      if (had[k].steps < min(foesBlowSteps, wanted[k].steps))
        'blow ${k + 1} (${had[k].foe}) was on screen for ${had[k].steps} '
            'step(s) of 50 ms, too short to read: ${names(had)}, untouched '
            '${names(wanted)}',
  ];
}

/// Opens [floor]'s fight of the seeded run through the real app (menu, the
/// Tower, the floor, Enter Battle while there is one) and returns as the
/// fight begins.
///
/// [fightSeed] is the seed of the fight's random (the foes' own dice play from
/// it as well, so a case that needs a given throw names its seed;
/// QA_FOES_SEED=n overrides it, to look for one).
///
/// [professionId] is the hero's calling, [prepare] changes the run before it
/// is saved (the bag, the spells), [foes] is how many foes the floor must
/// hold and [extraPrefs] are saved settings on top of the watch's own.
Future<FoesFight> openFoesFight(
  WidgetTester tester, {
  required int floor,
  required bool ambush,
  String professionId = 'warrior',
  TowerRun Function(TowerRun run)? prepare,
  int? foes,
  Map<String, Object> extraPrefs = const {},
  int? fightSeed,
}) async {
  mockTts();
  final data = towerDataFromAssets();
  final started =
      towerStart(
        seed: foesRunSeed,
        raceId: 'human',
        professionId: professionId,
        data: data,
        // No floor event between the floor's screen and its fight.
        events: 0,
        // The floors' sky these cases were written on (rules 18 deals the
        // sky in spells; nothing else differs).
        rules: 17,
      )
      // The foes' turns as the move lists roll them: the cases script the
      // foes' moves (gamedb_enemies) and stand on the seeded rolls, which
      // the foes' own dice (live since v2.10.393, foe_real_dice.dart)
      // would draw differently. The climb's saved flag, as an older climb
      // keeps it.
      .copyWith(floor: floor, foeRealDice: foesRealDice);
  final run = prepare == null ? started : prepare(started);
  final plan = towerFloorOf(run, data);
  // What the case stands on: the floor's kind, the foes' dice, no automatic
  // first roll (a roll that began by itself would read as the player's).
  expect(plan.ambush, ambush, reason: 'floor $floor: ambush');
  expect(plan.kind, TowerFloorKind.fight);
  expect(plan.enemyIds.length, foes ?? (ambush ? 1 : 2));
  expect(run.autoFirstRoll, isFalse);
  final foeRows = jsonDecode(
    File('assets/gamedata/enemies.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  SharedPreferences.setMockInitialValues(
    _withFoeDie({
      towerRunPrefsKey: jsonEncode(run.toJson()),
      'tutorial_enabled': false,
      'tower_auto_first_roll': false,
      // The normal dice speed: the foes' throw lasts about 2 s, each foe's
      // blow about 1.5 s.
      'combat_dice_speed': 'normal',
      // No foe falls in the rounds watched.
      'gamedb_enemies': jsonEncode({
        for (final e in foeRows.entries)
          e.key: {...(e.value as Map<String, dynamic>), 'maxHealth': 400},
      }),
      ...extraPrefs,
    }),
  );
  usePhone(tester, const Size(412, 860));
  // The test font is far wider: a health of three figures leaves its line.
  await tester.runAsync(loadAppFonts);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: [
        fightRandomProvider.overrideWithValue(
          () => Random(
            int.tryParse(Platform.environment['QA_FOES_SEED'] ?? '') ??
                fightSeed ??
                foesFightSeed,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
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
  final fightButton = find.byWidgetPredicate(
    (w) => switch (w.key) {
      ValueKey<String>(:final value) =>
        value == 'tower_fight' ||
            (value.startsWith('tower_fight_') &&
                !value.startsWith('tower_fight_faces_')),
      _ => false,
    },
  );
  // The way in opens the page before the fight, or since v2.10.522 the fight
  // itself: then every 50 ms counts from its first frame, so the tap is not
  // followed by a long wait.
  bool begun() =>
      find.byType(FightFoePlate).evaluate().isNotEmpty ||
      find.byKey(const Key('foe_dice_tray')).evaluate().isNotEmpty ||
      find.byKey(const Key('roll_dice_button')).evaluate().isNotEmpty ||
      find
          .ancestor(
            of: find.byIcon(Icons.casino),
            matching: find.byWidgetPredicate((w) => w is ElevatedButton),
          )
          .evaluate()
          .isNotEmpty ||
      find
          .byWidgetPredicate((w) => FoesFight.keyed(w, 'colossus_'))
          .evaluate()
          .isNotEmpty;
  for (var i = 0; i < 200 && enter.evaluate().isEmpty && !begun(); i++) {
    if (fightButton.evaluate().isNotEmpty && i % 20 == 0) {
      await tester.ensureVisible(fightButton.first);
      await tester.pump();
      await tester.tap(fightButton.first);
    }
    await settleRounds(tester, rounds: 1, realMs: 40);
  }
  if (begun()) return FoesFight(tester);
  expect(
    enter,
    findsOneWidget,
    reason:
        'the fight\'s first screen did not open. On screen: ${[for (final e in find.byType(Text).evaluate())
          if ((e.widget as Text).data case final String t when t.isNotEmpty) t].take(40).join(' | ')}',
  );
  await tester.ensureVisible(enter);
  await tester.pump();
  // The fight begins on this tap: every 50 ms from here is watched.
  await tester.tap(enter);
  await tester.pump();
  return FoesFight(tester);
}

/// Leaves the app (its timers end) before the same case is opened again.
Future<void> closeFoesApp(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 5));
}

/// Plays [scene] untouched, then tapped, and judges the two.
Future<void> guardFoesTurnRoll(
  WidgetTester tester, {
  required String name,
  required int floor,
  bool ambush = false,
  required int minBanner,
  required int minActing,
  bool between = false,
  required Future<FoesPlay> Function(FoesFight fight, bool poking) scene,
}) async {
  Future<FoesPlay> play(bool poking) async {
    final fight = await openFoesFight(tester, floor: floor, ambush: ambush);
    final played = await scene(fight, poking);
    if (foesPrintTrace) {
      debugPrint(
        '$name, ${poking ? 'tapped' : 'untouched'} '
        '(Roll taps ${fight.rollTaps}, dice taps ${fight.dieTaps}): '
        '${foesPicture(fight.trace)}',
      );
    }
    return played;
  }

  // The app is left whatever the verdict: a fight left open by a failure
  // kept the next case's from opening.
  addTearDown(() => closeFoesApp(tester));

  // Untouched: the foes' turn is really seen, for long enough, and the
  // board is then the player's (a roll by itself would spoil the reading).
  final control = await play(false);
  final seen = foesPicture(control.fight.trace, control.from);
  expect(
    control.count((l) => l.banner),
    greaterThanOrEqualTo(minBanner),
    reason:
        '$name, untouched: "Foes\' turn" was not seen for $minBanner '
        'steps: the guard would check nothing. $seen',
  );
  expect(
    control.count((l) => l.acting),
    greaterThanOrEqualTo(minActing),
    reason:
        '$name, untouched: no foe was seen acting for $minActing '
        'steps: the guard would check nothing. $seen',
  );
  if (between) {
    expect(
      control.count((l) => l.between && !l.acting),
      greaterThan(0),
      reason:
          '$name, untouched: the beat between two foes was not seen. '
          '$seen',
    );
  }
  expect(
    control.count((l) => l.foesTurn && l.hand),
    0,
    reason:
        '$name, untouched: the player\'s dice and the foes\' turn '
        'are on screen together: the signs no longer tell them apart. '
        '$seen',
  );
  expect(
    control.count((l) => l.hand),
    0,
    reason: '$name, untouched: a hand began by itself. $seen',
  );
  await closeFoesApp(tester);

  // Tapped at every step of the foes' turn.
  final tapped = await play(true);
  final trace = tapped.fight.trace;
  final got = foesPicture(trace, tapped.from);
  final wanted = control.turns;
  final turns = tapped.turns;
  String lasted(int k) =>
      'the foes\' turn was on for '
      '${k < turns.length ? turns[k].steps : 0} step(s) of 50 ms; untouched '
      'it lasts ${k < wanted.length ? wanted[k].steps : 0}';
  // Both on screen at once: the dice thrown under the foes' turn.
  final both = trace.indexWhere((l) => l.foesTurn && l.hand, tapped.from);
  // A hand begun by a tap made during the foes' turn.
  final hand = trace.indexWhere((l) => l.hand, tapped.from);
  if (hand >= 0) {
    final k = turns.lastIndexWhere((t) => t.at < hand);
    fail(
      '$name: the player rolled during the foes\' turn. Tapped only '
      'while the foes\' turn was on screen (Roll ${tapped.fight.rollTaps} '
      'time(s), their dice ${tapped.fight.dieTaps}), the player\'s dice '
      'were ${trace[hand].inAir ? 'in the air' : 'showing a face'} at step '
      '$hand${trace[hand].foesTurn ? ', the foes\' turn still on' : ''}; '
      '${lasted(max(k, 0))}. $got',
    );
  }
  expect(
    both,
    -1,
    reason:
        '$name: the player\'s dice are in the air or showing a face '
        'while the foes\' turn is on screen (step $both). $got',
  );
  // The taps may hurry the foes' turn (2.10.460), never take a blow from it.
  expect(
    foesBlowsLost(control, tapped),
    isEmpty,
    reason:
        '$name: Roll tapped ${tapped.fight.rollTaps} time(s), the dice '
        '${tapped.fight.dieTaps}. $got',
  );
  // The board is the player's again: Roll is found and rolls, so the taps
  // above were on the real button.
  final fight = tapped.fight;
  await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
  // A press just after a tap that hurried the turn is ignored (450 ms,
  // towerTapGuard): this one is a new press.
  await tester.pump(const Duration(milliseconds: 500));
  await tester.tap(fight.rollButton.first);
  await tester.pump(foesStep);
  expect(
    fight.look().hand,
    isTrue,
    reason: '$name: once the foes\' turn is over, Roll rolls',
  );
}
