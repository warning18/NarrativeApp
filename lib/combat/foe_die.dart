// The foes' dice (version B, the user's go of 4 December 2026): a round
// opens with the foes' phase, each foe throwing a die that lands on the move
// it already rolled for its next turn (the fight's _preRollMoveFor), then
// the player's turn as before. The die is a picture of that roll: its faces
// are the foe's moves in proportion to their odds (resolveEnemyMove's
// priority list), rounded to a d10, or a d20 when the d10 is too coarse.
// Nothing is rolled anew, so no rule, number or save changes.
//
// What a die shows follows the party's read of the foe (TelegraphTier):
// none and target show nothing of the move (face down; the target arrow at
// target), category shows each face's kind, full shows the moves.

import 'dart:math';

import 'combat_engine.dart';

/// Whether the Tower's fights open with the foes' dice (EncounterModifiers
/// .foeDice). On since v2.10.141, with UX's screen of the phase.
const bool foeDiceLive = true;

/// Test hook: when set, wins over [foeDiceLive].
bool? foeDiceOverride;

/// Whether the foes' dice are on ([foeDiceOverride], else [foeDiceLive]).
bool get foeDiceOn => foeDiceOverride ?? foeDiceLive;

/// One face of a foe's die: one of its moves.
class FoeDieFace {
  const FoeDieFace({
    required this.skillId,
    required this.intent,
    required this.category,
    required this.damage,
    required this.element,
  });

  /// The move's skill; '' for the foe's plain attack.
  final String skillId;
  final EnemyIntent intent;
  final MoveCategory category;

  /// What it does to its target, before the round's Weaken or a packmate's
  /// rally (resolveEnemyMove's damage: a wind-up's is the blow it releases;
  /// a heal, guard or rally's is 0).
  final int damage;
  final String element;

  @override
  bool operator ==(Object other) =>
      other is FoeDieFace &&
      other.skillId == skillId &&
      other.intent == intent &&
      other.category == category &&
      other.damage == damage &&
      other.element == element;

  @override
  int get hashCode => Object.hash(skillId, intent, category, damage, element);
}

/// The sides a foe's die has: a d10, or a d20 when a d10 would leave a move
/// off the die or miss its odds by more than [foeDieTolerance].
const List<int> foeDieSides = [10, 20];

/// The most a d10's face count may miss a move's odds by (one face is 10%).
const double foeDieTolerance = 0.05;

/// The odds of each move of [enemy] (its skillMoves, as resolveEnemyMove
/// tries them) as the fight would roll it now: the foe at [healthPercent]
/// of its max health, hit this round by [elementsHit]. Moves of the same
/// skill are summed; what no move takes is the plain attack's (''). Only
/// the moves with odds above zero, in the order tried.
Map<String, double> enemyMoveOddsOf(
  Map<String, dynamic> enemy, {
  required double healthPercent,
  Set<String> elementsHit = const {},
}) {
  final moves =
      (enemy['skillMoves'] as List?)?.cast<Map<String, dynamic>>() ?? const [];
  // The same order resolveEnemyMove tries them in.
  final sorted = [...moves]..sort((a, b) {
      final pa = (a['priority'] as num?)?.toInt() ?? 0;
      final pb = (b['priority'] as num?)?.toInt() ?? 0;
      return pb.compareTo(pa);
    });
  final odds = <String, double>{};
  var left = 1.0;
  for (final move in sorted) {
    if (left <= 0) break;
    final chance = (((move['chance'] as num?)?.toDouble() ?? 100) / 100).clamp(
      0.0,
      1.0,
    );
    final threshold = (move['healthThreshold'] as num?)?.toDouble() ?? 0;
    final p = switch (move['condition']?.toString() ?? 'Always') {
      'Always' => 1.0,
      'Chance' => chance,
      'OnLowHealth' => healthPercent <= threshold ? chance : 0.0,
      'OnHitByElement' =>
        elementsHit.contains(move['requiredElement']?.toString() ?? '')
            ? 1.0
            : 0.0,
      _ => 0.0,
    };
    if (p <= 0) continue;
    final id = move['skillID']?.toString() ?? '';
    odds[id] = (odds[id] ?? 0) + left * p;
    left *= 1 - p;
  }
  if (left > 1e-9) odds[''] = (odds[''] ?? 0) + left;
  return odds;
}

