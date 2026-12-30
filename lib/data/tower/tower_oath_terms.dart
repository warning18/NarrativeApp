// The oaths, second version (rules 38; docs/proposals/tower-oaths-v2.md, the
// user's yes of 29 December 2026): each clan's oath gives one gain and one
// cost that change how the hero fights, and the gain grows twice, at the
// guardians of floors 15 and 25 (a descent's depths 12 and 18). The clan's
// die stays the oath's welcome gift. A climb or a descent begun before rules
// 38 (TowerRun.oathTerms false) keeps its old oath: its die, the half-price
// stall and the free parley.
//
// - dominion: Attack faces hit +1/+2/+3, Skill strikes +1/+1/+2; a roll
//   fewer each round.
// - vigil: heal 1/2/3 at the start of each round; hits deal 2/3/4 less
//   (never below 1).
// - compact: 25/40/55% of what the hero blocks is stored and added to its
//   next hit that lands (the riposte); hits deal 2 less.
// - mire: every hit that lands adds 1/2/3 poison, up to 4 on a foe; each
//   fight starts with 3 poison on the hero.
// - crows: Momentum builds twice as fast, and survives the first 1/2/3 hits
//   taken each fight; a hit taken past those ends it.
// - penitents (set aside, towerOathsSetAside): spells cost 1/2/3 mana less;
//   each spell costs 5 health.
//
// Pure (no run here: tower_oaths.dart reads the run): the app's fight (EncounterModifiers.towerOath) and the simulator's
// (simulateSimFight's oath) read the same [TowerOathTerms].

import 'dart:math' show max;

import 'package:flutter/foundation.dart' show visibleForTesting;

/// The oaths set aside on rules 38 (the manager's call of 29 December
/// 2026: Penitents' spells for health couldn't be both felt and fair
/// across the callings): their clan keeps its gifts and standing, its oath
/// is not offered to a new climb. Empty this set to put one back.
const Set<String> towerOathsSetAside = {'penitents'};

/// The six oaths, by the clan that swears them.
enum TowerOath { dominion, vigil, compact, mire, crows, penitents }

/// The oath of [clanId], or null for a clan with none.
TowerOath? towerOathOf(String clanId) {
  for (final o in TowerOath.values) {
    if (o.name == clanId) return o;
  }
  return null;
}

/// The floors whose guardian, beaten, raises the oath a level (the Tower).
const List<int> towerOathGrowFloors = [15, 25];

/// The depths whose guardian, beaten, raises the oath a level (the Descent).
const List<int> descentOathGrowDepths = [12, 18];

/// The oath's level, 1 to 3, on [floor] (a descent's depth when [descent]):
/// one more for each growth floor already beaten (below [floor]).
int towerOathLevelAt(int floor, {bool descent = false}) {
  final grows = descent ? descentOathGrowDepths : towerOathGrowFloors;
  return 1 + grows.where((g) => floor > g).length;
}

/// The next floor (depth) whose guardian raises the oath, or null at level 3.
int? towerOathNextGrowth(int floor, {bool descent = false}) {
  for (final g in descent ? descentOathGrowDepths : towerOathGrowFloors) {
    if (floor <= g) return g;
  }
  return null;
}

// The numbers (the user's yes of 30 December 2026: set B of the playthrough
// with the Compact's riposte; docs/simulation/oaths-v2-playthrough.md).

/// Dominion: an Attack face's flat bonus, by level.
const List<int> oathDominionAttack = [1, 2, 3];

/// Dominion: a Skill face's strike's bonus, by level.
const List<int> oathDominionSkill = [1, 1, 2];

/// Dominion's cost: rolls a round taken away.
const int oathDominionRollsLess = 1;

/// Vigil: the heal at the start of each round, by level.
const List<int> oathVigilHeal = [1, 2, 3];

/// Vigil's cost: what each hit loses (never below 1), by level.
const List<int> oathVigilHitLess = [2, 3, 4];

/// The Compact's riposte: the share of a blocked blow stored, by level, and
/// added to the hero's next hit that lands. The store empties as each fight
/// opens.
const List<double> oathCompactRiposteShare = [0.25, 0.4, 0.55];

/// Compact's cost: what each hit loses (never below 1).
const int oathCompactHitLess = 2;

/// Mire: the poison each hit that lands adds to a foe's, by level, up to
/// [oathMireStackCap].
const List<int> oathMirePoison = [1, 2, 3];
const int oathMireStackCap = 4;

/// Mire's cost: the poison on the hero as each fight opens.
const int oathMireStartPoison = 3;

/// The rounds Mire's poison (on a foe or on the hero) lasts.
const int oathMirePoisonTurns = 3;

