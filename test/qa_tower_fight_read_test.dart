// QA guard for the user's feedback note 15 of 6 December 2026: in a Tower
// fight the red arrow from a foe to the hero showed during the player's turn.
// The user's answer: no arrows at all, "show what will happen on the enemy
// die or health bar". Built by UX in v2.10.222: both arrows are gone from the
// Tower fight (the foe-to-hero line and the picked die's aim line) and the
// health bars carry the read: the blow read on the hero, the picked die's
// blow on the foe it is aimed at, and poison, stun and weaken. What this
// guard first found (issue 1483) was fixed in v2.10.225, and the rules below
// are that version's.
//
// Real Tower fights are opened through the real app from a saved, seeded run
// (support/tower_foes_turn.dart) and read 50 ms at a time, on public widgets,
// keys and texts only:
//
// - an arrow is a `FightAimLine`, its drawn line (`fight_aim_line`) or any
//   widget whose key begins with `tower_threat_`;
// - a figure's plate is `party_slot_<id>` or `enemy_slot_<key>`; its bar is
//   the `InkHpBar` inside, and the loss it announces is the text "-N" beside
//   the bar, whose pale end (`hp_pending`) is the same N;
// - what the party reads of a foe's blow is what its die shows
//   (FoeDieChip.view, and its words under the foe's bar, "Strike −4"); the
//   eye (`tower_eye_<foe>`, InkEyeMark.tier) is the read without the Tower's
//   early floors' dice read;
// - poison is the bar's green fill and its hatched next tick
//   (`hp_poison_tick`), a stun its ice-blue fill or its ice rails (`hp_stun`,
//   which show on a green bar too), a weakening its grey stripes
//   (`hp_weaken`).
//
// What the fight is made of comes from saved settings only: the hero's
// Perception (the race's bonus, `gamedb_races`), the foes' health, guile,
// blow and moves (`gamedb_enemies`), what the hero's techniques inflict
// (`gamedb_skills`), the dice speed.
//
// The rules:
// 1. No arrow at any step of a Tower fight. The story's fight still draws
//    the picked die's line: the same finder sees it there.
// 2. The hero's bar follows the foes' dice: it says "-N" exactly when a die
//    shows the number of a blow that falls on the hero this round, never
//    more than the dice show. Since 2.10.518 (the user, 26 December 2026:
//    "when the page says a foe will attack, it says how much") every die is
//    told in full whatever the party's Perception, on every floor, unless
//    the screen says why it is hidden: an ambush's opening round, always;
//    fog, under a Perception 5 over the foe's guile; a Dark floor, under 8
//    (towerMovesAlwaysTold). There the dice and the bar say nothing. Before,
//    the read was the Perception
//    over the foe's guile plus the floor's dice read. N is the sum of the dice's numbers and the health the
//    blows take. A wind-up being charged, a guard, a stunned foe's blow and
//    a blow that has landed are not on the bar. The Tower's party is the
//    hero alone: no foe aims elsewhere.
// 3. Once the player's dice are down, the foe their striking die is aimed at
//    wears "-N" (picked or not, kept or not), N being what Confirm takes;
//    another target moves it; a face that strikes nobody shows none.
// 4. Poison, stun and weaken show on the bar of whoever carries them for as
//    long as they last, and not otherwise, a stun on a poisoned bar too. The
//    witness is the hero's sheet and each foe's, read each time the board is
//    the player's; a foe's stun is its die's "zz", the hero's the turn it
//    costs.
// 5. With Core's armour meter on (combat/armour_meter.dart, off by default;
//    turned on here as the player's "try" setting does, armourMeterOverride
//    and `armour_meter_try`), "-N" is the health that gets past the armour's
//    flat cut and the meter's soak, blow after blow (the second blow meets
//    the meter the first left): no number, never "-0", when the meter takes
//    it all. The armour chip under the bar (`armour_chip_<id>`,
//    InkArmourChip) is the meter and what the read blows will leave of it.
//    Each blow is checked against armourMeterFlatCut and armourMeterSoak and
//    against the hero's health and the chip before and after it.
//    With the player's dice down, a die whose heal (or mana) fills the
//    meter is in the bar's number before Confirm, as a Defend die's block is
//    (v2.10.245): the preview says what Confirm will do.
// No frame of a fight may raise an error (the foes' throw at a full read did
// on every frame until v2.10.225).
//
// The hero's blows are picked where the dice land them in full: a warrior's
// Perception blocks half a blow now and then, a critical hit takes more than
// the bar said (seen: "-5" said, 13 taken), and neither can be read ahead.
//
// A stunned foe's lost turn does not bring its blow back on the bar (#1483,
// fixed in v2.10.228): the wind-up case holds its third round to the end.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/armour_meter.dart';
import 'package:narrative_data_app/combat/combat_engine.dart'
    show EnemyIntent, MoveCategory, TelegraphTier;
import 'package:narrative_data_app/data/tower/tower_gentle_start.dart'
    show towerFoeDiceReadOf;
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart' show TowerRun;
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_armour_chip.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_fight_marks.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_block.dart';
import 'package:narrative_data_app/widgets/fight_board.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';
import 'package:narrative_data_app/widgets/foe_die.dart';

import 'skill_fight_harness.dart' as story;
import 'support/pump.dart';
import 'support/todays_fight_page.dart';
import 'support/tower_foes_turn.dart';

/// QA_READ_TRACE=1 prints every fight's reading, step by step.
final _printTrace = Platform.environment['QA_READ_TRACE'] == '1';

/// The Tower's hero in the fight, and the plain floor's two foes.
const _hero = 'player';
const _foeA = 'enemy_0';
const _foeB = 'enemy_1';

/// A plain floor of two foes above floor 20 (the same run): no dice read.
const _lateFloor = 22;

/// A floor of two foes the run fights in the Dark, from rules 29.
const _darkFloor = 14;

/// The loss beside a bar: "-N" (either minus sign: the glyph is not the
/// rule).
final _figureText = RegExp(r'^[−-](\d+)$');

/// A foe's die's words at a full read: its move and its number.
final _dieText = RegExp(r'^\D+ [−-](\d+)$');

String? _keyOf(Widget w) => switch (w.key) {
  ValueKey<String>(:final value) => value,
  _ => null,
};

/// What makes an arrow: the widget, its drawn line, or the threat's key.
String? _arrowOf(Widget w) {
  final key = _keyOf(w);
  if (w is FightAimLine) return 'FightAimLine${key == null ? '' : ' ($key)'}';
  if (key == 'fight_aim_line') return 'fight_aim_line';
  if (key != null && key.startsWith('tower_threat_')) return key;
  return null;
}

/// One figure's bar at one step.
class _Bar {
  _Bar(this.bar, this.figures, this.keys, this.fill, this.texts);
  final InkHpBar bar;

  /// The losses written beside the bar (one at most).
  final List<int> figures;
  final Set<String> keys;
  final Color? fill;
  final List<String> texts;

  int get hp => bar.current;
  int? get figure => figures.isEmpty ? null : figures.first;
  bool get pale => keys.contains('hp_pending');
  bool get poison => fill == inkPoison;
  bool get tick => keys.contains('hp_poison_tick');

  /// A stun's sign: the ice-blue fill, or the ice rails (`hp_stun`, which
  /// show on a bar poison has turned green too).
  bool get stun => fill == inkIce || keys.contains('hp_stun');
  bool get stripes => keys.contains('hp_weaken');

  /// The number a foe's die says under its bar ("Strike −4"), if any.
  int? get dieSays {
    for (final t in texts) {
      final m = _dieText.firstMatch(t);
      if (m != null) return int.parse(m.group(1)!);
    }
    return null;
  }

  /// The signs as letters: P poison, S stun, W weaken.
  String get signs =>
      '${poison ? 'P' : ''}${stun ? 'S' : ''}'
      '${stripes ? 'W' : ''}';

  @override
  String toString() =>
      '$hp${figure == null ? '' : ' −$figure'}'
      '${pale ? '~' : ''}${signs.isEmpty ? '' : ' $signs'}'
      '${tick ? '\'' : ''}';
}

/// The fight's reading at one step.
class _Read {
  _Read(this.look);
  final FoesLook look;
  final bars = <String, _Bar>{};
  final chips = <String, FoeDieChip>{};
  final eyes = <String, TelegraphTier>{};
  final arrows = <String>[];

  /// The hero's armour chip under the bar (`armour_chip_<id>`): the meter,
  /// and what the read blows will leave of it.
  InkArmourChip? armour;

  /// The player's die: its face's words, picked (gold frame), kept (the
  /// kept row).
  var die = <String>[];
  var picked = false, kept = false;

  _Bar? get hero => bars[_hero];
  bool acting(String foe) => chips[foe]?.acting ?? false;
  bool get anyActing => chips.values.any((c) => c.acting);

  @override
  String toString() {
    String chip(FoeDieChip c) {
      final face = foeLandedFaceOf(c.view);
      return '${c.view.tier.name[0]}:${face?.category?.name ?? '?'}'
          '${face?.damage == null ? '' : ' ${face!.damage}'}'
          '${c.acting ? ' A' : ''}${c.done ? ' D' : ''}'
          '${c.view.stunned ? ' zz' : ''}${c.view.locked ? ' L' : ''}';
    }

    return '$look | ${[for (final e in bars.entries) '${e.key}: ${e.value}'].join(', ')} | ${[for (final e in chips.entries) '${eyes[e.key]?.name[0] ?? '-'}/${chip(e.value)}'].join(', ')} | die ${die.join(' ')}${picked ? ' picked' : ''}'
        '${kept ? ' kept' : ''}'
        '${armour == null ? '' : ' | armour ${armour!.value}${armour!.after == null || armour!.after == armour!.value ? '' : ' » ${armour!.after}'}'}'
        '${arrows.isEmpty ? '' : ' ARROWS $arrows'}';
  }
}