/// Face counts for [odds] on a die of [sides] (largest remainder, every
/// move at least one face), or null when [sides] can't hold them within
/// [foeDieTolerance] (or holds fewer faces than moves).
Map<String, int>? _countsOn(
  Map<String, double> odds,
  int sides, {
  required bool last,
}) {
  if (odds.length > sides) return null;
  final counts = {
    for (final e in odds.entries) e.key: (e.value * sides).floor(),
  };
  var left = sides - counts.values.fold<int>(0, (a, b) => a + b);
  final byRest = odds.keys.toList()
    ..sort(
      (a, b) => (odds[b]! * sides - counts[b]!).compareTo(
        odds[a]! * sides - counts[a]!,
      ),
    );
  for (final id in byRest) {
    if (left <= 0) break;
    counts[id] = counts[id]! + 1;
    left--;
  }
  // Every move on the die.
  for (final id in odds.keys) {
    if (counts[id]! > 0) continue;
    final most = counts.keys.reduce((a, b) => counts[a]! >= counts[b]! ? a : b);
    counts[most] = counts[most]! - 1;
    counts[id] = 1;
  }
  if (last) return counts;
  final fits = odds.entries.every(
    (e) => (counts[e.key]! / sides - e.value).abs() <= foeDieTolerance,
  );
  return fits ? counts : null;
}

/// The faces of [enemy]'s die as the fight would roll its next move now
/// (see [enemyMoveOddsOf]): each move once a face, in the order tried, the
/// plain attack last. [skills] is the fight's skills table; [enemy] its
/// record with its scaled `damage` (as the fight passes it to
/// resolveEnemyMove).
List<FoeDieFace> enemyDieFacesOf(
  Map<String, dynamic> enemy,
  Map<String, dynamic> skills, {
  required double healthPercent,
  Set<String> elementsHit = const {},
}) {
  final odds = enemyMoveOddsOf(
    enemy,
    healthPercent: healthPercent,
    elementsHit: elementsHit,
  );
  Map<String, int>? counts;
  for (var i = 0; i < foeDieSides.length && counts == null; i++) {
    counts = _countsOn(odds, foeDieSides[i], last: i == foeDieSides.length - 1);
  }
  counts ??= {for (final id in odds.keys) id: 1};
  final faces = <FoeDieFace>[];
  for (final id in odds.keys) {
    final face = foeDieFaceOf(enemy, skills, id);
    for (var n = 0; n < counts[id]!; n++) {
      faces.add(face);
    }
  }
  return faces;
}

/// The face of [enemy]'s move [skillId] ('' its plain attack), as
/// resolveEnemyMove makes it.
FoeDieFace foeDieFaceOf(
  Map<String, dynamic> enemy,
  Map<String, dynamic> skills,
  String skillId,
) {
  final move = resolveEnemyMove(
    enemy: {
      ...enemy,
      'skillMoves': [
        if (skillId.isNotEmpty) {'skillID': skillId, 'condition': 'Always'},
      ],
    },
    skills: skills,
    enemyCurrentHealth: 1,
    enemyMaxHealth: 1,
    random: Random(0),
  );
  return foeDieFaceOfMove(move);
}

/// The face showing [move] (a move already rolled).
FoeDieFace foeDieFaceOfMove(EnemyMoveResult move) => FoeDieFace(
      skillId: move.skillId,
      intent: move.intent,
      category: categoryFor(move),
      damage: move.damage,
      element: move.element,
    );

/// The face [faces] lands on for the move [skillId] already rolled: one of
/// that move's faces, picked by [seed] (the same each time, so a resume
/// shows the same face); null when no face shows it.
int? foeDieLandedFaceOf(List<FoeDieFace> faces, String skillId, int seed) {
  final mine = [
    for (var i = 0; i < faces.length; i++)
      if (faces[i].skillId == skillId) i,
  ];
  if (mine.isEmpty) return null;
  return mine[seed.abs() % mine.length];
}

