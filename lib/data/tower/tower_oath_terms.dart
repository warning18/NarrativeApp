// The oaths, second version (rules 38; docs/proposals/tower-oaths-v2.md, the
// user's yes of 29 December 2026): each clan's oath gives one gain and one
// cost that change how the hero fights, and the gain grows twice, at the
// guardians of floors 15 and 25 (a descent's depths 12 and 18). The clan's
// die stays the oath's welcome gift. A climb or a descent begun before rules
// 38 (TowerRun.oathTerms false) keeps its old oath: its die, the half-price
// stall and the free parley.
//
// - dominion: Attack faces hit +1/+2/+3; two rolls a round, not three.
// - vigil: heal 1/2/3 at the start of each round; hits deal 2/3/4 less
//   (never below 1).
// - compact: a foe takes half, two thirds, all of what the hero blocks;
//   Heal faces heal half.
// - mire: every hit that lands adds 1/2/3 poison, up to 4 on a foe; each
//   fight starts with 3 poison on the hero.
// - crows: Momentum builds twice as fast, and holds through 0/1/2 hits taken
//   a fight; a hit taken past those ends it.
// - penitents: spells cost no mana, +0/+1/+2 power; each spell costs 2
//   health.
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

// The numbers (the proposal's first guess; the simulator's checks may move
// them, never the gain or the cost themselves).

/// Dominion: an Attack face's flat bonus, by level.
final List<int> oathDominionAttack = [1, 2, 3];

/// Dominion: whether the bonus is on every hit (a Skill face's strike
/// too), not on Attack faces alone (the variant put to the user).
bool oathDominionAllHits = true;

/// Dominion's cost, by kind (the variants put to the user): a roll fewer
/// each round ([rollLess]), or the Defend faces block
/// [oathDominionBlockShare] ([blockHalf]).
enum OathDominionCost { rollLess, blockHalf }

OathDominionCost oathDominionCost = OathDominionCost.rollLess;

/// Dominion's cost [OathDominionCost.blockHalf]: what a Defend face still
/// blocks.
double oathDominionBlockShare = 0.5;

/// The oath's die comes as step II's reward (the guardian of floor 15, a
/// descent's depth 12), not with the oath (the manager's variant B).
bool oathDieAtTwo = true;

/// Dominion's cost: rolls a round taken away.
int oathDominionRollsLess = 1;

/// Vigil: the heal at the start of each round, by level.
final List<int> oathVigilHeal = [1, 2, 3];

/// Vigil's cost: what each hit loses (never below 1).
int oathVigilHitLess = 3;

/// Compact: the share of a blocked blow sent back to the foe, by level.
final List<double> oathCompactThorns = [0.25, 0.4, 0.55];

/// The Compact's gain, by kind (the manager's idea of 29 December 2026: one
/// strong moment, not a trickle; both put to the user to play).
/// [thorns]: a share of each blocked blow goes back at once (the first
/// version). [burst]: a share [oathCompactStoreShare] of the blocked damage
/// is stored, and when the store reaches [oathCompactBurstAt] it all goes
/// back in one blow. [riposte]: a share [oathCompactRiposteShare] of it is
/// stored and added to the hero's next hit that lands. The store empties as
/// the fight ends.
enum OathCompactGain { thorns, burst, riposte }

OathCompactGain oathCompactGain = OathCompactGain.riposte;

/// The Compact's burst: the share of a blocked blow stored, by level.
List<double> oathCompactStoreShare = [0.5, 0.5, 0.5];

/// The Compact's burst: the store that goes back in one blow, by level.
List<int> oathCompactBurstAt = [6, 8, 10];

/// The Compact's riposte: the share of a blocked blow stored, by level.
List<double> oathCompactRiposteShare = [0.25, 0.4, 0.55];

/// Compact's cost, by kind (the variants put to the user): Heal faces heal
/// [oathCompactHealShare] ([healHalf]), the hits deal 1 less ([hitLess]),
/// a roll fewer each round ([rollLess]).
enum OathCompactCost { healHalf, hitLess, rollLess }

OathCompactCost oathCompactCost = OathCompactCost.hitLess;

