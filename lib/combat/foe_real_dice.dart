// The foes' own dice, as rules (the user's Option B of 5 December 2026,
// UX's storyboard "each foe throws its own plated die, one after
// another"): a trial, OFF ([foeRealDiceLive]).
//
// Every foe has a die from the player's set (dice.json, so it shows Art's
// plates): [foeDieOf] reads the foe's own `dieId` when it has one, else
// picks by its kind, its clan and whether it is a boss. With the trial on,
// a foe's turn is that die's roll ([rollFoeDie]): the face's type picks the
// move, from the foe's own moves:
// - Attack: its plain blow or one of its attacking moves (by their odds);
// - Skill (and Mana): one of its special moves (a wind-up, a rally, a
//   tamper, an attacking skill), else its blow;
// - Defend: its guard move, else a plain guard ([foePlainGuardSkill]);
// - Heal: its heal move, else its guard, else a plain guard.
// A move still gated by health (OnLowHealth) or by an element just hit
// (OnHitByElement) counts only while its gate is open.
//
// One roll per foe, in turn order, from the fight's own random, so the
// screen throws them one at a time. With the trial off nothing here is
// called: today's draws, seeds, saves and sweeps are unchanged.

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../l10n/app_locale.dart';
import 'combat_engine.dart';
import 'status_effect.dart' show StatusEffect;

/// Whether the foes' own dice decide their turns (the trial).
const bool foeRealDiceLive = false;

@visibleForTesting
bool? foeRealDiceOverride;

/// Whether the trial is on (saved with a Tower climb as it begins).
bool get foeRealDiceOn => foeRealDiceOverride ?? foeRealDiceLive;

