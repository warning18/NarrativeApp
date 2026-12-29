// The foes' own dice, as rules (the user's Option B of 5 December 2026,
// UX's storyboard "each foe throws its own plated die, one after
// another"): a trial, OFF ([foeRealDiceLive]).
//
// Every foe has a die from the player's set (dice.json, so it shows Art's
// plates): [foeDieOf] reads the foe's own `dieId` when it has one, else
// picks by its kind, its clan and whether it is a boss. With the trial on,
// a foe's turn is that die's roll ([rollFoeDie]): the face's type picks the
// move, from the foe's own moves:
// - Attack: its usual turn, by its own moves' odds (resolveEnemyMove);
// - Skill (and Mana): its special moves (a wind-up, a rally, a tamper, an
//   attacking skill) at their own odds, else its blow;
// - Defend: its guard move when at [foeGuardFaceHealth] or under, else its
//   usual turn;
// - Heal: its heal move when at [foeHealFaceHealth] or under, else its
//   usual turn.
// An Attack face weighs [foeAttackFaceWeight] times its weight on the
// player's die (the retune of v2.10.197).
// A move still gated by health (OnLowHealth) or by an element just hit
// (OnHitByElement) counts only while its gate is open.
//
// One roll per foe, in turn order, from the fight's own random, so the
// screen throws them one at a time. With the trial off nothing here is
// called: today's draws, seeds, saves and sweeps are unchanged.

import 'dart:math';

import 'package:flutter/foundation.dart' show Listenable, visibleForTesting;

import '../l10n/app_locale.dart';
import 'combat_engine.dart';
import 'status_effect.dart' show StatusEffect;

/// Whether the foes' own dice decide their turns (the trial).
const bool foeRealDiceLive = true;

@visibleForTesting
bool? foeRealDiceOverride;

/// Whether the trial is on (saved with a Tower climb as it begins).
bool get foeRealDiceOn => foeRealDiceOverride ?? foeRealDiceLive;

/// How much more an Attack face weighs on a foe's die than on the player's
/// (the retune of v2.10.197): the foes keep the player's plates and their
/// faces, and attack about as often as their own moves made them.
const double foeAttackFaceWeightLive = 1.0;

/// What the trial puts on a foe's blows (its `damage`), so that its turns
/// deal what they dealt without its die: the Skill, Defend and Heal faces
/// steer it to moves that do not strike (a rally, a curse, a guard, a heal)
/// more often than its own odds did. By the hero's calling, as each calling's
/// climb came out of the sweep without the trial (v2.10.393: 3,000 seeds a
/// calling, Heat 0 and 3, the same seeds; a foe die's blow ×1.02 left every
/// calling stronger, ×1.04 every one weaker, the zero between them).
const Map<String, double> foeDieDamageScaleByCalling = {
  'mage': 1.036,
  'warrior': 1.024,
  'rogue': 1.031,
  'cleric': 1.024,
  'ranger': 1.017,
};
@visibleForTesting
double? foeDieDamageScaleOverride;

/// The scale a foe die's blows take against a hero of [calling].
double foeDieDamageScaleOf(String calling) =>
    foeDieDamageScaleOverride ?? foeDieDamageScaleByCalling[calling] ?? 1.0;

/// The sweep's ablations of the trial's three knobs (null: the live value).
@visibleForTesting
double? foeAttackFaceWeightOverride;
@visibleForTesting
double? foeHealFaceHealthOverride;
@visibleForTesting
double? foeGuardFaceHealthOverride;

double get foeAttackFaceWeight =>
    foeAttackFaceWeightOverride ?? foeAttackFaceWeightLive;

/// The health (in percent) at or under which a Heal face makes a foe heal;
/// above it, the face plays the foe's usual turn (the retune of v2.10.197).
const double foeHealFaceHealthLive = 50;
double get foeHealFaceHealth =>
    foeHealFaceHealthOverride ?? foeHealFaceHealthLive;