/// Compact's cost [OathCompactCost.hitLess]: what each hit loses.
int oathCompactHitLess = 2;

/// Compact's cost: what a Heal face still heals.
double oathCompactHealShare = 0.5;

/// Mire: the poison laid by each hit that lands, by level.
final List<int> oathMirePoison = [1, 2, 3];

/// Mire's cost: the poison on the hero as each fight opens.
int oathMireStartPoison = 3;

/// The rounds Mire's poison (on a foe or on the hero) lasts.
int oathMirePoisonTurns = 3;

/// Studies: the rounds the Mire's poison on a foe lasts (null: as the
/// hero's, [oathMirePoisonTurns]).
int? oathMireFoeTurns;

/// The Mire's poison on a foe adds up hit after hit, up to this much (QA's
/// idea, set B of the playthrough; null: a hit sets it, the stronger kept,
/// as any poison).
int? oathMireStackCap = 4;

/// Vigil's cost by level (QA's idea, set B of the playthrough; null:
/// [oathVigilHitLess] at every level).
List<int>? oathVigilHitLessByLevel = [2, 3, 4];

/// The poison a Mire hit leaves on a foe already holding [held]: [n], or with
/// [oathMireStackCap] set, [held] + [n] up to it.
int oathMirePoisonAfter(int held, int n) =>
    oathMireStackCap == null ? n : (held + n).clamp(n, oathMireStackCap!);

/// Studies: Dominion's bonus on a Skill strike, by level (null: as on an
/// Attack face).
List<int>? oathDominionSkill = [1, 1, 2];

/// Studies: no oath is ever offered (the "unsworn" column).
bool debugNoOaths = false;

/// Crows: Momentum built per strike landed (×), and the hits it holds
/// through a fight, by level.
int oathCrowsRate = 2;
final List<int> oathCrowsHolds = [1, 2, 3];

/// Penitents: a spell's added power, by level; and its health price.
final List<int> oathPenitentsPower = [0, 1, 2];
int oathPenitentsHealth = 5;

/// Penitents: the spells a round that cost no mana (the first; the app's
/// fight sets no limit of spells a round, so every spell free would let a
/// caster spend its health on spells without end).
int oathPenitentsFreeSpells = 1;

/// Penitents' gain, by kind (the variants put to the user): the round's
/// first spell free ([freeFirst]), or every spell [oathPenitentsDiscount]
/// mana less, never under 1 ([discount]).
enum OathPenitentsGain { freeFirst, discount }

OathPenitentsGain oathPenitentsGain = OathPenitentsGain.discount;

/// Penitents: the mana a spell costs less, by level ([discount]).
final List<int> oathPenitentsDiscount = [1, 2, 3];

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
/// field is neutral (0, 1.0, false) when that oath or that half does not
/// play.
class TowerOathTerms {
  const TowerOathTerms({
    required this.oath,
    required this.level,
    this.attackBonus = 0,
    this.skillBonus = 0,
    this.rollsLess = 0,
    this.roundHeal = 0,
    this.hitLess = 0,
    this.thornShare = 0,
    this.healFaceShare = 1.0,
    this.blockShare = 1.0,
    this.poisonOnHit = 0,
    this.startPoison = 0,
    this.momentumRate = 1,
    this.momentumHolds = 0,
    this.hitEndsMomentum = false,
    this.spellsFree = false,
    this.spellPower = 0,
    this.spellDiscount = 0,
    this.spellHealth = 0,
    this.storeShare = 0,
    this.burstAt = 0,
  });

  final TowerOath oath;
  final int level;

  final int attackBonus;

  /// What a Skill face's strike gains (Dominion's "every hit" variant).
  final int skillBonus;
  final int rollsLess;
  final int roundHeal;
  final int hitLess;
  final double thornShare;
  final double healFaceShare;

  /// What the hero's Defend faces still block (Dominion's cost).
  final double blockShare;
  final int poisonOnHit;
  final int startPoison;
  final int momentumRate;
  final int momentumHolds;
  final bool hitEndsMomentum;
  final bool spellsFree;
  final int spellPower;