/// The poison a Mire hit of [n] leaves on a foe already holding [held]:
/// [held] + [n], up to [oathMireStackCap] (never less than [n]).
int oathMirePoisonAfter(int held, int n) =>
    (held + n).clamp(n, max(n, oathMireStackCap));

/// Crows: Momentum built per strike landed (×), and the hits taken it
/// survives each fight, by level.
const int oathCrowsRate = 2;
const List<int> oathCrowsHolds = [1, 2, 3];

/// Penitents (set aside): the mana a spell costs less, by level; and each
/// spell's health price.
const List<int> oathPenitentsDiscount = [1, 2, 3];
const int oathPenitentsHealth = 5;

/// Studies only: no oath is ever offered (the simulator's "unsworn" column;
/// never set in play).
bool debugNoOaths = false;

/// Studies only (the simulator's check that the cost alone loses and the
/// gain alone wins): which halves of the oath play ([none]: the die only).
enum TowerOathParts { both, gainOnly, costOnly, none }

@visibleForTesting
TowerOathParts debugOathParts = TowerOathParts.both;

/// Studies only: the hits a "hits deal less" cost touched, and those it
/// brought to 1.
final Map<String, int> debugOathHits = {};

/// Studies only: a climb's fight counters, read and cleared by the
/// simulator's job after each climb (fights, rounds, dealt, taken; the
/// oath's gain and cost: how often each acted, and by how much).
final Map<String, int> debugOathStats = {};

/// Adds [n] to [key] of [debugOathStats].
void oathStat(String key, [int n = 1]) =>
    debugOathStats[key] = (debugOathStats[key] ?? 0) + n;

/// What one oath does in one fight: its gain at [level] and its cost. Every
/// field is neutral (0, false) when that oath or that half does not play.
class TowerOathTerms {
  const TowerOathTerms({
    required this.oath,
    required this.level,
    this.attackBonus = 0,
    this.skillBonus = 0,
    this.rollsLess = 0,
    this.roundHeal = 0,
    this.hitLess = 0,
    this.storeShare = 0,
    this.poisonOnHit = 0,
    this.startPoison = 0,
    this.momentumRate = 1,
    this.momentumHolds = 0,
    this.hitEndsMomentum = false,
    this.spellDiscount = 0,
    this.spellHealth = 0,
  });

  final TowerOath oath;
  final int level;

  /// Dominion: what an Attack face's and a Skill face's strike gain; the
  /// rolls a round taken away.
  final int attackBonus;
  final int skillBonus;
  final int rollsLess;

  /// Vigil: the heal as each round opens.
  final int roundHeal;

  /// Vigil's and the Compact's cost: what each hit loses.
  final int hitLess;

  /// The Compact's riposte: the share of a blocked blow stored.
  final double storeShare;

  /// Mire: the poison a hit adds, and the hero's as each fight opens.
  final int poisonOnHit;
  final int startPoison;

  /// Crows: Momentum's rate, the hits it survives, and its end.
  final int momentumRate;
  final int momentumHolds;
  final bool hitEndsMomentum;

  /// Penitents: the mana a spell costs less (never under 1), and its health
  /// price.
  final int spellDiscount;
  final int spellHealth;

  /// The terms of [oath] at [level] (1 to 3), [parts] of it.
  factory TowerOathTerms.of(TowerOath oath, int level,
      {TowerOathParts? parts}) {
    final p = parts ?? debugOathParts;
    final gain = p == TowerOathParts.both || p == TowerOathParts.gainOnly;
    final cost = p == TowerOathParts.both || p == TowerOathParts.costOnly;
    final i = (level - 1).clamp(0, 2);
    return switch (oath) {
      TowerOath.dominion => TowerOathTerms(
          oath: oath,
          level: level,
          attackBonus: gain ? oathDominionAttack[i] : 0,
          skillBonus: gain ? oathDominionSkill[i] : 0,
          rollsLess: cost ? oathDominionRollsLess : 0),
      TowerOath.vigil => TowerOathTerms(
          oath: oath,
          level: level,
          roundHeal: gain ? oathVigilHeal[i] : 0,
          hitLess: cost ? oathVigilHitLess[i] : 0),
      TowerOath.compact => TowerOathTerms(
          oath: oath,
          level: level,
          storeShare: gain ? oathCompactRiposteShare[i] : 0,
          hitLess: cost ? oathCompactHitLess : 0),
      TowerOath.mire => TowerOathTerms(
          oath: oath,
          level: level,
          poisonOnHit: gain ? oathMirePoison[i] : 0,
          startPoison: cost ? oathMireStartPoison : 0),
      TowerOath.crows => TowerOathTerms(
          oath: oath,
          level: level,
          momentumRate: gain ? oathCrowsRate : 1,
          momentumHolds: gain ? oathCrowsHolds[i] : 0,
          hitEndsMomentum: cost),
      TowerOath.penitents => TowerOathTerms(
          oath: oath,
          level: level,
          spellDiscount: gain ? oathPenitentsDiscount[i] : 0,
          spellHealth: cost ? oathPenitentsHealth : 0),
    };
  }