/// The health (in percent) at or under which a Defend face makes a foe
/// guard; above it, the face plays its usual turn (the retune of v2.10.197).
const double foeGuardFaceHealthLive = 75;
double get foeGuardFaceHealth =>
    foeGuardFaceHealthOverride ?? foeGuardFaceHealthLive;

/// The Tower's floor bosses and the Green Descent's mid boss and heart
/// (tower_tables.dart's towerBosses; tower_descent.dart's guardians): a
/// boss's die too.
const Set<String> towerBossEnemyIds = {
  'inquisition_legate',
  'claimant_morrow',
  'void_sovereign',
  'descent_bone_keeper',
  'descent_gardener',
};

/// Each die's faces, their type and weight (dice.json, as the player's
/// rolls read them; test/foe_real_dice_test.dart keeps them equal).
const Map<String, List<(String, double)>> foeDieFaces = {
  'apprentice_die': [
    ('Mana', 1.0),
    ('Skill', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
  ],
  'arcane_die': [
    ('Skill', 0.7),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Mana', 0.8),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Attack', 1.0),
  ],
  'berserker_die': [
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.4),
    ('Attack', 1.0),
  ],
  'bulwark_die': [
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Attack', 0.8),
    ('Skill', 0.6),
    ('Heal', 0.6),
  ],
  'chorus_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
  ],
  'cinder_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Defend', 0.7),
    ('Skill', 0.7),
    ('Attack', 0.9),
    ('Defend', 0.5),
  ],
  'court_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.8),
    ('Skill', 0.6),
    ('Defend', 1.0),
    ('Attack', 0.9),
    ('Skill', 0.5),
    ('Mana', 0.5),
  ],
  'flame_die': [
    ('Skill', 0.8),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Heal', 0.6),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Skill', 0.6),
  ],
  'frost_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Mana', 0.6),
    ('Heal', 0.6),
    ('Skill', 0.5),
    ('Attack', 1.0),
    ('Defend', 1.0),
  ],
  'gambler_die': [
    ('Attack', 0.6),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Heal', 0.8),
    ('Mana', 0.6),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
  ],
  'greenwood_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Mana', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
  ],
  'grosh_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Heal', 0.5),
  ],
  'headsman_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Defend', 1.0),
  ],
  'holy_die': [
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Skill', 0.5),
    ('Mana', 0.8),
  ],
  'hound_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Defend', 1.0),
    ('Skill', 1.0),
    ('Heal', 1.0),
  ],
  'huntsman_die': [
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Skill', 0.3),
    ('Defend', 1.0),
    ('Skill', 0.4),
    ('Attack', 1.0),
    ('Defend', 1.0),
  ],
  'iron_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
  ],
  'lantern_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.8),
    ('Defend', 1.0),
    ('Attack', 0.9),
    ('Skill', 0.6),
  ],
  'liora_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Heal', 0.6),
    ('Skill', 0.4),
  ],
  'malrik_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Skill', 0.4),
  ],
  'ossuary_die': [
    ('Attack', 1.1),
    ('Defend', 0.7),
    ('Heal', 0.6),
    ('Skill', 0.8),
    ('Skill', 0.5),
    ('Skill', 0.8),
    ('Attack', 1.0),
    ('Defend', 0.6),
    ('Heal', 0.6),
    ('Attack', 1.0),
  ],
  'pilgrim_die': [
    ('Heal', 1.0),
    ('Mana', 0.8),
    ('Attack', 1.0),
    ('Skill', 0.3),
    ('Skill', 0.5),
    ('Defend', 0.8),
  ],
  'sage_die': [
    ('Mana', 1.0),
    ('Mana', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Heal', 0.6),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
  ],
  'shadow_die': [
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.6),
    ('Skill', 0.4),
  ],
  'starter_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
  ],
  'stone_die': [
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.4),
  ],
  'storm_die': [
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Defend', 0.6),
    ('Skill', 0.6),
    ('Attack', 1.0),
  ],
  'tally_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Defend', 0.8),
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Heal', 0.8),
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Defend', 0.8),
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Heal', 0.8),
  ],
  'tearglass_die': [
    ('Attack', 1.2),
    ('Defend', 0.6),
    ('Skill', 0.7),
    ('Heal', 0.5),
    ('Skill', 0.6),
    ('Skill', 0.35),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
  ],
  'tempest_die': [
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Mana', 0.6),
    ('Defend', 1.0),
    ('Skill', 0.4),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
  ],
  'tide_die': [
    ('Heal', 0.8),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Skill', 0.6),
  ],
  'tobin_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Skill', 0.4),
    ('Heal', 0.6),
  ],
  'twinfang_die': [
    ('Attack', 1.0),
    ('Skill', 0.4),
    ('Skill', 0.5),
    ('Skill', 0.6),
  ],
  'vess_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.3),
    ('Heal', 0.5),
    ('Attack', 1.0),
    ('Defend', 1.0),
  ],
  'vigil_die': [
    ('Attack', 1.0),
    ('Defend', 0.9),
    ('Heal', 0.9),
    ('Skill', 0.6),
    ('Skill', 0.5),
    ('Mana', 0.4),
    ('Skill', 0.6),
    ('Attack', 1.0),
  ],
  'void_die': [('Skill', 0.35), ('Skill', 0.7), ('Heal', 0.8), ('Attack', 1.2)],
};