/// The bar inside [slot] and what is written and keyed around it.
_Bar? _barIn(Element slot) {
  InkHpBar? bar;
  Color? fill;
  final figures = <int>[];
  final keys = <String>{};
  final texts = <String>[];
  void visit(Element e, bool inBar) {
    final w = e.widget;
    if (w is InkHpBar) {
      bar = w;
      inBar = true;
    }
    final key = _keyOf(w);
    if (key != null) keys.add(key);
    if (inBar && w is AnimatedContainer) {
      final d = w.decoration;
      if (d is BoxDecoration && d.gradient is LinearGradient) {
        fill = (d.gradient! as LinearGradient).colors.last;
      }
    }
    if (w is Text && w.data != null) {
      texts.add(w.data!);
      final m = _figureText.firstMatch(w.data!);
      if (m != null) figures.add(int.parse(m.group(1)!));
    }
    e.visitChildren((c) => visit(c, inBar));
  }

  visit(slot, false);
  return bar == null ? null : _Bar(bar!, figures, keys, fill, texts);
}

_Read _read(WidgetTester tester, FoesLook look) {
  final out = _Read(look);
  for (final e in tester.allElements) {
    final w = e.widget;
    final arrow = _arrowOf(w);
    if (arrow != null) out.arrows.add(arrow);
    if (w is FoeDieChip) out.chips[w.view.enemyKey] = w;
    final key = _keyOf(w);
    if (key == null) continue;
    if (key.startsWith('party_slot_') || key.startsWith('enemy_slot_')) {
      final bar = _barIn(e);
      if (bar != null) out.bars[key.substring(key.indexOf('slot_') + 5)] = bar;
    } else if (key.startsWith('tower_eye_') && w is InkEyeMark) {
      out.eyes[key.substring('tower_eye_'.length)] = w.tier;
    } else if (key == 'armour_chip_$_hero' && w is InkArmourChip) {
      out.armour = w;
    } else if (key == 'die_picked_$_hero') {
      out.picked = true;
    } else if (key == 'kept_die_$_hero') {
      out.kept = true;
    } else if (key == 'die_tile_$_hero') {
      out.die = [
        for (final t
            in find
                .descendant(of: find.byWidget(w), matching: find.byType(Text))
                .evaluate())
          if ((t.widget as Text).data case final String s when s.isNotEmpty) s,
      ];
    }
  }
  return out;
}

/// A Tower fight read at every step of its watch.
class _Watch {
  _Watch(this.tester, this.fight, this.name) {
    fight.onStep = (now) {
      _noError();
      final r = _read(tester, now);
      log.add(r);
      if (_printTrace && '$r' != _last) {
        debugPrint('$name ${log.length - 1}: $r');
        _last = '$r';
      }
    };
  }

  final WidgetTester tester;
  final FoesFight fight;
  final String name;

  /// One reading per step, as fight.trace.
  final log = <_Read>[];

  String _last = '';

  /// No frame of the fight raises an error (the foes' throw at a full read
  /// raised a layout error on every frame until v2.10.225).
  void _noError() {
    final error = tester.takeException();
    if (error == null) return;
    final at = log.length - 1;
    fail(
      '$name: the frame after step $at '
      '(${at < 0 ? 'the first' : _phaseOf(log[at].look)}) raised an error: '
      '${'$error'.split('\n').take(3).join(' ')}',
    );
  }

  /// The screen now (not a step of the watch).
  _Read get now => _read(tester, fight.look());

  /// Rule 1 and the watch's own health, judged on every fight of the file.
  void judge() {
    _noError();
    final at = log.indexWhere((r) => r.arrows.isNotEmpty);
    if (at >= 0) {
      final r = log[at];
      fail(
        '$name: an arrow is on screen in a Tower fight at step $at '
        '(${at * 50} ms): ${r.arrows.join(', ')}; the screen then: '
        '${_phaseOf(r.look)}. ${foesPicture(fight.trace)}',
      );
    }
  }

  Future<void> roll() async {
    await fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
    await tester.tap(fight.rollButton.first);
    await fight.stepUntil((l) => l.decision, 'Reroll and Confirm');
    // The choice read for a few steps before it is made.
    for (var i = 0; i < 4; i++) {
      await fight.step();
    }
  }

  Future<void> confirm() async {
    await tester.tap(fight.confirmButton.first);
    await fight.stepUntil((l) => !l.hand, 'the hand to be played');
  }

  /// The foes act, then throw the next round's dice.
  Future<void> foesTurn() => fight.watchFoesTurn(poking: false);

  /// A tap, then a step for the screen to follow.
  Future<void> tap(Finder target) async {
    await tester.tap(target.first, warnIfMissed: false);
    await fight.step();
    await fight.step();
  }

  Finder get dieTile => find.byKey(const ValueKey('die_tile_$_hero'));

  /// A foe's plate, by its bar (the die under it has a tap of its own).
  Finder slot(String foe) => find.descendant(
    of: find.byKey(Key('enemy_slot_$foe')),
    matching: find.byType(InkHpBar),
  );
}

String _phaseOf(FoesLook l) => [
  if (l.banner) 'the foes\' throw',
  if (l.acting) 'a foe acting',
  if (l.between && !l.acting) 'the beat between two foes',
  if (l.inAir) 'the player\'s dice in the air',
  if (l.faced && !l.decision) 'the dice just landed',
  if (l.decision) 'Reroll and Confirm up',
  if (!l.foesTurn && !l.hand) 'the board waiting',
].join(', ');