  /// A spell's mana [cost] after this oath's discount, never under 1 (a cost
  /// of 0 stays 0).
  int spellCost(int cost) =>
      spellDiscount == 0 || cost <= 0 ? cost : max(1, cost - spellDiscount);

  /// The Compact's store after a blow that [stopped] that much.
  double stored(double store, int stopped) =>
      storeShare <= 0 || stopped <= 0 ? store : store + stopped * storeShare;

  /// What the store adds to the hero's next hit (the riposte), else 0.
  int riposteFrom(double store) => storeShare > 0 ? store.floor() : 0;

  /// [value] less this oath's hit cost, never below 1 (a hit of 0 stays 0).
  int hitAfterCost(int value) {
    if (value <= 0 || hitLess == 0) return value;
    debugOathHits['hits'] = (debugOathHits['hits'] ?? 0) + 1;
    if (value - hitLess <= 1) {
      debugOathHits['atOne'] = (debugOathHits['atOne'] ?? 0) + 1;
    }
    final after = (value - hitLess).clamp(1, value);
    oathStat('costActs');
    oathStat('costAmt', value - after);
    return after;
  }

  /// What the screens read (UX, Narrative): the oath, its level, the gain's
  /// figures now and at the next level, and the cost's.
  TowerOathView view({int? nextGrowth}) => TowerOathView(
        oath: oath,
        step: level,
        nextStep: level < 3 ? level + 1 : null,
        nextGrowthAt: nextGrowth,
        gainFigure: _gainFigure(level),
        nextGainFigure: level < 3 ? _gainFigure(level + 1) : null,
        skillGainFigure: oath == TowerOath.dominion
            ? oathDominionSkill[(level - 1).clamp(0, 2)]
            : null,
        nextSkillGainFigure: oath == TowerOath.dominion && level < 3
            ? oathDominionSkill[level]
            : null,
        costFigure: _costFigure(level),
        nextCostFigure: level < 3 ? _costFigure(level + 1) : null,
        mireCap: oath == TowerOath.mire ? oathMireStackCap : null,
      );

  int _gainFigure(int at) {
    final i = (at - 1).clamp(0, 2);
    return switch (oath) {
      TowerOath.dominion => oathDominionAttack[i],
      TowerOath.vigil => oathVigilHeal[i],
      TowerOath.compact => (oathCompactRiposteShare[i] * 100).round(),
      TowerOath.mire => oathMirePoison[i],
      TowerOath.crows => oathCrowsHolds[i],
      TowerOath.penitents => oathPenitentsDiscount[i],
    };
  }

  int _costFigure(int at) => switch (oath) {
        TowerOath.dominion => oathDominionRollsLess,
        TowerOath.vigil => oathVigilHitLess[(at - 1).clamp(0, 2)],
        TowerOath.compact => oathCompactHitLess,
        TowerOath.mire => oathMireStartPoison,
        TowerOath.crows => 1,
        TowerOath.penitents => oathPenitentsHealth,
      };
}

/// What a screen shows of a sworn oath (or of an oath card before it is
/// sworn, at level 1): [oath] (its clan id is `oath.name`), [step] 1 to 3,
/// [nextStep] (null at 3), [nextGrowthAt] the floor (depth) whose guardian
/// raises it, [gainFigure] and [nextGainFigure] the `{n}` of the gain's
/// sentence now and at the next step (the Compact's: the % stored),
/// [skillGainFigure] and [nextSkillGainFigure] Dominion's `{m}` (a Skill
/// strike's bonus; null for another oath), [costFigure] and [nextCostFigure]
/// the `{n}` of the cost's (they differ only for the Vigil, whose cost
/// grows), [mireCap] the Mire's `{max}` (null for another oath).
class TowerOathView {
  const TowerOathView({
    required this.oath,
    required this.step,
    required this.nextStep,
    required this.nextGrowthAt,
    required this.gainFigure,
    required this.nextGainFigure,
    required this.costFigure,
    this.skillGainFigure,
    this.nextSkillGainFigure,
    this.nextCostFigure,
    this.mireCap,
  });

  final TowerOath oath;
  final int step;
  final int? nextStep;
  final int? nextGrowthAt;
  final int gainFigure;
  final int? nextGainFigure;
  final int? skillGainFigure;
  final int? nextSkillGainFigure;
  final int costFigure;
  final int? nextCostFigure;
  final int? mireCap;
}