/// The die [enemy] (record of [enemyId]) throws: its own `dieId`, else by
/// its kind, its clan, a boss's twelve-faced die (the solo bosses and the
/// Tower's floor bosses), the Green Descent's
/// greenwood and lantern.
String foeDieOf(String enemyId, Map<String, dynamic> enemy) {
  final own = enemy['dieId']?.toString() ?? '';
  if (own.isNotEmpty && foeDieFaces.containsKey(own)) return own;
  final kind = enemy['kind']?.toString() ?? '';
  final pack = enemy['packEligible'] == true;
  if (enemyId == 'descent_lantern_husk') return 'lantern_die';
  if (enemy['descentOnly'] == true && kind == 'beast') return 'greenwood_die';
  // The story's and the Tower's bosses (the solo fights), not every foe
  // with a phase.
  if (soloOnlyEnemyIds.contains(enemyId) ||
      towerBossEnemyIds.contains(enemyId)) {
    // The person bosses threw the tally die until v2.10.399: it has no
    // Skill face, so their specials had none to land on.
    return kind == 'void' ? 'tearglass_die' : 'tempest_die';
  }
  return switch (kind) {
    'beast' => pack ? 'twinfang_die' : 'hound_die',
    'construct' => 'stone_die',
    'undead' => 'ossuary_die',
    'void' => 'void_die',
    'angel' => 'holy_die',
    'demon' => 'shadow_die',
    'giant' => 'frost_die',
    _ => switch (enemy['faction']?.toString() ?? '') {
        'dominion' => 'court_die',
        'vigil' => 'vigil_die',
        'crows' => 'gambler_die',
        'compact' => 'cinder_die',
        'penitents' => 'pilgrim_die',
        'mire' => 'huntsman_die',
        'choir' => 'chorus_die',
        'pit' => 'berserker_die',
        'giants' => 'frost_die',
        'tidekin' => 'tide_die',
        _ => pack ? 'starter_die' : 'iron_die',
      },
  };
}

/// One foe's throw: its die, the face it landed on (an index into
/// [foeDieFaces]), that face's type and the move it plays.
class FoeDieRoll {
  const FoeDieRoll({
    required this.dieId,
    required this.face,
    required this.faceType,
    required this.move,
    int? rolledFace,
  }) : rolledFace = rolledFace ?? face;

  final String dieId;

  /// The face shown: the move's ([foeShownFace], v2.10.399).
  final int face;

  /// The face the throw drew, which steered the move; [face] when it got
  /// its way.
  final int rolledFace;

  /// 'Attack', 'Defend', 'Skill', 'Heal' or 'Mana'.
  final String faceType;
  final EnemyMoveResult move;
}