/// The skill a plain guard plays (skills.json): a foe with no guard of its
/// own sets its feet.
const String foePlainGuardSkill = 'brace';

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
    ('Skill', 0.6)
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
    ('Attack', 1.0)
  ],
  'berserker_die': [
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.4),
    ('Attack', 1.0)
  ],
  'bulwark_die': [
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Attack', 0.8),
    ('Skill', 0.6),
    ('Heal', 0.6)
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
    ('Heal', 1.0)
  ],
  'cinder_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Defend', 0.7),
    ('Skill', 0.7),
    ('Attack', 0.9),
    ('Defend', 0.5)
  ],
  'court_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.8),
    ('Skill', 0.6),
    ('Defend', 1.0),
    ('Attack', 0.9),
    ('Skill', 0.5),
    ('Mana', 0.5)
  ],
  'flame_die': [
    ('Skill', 0.8),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Heal', 0.6),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Skill', 0.6)
  ],
  'frost_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Mana', 0.6),
    ('Heal', 0.6),
    ('Skill', 0.5),
    ('Attack', 1.0),
    ('Defend', 1.0)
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
    ('Heal', 1.0)
  ],
  'greenwood_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Mana', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0)
  ],
  'grosh_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Heal', 0.5)
  ],
  'headsman_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Defend', 1.0)
  ],
  'holy_die': [
    ('Heal', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Skill', 0.5),
    ('Mana', 0.8)
  ],
  'hound_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Defend', 1.0),
    ('Skill', 1.0),
    ('Heal', 1.0)
  ],
  'huntsman_die': [
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Skill', 0.3),
    ('Defend', 1.0),
    ('Skill', 0.4),
    ('Attack', 1.0),
    ('Defend', 1.0)
  ],
  'iron_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6)
  ],
  'lantern_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.8),
    ('Defend', 1.0),
    ('Attack', 0.9),
    ('Skill', 0.6)
  ],
  'liora_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Heal', 0.6),
    ('Skill', 0.4)
  ],
  'malrik_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Skill', 0.4)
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
    ('Attack', 1.0)
  ],
  'pilgrim_die': [
    ('Heal', 1.0),
    ('Mana', 0.8),
    ('Attack', 1.0),
    ('Skill', 0.3),
    ('Skill', 0.5),
    ('Defend', 0.8)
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
    ('Attack', 1.0)
  ],
  'shadow_die': [
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.6),
    ('Skill', 0.4)
  ],
  'starter_die': [
    ('Attack', 1.0),
    ('Attack', 1.0),
    ('Skill', 0.6),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6)
  ],
  'stone_die': [
    ('Attack', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.4)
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
    ('Attack', 1.0)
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
    ('Heal', 0.8)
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
    ('Heal', 1.0)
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
    ('Heal', 1.0)
  ],
  'tide_die': [
    ('Heal', 0.8),
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Skill', 0.6),
    ('Attack', 1.0),
    ('Skill', 0.6)
  ],
  'tobin_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.4),
    ('Skill', 0.4),
    ('Heal', 0.6)
  ],
  'twinfang_die': [
    ('Attack', 1.0),
    ('Skill', 0.4),
    ('Skill', 0.5),
    ('Skill', 0.6)
  ],
  'vess_die': [
    ('Attack', 1.0),
    ('Defend', 1.0),
    ('Skill', 0.5),
    ('Skill', 0.5),
    ('Skill', 0.3),
    ('Heal', 0.5),
    ('Attack', 1.0),
    ('Defend', 1.0)
  ],
  'vigil_die': [
    ('Attack', 1.0),
    ('Defend', 0.9),
    ('Heal', 0.9),
    ('Skill', 0.6),
    ('Skill', 0.5),
    ('Mana', 0.4),
    ('Skill', 0.6),
    ('Attack', 1.0)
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
    return switch (kind) {
      'void' => 'tearglass_die',
      'person' => 'tally_die',
      _ => 'tempest_die',
    };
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
  });

  final String dieId;
  final int face;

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
  AppLanguage language = AppLanguage.en,
  List<StatusEffect> activeEffects = const [],
  Set<String> elementsHitThisRound = const {},
}) {
  final dieId = foeDieOf(enemyId, enemy);
  final faces = foeDieFaces[dieId]!;
  final total = faces.fold<double>(0, (n, f) => n + f.$2);
  var roll = random.nextDouble() * total;
  var face = faces.length - 1;
  for (var i = 0; i < faces.length; i++) {
    roll -= faces[i].$2;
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
      'OnHitByElement' =>
        elementsHitThisRound.contains(m['requiredElement']?.toString() ?? ''),
      _ => true,
    };
    if (gate) open.add((m, enemyIntentOf(skill)));
  }
  List<Map<String, dynamic>> of(Set<EnemyIntent> intents) => [
        for (final (m, intent) in open)
          if (intents.contains(intent)) m,
      ];
  final attacks = of({EnemyIntent.attack});
  final specials = of({
    EnemyIntent.charge,
    EnemyIntent.rally,
    EnemyIntent.tamper,
    EnemyIntent.attack,
  });
  final guards = of({EnemyIntent.guard});
  final heals = of({EnemyIntent.heal});

  // The plain blow weighs as a move that always fires.
  Map<String, dynamic>? pick(List<Map<String, dynamic>> moves,
      {bool withBlow = false}) {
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

  final plainGuard = skills.containsKey(foePlainGuardSkill)
      ? <String, dynamic>{'skillID': foePlainGuardSkill}
      : null;
  final chosen = switch (type) {
    'Attack' => pick(attacks, withBlow: true),
    'Defend' => pick(guards) ?? plainGuard,
    'Heal' => pick(heals) ?? pick(guards) ?? plainGuard,
    _ => pick(specials) ?? pick(attacks, withBlow: true),
  };
  final move = resolveEnemyMove(
    enemy: {
      ...enemy,
      'skillMoves': [
        if (chosen != null) {...chosen, 'condition': 'Always'},
      ],
    },
    skills: skills,
    enemyCurrentHealth: enemyCurrentHealth,
    enemyMaxHealth: enemyMaxHealth,
    random: random,
    language: language,
    activeEffects: activeEffects,
    elementsHitThisRound: elementsHitThisRound,
  );
  return FoeDieRoll(dieId: dieId, face: face, faceType: type, move: move);
}