Map<String, dynamic> _table(String name) =>
    jsonDecode(File('assets/gamedata/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// The saved settings of a case: the hero's Perception bonus, the foes'
/// guile, blow and moves (each an equal chance), the hero's techniques'
/// status, the dice speed.
Map<String, Object> _prefs({
  int perception = 0,
  int? guile,
  int? damage,
  List<String>? moves,
  String? technique,
  String speed = 'normal',
  int armour = 0,
  bool meter = false,
}) => {
  // The player's "try the armour meter" setting (tower_armour_try.dart).
  if (meter) 'armour_meter_try': true,
  'combat_dice_speed': speed,
  'gamedb_enemies': jsonEncode({
    for (final e in _table('enemies').entries)
      e.key: {
        ...(e.value as Map<String, dynamic>),
        // No foe falls in the rounds watched.
        'maxHealth': 400,
        if (guile != null) 'guile': guile,
        if (damage != null) 'damage': damage,
        if (moves != null)
          'skillMoves': [
            for (final m in moves)
              {
                'skillID': m,
                'condition': 'Chance',
                'requiredElement': 'None',
                'chance': 100 ~/ moves.length,
                'healthThreshold': 0,
                'priority': 1,
              },
          ],
      },
  }),
  if (perception != 0 || armour != 0)
    'gamedb_races': jsonEncode({
      for (final e in _table('races').entries)
        e.key: {
          ...(e.value as Map<String, dynamic>),
          'bonusPerception': perception,
          if (armour != 0) 'bonusBaseArmor': armour,
        },
    }),
  if (technique != null)
    'gamedb_skills': jsonEncode({
      for (final e in _table('skills').entries)
        e.key: {
          ...(e.value as Map<String, dynamic>),
          // Every technique but the Shield Bash (its own stun) and the
          // foes' moves.
          if (e.key != 'warrior_shield_bash' &&
              !const ['heavy_windup', 'brace'].contains(e.key)) ...{
            'inflictsStatus': technique,
            'statusDuration': 2,
            'statusMagnitude': technique == 'Poison' ? 2 : 30,
          },
        },
    }),
};

Future<_Watch> _open(
  WidgetTester tester,
  String name, {
  int floor = foesPlainFloor,
  bool ambush = false,
  int rules = 17,
  String profession = 'warrior',
  Map<String, Object>? prefs,
}) async {
  addTearDown(() => closeFoesApp(tester));
  final fight = await openFoesFight(
    tester,
    floor: floor,
    ambush: ambush,
    professionId: profession,
    prepare: rules == 17
        ? null
        : (run) => TowerRun.fromJson({...run.toJson(), 'rules': rules}),
    fightSeed: foesRealDice ? _realSeeds[name] ?? foesRealSeed : null,
    extraPrefs: prefs ?? _prefs(),
  );
  return _Watch(tester, fight, name);
}

/// Two cases skip the foes' own dice (`skip: real`): the wind-up and the
/// poisoning of the hero are scripted moves; with their own dice they come on
/// a Skill face at the foe's odds, and no seed in 24 gave either case its
/// throw. Core's foe_real_dice tests hold the dice, the move-list run holds
/// this read.
///
/// The seeds of the fights with the foes' own dice (v2.10.393), where a case
/// needs a throw the default seed ([foesRealSeed]) does not give: case 2's
/// guard needs one foe to throw a guard and the other a blow, case 3 a round
/// with a die aimed at the other foe, case 5 two blows the meter soaks, case 4 a
/// poisoned hero a foe stuns, the hidden dice two blows.
const _realSeeds = <String, int>{
  'Full read, a guard': 3,
  'The picked die': 9,
  'Meter on, blows of 6': 4,
  'Meter on, the hand': 4,
  'Poison and stun together': 2,
  'floor 4 in fog, Perception 5 over the guile': 2,
  'floor 4 in fog, Perception 4 over the guile': 2,
  'floor 14 in the dark, Perception 8 over the guile': 2,
  'floor 14 in the dark, Perception 7 over the guile': 2,
};

/// The cases of this file run with the foes of the move lists (the climbs
/// saved before v2.10.393); the file named `*_real_dice_test.dart` runs them
/// with the foes' own dice (the Tower's default since), in a process of its
/// own: the two modes share the app's statics.
void main() => runCases(real: false);

void runCases({required bool real}) {
  pinTodaysFightPage();
  setUp(() => foesRealDice = real);
  // What a test loaded stays in these caches as futures of its own zone: the
  // next test's floor screen would wait on them for ever.
  // The climbs of rules 1 to 4 are begun with the armour meter off, whatever
  // the game's default is by then (rule 5 turns it on for its own).
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    armourMeterOverride = false;
  });
  tearDown(() => armourMeterOverride = null);

  group('1. no arrow in a Tower fight', () {
    testWidgets(
      'a plain floor of two foes, two rounds: the throw, the roll, a die '
      'picked and aimed at the other foe, Confirm, the foes one by one',
      (tester) async {
        const name = 'Plain floor';
        // Perception 2 over the foes' guile: who is struck is read and no
        // more, the read the dashed arrow was drawn at.
        final w = await _open(tester, name, prefs: _prefs(perception: 2));
        var pickedSteps = 0, aimedSteps = 0;
        for (var round = 0; round < 2; round++) {
          await w.roll();
          // The die picked (its gold frame), then aimed at the other foe (a
          // tap on its plate), a few steps each: where the aim line was drawn.
          await w.tap(w.dieTile);
          for (var i = 0; i < 6; i++) {
            if (w.now.picked) pickedSteps++;
            await w.fight.step();
          }
          final before = w.now;
          await w.tap(w.slot(_foeB));
          for (var i = 0; i < 6; i++) {
            final r = w.now;
            if (r.bars[_foeB]?.figure != null &&
                before.bars[_foeB]?.figure == null) {
              aimedSteps++;
            }
            await w.fight.step();
          }
          await w.confirm();
          await w.foesTurn();
        }
        final trace = w.fight.trace;
        final seen = foesPicture(trace);
        // The phases were really on screen.
        int count(bool Function(FoesLook) test) => trace.where(test).length;
        expect(
          count((l) => l.banner),
          greaterThanOrEqualTo(60),
          reason:
              '$name: three throws of the foes\' dice were not seen '
              '(the first, and one after each round). $seen',
        );
        expect(
          count((l) => l.acting),
          greaterThanOrEqualTo(40),
          reason: '$name: the foes were not seen acting. $seen',
        );
        expect(
          count((l) => l.between && !l.acting),
          greaterThan(0),
          reason: '$name: the beat between two foes was not seen. $seen',
        );
        expect(
          count((l) => l.inAir),
          greaterThan(10),
          reason: '$name: the player\'s dice were not seen in the air. $seen',
        );
        expect(
          count((l) => l.faced && !l.decision && !l.inAir),
          greaterThan(2),
          reason: '$name: the landing beat was not seen. $seen',
        );
        expect(
          count((l) => l.decision),
          greaterThan(20),
          reason: '$name: Reroll and Confirm were not seen. $seen',
        );
        expect(
          pickedSteps,
          greaterThan(6),
          reason: '$name: the die was never picked',
        );
        expect(
          aimedSteps,
          greaterThan(6),
          reason: '$name: the die was never aimed at the other foe',
        );
        expect(w.log.first.eyes.values.toSet(), {
          TelegraphTier.target,
        }, reason: '$name: the party\'s read of the foes');
        w.judge();
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );

    testWidgets('an ambush floor, two rounds: the foes strike first', (
      tester,
    ) async {
      const name = 'Ambush floor';
      final w = await _open(tester, name, floor: foesAmbushFloor, ambush: true);
      // The foes' first turn, before any hand.
      await w.fight.watchFoesTurn(poking: false);
      final first = w.fight.trace.length;
      expect(
        w.fight.trace.where((l) => l.acting).length,
        greaterThanOrEqualTo(20),
        reason:
            '$name: the foe was not seen striking first. '
            '${foesPicture(w.fight.trace)}',
      );
      expect(
        w.fight.trace.any((l) => l.hand),
        isFalse,
        reason: '$name: a hand began before the foes had struck',
      );
      for (var round = 0; round < 2; round++) {
        await w.roll();
        await w.tap(w.dieTile);
        await w.confirm();
        await w.foesTurn();
      }
      final after = w.fight.trace.sublist(first);
      expect(
        after.where((l) => l.acting).length,
        greaterThanOrEqualTo(40),
        reason:
            '$name: the foe was not seen acting in the two rounds. '
            '${foesPicture(w.fight.trace)}',
      );
      expect(after.where((l) => l.decision).length, greaterThan(4));
      // The opening round hides the foe's die, the next one tells it, and
      // the hero's bar says a loss only then.
      final tiers = [
        for (final r in w.log)
          for (final c in r.chips.values) c.view.tier,
      ];
      final told = tiers.indexOf(TelegraphTier.full);
      expect(
        tiers.first,
        TelegraphTier.none,
        reason: '$name: the ambush\'s opening round tells the foe\'s move',
      );
      expect(
        told,
        greaterThan(first),
        reason:
            '$name: the foe\'s move is never told after the opening '
            'round, or already in it',
      );
      expect(
        tiers.sublist(told),
        isNot(contains(TelegraphTier.none)),
        reason: '$name: a foe\'s move is hidden again after the opening',
      );
      expect(
        w.log.take(told).any((r) => r.hero!.figure != null),
        isFalse,
        reason: '$name: the hero\'s bar says a loss the die hides',
      );
      w.judge();
    }, timeout: const Timeout(Duration(minutes: 3)));

    testWidgets('the finder is not blind: the story\'s fight draws the picked '
        'die\'s line, and a threat\'s key is seen', (tester) async {
      // A threat line as v2.10.221 built it, alone.
      final a = GlobalKey(), b = GlobalKey(), space = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          home: Stack(
            key: space,
            children: [
              Positioned(left: 10, top: 10, child: SizedBox(key: a, width: 20)),
              Positioned(
                left: 200,
                top: 300,
                child: SizedBox(key: b, width: 20),
              ),
              Positioned.fill(
                child: FightAimLine(
                  key: const Key('tower_threat_enemy_0'),
                  from: a,
                  to: b,
                  space: space,
                  color: inkRed,
                  threat: true,
                ),
              ),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 100));
      List<String> arrows() => [
        for (final e in tester.allElements)
          if (_arrowOf(e.widget) case final String s) s,
      ];
      expect(
        arrows(),
        containsAll(['FightAimLine (tower_threat_enemy_0)', 'fight_aim_line']),
        reason: 'a threat line alone is not seen by the guard\'s finder',
      );
      await tester.pumpWidget(const SizedBox());

      // A story fight (no Tower look): a picked die still has its line.
      SharedPreferences.setMockInitialValues({
        'combat_dice_speed': 'quad',
        'gamedb_dice': jsonEncode({
          ..._table('dice'),
          'read_die': {
            'diceName': 'read_die',
            'numberOfFaces': 1,
            'faces': [
              {
                'faceName': 'Strike',
                'type': 'Attack',
                'value': 4,
                'element': 'None',
              },
            ],
          },
        }),
      });
      usePhone(tester, const Size(412, 860));
      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
          child: const MyApp(),
        ),
      );
      await story.settle(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      await tester.runAsync(
        () => container
            .read(playerSessionProvider.notifier)
            .loadSession(
              PlayerSession.fromJson({
                'raceId': 'human',
                'professionId': 'warrior',
                'ownedDiceIds': ['read_die'],
                'equippedDiceId': 'read_die',
                'maxHealth': 400,
                'currentHealth': 400,
              }),
            ),
      );
      final thug = {
        ...(_table('enemies')['slum_thug'] as Map<String, dynamic>),
        'maxHealth': 900,
        'skillMoves': <dynamic>[],
      };
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .push(
            MaterialPageRoute<bool>(
              builder: (_) => FightScreen(
                enemyId: 'slum_thug',
                enemy: thug,
                modifiers: EncounterModifiers.none,
              ),
            ),
          );
      await story.settle(tester);
      final enter = find.text('Enter Battle');
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter);
        await tester.pump();
        await tester.tap(enter);
      }
      await story.settle(tester);
      await story.pumpUntil(tester, () => story.shows('Roll Dice'));
      await story.tapWhenEnabled(tester, 'Roll Dice');
      await story.pumpUntil(tester, () => story.shows('Confirm'));
      await story.settle(tester);
      expect(arrows(), isEmpty, reason: 'no die is picked yet');
      await tester.tap(find.byKey(const ValueKey('die_tile_$_hero')));
      await story.settle(tester);
      expect(
        arrows(),
        containsAll(['FightAimLine', 'fight_aim_line']),
        reason:
            'the story\'s fight no longer draws the picked die\'s '
            'line: the guard\'s finder has nothing to prove it sees',
      );
      await closeFoesApp(tester);
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  group('2. the hero\'s bar says the blow the foe\'s die shows', () {
    // Every foe's die is told in full (2.10.518), whatever the hero's eye
    // reads: this ranger's Perception is 2; each case sets the bonus over it,
    // the foes' guile, and the rules the climb was begun on (from rules 29
    // the sky and the ground are drawn and told: this run's floor 4 is in
    // fog, its floor 14 in the dark). Perception pierces them (the user, 26 December 2026): 5 over
    // the guile through fog, 8 in the dark; one point less reads nothing.
    const cases =
        <
          ({
            String name,
            int floor,
            int rules,
            int bonus,
            int guile,
            TelegraphTier? eye,
            TelegraphTier die,
          })
        >[
          (
            name: 'floor 4, guile far over the eye',
            floor: foesPlainFloor,
            rules: 17,
            bonus: 0,
            guile: 20,
            eye: TelegraphTier.none,
            die: TelegraphTier.full,
          ),
          (
            name: 'floor 22, guile far over the eye, no dice read',
            floor: _lateFloor,
            rules: 17,
            bonus: 0,
            guile: 20,
            eye: TelegraphTier.none,
            die: TelegraphTier.full,
          ),
          (
            name: 'floor 4 in fog, Perception 5 over the guile',
            floor: foesPlainFloor,
            rules: 31,
            bonus: 6,
            guile: 3,
            eye: null,
            die: TelegraphTier.full,
          ),
          (
            name: 'floor 4 in fog, Perception 4 over the guile',
            floor: foesPlainFloor,
            rules: 31,
            bonus: 5,
            guile: 3,
            eye: null,
            die: TelegraphTier.none,
          ),
          (
            name: 'floor 14 in the dark, Perception 8 over the guile',
            floor: _darkFloor,
            rules: 31,
            bonus: 9,
            guile: 3,
            eye: null,
            die: TelegraphTier.full,
          ),
          (
            name: 'floor 14 in the dark, Perception 7 over the guile',
            floor: _darkFloor,
            rules: 31,
            bonus: 8,
            guile: 3,
            eye: null,
            die: TelegraphTier.none,
          ),
        ];

    for (final c in cases) {
      final full = c.die == TelegraphTier.full;
      testWidgets(
        '${c.name}: two foes strike the hero, the bar says '
        '${full ? '"-N", the dice\'s sum, and N is the health they take' : 'no number'}',
        (tester) async {
          final name = c.name;
          // Plain strikers: no wind-up, no guard (the cases after).
          final w = await _open(
            tester,
            name,
            floor: c.floor,
            rules: c.rules,
            profession: 'ranger',
            prefs: _prefs(
              perception: c.bonus,
              guile: c.guile,
              damage: c.floor == _lateFloor ? 1 : null,
              moves: const ['heavy_attack'],
              speed: 'quad',
            ),
          );
          await w.roll();
          await w.confirm();
          await w.foesTurn();
          final round = _Round.first(w);
          final seen = _story(w, round.from, round.to);
          expect(
            [towerFoeDiceReadOf(c.floor), w.log.first.eyes, _dieTiers(w)],
            [
              switch (c.floor) {
                _lateFloor => 0,
                _darkFloor => 3,
                _ => 5,
              },
              c.eye == null ? w.log.first.eyes : {_foeA: c.eye, _foeB: c.eye},
              {_foeA: c.die, _foeB: c.die},
            ],
            reason:
                '$name: the floor\'s dice read, the party\'s read of the '
                'two foes (their eyes) and what their dice show',
          );
          // The blows are real: each foe takes health from the hero.
          final a = round.lossWhile(_foeA), b = round.lossWhile(_foeB);
          expect(
            [a > 0, b > 0],
            [true, true],
            reason:
                '$name: the two foes did not both hurt the hero '
                '($a and $b): the case would check nothing. $seen',
          );
          final loss = round.loss;
          expect(loss, a + b, reason: '$name: the hero lost $loss. $seen');
          // The bar against the dice, at every step of the round.
          _judgeBarAgainstDice(w, round);
          // From the throw until the first foe acts.
          final before = w.log.sublist(round.from, round.firstActing);
          expect(
            before.length,
            greaterThan(40),
            reason: '$name: the throw, the roll and the hand were not seen',
          );
          expect(before.where((r) => r.look.banner).length, greaterThan(5));
          expect(before.where((r) => r.look.decision).length, greaterThan(0));
          for (var i = 0; i < before.length; i++) {
            final hero = before[i].hero!;
            final at =
                'step ${round.from + i} '
                '(${_phaseOf(before[i].look)})';
            if (!full) {
              expect(
                hero.figures,
                isEmpty,
                reason:
                    '$name: the hero\'s bar says "-${hero.figure}" at $at '
                    'though the foes\' dice show no number (they read at '
                    '${c.die.name}). $seen',
              );
              expect(
                hero.pale,
                isFalse,
                reason:
                    '$name: the hero\'s bar has a pale end at $at though '
                    'the foes\' dice show no number. $seen',
              );
              continue;
            }
            expect(
              hero.figures,
              [loss],
              reason:
                  '$name: at $at the hero\'s bar says '
                  '${hero.figures.isEmpty ? 'no loss' : '"-${hero.figures.join(', -')}"'}; '
                  'the two blows the dice show then take $a + $b = $loss. '
                  '$seen',
            );
            expect(
              [hero.bar.pending, hero.pale],
              [loss, true],
              reason:
                  '$name: at $at the bar\'s pale end is not the $loss '
                  'written beside it. $seen',
            );
          }
          w.judge();
        },
        timeout: const Timeout(Duration(minutes: 3)),
      );
    }

    testWidgets('a blow that has landed leaves the bar: after the first foe only '
        'the second\'s is left, after the second none', (tester) async {
      const name = 'Full read, the blows landing';
      final w = await _open(
        tester,
        name,
        profession: 'ranger',
        prefs: _prefs(
          perception: 12,
          moves: const ['heavy_attack'],
          speed: 'quad',
        ),
      );
      await w.roll();
      await w.confirm();
      await w.foesTurn();
      final round = _Round.first(w);
      final seen = _story(w, round.firstActing - 2, round.to);
      final a = round.lossWhile(_foeA), b = round.lossWhile(_foeB);
      expect(
        [a > 0, b > 0],
        [true, true],
        reason: '$name: the two foes did not both hurt the hero. $seen',
      );
      // The first foe done, the second now acting (its blow not yet in).
      final mid = w.log.indexWhere(
        (r) => r.acting(_foeB) && (r.chips[_foeA]?.done ?? false),
        round.firstActing,
      );
      expect(
        mid,
        greaterThan(0),
        reason: '$name: the second foe was not seen acting. $seen',
      );
      final failures = <String>[];
      if (w.log[mid].hero!.figures.toString() != '[$b]') {
        failures.add(
          'once the first foe has struck (its blow of $a is in: '
          'the hero is at ${w.log[mid].hero!.hp}) and the second begins '
          '(step $mid), the bar says '
          '${w.log[mid].hero!.figure == null ? 'no loss' : '"−${w.log[mid].hero!.figure}"'}; '
          'only the second foe\'s $b is still to come',
        );
      }
      final end = w.log[round.to - 1].hero!;
      if (end.figures.isNotEmpty || end.pale) {
        failures.add(
          'once both foes have struck (step ${round.to - 1}, '
          'the hero at ${end.hp}), the bar still says "−${end.figure}" '
          '(${end.texts.where((t) => t.contains('»')).join()}); nothing '
          'more is to come this round',
        );
      }
      w.judge();
      _judgeBarAgainstDice(w, round);
      expect(
        failures,
        isEmpty,
        reason:
            '$name: a blow stays on the hero\'s bar after it has '
            'landed. ${failures.join('; ')}. $seen',
      );
    }, timeout: const Timeout(Duration(minutes: 3)));

    testWidgets(
      'a wind-up being charged is not this round\'s loss: N is the '
      'health the round takes',
      (tester) async {
        const name = 'Full read, a wind-up';
        // The floor's own moves: its first foe winds up in round 1.
        final w = await _open(
          tester,
          name,
          prefs: _prefs(perception: 12, speed: 'quad'),
        );
        // Three rounds: the wind-up charged, then released; in the third the
        // hero's Shield Bash stuns a foe whose die shows a blow.
        for (var i = 0; i < 3; i++) {
          await w.roll();
          await w.confirm();
          await w.foesTurn();
        }
        final rounds = _Round.all(w);
        expect(rounds.length, greaterThanOrEqualTo(3));
        // All three rounds to their end: a stunned foe's lost turn leaves its
        // blow off the bar (v2.10.228).
        _judgeBarAgainstDice(w, rounds[0]);
        _judgeBarAgainstDice(w, rounds[1]);
        _judgeBarAgainstDice(w, rounds[2]);
        bool blowOf(FoeDieChip c) =>
            c.view.tier == TelegraphTier.full &&
            (foeLandedFaceOf(c.view)?.damage ?? 0) > 0 &&
            c.view.targetId == _hero;
        expect(
          w.log.any(
            (r) =>
                r.chips.values.any((c) => blowOf(c) && c.view.locked) &&
                r.hero!.figure != null,
          ),
          isTrue,
          reason:
              '$name: no wind-up was seen released with its blow on the '
              'hero\'s bar. ${_story(w, 0, w.log.length)}',
        );
        expect(
          w.log.any(
            (r) => r.chips.values.any(
              (c) => blowOf(c) && c.view.stunned && !c.done && !c.acting,
            ),
          ),
          isTrue,
          reason:
              '$name: no foe was seen stunned with a blow on its die '
              '(that blow is not on the hero\'s bar): the case would check '
              'nothing of it. ${_story(w, 0, w.log.length)}',
        );
        final round = rounds.first;
        final seen = _story(w, round.from, round.to);
        final start = w.log[round.firstActing - 1];
        final charging = [
          for (final c in start.chips.values)
            if (foeLandedFaceOf(c.view)?.category == MoveCategory.charge &&
                !c.view.locked)
              c,
        ];
        expect(
          charging,
          hasLength(1),
          reason:
              '$name: no foe winds up in round 1: the case would check '
              'nothing. $seen',
        );
        final held = foeLandedFaceOf(charging.single.view)!.damage;
        w.judge();
        expect(
          start.hero!.figure,
          round.loss == 0 ? isNull : round.loss,
          reason:
              '$name: as the foes begin (step ${round.firstActing - 1}) '
              'the hero\'s bar says "−${start.hero!.figure}" '
              '(${start.hero!.texts.where((t) => t.contains('»')).join()}) '
              'and the round takes ${round.loss}: '
              '${charging.single.view.enemyKey} only winds up this round '
              '(its die: a wind-up of $held, released next round), and its '
              '$held is counted as this round\'s loss. $seen',
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
      skip: real,
    );

    testWidgets(
      'a foe that guards puts no loss on the bar: one guards, one strikes, '
      'N is the striker\'s blow alone',
      (tester) async {
        const name = 'Full read, a guard';
        // Half the foes' dice are a guard (Brace): in round 1 the first foe
        // guards and the second strikes.
        final w = await _open(
          tester,
          name,
          profession: 'ranger',
          prefs: _prefs(
            perception: 12,
            moves: const ['brace', 'heavy_attack'],
            speed: 'quad',
          ),
        );
        await w.roll();
        await w.confirm();
        await w.foesTurn();
        final round = _Round.first(w);
        final seen = _story(w, round.from, round.to);
        MoveCategory? kind(String foe) =>
            foeLandedFaceOf(w.log.first.chips[foe]!.view)?.category;
        expect(w.log.first.eyes.values.toSet(), {TelegraphTier.full});
        expect(
          {kind(_foeA), kind(_foeB)},
          {MoveCategory.guard, MoveCategory.attack},
          reason: '$name: one foe\'s die a guard, the other\'s a blow. $seen',
        );
        final guard = kind(_foeA) == MoveCategory.guard ? _foeA : _foeB;
        final striker = guard == _foeA ? _foeB : _foeA;
        expect(
          [round.lossWhile(guard), round.lossWhile(striker) > 0],
          [0, true],
          reason:
              '$name: the guarding foe hurt the hero, or the striker did '
              'not. $seen',
        );
        for (var i = round.from; i < round.firstActing; i++) {
          expect(
            w.log[i].hero!.figures,
            [round.loss],
            reason:
                '$name: at step $i (${_phaseOf(w.log[i].look)}) the '
                'hero\'s bar does not say the striker\'s blow alone '
                '(${round.loss}); $guard guards. $seen',
          );
        }
        _judgeBarAgainstDice(w, round);
        w.judge();
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  });
  group('3. the foe\'s bar says the blow of the die aimed at it', () {
    testWidgets(
      'the figure is what Confirm takes; another target moves it; a kept '
      'die keeps it',
      (tester) async {
        const name = 'The picked die';
        final w = await _open(tester, name, prefs: _prefs(speed: 'quad'));
        int? on(_Read r, String foe) => r.bars[foe]!.figure;
        var strikes = 0, others = 0, reaimed = 0;
        final faces = <String>[];
        for (var round = 0; round < 3; round++) {
          // Until the dice are down no foe's bar says a loss.
          await w.fight.stepUntil(
            (l) => !l.foesTurn && l.rollEnabled,
            'Roll to tap',
          );
          final quiet = w.log.length;
          await tester.tap(w.fight.rollButton.first);
          await w.fight.stepUntil((l) => l.faced && !l.inAir, 'the dice down');
          for (var i = quiet - 10; i < w.log.length; i++) {
            if (i < 0 || w.log[i].look.faced) continue;
            for (final foe in [_foeA, _foeB]) {
              expect(
                w.log[i].bars[foe]!.figures,
                isEmpty,
                reason:
                    '$name, round ${round + 1}: $foe\'s bar says a loss '
                    'at step $i (${_phaseOf(w.log[i].look)}), before the '
                    'player\'s dice are down',
              );
            }
          }
          await w.fight.stepUntil((l) => l.decision, 'Reroll and Confirm');
          var r = w.now;
          final face = r.die.skip(r.die.indexOf('You') + 1).join(' ');
          faces.add(face);
          final where = '$name, round ${round + 1} ("$face")';
          final aimed = [
            for (final foe in [_foeA, _foeB])
              if (on(r, foe) != null) foe,
          ];
          expect(
            aimed.length,
            lessThan(2),
            reason: '$where: both foes\' bars say a loss for one die',
          );
          final before = {
            for (final foe in [_foeA, _foeB]) foe: r.bars[foe]!.hp,
          };
          if (aimed.isEmpty) {
            // A face that strikes nobody: no figure, picked or not.
            await w.tap(w.dieTile);
            r = w.now;
            expect(
              [on(r, _foeA), on(r, _foeB)],
              [null, null],
              reason: '$where: picked, a foe\'s bar says a loss',
            );
            await w.confirm();
            await w.fight.stepUntil((l) => l.foesTurn, 'the foes\' turn');
            r = w.now;
            expect(
              {for (final foe in before.keys) foe: r.bars[foe]!.hp},
              before,
              reason:
                  '$where: no foe\'s bar said a loss, and a foe lost '
                  'health when the hand was played',
            );
            others++;
          } else {
            final first = aimed.single;
            final other = first == _foeA ? _foeB : _foeA;
            final n = on(r, first)!;
            expect(
              [r.bars[first]!.bar.pending, r.bars[first]!.pale],
              [n, true],
              reason:
                  '$where: the pale end of $first\'s bar is not the $n '
                  'written beside it',
            );
            // Picked: the figure stays where the die is aimed.
            await w.tap(w.dieTile);
            r = w.now;
            expect(r.picked, isTrue, reason: '$where: the die is not picked');
            expect(
              [on(r, first), on(r, other)],
              [n, null],
              reason: '$where: picked, the figure is not on $first alone',
            );
            // Aimed at the other foe (a tap on its plate): the figure moves
            // to its bar. A technique that is not re-aimed by a tap opens the
            // foe's sheet instead: the figure stays.
            await w.tap(w.slot(other));
            var target = other;
            if (find.byType(BottomSheet).evaluate().isNotEmpty) {
              await tester.tapAt(const Offset(20, 20));
              for (var i = 0; i < 8; i++) {
                await w.fight.step();
              }
              expect(find.byType(BottomSheet), findsNothing);
              target = first;
            } else {
              reaimed++;
            }
            r = w.now;
            final moved = on(r, target);
            final left = target == first ? other : first;
            expect(
              [moved != null, on(r, left)],
              [true, null],
              reason:
                  '$where: aimed at $target, its bar says '
                  '${moved == null ? 'no loss' : '"-$moved"'} and $left\'s '
                  '${on(r, left) == null ? 'none' : '"-${on(r, left)}"'}',
            );
            expect(r.bars[target]!.bar.pending, moved);
            // Kept (a second tap on the die): the figure stays.
            await w.tap(w.dieTile);
            r = w.now;
            // (In the Tower a kept die is on neither the board nor a kept
            // row: its tile is gone until the hand is played.)
            expect(
              [r.picked, r.kept || r.die.isEmpty],
              [false, true],
              reason: '$where: a second tap did not keep the die',
            );
            expect(
              [on(r, target), on(r, left)],
              [moved, null],
              reason:
                  '$where: once the die is kept, the figure left '
                  '$target\'s bar',
            );
            await w.confirm();
            await w.fight.stepUntil((l) => l.foesTurn, 'the foes\' turn');
            r = w.now;
            expect(
              [
                before[target]! - r.bars[target]!.hp,
                before[left]! - r.bars[left]!.hp,
              ],
              [moved, 0],
              reason:
                  '$where: $target\'s bar said "-$moved" and the hit took '
                  '${before[target]! - r.bars[target]!.hp} '
                  '(${before[left]! - r.bars[left]!.hp} from $left)',
            );
            expect(
              [on(r, _foeA), on(r, _foeB)],
              [null, null],
              reason:
                  '$where: a foe\'s bar still says a loss once the hand '
                  'is played',
            );
            strikes++;
          }
          await w.foesTurn();
        }
        expect(
          reaimed,
          greaterThan(0),
          reason: '$name: no die was aimed at the other foe ($faces)',
        );
        expect(
          strikes,
          3,
          reason:
              '$name: the three rounds\' dice did not all strike '
              '($faces): $others struck nobody',
        );
        w.judge();
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );

    testWidgets('a face that strikes nobody puts no loss on a foe\'s bar', (
      tester,
    ) async {
      const name = 'A face that strikes nobody';
      // The cleric's first die of this fight is a Mana face.
      final w = await _open(
        tester,
        name,
        profession: 'cleric',
        prefs: _prefs(moves: const ['heavy_attack'], speed: 'quad'),
      );
      await w.roll();
      var r = w.now;
      final face = r.die.skip(r.die.indexOf('You') + 1).join(' ');
      final before = {
        for (final foe in [_foeA, _foeB]) foe: r.bars[foe]!.hp,
      };
      await w.tap(w.dieTile);
      expect(w.now.picked, isTrue, reason: '$name: the die is not picked');
      await w.confirm();
      await w.fight.stepUntil((l) => l.foesTurn, 'the foes\' turn');
      r = w.now;
      expect(
        {for (final foe in before.keys) foe: r.bars[foe]!.hp},
        before,
        reason:
            '$name: the die ("$face") took health from a foe: it is '
            'not the case meant',
      );
      final at = w.log.indexWhere(
        (r) => [
          _foeA,
          _foeB,
        ].any((foe) => r.bars[foe]!.figures.isNotEmpty || r.bars[foe]!.pale),
      );
      expect(
        at,
        -1,
        reason:
            '$name: a foe\'s bar says a loss at step $at for a die '
            '("$face") that strikes nobody. ${_story(w, 0, w.log.length)}',
      );
      expect(
        w.log.where((r) => r.look.decision && r.picked).length,
        greaterThan(0),
      );
      w.judge();
    }, timeout: const Timeout(Duration(minutes: 3)));
  });

  group('4. poison, stun and weaken show on the bar while they last', () {
    testWidgets(
      'on the hero: stunned and weakened by the foes, each sign comes with '
      'the status and goes with it',
      (tester) async {
        const name = 'Stun and weaken on the hero';
        // The foes' dice: a stun, a weakening or a guard; their blow at its
        // least, for the hero to last the rounds.
        final w = await _open(
          tester,
          name,
          prefs: _prefs(
            moves: const ['frigid_grip', 'void_drain', 'brace'],
            damage: 0,
            speed: 'quad',
          ),
        );
        final seen = await _watchStatuses(w, hands: 5);
        seen.judge(ids: const [_hero], wanted: 'SW');
        w.judge();
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );

    testWidgets(
      'poison: on a foe from the hero\'s technique (it comes and goes), on '
      'the hero from the Venomous thug',
      (tester) async {
        const name = 'Poison';
        final w = await _open(
          tester,
          name,
          prefs: _prefs(technique: 'Poison', speed: 'quad'),
        );
        final seen = await _watchStatuses(w, hands: 4);
        seen.judge(ids: const [_foeA, _foeB], wanted: 'P');
        // The hero's poison is renewed by every blow of the Venomous thug:
        // its coming is seen, and the sheet agrees at every read.
        seen.judge(ids: const [_hero], wanted: 'P', going: false);
        // The poisoned foe is then stunned by the Shield Bash: both show.
        expect(
          seen.foeStunnedPoisoned,
          greaterThan(0),
          reason:
              '$name: no foe was seen stunned while poisoned. '
              '${_story(w, 0, w.log.length)}',
        );
        w.judge();
      },
      timeout: const Timeout(Duration(minutes: 3)),
      skip: real,
    );

    testWidgets(
      'on a foe: weakened by the hero\'s technique and stunned by the '
      'Shield Bash, each sign comes and goes with its status',
      (tester) async {
        const name = 'Weaken and stun on a foe';
        final w = await _open(
          tester,
          name,
          prefs: _prefs(technique: 'Weaken', speed: 'quad'),
        );
        final seen = await _watchStatuses(w, hands: 4);
        seen.judge(ids: const [_foeA, _foeB], wanted: 'WS');
        w.judge();
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );

    testWidgets(
      'a stun shows on a poisoned bar too: the hero, poisoned, loses a '
      'turn to a stun and the bar says so',
      (tester) async {
        const name = 'Poison and stun together';
        final w = await _open(
          tester,
          name,
          prefs: _prefs(
            moves: const ['plague_bite', 'frigid_grip', 'void_drain'],
            damage: 0,
            speed: 'quad',
          ),
        );
        final seen = await _watchStatuses(w, hands: 3);
        seen.judge(ids: const [_hero], wanted: 'PS', going: false);
        w.judge();
        expect(
          seen.lostPoisoned,
          greaterThan(0),
          reason:
              '$name: the hero never lost a turn to a stun while '
              'poisoned: the case would check nothing. '
              '${_story(w, 0, w.log.length)}',
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  });

  group('5. with the armour meter on, the bar says what gets past it', () {
    // Core's armour meter (combat/armour_meter.dart), off by default: the
    // player's "try" setting turns it on (armourMeterOverride), and a climb
    // begun then keeps it (TowerRun.armourMeter). A ranger of 3 armour (the
    // people's base): the meter opens at 6 and 2 of every blow is cut flat.
    // The hero's first die is Resolve: its heal adds 3 to the meter as the
    // hand is played.
    setUp(() => armourMeterOverride = true);
    tearDown(() => armourMeterOverride = null);

    testWidgets(
      'two blows of 6, each soaked whole: no number on the bar (never '
      '"-0"), the chip says what the meter will be left with',
      (tester) async {
        final m = await _meterRound(tester, 'Meter on, blows of 6', damage: 3);
        m.judge();
        expect(
          [m.blows[0].lost, m.blows[1].lost],
          [0, 0],
          reason: '${m.name}: a blow got through. ${m.told}',
        );
        expect(m.blows[1].meterAfter, greaterThan(0));
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );

    testWidgets(
      'two blows of 8: the first is soaked whole, the second meets the '
      'meter the first left and empties it; "-N" is the health that gets '
      'through',
      (tester) async {
        final m = await _meterRound(tester, 'Meter on, blows of 8', damage: 4);
        m.judge();
        final first = m.blows[0], second = m.blows[1];
        expect(
          [
            first.lost,
            first.meterAfter > 0,
            second.meterBefore,
            second.meterAfter,
            second.lost > 0,
            second.lost < second.cut,
          ],
          [0, true, first.meterAfter, 0, true, true],
          reason:
              '${m.name}: the first blow soaked whole, the second '
              'emptying the meter the first left (part soaked, the rest '
              'lost). ${m.told}',
        );
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );

    testWidgets(
      'the dice on the table: a die whose heal fills the meter is in the '
      'bar\'s number before Confirm, as a Defend die\'s block is',
      (tester) async {
        final m = await _meterRound(tester, 'Meter on, the hand', damage: 3);
        expect(
          m.meterAsPlayed,
          greaterThan(m.meterAtDecision),
          reason:
              '${m.name}: the hand ("${m.face}") did not raise the '
              'meter: the case would check nothing. ${m.told}',
        );
        final w = m.w;
        // Judged while Reroll and Confirm are up. In the beat before them
        // (the dice just landed, about 450 ms) the bar still shows the figure
        // without the hand; reported to Core, not held here.
        var judged = 0;
        for (var i = m.diceDown; i < m.confirmed; i++) {
          final r = w.log[i];
          if (!r.look.decision) continue;
          judged++;
          expect(
            r.hero!.figure ?? 0,
            m.round.loss,
            reason:
                '${m.name}: at step $i (${_phaseOf(r.look)}), the hero\'s '
                'die "${m.face}" on the table, the bar says '
                '${r.hero!.figure == null ? 'no loss' : '"-${r.hero!.figure}"'} '
                'and the chip ${r.armour!.value} » ${r.armour!.after}; '
                'confirming that hand raises the meter from '
                '${m.meterAtDecision} to ${m.meterAsPlayed} and the foes\' '
                'blows then take ${m.round.loss}. ${m.told}',
          );
        }
        expect(
          judged,
          greaterThanOrEqualTo(3),
          reason: '${m.name}: the decision was seen for $judged steps only',
        );
        w.judge();
      },
      timeout: const Timeout(Duration(minutes: 3)),
    );
  });
}

/// One blow of a round played with the armour meter on.
typedef _Blow = ({
  String foe,
  int die,
  int cut,
  int meterBefore,
  int meterAfter,
  int lost,
});

/// One round with the armour meter on: two strikers read in full.
class _MeterRound {
  _MeterRound(
    this.w,
    this.round,
    this.armour,
    this.diceDown,
    this.confirmed,
    this.face,
  );
  final _Watch w;
  final _Round round;

  /// The hero's armour (the plate's own number).
  final int armour;

  /// The first step with the player's dice down, and the step of Confirm.
  final int diceDown, confirmed;

  /// The hero's die's words.
  final String face;
  String get name => w.name;

  int get meterAtDecision => w.log[confirmed - 1].armour!.value;
  int get meterAsPlayed => w.log[round.firstActing - 1].armour!.value;

  /// Each foe's blow as the screen showed it: its die, the armour's flat
  /// cut off it, the meter (the chip) and the hero's health before and
  /// after.
  late final List<_Blow> blows = [
    for (final foe in [_foeA, _foeB])
      () {
        final from = w.log.indexWhere((r) => r.acting(foe), round.firstActing);
        var to = from;
        while (to < round.to &&
            (w.log[to].acting(foe) || !w.log[to].anyActing)) {
          to++;
        }
        final die = foeLandedFaceOf(w.log[from].chips[foe]!.view)!.damage!;
        return (
          foe: foe,
          die: die,
          cut: max(0, die - armourMeterFlatCut(armour)),
          meterBefore: w.log[from - 1].armour!.value,
          meterAfter: w.log[to - 1].armour!.value,
          lost: w.log[from - 1].hero!.hp - w.log[to - 1].hero!.hp,
        );
      }(),
  ];

  /// The round in numbers.
  String get told =>
      'Armour $armour (flat cut '
      '${armourMeterFlatCut(armour)}), the hero\'s die "$face", the meter '
      '$meterAtDecision at the decision and $meterAsPlayed as the foes '
      'begin. ${[for (final b in blows) '${b.foe}: die -${b.die}, after the flat cut ${b.cut}, meter '
            '${b.meterBefore} -> ${b.meterAfter}, health lost ${b.lost}'].join('; ')}. ${_story(w, round.from, round.to)}';

  /// What the engine's own rule gives for the foes' dice against a meter of
  /// [meter]: the health lost and the meter left.
  ({int lost, int meter}) rule(int meter) {
    var lost = 0;
    for (final b in blows) {
      final soak = armourMeterSoak(b.cut, meter);
      lost += soak.damage;
      meter = soak.meter;
    }
    return (lost: lost, meter: meter);
  }

  /// The verdict of every case but the dice on the table.
  void judge() {
    final maxHealth = w.log.first.hero!.bar.max;
    expect(
      w.log.first.armour,
      isNotNull,
      reason: '$name: the hero\'s armour chip is not under the bar',
    );
    expect(
      [w.log.first.armour!.value, w.log.first.eyes.values.toSet()],
      [
        armourMeterOpening(armour, maxHealth),
        {TelegraphTier.full},
      ],
      reason:
          '$name: the meter as the fight opens (for $armour armour '
          'and $maxHealth health) and the party\'s read. $told',
    );
    // Each blow against the engine's own rule and the screen: the die's
    // number less the flat cut, then the meter's soak.
    var meter = meterAsPlayed;
    for (final b in blows) {
      final soak = armourMeterSoak(b.cut, meter);
      expect(
        [b.meterBefore, b.meterAfter, b.lost],
        [meter, soak.meter, soak.damage],
        reason:
            '$name: ${b.foe}\'s blow does not follow armourMeterSoak '
            '(meter $meter -> ${soak.meter}, ${soak.damage} lost). $told',
      );
      meter = soak.meter;
    }
    expect(
      round.loss,
      blows.fold<int>(0, (sum, b) => sum + b.lost),
      reason: '$name: $told',
    );
    void says(int i, int lost, int left, String why) {
      final r = w.log[i];
      final hero = r.hero!;
      expect(
        [
          hero.figure ?? 0,
          hero.bar.pending,
          hero.pale,
          r.armour!.value,
          r.armour!.after ?? r.armour!.value,
        ],
        [lost, lost, lost > 0, r.armour!.value, left],
        reason:
            '$name: at step $i (${_phaseOf(r.look)}) the hero\'s bar '
            'says ${hero.figure == null ? 'no loss' : '"-${hero.figure}"'} '
            '(pale end ${hero.bar.pending}) and the chip '
            '${r.armour!.value} » ${r.armour!.after}; $why: $lost lost, '
            'the meter left at $left. $told',
      );
      expect(
        hero.figures.contains(0),
        isFalse,
        reason: '$name: at step $i the bar says "-0"',
      );
    }

    // Until the player's dice are down: the foes' dice against the meter
    // as it stands (the chip), by the engine's rule.
    for (var i = round.from; i < diceDown; i++) {
      final by = rule(w.log[i].armour!.value);
      says(
        i,
        by.lost,
        by.meter,
        'the dice against a meter of ${w.log[i].armour!.value}',
      );
    }
    // From the hand played until the first foe acts: what the foes' turn
    // then takes.
    final played = w.log.indexWhere(
      (r) => r.armour!.value == meterAsPlayed && !r.look.hand,
      confirmed,
    );
    expect(played < round.firstActing, isTrue);
    for (var i = played; i < round.firstActing; i++) {
      says(i, round.loss, blows.last.meterAfter, 'the foes\' turn takes');
    }
    // As the blows land, the bar never says more than is still to come.
    for (var i = round.firstActing; i < round.to; i++) {
      final hero = w.log[i].hero!;
      final left = hero.hp - w.log[round.to - 1].hero!.hp;
      expect(
        (hero.figure ?? 0) == left || hero.figure == null,
        isTrue,
        reason:
            '$name: at step $i (${_phaseOf(w.log[i].look)}) the hero '
            'is at ${hero.hp}, $left more is to come this round and the '
            'bar says "-${hero.figure}". $told',
      );
    }
    if (_printTrace) debugPrint('$name: $told');
    w.judge();
  }
}

/// Opens the plain floor with the meter on (a ranger of 3 armour reading
/// the foes in full, their blow set by [damage]) and plays one round.
Future<_MeterRound> _meterRound(
  WidgetTester tester,
  String name, {
  required int damage,
}) async {
  final w = await _open(
    tester,
    name,
    profession: 'ranger',
    prefs: _prefs(
      perception: 12,
      armour: 3,
      damage: damage,
      moves: const ['heavy_attack'],
      speed: 'quad',
      meter: true,
    ),
  );
  await w.fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
  await tester.tap(w.fight.rollButton.first);
  await w.fight.stepUntil((l) => l.faced && !l.inAir, 'the dice down');
  final diceDown = w.log.length;
  await w.fight.stepUntil((l) => l.decision, 'Reroll and Confirm');
  for (var i = 0; i < 4; i++) {
    await w.fight.step();
  }
  final die = w.now.die;
  final confirmed = w.log.length;
  await w.confirm();
  await w.foesTurn();
  final armour = tester
      .widget<FightBlock>(
        find.descendant(
          of: find.byKey(const Key('party_slot_$_hero')),
          matching: find.byType(FightBlock),
        ),
      )
      .armor!;
  return _MeterRound(
    w,
    _Round.first(w),
    armour,
    diceDown,
    confirmed,
    die.skip(die.indexOf('You') + 1).join(' '),
  );
}

/// What a fight's sheets say of the statuses (the witness), beside what the
/// bars showed.
class _Statuses {
  _Statuses(this.w);
  final _Watch w;

  /// Each time the board was the player's: who carried what by the sheets
  /// ("P", "S", "W"), and what the bars showed then.
  final samples = <({int step, Map<String, String> sheet, _Read bars})>[];

  /// The steps at which the player rolled.
  final rolls = <int>[];

  /// The turns the hero lost to a stun, and those lost while poisoned (the
  /// bar green: the stun is its ice rails, `hp_stun`).
  int lost = 0, lostPoisoned = 0;

  /// The steps a foe was stunned ("zz" on its die) with its bar green.
  int foeStunnedPoisoned = 0;
  bool _judged = false;

  void _judgeAll() {
    if (_judged) return;
    _judged = true;
    final name = w.name;
    final story = _story(w, 0, w.log.length);
    // The sheets against the bars, each time the board was the player's.
    for (final s in samples) {
      for (final e in s.sheet.entries) {
        final bar = s.bars.bars[e.key]!;
        // A stun never outlives the turn it takes: it is judged below.
        final said = e.value.replaceAll('S', '');
        expect(
          bar.signs.replaceAll('S', ''),
          said,
          reason:
              '$name: at step ${s.step} ${e.key}\'s sheet says '
              '"${e.value}" (P poison, S stun, W weaken) and its bar shows '
              '"${bar.signs}". $story',
        );
        expect(
          bar.tick,
          bar.poison,
          reason:
              '$name: at step ${s.step} ${e.key}\'s bar is '
              '${bar.poison ? '' : 'not '}green and its next tick is '
              '${bar.tick ? '' : 'not '}drawn',
        );
      }
    }
    // A foe's stun: its bar wears the stun's sign (the ice-blue fill or the
    // ice rails) exactly while its die wears "zz", poisoned or not.
    for (var i = 0; i < w.log.length; i++) {
      final r = w.log[i];
      for (final c in r.chips.values) {
        final bar = r.bars[c.view.enemyKey]!;
        if (c.view.stunned && bar.poison) foeStunnedPoisoned++;
        expect(
          bar.stun,
          c.view.stunned,
          reason:
              '$name: at step $i ${c.view.enemyKey}\'s die '
              '${c.view.stunned ? 'wears "zz" (stunned)' : 'is not stunned'} '
              'and its bar ${bar.stun ? 'shows' : 'does not show'} a stun '
              '(the ice-blue fill or the ice rails, hp_stun)'
              '${bar.poison ? '; the bar is green with poison' : ''}. '
              '$story',
        );
      }
    }
    // The hero's stun: it comes in the foes' turn and takes the hero's next
    // turn as the next round is thrown. The bar shows a stun at the end of a
    // round exactly when the turn of the round after is lost (no roll in
    // it), poisoned or not.
    final throws = [
      for (var i = 0; i < w.log.length; i++)
        if (w.log[i].look.banner && (i == 0 || !w.log[i - 1].look.banner)) i,
    ];
    for (var k = 1; k + 1 < throws.length; k++) {
      final end = throws[k] - 1;
      final hero = w.log[end].hero!;
      final rolled = rolls.any((r) => r > throws[k] && r < throws[k + 1]);
      if (!rolled) lost++;
      if (!rolled && hero.poison) lostPoisoned++;
      expect(
        hero.stun,
        !rolled,
        reason:
            '$name: the hero '
            '${rolled ? 'rolled in' : 'lost the turn of'} the round thrown '
            'at step ${throws[k]} and the hero\'s bar '
            '${hero.stun ? 'showed' : 'did not show'} a stun (the ice-blue '
            'fill or the ice rails, hp_stun) at the end of the round '
            'before (step $end)'
            '${hero.poison ? '; the bar was green with poison' : ''}. '
            '$story',
      );
    }
  }

  /// The verdict, and that each status of [wanted] was seen coming (and
  /// [going]) on one of [ids].
  void judge({
    required List<String> ids,
    required String wanted,
    bool going = true,
  }) {
    _judgeAll();
    final name = w.name;
    final story = _story(w, 0, w.log.length);
    String signsAt(_Read r, String id) => r.bars[id]!.signs;
    for (final letter in wanted.split('')) {
      final on = w.log.indexWhere(
        (r) => ids.any((id) => signsAt(r, id).contains(letter)),
      );
      expect(
        on,
        greaterThanOrEqualTo(0),
        reason:
            '$name: "$letter" never showed on $ids: the case would '
            'check nothing of it. $story',
      );
      final id = ids.firstWhere(
        (id) => signsAt(w.log[on], id).contains(letter),
      );
      if (going) {
        expect(
          w.log.skip(on).any((r) => !signsAt(r, id).contains(letter)),
          isTrue,
          reason:
              '$name: "$letter" never left $id\'s bar in the rounds '
              'watched: its going is not seen. $story',
        );
      }
      if (letter != 'S') {
        expect(
          samples.any((s) => (s.sheet[id] ?? '').contains(letter)),
          isTrue,
          reason: '$name: no sheet was read while $id carried "$letter"',
        );
      } else if (id == _hero) {
        expect(
          lost,
          greaterThan(0),
          reason: '$name: the hero never lost a turn to a stun. $story',
        );
      }
    }
  }
}

/// Plays [hands] hands; each time the board is the player's, reads the
/// hero's sheet and each foe's (what they carry), then rolls and confirms.
Future<_Statuses> _watchStatuses(_Watch w, {required int hands}) async {
  final tester = w.tester;
  final out = _Statuses(w);
  Future<void> steps(int n) async {
    for (var i = 0; i < n; i++) {
      await w.fight.step();
    }
  }

  Future<void> close() async {
    await tester.tapAt(const Offset(20, 20));
    await steps(8);
    expect(
      find.byType(BottomSheet),
      findsNothing,
      reason: '${w.name}: the sheet did not close',
    );
  }

  for (var hand = 0; hand < hands; hand++) {
    // A stunned hero's turn is lost: the board comes back a round later.
    await w.fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
    final bars = w.now;
    final sheet = <String, String>{};
    // The hero's sheet: the marks of what acts on them.
    await tester.tap(
      find.byKey(const Key('party_slot_$_hero')),
      warnIfMissed: false,
    );
    await steps(8);
    final heroSheet = find.byKey(const Key('tower_hero_sheet_$_hero'));
    expect(
      heroSheet,
      findsOneWidget,
      reason: '${w.name}: the hero\'s sheet did not open',
    );
    final marks = {
      for (final e
          in find
              .descendant(of: heroSheet, matching: find.byType(FightEffectChip))
              .evaluate())
        (e.widget as FightEffectChip).effect,
    };
    sheet[_hero] =
        '${marks.contains(FightEffect.poison) ? 'P' : ''}'
        '${marks.contains(FightEffect.stun) ? 'S' : ''}'
        '${marks.contains(FightEffect.weaken) ? 'W' : ''}';
    await close();
    // Each foe's sheet: a pill per status.
    for (final foe in [_foeA, _foeB]) {
      await tester.tap(w.slot(foe), warnIfMissed: false);
      await steps(8);
      final foeSheet = find.byType(BottomSheet);
      expect(
        foeSheet,
        findsOneWidget,
        reason: '${w.name}: $foe\'s sheet did not open',
      );
      bool has(IconData icon) => find
          .descendant(of: foeSheet, matching: find.byIcon(icon))
          .evaluate()
          .isNotEmpty;
      sheet[foe] =
          '${has(Icons.coronavirus) ? 'P' : ''}'
          '${has(Icons.flash_on) ? 'S' : ''}'
          '${has(Icons.trending_down) ? 'W' : ''}';
      await close();
    }
    out.samples.add((step: w.log.length, sheet: sheet, bars: bars));
    if (_printTrace) debugPrint('${w.name} ${w.log.length}: sheets $sheet');
    out.rolls.add(w.log.length);
    await w.roll();
    await w.confirm();
    await w.fight.stepUntil((l) => l.foesTurn, 'the foes\' turn');
  }
  // The last hand's foes' turn, and the throw after it.
  await w.fight.stepUntil((l) => !l.foesTurn && l.rollEnabled, 'Roll to tap');
  return out;
}

/// What each foe's die shows as the fight begins (FoeDieChip.view.tier).
Map<String, TelegraphTier> _dieTiers(_Watch w) => {
  for (final c in w.log.first.chips.values) c.view.enemyKey: c.view.tier,
};

/// The hero's bar against the foes' dice at every step of [round]: the bar
/// says a number exactly when a die shows one for a blow that falls on the
/// hero this round, and the number is the dice's sum.
///
/// A die counts while it is read in full, aimed at the hero, shows a blow
/// (a strike, or a wind-up released: not one being charged, a guard or a
/// heal), is not stunned ("zz") nor broken, and its blow has not landed
/// (its foe has not acted). While a foe acts its blow lands at some step:
/// the bar may count it or not. The heroes of these cases wear no armour
/// and raise no block, so what lands is what the die says.
void _judgeBarAgainstDice(_Watch w, _Round round, {int? to}) {
  var spoke = 0;
  for (var i = round.from; i < (to ?? round.to); i++) {
    final r = w.log[i];
    var must = 0, may = 0;
    final dice = <String>[];
    for (final c in r.chips.values) {
      final v = c.view;
      final face = foeLandedFaceOf(v);
      final damage = face?.damage ?? 0;
      final said = r.bars[v.enemyKey]!.dieSays;
      final full = v.tier == TelegraphTier.full;
      // The die's own words and what it holds agree (the number only at a
      // full read).
      expect(
        said,
        full && damage > 0 ? damage : null,
        reason:
            '${w.name}: at step $i ${v.enemyKey}\'s die (read at '
            '${v.tier.name}, a ${face?.category?.name ?? 'hidden'} face of '
            '$damage) is written '
            '${said == null ? 'with no number' : '"-$said"'} under its '
            'bar. ${_story(w, i - 1, i + 1)}',
      );
      final blow =
          full &&
          damage > 0 &&
          v.targetId == _hero &&
          (face!.intent == EnemyIntent.attack || v.locked) &&
          !v.stunned &&
          !v.broken;
      dice.add(
        '${v.enemyKey} ${v.tier.name}'
        '${face?.category == null ? '' : ' ${face!.category!.name}'}'
        '${full && damage > 0 ? ' -$damage' : ''}'
        '${c.acting
            ? ' (acting)'
            : c.done
            ? ' (done)'
            : ''}'
        '${v.stunned ? ' (stunned)' : ''}',
      );
      if (!blow || c.done) continue;
      if (c.acting) {
        may += damage;
      } else {
        must += damage;
      }
    }
    final hero = r.hero!;
    final figure = hero.figure ?? 0;
    if (figure > 0) spoke++;
    expect(
      figure == must || figure == must + may,
      isTrue,
      reason:
          '${w.name}: at step $i (${_phaseOf(r.look)}) the hero\'s bar '
          'says ${hero.figure == null ? 'no loss' : '"-$figure"'} and the '
          'foes\' dice show ${must == 0 && may == 0 ? 'no blow to come' : 'a blow of $must to come${may > 0 ? ' (and $may landing)' : ''}'} '
          '($dice): the bar does not follow the dice. '
          '${_story(w, i - 2, i + 1)}',
    );
    expect(
      hero.pale,
      figure > 0,
      reason:
          '${w.name}: at step $i the bar\'s pale end and its number '
          'disagree',
    );
  }
  if (_printTrace) debugPrint('${w.name}: the bar spoke at $spoke steps');
}

/// One round of a watch: from the foes' throw to the step before the next.
class _Round {
  _Round(this.w, this.from, this.to)
    : firstActing = w.log.indexWhere((r) => r.anyActing, from);
  final _Watch w;
  final int from, to, firstActing;

  /// The watch's first round (the fight's first throw at step 0).
  factory _Round.first(_Watch w) {
    var i = 0;
    while (i < w.log.length && w.log[i].look.banner) {
      i++;
    }
    final next = w.log.indexWhere((r) => r.look.banner, i);
    expect(next, greaterThan(0), reason: '${w.name}: the next throw');
    return _Round(w, 0, next);
  }

  /// Every round of the watch that was seen to its end (the next throw).
  static List<_Round> all(_Watch w) {
    final throws = [
      for (var i = 0; i < w.log.length; i++)
        if (w.log[i].look.banner && (i == 0 || !w.log[i - 1].look.banner)) i,
    ];
    return [
      for (var k = 0; k + 1 < throws.length; k++)
        _Round(w, throws[k], throws[k + 1]),
    ];
  }

  int _hp(int at) => w.log[at].hero!.hp;

  /// The health the hero lost in the foes' turn.
  int get loss => _hp(firstActing - 1) - _hp(to - 1);

  /// The health the hero lost from [foe]'s die lighting up to the next
  /// foe's (or the round's end).
  int lossWhile(String foe) {
    final start = w.log.indexWhere((r) => r.acting(foe), firstActing);
    if (start < 0 || start >= to) return 0;
    var end = start;
    while (end < to && (w.log[end].acting(foe) || !w.log[end].anyActing)) {
      end++;
    }
    return _hp(start - 1) - _hp(end - 1);
  }
}

/// The readings from [from] to [to], as runs of the same picture.
String _story(_Watch w, int from, int to) {
  final out = StringBuffer('Seen:');
  var last = '';
  for (var i = max(0, from); i < min(to, w.log.length); i++) {
    final s = '${w.log[i]}';
    if (s == last) continue;
    out.write(' [$i: $s]');
    last = s;
  }
  return '$out';
}
