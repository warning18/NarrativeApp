// A fighter's odds as the fight rolls them (the passive stat display, UX's):
// the chance to dodge a blow, to land a critical hit, to block half a blow,
// the Luck nudges left, and how much of each foe's next move the party
// reads (the telegraph tier). Read-only: the same rules the fight rolls
// with (combat_engine.dart's dodgeChanceFor and criticalChanceFor,
// stat_rules.dart's blockChanceWith and perceptionCritBonus), so the
// display can never disagree with the roll. The fight screen fills it
// (fight_queries.dart's heroCombatOdds).

import 'dart:math' show min;

import 'combat_engine.dart'
    show TelegraphTier, criticalChanceFor, dodgeChanceFor;
import 'stat_rules.dart' show blockChanceWith, perceptionCritBonus;

/// The highest a critical-hit chance gets with gear and its bonuses on top
/// of the Luck curve (combat_engine.dart's _withCritical).
const double heroCritChanceCap = 50;

/// A fighter's odds, in percent (0 to 100), and the party's read of each
/// foe.
class HeroCombatOdds {
  const HeroCombatOdds({
    required this.dodge,
    required this.crit,
    required this.block,
    required this.nudgesLeft,
    this.telegraph = const {},
  });

  /// The chance a foe's blow misses this fighter outright.
  final double dodge;

  /// The chance this fighter's damaging face lands a critical hit (×1.5).
  final double crit;

  /// The chance a blow that lands is halved.
  final double block;

  /// The party's Luck nudges left this fight.
  final int nudgesLeft;

  /// Each foe (by its fight key, `enemy_0`…) and how much of its next move
  /// the party reads.
  final Map<String, TelegraphTier> telegraph;
}

/// [HeroCombatOdds] from a fighter's numbers, as the fight rolls them:
/// dodge from [dexterity] (and a ranger's or rogue's [perception]) plus
/// [gearDodge], none when [cannotDodge] (the Briar Guard); crit from
/// [luck] (plus [luckBonus], the armed lucky coin) and [critBonus] (gear,
/// a ranger's or rogue's Perception, the ledger chain), capped at
/// [heroCritChanceCap]; block from a warrior's [perception] plus
/// [gearBlock].
HeroCombatOdds heroCombatOddsFor({
  required String professionId,
  required int dexterity,
  required int luck,
  required int perception,
  required int nudgesLeft,
  double gearDodge = 0,
  double gearCrit = 0,
  double gearBlock = 0,
  int luckBonus = 0,
  double chainBonus = 0,
  bool cannotDodge = false,
  Map<String, TelegraphTier> telegraph = const {},
}) =>
    HeroCombatOdds(
      dodge: cannotDodge
          ? 0
          : dodgeChanceFor(
                dexterity,
                perception: perception,
                professionId: professionId,
              ) +
              gearDodge,
      crit: min(
        heroCritChanceCap,
        criticalChanceFor(luck + luckBonus) +
            gearCrit +
            perceptionCritBonus(professionId, perception) +
            chainBonus,
      ),
      block: blockChanceWith(professionId, perception, gearBlock),
      nudgesLeft: nudgesLeft,
      telegraph: telegraph,
    );

/// [odds] as one line for the feedback note (fight_snapshot.dart's `odds`):
/// "dodge 17%, crit 12%, block 0%, nudges 1".
String heroOddsLine(HeroCombatOdds odds) {
  String pct(double v) => '${v.round()}%';
  return 'dodge ${pct(odds.dodge)}, crit ${pct(odds.crit)}, '
      'block ${pct(odds.block)}, nudges ${odds.nudgesLeft}';
}