/// [enemy]'s turn by its die ([foeDieOf]): one draw for the face, one for
/// the move among those its type allows (none when only one fits).
FoeDieRoll rollFoeDie({
  required String enemyId,
  required Map<String, dynamic> enemy,
  required Map<String, dynamic> skills,
  required int enemyCurrentHealth,
  required int enemyMaxHealth,
  required Random random,
  String heroCalling = '',
  AppLanguage language = AppLanguage.en,
  List<StatusEffect> activeEffects = const [],
  Set<String> elementsHitThisRound = const {},
}) {
  final dieId = foeDieOf(enemyId, enemy);
  final faces = foeDieFaces[dieId]!;
  double weightOf((String, double) f) =>
      f.$2 * (f.$1 == 'Attack' ? foeAttackFaceWeight : 1.0);
  final total = faces.fold<double>(0, (n, f) => n + weightOf(f));
  var roll = random.nextDouble() * total;
  var face = faces.length - 1;
  for (var i = 0; i < faces.length; i++) {
    roll -= weightOf(faces[i]);
    if (roll < 0) {
      face = i;
      break;
    }
  }
  final type = faces[face].$1;

  final healthPercent =
      enemyMaxHealth <= 0 ? 100.0 : enemyCurrentHealth / enemyMaxHealth * 100;
  final open = <(Map<String, dynamic>, EnemyIntent)>[];
  for (final m
      in (enemy['skillMoves'] as List?)?.cast<Map<String, dynamic>>() ??
          const <Map<String, dynamic>>[]) {
    final skill = skills[m['skillID']?.toString() ?? ''];
    if (skill is! Map<String, dynamic>) continue;
    final gate = switch (m['condition']?.toString() ?? 'Always') {
      'OnLowHealth' =>
        healthPercent <= ((m['healthThreshold'] as num?)?.toDouble() ?? 0),
      'OnHitByElement' => elementsHitThisRound.contains(
          m['requiredElement']?.toString() ?? '',
        ),
      _ => true,
    };
    if (gate) open.add((m, enemyIntentOf(skill)));
  }
  List<Map<String, dynamic>> of(Set<EnemyIntent> intents) => [
        for (final (m, intent) in open)
          if (intents.contains(intent)) m,
      ];
  final specials = of({
    EnemyIntent.charge,
    EnemyIntent.rally,
    EnemyIntent.tamper,
    EnemyIntent.attack,
  });
  final guards = of({EnemyIntent.guard});
  final heals = of({EnemyIntent.heal});

  // The plain blow weighs as a move that always fires.
  Map<String, dynamic>? pick(
    List<Map<String, dynamic>> moves, {
    bool withBlow = false,
  }) {
    if (moves.isEmpty) return null;
    final weights = [
      for (final m in moves) max(1.0, (m['chance'] as num?)?.toDouble() ?? 100),
      if (withBlow) 100.0,
    ];
    if (weights.length == 1) return moves.first;
    var r = random.nextDouble() * weights.fold<double>(0, (a, b) => a + b);
    for (var i = 0; i < weights.length; i++) {
      r -= weights[i];
      if (r < 0) return i < moves.length ? moves[i] : null;
    }
    return withBlow ? null : moves.last;
  }

  // An Attack face, and any face the foe has no move for, plays its usual
  // turn (resolveEnemyMove, its own odds); the others steer it to a move of
  // their kind (the retune of v2.10.197).
  final chosen = switch (type) {
    'Attack' => null,
    // A guard only for a foe that has taken a beating.
    'Defend' => healthPercent <= foeGuardFaceHealth ? pick(guards) : null,
    // A heal only for a foe hurt enough to want one.
    'Heal' => healthPercent <= foeHealFaceHealth ? pick(heals) : null,
    _ => null,
  };
  // A Skill (or Mana) face plays the foe's special moves at their own odds
  // (a wind-up or a curse is not forced); with none firing, its blow.
  final skillTurn = (type == 'Skill' || type == 'Mana') && specials.isNotEmpty;
  final base = (enemy['damage'] as num?)?.toDouble();
  final scale = foeDieDamageScaleOf(heroCalling);
  if (base != null && scale != 1.0) {
    enemy = {...enemy, 'damage': (base * scale).round()};
  }
  final move = resolveEnemyMove(
    enemy: chosen != null
        ? {
            ...enemy,
            'skillMoves': [
              {...chosen, 'condition': 'Always'},
            ],
          }
        : skillTurn
            ? {...enemy, 'skillMoves': specials}
            : enemy,
    skills: skills,
    enemyCurrentHealth: enemyCurrentHealth,
    enemyMaxHealth: enemyMaxHealth,
    random: random,
    language: language,
    activeEffects: activeEffects,
    elementsHitThisRound: elementsHitThisRound,
  );
  // The face shown is the move's (v2.10.399): the landed face only steers
  // the move, and a face that didn't get its way (a heal for an unhurt foe,
  // a Skill face whose specials held back) shows the face of the move
  // played. No extra draw: every move is as before.
  final shown = foeShownFace(faces, face, foeFaceTypeOfMove(move));
  return FoeDieRoll(
    dieId: dieId,
    face: shown,
    faceType: faces[shown].$1,
    move: move,
    rolledFace: face,
  );
}