/// What a face shows at a read: everything at full, its kind at category,
/// nothing below.
class FoeDieFaceView {
  const FoeDieFaceView({
    this.category,
    this.skillId,
    this.intent,
    this.damage,
    this.element,
  });

  final MoveCategory? category;
  final String? skillId;
  final EnemyIntent? intent;
  final int? damage;
  final String? element;

  static FoeDieFaceView of(FoeDieFace face, TelegraphTier tier) =>
      switch (tier) {
        TelegraphTier.full => FoeDieFaceView(
            category: face.category,
            skillId: face.skillId,
            intent: face.intent,
            damage: face.damage,
            element: face.element,
          ),
        TelegraphTier.category => FoeDieFaceView(category: face.category),
        _ => const FoeDieFaceView(),
      };
}

/// One foe's die in the round's phase, as the screen may show it at the
/// party's read ([tier]). At [TelegraphTier.none] it exposes nothing but
/// that a foe threw: no faces, no landed face, no target, no next move.
class FoeDieView {
  const FoeDieView({
    required this.enemyKey,
    required this.enemyId,
    required this.tier,
    required this.faces,
    required this.landedFace,
    required this.targetId,
    required this.locked,
    required this.live,
    required this.next,
    required this.broken,
    required this.stunned,
    required this.gone,
    this.frozen = false,
  });

  /// The foe (its key in the fight, its enemies.json id).
  final String enemyKey;
  final String enemyId;

  /// The party's read of it this round.
  final TelegraphTier tier;

  /// The die's faces as the read shows them: each its kind at category,
  /// the moves at full; empty (face down) below category.
  final List<FoeDieFaceView> faces;

  /// The face it landed on ([faces]' index); null below category, and for
  /// a [live] foe (its move is rolled at its turn).
  final int? landedFace;

  /// The party member it aims at; null below [TelegraphTier.target].
  final String? targetId;

  /// A wind-up's release: no throw, the die set on that face.
  final bool locked;

  /// A foe whose move is rolled at its own turn (a reactive foe): its die
  /// stays face down until then, whatever the read.
  final bool live;

  /// The move after (Open Eyes), as the read shows it; null otherwise.
  final FoeDieFaceView? next;

  /// Its wind-up broken this round: the landed blow won't come.
  final bool broken;

  /// Stunned this round: its turn is lost.
  final bool stunned;

  /// Fallen (or fled) this round.
  final bool gone;

  /// Frozen (the Chill's freeze): the die wears a crust of ice.
  final bool frozen;
}

/// The view of one foe's die (see [FoeDieView]) from what the fight holds:
/// its die's [faces], the face [landed] on, its [move] (the rolled one),
/// its [targetId], the read [tier]. The strip by tier is done here, so the
/// screen can't show more than the eye reads.
FoeDieView foeDieViewOf({
  required String enemyKey,
  required String enemyId,
  required TelegraphTier tier,
  required List<FoeDieFace> faces,
  required int? landed,
  required String? targetId,
  bool locked = false,
  bool live = false,
  FoeDieFace? next,
  bool broken = false,
  bool stunned = false,
  bool gone = false,
  bool frozen = false,
}) {
  final shows = tier == TelegraphTier.category || tier == TelegraphTier.full;
  return FoeDieView(
    enemyKey: enemyKey,
    enemyId: enemyId,
    tier: tier,
    faces: shows && !live
        ? [for (final f in faces) FoeDieFaceView.of(f, tier)]
        : const [],
    landedFace: shows && !live ? landed : null,
    targetId: tier == TelegraphTier.none || live ? null : targetId,
    locked: locked,
    live: live,
    next: shows && next != null ? FoeDieFaceView.of(next, tier) : null,
    broken: broken,
    stunned: stunned,
    gone: gone,
    frozen: frozen,
  );
}