  /// The mana a spell costs less (Penitents' discount), never under 1.
  final int spellDiscount;
  final int spellHealth;

  /// The Compact's store (studies, [OathCompactGain]): the share of a
  /// blocked blow kept, and the store that bursts back (0: the store rides
  /// the next hit instead).
  final double storeShare;
  final int burstAt;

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
          skillBonus: gain && oathDominionAllHits
              ? (oathDominionSkill ?? oathDominionAttack)[i]
              : 0,
          rollsLess: cost && oathDominionCost == OathDominionCost.rollLess
              ? oathDominionRollsLess
              : 0,
          blockShare: cost && oathDominionCost == OathDominionCost.blockHalf
              ? oathDominionBlockShare
              : 1.0),
      TowerOath.vigil => TowerOathTerms(
          oath: oath,
          level: level,
          roundHeal: gain ? oathVigilHeal[i] : 0,
          hitLess:
              cost ? (oathVigilHitLessByLevel?[i] ?? oathVigilHitLess) : 0),
      TowerOath.compact => TowerOathTerms(
          oath: oath,
          level: level,
          thornShare: gain && oathCompactGain == OathCompactGain.thorns
              ? oathCompactThorns[i]
              : 0,
          storeShare: !gain
              ? 0
              : switch (oathCompactGain) {
                  OathCompactGain.thorns => 0,
                  OathCompactGain.burst => oathCompactStoreShare[i],
                  OathCompactGain.riposte => oathCompactRiposteShare[i],
                },
          burstAt: gain && oathCompactGain == OathCompactGain.burst
              ? oathCompactBurstAt[i]
              : 0,
          healFaceShare: cost && oathCompactCost == OathCompactCost.healHalf
              ? oathCompactHealShare
              : 1.0,
          hitLess: cost && oathCompactCost == OathCompactCost.hitLess
              ? oathCompactHitLess
              : 0,
          rollsLess:
              cost && oathCompactCost == OathCompactCost.rollLess ? 1 : 0),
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
          spellsFree: gain && oathPenitentsGain == OathPenitentsGain.freeFirst,
          spellPower: gain && oathPenitentsGain == OathPenitentsGain.freeFirst
              ? oathPenitentsPower[i]
              : 0,
          spellDiscount: gain && oathPenitentsGain == OathPenitentsGain.discount
              ? oathPenitentsDiscount[i]
              : 0,
          spellHealth: cost ? oathPenitentsHealth : 0),
    };
  }

  /// Whether the next spell costs no mana, [castThisRound] spells already
  /// cast this round (the Penitents' gain).
  bool spellFree(int castThisRound) =>
      spellsFree && castThisRound < oathPenitentsFreeSpells;

  /// A spell's mana [cost] after this oath's discount, never under 1 (a cost
  /// of 0 stays 0).
  int spellCost(int cost) =>
      spellDiscount == 0 || cost <= 0 ? cost : max(1, cost - spellDiscount);

  /// A damage or heal spell's [amount] with this oath's power.
  int spellAmount(int amount) => amount <= 0 ? amount : amount + spellPower;

  /// The Compact's store: whether it rides the hero's next hit (riposte)
  /// rather than bursting back.
  bool get riposte => storeShare > 0 && burstAt == 0;

  /// The Compact's store after a blow that [stopped] that much.
  double stored(double store, int stopped) =>
      storeShare <= 0 || stopped <= 0 ? store : store + stopped * storeShare;

  /// What the store sends back now: all of it once it reaches [burstAt]
  /// (the burst), else 0.
  int burstFrom(double store) =>
      burstAt > 0 && store >= burstAt ? store.floor() : 0;

  /// What the store adds to the hero's next hit (the riposte), else 0.
  int riposteFrom(double store) => riposte ? store.floor() : 0;

  /// A Defend face's [block] under this oath (Dominion's cost), never under
  /// 1 (a block of 0 stays 0).
  int blockAfterCost(int block) => blockShare >= 1 || block <= 0
      ? block
      : max(1, (block * blockShare).round());

  /// A Heal face's [raw] heal under this oath (the Compact's cost).
  int healFaceRaw(int raw) =>
      healFaceShare >= 1 ? raw : (raw * healFaceShare).round();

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
  /// figure now and at the next level, and the cost's figure.
  TowerOathView view({int? nextGrowth}) => TowerOathView(
        oath: oath,
        step: level,
        nextStep: level < 3 ? level + 1 : null,
        nextGrowthAt: nextGrowth,
        gainFigure: _gainFigure(level),
        nextGainFigure: level < 3 ? _gainFigure(level + 1) : null,
        costFigure: _costFigure(level),
        nextCostFigure: level < 3 ? _costFigure(level + 1) : null,
        mireCap: oath == TowerOath.mire ? oathMireStackCap : null,
        compactGain: oath == TowerOath.compact ? oathCompactGain : null,
        storePercent: oath == TowerOath.compact &&
                oathCompactGain == OathCompactGain.burst
            ? (oathCompactStoreShare[(level - 1).clamp(0, 2)] * 100).round()
            : null,
      );

  int _gainFigure(int at) {
    final i = (at - 1).clamp(0, 2);
    return switch (oath) {
      TowerOath.dominion => oathDominionAttack[i],
      TowerOath.vigil => oathVigilHeal[i],
      TowerOath.compact => switch (oathCompactGain) {
          OathCompactGain.thorns => (oathCompactThorns[i] * 100).round(),
          OathCompactGain.burst => oathCompactBurstAt[i],
          OathCompactGain.riposte => (oathCompactRiposteShare[i] * 100).round(),
        },
      TowerOath.mire => oathMirePoison[i],
      TowerOath.crows => oathCrowsHolds[i],
      TowerOath.penitents => oathPenitentsGain == OathPenitentsGain.discount
          ? oathPenitentsDiscount[i]
          : oathPenitentsPower[i],
    };
  }

  int _costFigure(int at) => switch (oath) {
        TowerOath.dominion => oathDominionRollsLess,
        TowerOath.vigil =>
          oathVigilHitLessByLevel?[(at - 1).clamp(0, 2)] ?? oathVigilHitLess,
        TowerOath.compact => switch (oathCompactCost) {
            OathCompactCost.healHalf => 2, // heals half
            OathCompactCost.hitLess => oathCompactHitLess,
            OathCompactCost.rollLess => 1,
          },
        TowerOath.mire => oathMireStartPoison,
        TowerOath.crows => 1,
        TowerOath.penitents => oathPenitentsHealth,
      };
}