/// The face type of the move [move] plays: the plain blow an Attack, a
/// guard a Defend, a heal a Heal, every special (a spell, a wind-up, a
/// rally, a curse) a Skill.
String foeFaceTypeOfMove(EnemyMoveResult move) {
  if (move.skillId.isEmpty) return 'Attack';
  return switch (move.intent) {
    EnemyIntent.guard => 'Defend',
    EnemyIntent.heal => 'Heal',
    _ => 'Skill',
  };
}

/// The face of [faces] shown for a move of [type]: [landed] if it is of
/// that type (a Mana face counts as a Skill face), else the heaviest face of
/// that type (the first on a tie; a Skill before a Mana), else [landed].
int foeShownFace(List<(String, double)> faces, int landed, String type) {
  bool fits(String t) => t == type || (type == 'Skill' && t == 'Mana');
  if (fits(faces[landed].$1)) return landed;
  var best = -1;
  for (final want in type == 'Skill' ? ['Skill', 'Mana'] : [type]) {
    for (var i = 0; i < faces.length; i++) {
      if (faces[i].$1 != want) continue;
      if (best < 0 || faces[i].$2 > faces[best].$2) best = i;
    }
    if (best >= 0) return best;
  }
  return landed;
}

// --- The view's hooks (v2.10.393, for UX-2's foe dice) -------------------

/// Where one foe's throw stands in the round.
enum FoeDieStep {
  /// Thrown (its face landed), its turn still to come.
  landed,

  /// Its turn playing now: the move the face chose.
  acting,

  /// Its turn played.
  done,
}

/// One foe's throw this round, as the screen draws it.
class FoeDieThrowView {
  const FoeDieThrowView({
    required this.enemyKey,
    required this.enemyId,
    required this.dieId,
    required this.face,
    required this.faceType,
    required this.step,
  });

  /// The foe on the board (the fight's own key for it) and its record.
  final String enemyKey;
  final String enemyId;

  /// Its die (dice.json, Art's plate) and the face it landed on (an index
  /// into the die's faces), with that face's type.
  final String dieId;
  final int face;
  final String faceType;
  final FoeDieStep step;
}

/// The open fight's foe dice, for the screen (null with no fight on the
/// foes' own dice open).
class FoeRealDiceApi {
  const FoeRealDiceApi({
    required this.changes,
    required this.throws,
    required this.foesTurn,
  });

  /// Fires whenever a throw lands, a foe starts or ends its turn.
  final Listenable changes;

  /// This round's throws, in the order the foes act.
  final List<FoeDieThrowView> Function() throws;

  /// Whether the foes are throwing or acting: the player's Roll waits until
  /// it is false.
  final bool Function() foesTurn;

  /// The foe acting now, if any.
  FoeDieThrowView? get acting {
    for (final t in throws()) {
      if (t.step == FoeDieStep.acting) return t;
    }
    return null;
  }
}

FoeRealDiceApi? foeRealDiceApi;