/// What a screen shows of a sworn oath (or of an oath card before it is
/// sworn, at level 1): [oath] (its clan id is `oath.name`), [step] 1 to 3,
/// [nextStep] (null at 3), [nextGrowthAt] the floor (depth) whose guardian
/// raises it, [gainFigure] and [nextGainFigure] the `{n}` of the gain's
/// sentence now and at the next step, [costFigure] and [nextCostFigure] the
/// `{n}` of the cost's (they differ only for the Vigil, whose cost grows),
/// [mireCap] how high the Mire's poison stacks on a foe (null: not the Mire,
/// or no stacking). The Compact's [compactGain] (null for another oath)
/// says which sentence: [OathCompactGain.thorns] "{n}% of a blocked blow
/// strikes back", [OathCompactGain.burst] "[storePercent]% of what you block
/// is stored; at {n} it strikes back all at once", [OathCompactGain.riposte]
/// "{n}% of what you block is added to your next hit".
class TowerOathView {
  const TowerOathView({
    required this.oath,
    required this.step,
    required this.nextStep,
    required this.nextGrowthAt,
    required this.gainFigure,
    required this.nextGainFigure,
    required this.costFigure,
    this.nextCostFigure,
    this.mireCap,
    this.compactGain,
    this.storePercent,
  });

  final TowerOath oath;
  final int step;
  final int? nextStep;
  final int? nextGrowthAt;
  final int gainFigure;
  final int? nextGainFigure;
  final int costFigure;
  final int? nextCostFigure;
  final int? mireCap;
  final OathCompactGain? compactGain;
  final int? storePercent;
}
