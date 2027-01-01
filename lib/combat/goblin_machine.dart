// The goblin's machine (rules 40, the user's rule of 1 January 2027): the
// goblin assembles a weapon, a part at a time, and fires it when they
// choose.
//
// - The face kept each turn adds a part; the goblin's own face lands the
//   plain hit and adds [goblinFaceParts]. Parts carry from fight to fight in
//   the climb, up to [goblinMaxParts] (the clans raise it, to
//   [goblinTopParts] at most).
// - Once a turn, on top of the die, the hero may fire: every part is spent,
//   and the risk shown before firing ([GoblinMachine.riskNow]) is drawn. A
//   backfire works at half strength, with none of the extras, and costs the
//   hero the calling's malus (never the last health point).
//
// This file holds the rule and the numbers; the app's fight
// (fight_people.dart) and the simulator (sim_goblin.dart) play what
// [GoblinMachine.fire] gives back, so both play the same.
import 'dart:math';

/// The most parts a climb starts with, the most the clans raise it to, and
/// what the goblin's own face adds.
const int goblinMaxParts = 4;
const int goblinTopParts = 7;
const int goblinFaceParts = 2;

/// The parts at which each of the three extras joins (they add up).
const List<int> goblinExtraAt = [3, 5, 7];

/// From this many parts the risk never falls under [goblinRiskFloor].
const int goblinRiskFloorFrom = 4;
const int goblinRiskFloor = 5;

/// The malus's step by parts: 1 to 3, 4 and 5, 6 and 7.
int goblinMalusStep(int parts) => parts <= 3
    ? 0
    : parts <= 5
        ? 1
        : 2;

/// The numbers by parts (index 0: one part).
class GoblinNumbers {
  const GoblinNumbers({
    required this.risk,
    required this.hammer,
    required this.arrow,
    required this.stink,
    required this.heal,
    required this.ink,
    required this.spell,
    this.weaken = 25,
    this.hurt = const [0, 4, 8],
    this.inkLost = const [1, 2, 99],
    this.strength = 2,
    this.dexterity = 2,
    this.wisdom = 2,
  });

  /// The risk of a backfire, out of 100.
  final List<int> risk;

  /// The warrior's blow; the ranger's damage an arrow (an arrow a part);
  /// the rogue's poison on every foe; the cleric's heal; the mage's ink.
  final List<int> hammer;
  final List<int> arrow;
  final List<int> stink;
  final List<int> heal;
  final List<int> ink;

  /// The mage's next spell.
  final List<int> spell;

  /// The stink's Weaken (%), and what the crossbow's backfire costs.
  final int weaken;
  final List<int> hurt;

  /// The ink the pump's backfire costs.
  final List<int> inkLost;

  /// The stat an extra lends for the fight.
  final int strength;
  final int dexterity;
  final int wisdom;
}

/// The user's first figures (1 January 2027).
const GoblinNumbers goblinFirstNumbers = GoblinNumbers(
  risk: [0, 5, 10, 20, 30, 40, 50],
  hammer: [4, 8, 12, 16, 21, 27, 34],
  arrow: [4, 4, 4, 4, 4, 4, 4],
  stink: [1, 2, 3, 4, 5, 6, 7],
  heal: [3, 5, 8, 11, 14, 18, 22],
  ink: [1, 1, 2, 2, 3, 3, 4],
  spell: [0, 0, 3, 3, 6, 6, 10],
);

/// The figures as tuned (docs/simulation/goblin-machine-study.md).
const GoblinNumbers goblinTunedNumbers = GoblinNumbers(
  risk: [0, 5, 15, 25, 35, 45, 55],
  hammer: [1, 5, 10, 15, 20, 26, 34],
  arrow: [1, 2, 4, 5, 5, 5, 5],
  stink: [1, 1, 2, 3, 3, 4, 5],
  heal: [0, 2, 4, 6, 8, 10, 12],
  ink: [0, 0, 1, 1, 2, 2, 3],
  spell: [0, 2, 2, 4, 5, 7, 9],
  weaken: 15,
  hurt: [0, 3, 6],
  inkLost: [2, 3, 99],
);

/// The numbers in play (the studies change them).
GoblinNumbers goblinNumbers = goblinTunedNumbers;

const int goblinStinkTurns = 3;
const int goblinStinkLongTurns = 5;
const int goblinHealBlock = 5;

/// What the Healing Machine heals past full becomes block this turn, at
/// most this much.
const int goblinOverhealBlockMost = 6;

int goblinOverhealBlock(int heal, int missing) =>
    min(goblinOverhealBlockMost, max(0, heal - missing));

/// What a backfire costs the hero, by [goblinMalusStep].
const List<int> goblinHammerHurt = [2, 4, 7];
const int goblinHammerWeak = 2;
const int goblinAimLost = 1;
const List<int> goblinStinkHurt = [1, 2, 3];
const List<int> goblinFoesHealed = [3, 6, 10];

/// What the one figure on the button counts.
enum GoblinFigure { damage, arrows, poison, heal, ink, spell }

/// What firing does: the engines play it, in the order of the fields.
class GoblinShot {
  const GoblinShot({
    required this.parts,
    required this.backfired,
    this.damage = 0,
    this.sweep = 0,
    this.arrows = 0,
    this.arrowDamage = 0,
    this.spills = false,
    this.breaksGuard = false,
    this.pierces = false,
    this.stuns = false,
    this.poison = 0,
    this.poisonTurns = 0,
    this.weaken = 0,
    this.weakenTurns = 1,
    this.heal = 0,
    this.cleanses = false,
    this.block = 0,
    this.ink = 0,
    this.spellBonus = 0,
    this.strength = 0,
    this.dexterity = 0,
    this.wisdom = 0,
    this.hurt = 0,
    this.halvesGuard = false,
    this.aimLost = 0,
    this.selfPoison = 0,
    this.foesHealed = 0,
    this.inkLost = 0,
  });

  final int parts;
  final bool backfired;

  /// The one figure the button shows: the hammer's blow, the arrows' damage
  /// in all, the poison a turn, the heal or the ink.
  (GoblinFigure, int) get headline => arrows > 0
      ? (GoblinFigure.arrows, arrows * arrowDamage)
      : damage > 0
          ? (GoblinFigure.damage, damage)
          : poison > 0
              ? (GoblinFigure.poison, poison)
              : heal > 0
                  ? (GoblinFigure.heal, heal)
                  : ink > 0 || spellBonus == 0
                      ? (GoblinFigure.ink, ink)
                      : (GoblinFigure.spell, spellBonus);

  /// The hammer's blow on the face's foe (stuns it, a boss never).
  /// [sweep] on each of the other foes.
  final int damage;
  final int sweep;
  final bool breaksGuard;
  final bool stuns;

  /// The crossbow's arrows, each [arrowDamage]: all on the face's foe, or
  /// moving on to the next when it falls ([spills]).
  final int arrows;
  final int arrowDamage;
  final bool spills;
  final bool pierces;

  /// The stink on every foe, and every foe's next attack lowered (%).
  final int poison;
  final int poisonTurns;
  final int weaken;
  final int weakenTurns;

  /// The cleric's: a heal, a bad effect lifted, a block.
  final int heal;
  final bool cleanses;
  final int block;

  /// The mage's: ink, and the next spell stronger.
  final int ink;
  final int spellBonus;

  /// Lent for the fight (Strength and Dexterity as damage, the latter as
  /// dodge too; Wisdom on every heal); under 0 on a backfire.
  final int strength;
  final int dexterity;
  final int wisdom;

  /// The malus: health, the next guard halved, Aim, poison on the hero, the
  /// foes healed, ink.
  final int hurt;
  final bool halvesGuard;
  final int aimLost;
  final int selfPoison;
  final int foesHealed;
  final int inkLost;
}

/// What the clans' cards changed (tower_goblin_offers.dart).
class GoblinKit {
  const GoblinKit({
    this.maxParts = goblinMaxParts,
    this.riskCut = 0,
    this.spareParts = false,
    this.heavierHead = false,
    this.biggerMagazine = false,
    this.stickyMixture = false,
    this.safetyFilter = false,
    this.inkTank = false,
  });

  /// The most parts, and the points of risk off.
  final int maxParts;
  final int riskCut;

  /// Once a fight, a part for [goblinPartPrice] coins.
  final bool spareParts;

  /// The hammer hits the other foes for half; the goblin's face adds
  /// [goblinMagazineParts]; the poisoned foes hit [goblinStickyWeaken] %
  /// weaker; a backfire heals no foe; a spell cast adds a part.
  final bool heavierHead;
  final bool biggerMagazine;
  final bool stickyMixture;
  final bool safetyFilter;
  final bool inkTank;
}

/// A part's price with Spare Parts.
const int goblinPartPrice = 2;
const int goblinMagazineParts = 3;
const int goblinStickyWeaken = 15;

/// The machine of one goblin in one fight: it opens with the climb's parts.
class GoblinMachine {
  GoblinMachine({
    required this.calling,
    this.parts = 0,
    int? maxParts,
    int? riskCut,
    this.kit = const GoblinKit(),
    this.coins = 0,
  })  : maxParts = maxParts ?? kit.maxParts,
        riskCut = riskCut ?? kit.riskCut;

  final String calling;

  /// The parts assembled, and the most it holds.
  int parts;
  final int maxParts;

  /// The points of risk the clans take off.
  final int riskCut;

  /// The clans' cards, and the climb's coins ([bought]: this fight's spare
  /// part taken).
  final GoblinKit kit;
  final int coins;
  bool bought = false;

  /// The coins this fight spent.
  int get spent => bought ? goblinPartPrice : 0;

  bool get canBuy =>
      kit.spareParts && !bought && !full && coins >= goblinPartPrice;

  /// Buys a part; false when it can't.
  bool buy() {
    if (!canBuy) return false;
    bought = true;
    add(1);
    return true;
  }

  /// A spell cast: the Ink Tank's part (0: none).
  int spellCast() => kit.inkTank ? add(1) : 0;

  /// Fired this turn already.
  bool fired = false;

  /// What the fight's shots lent every heal, and the next guard halved (the
  /// hammer's backfire).
  int healLent = 0;
  bool guardHalved = false;

  /// A face's [guard]: halved while [guardHalved], which it spends unless
  /// [peek] (the preview).
  int guardOf(int guard, {bool peek = false}) {
    if (guard <= 0 || !guardHalved) return guard;
    if (!peek) guardHalved = false;
    return (guard + 1) ~/ 2;
  }

  /// The last shot, and the last parts gained (from [partsBefore]), for the
  /// page's animations: each serial goes up as one comes.
  GoblinShot? lastShot;

  /// What the last shot took from each foe it hit (the foe's key in the
  /// fight, the health lost), in the order hit: the looks play them at their
  /// own moment. Set by the app before it says PeopleFightApi.changes.
  List<({String foe, int amount})> landed = const [];
  int shotSerial = 0;
  int lastGain = 0;
  int partsBefore = 0;
  int gainSerial = 0;

  bool get full => parts >= maxParts;
  bool get canFire => !fired && parts >= minParts;

  /// The parts the weapon needs to do anything: 1, or 2 for the Healing
  /// Machine and the Ink Pump (their one part gives nothing).
  int get minParts {
    for (var n = 1; n < goblinTopParts; n++) {
      if (shotAt(n, backfired: false).headline.$2 > 0) return n;
    }
    return 1;
  }

  /// The risk of a backfire with [count] parts, out of 100.
  int riskAt(int count) {
    if (count <= 0) return 0;
    final risk = goblinNumbers.risk[min(count, goblinTopParts) - 1];
    final cut = max(0, risk - riskCut);
    return count >= goblinRiskFloorFrom
        ? max(min(risk, goblinRiskFloor), cut)
        : cut;
  }

  int get riskNow => riskAt(parts);

  void openTurn() => fired = false;

  /// The parts a face kept adds.
  int facePartsOf(bool ownFace) => !ownFace
      ? 1
      : kit.biggerMagazine
          ? goblinMagazineParts
          : goblinFaceParts;

  /// The face kept: a part, [goblinFaceParts] for the goblin's own. Returns
  /// the parts gained (the cap's excess is lost).
  int assemble({required bool ownFace}) {
    return add(facePartsOf(ownFace));
  }

  /// [count] parts more, at most the maximum; returns what was gained.
  int add(int count) {
    partsBefore = parts;
    parts = min(maxParts, parts + count);
    lastGain = parts - partsBefore;
    if (lastGain > 0) gainSerial++;
    return lastGain;
  }

  /// What firing now does, [backfired] or not; the parts stay.
  GoblinShot shotOf({required bool backfired}) =>
      shotAt(parts, backfired: backfired);

  /// What firing [parts] parts does (the page's table).
  GoblinShot shotAt(int parts, {required bool backfired}) {
    final n = goblinNumbers;
    final i = parts.clamp(1, goblinTopParts) - 1;
    final step = goblinMalusStep(parts);
    int half(int v) => backfired ? (v + 1) ~/ 2 : v;
    bool extra(int k) => !backfired && parts >= goblinExtraAt[k];
    return switch (calling) {
      'ranger' => GoblinShot(
          parts: parts,
          backfired: backfired,
          arrows: half(parts),
          arrowDamage: n.arrow[i],
          spills: extra(0),
          pierces: extra(1),
          dexterity: extra(2) ? n.dexterity : 0,
          aimLost: backfired && step == 0 ? goblinAimLost : 0,
          hurt: backfired ? n.hurt[step] : 0,
        ),
      'rogue' => GoblinShot(
          parts: parts,
          backfired: backfired,
          poison: half(n.stink[i]),
          poisonTurns: extra(2) ? goblinStinkLongTurns : goblinStinkTurns,
          weaken: kit.stickyMixture
              ? goblinStickyWeaken
              : extra(0)
                  ? n.weaken
                  : 0,
          weakenTurns: kit.stickyMixture
              ? (extra(2) ? goblinStinkLongTurns : goblinStinkTurns)
              : 1,
          dexterity: extra(1) ? n.dexterity : 0,
          selfPoison: backfired ? goblinStinkHurt[step] : 0,
        ),
      'cleric' => GoblinShot(
          parts: parts,
          backfired: backfired,
          heal: half(n.heal[i]),
          cleanses: extra(0),
          block: extra(1) ? goblinHealBlock : 0,
          wisdom: extra(2) ? n.wisdom : 0,
          foesHealed:
              backfired && !kit.safetyFilter ? goblinFoesHealed[step] : 0,
        ),
      'mage' => GoblinShot(
          parts: parts,
          backfired: backfired,
          // Half a drop is none.
          ink: backfired ? n.ink[i] ~/ 2 : n.ink[i],
          spellBonus: backfired ? 0 : n.spell[i],
          inkLost: backfired ? n.inkLost[step] : 0,
        ),
      _ => GoblinShot(
          parts: parts,
          backfired: backfired,
          damage: half(n.hammer[i]),
          sweep: kit.heavierHead ? half(n.hammer[i]) ~/ 2 : 0,
          breaksGuard: extra(0),
          strength: extra(1)
              ? n.strength
              : backfired && step == 2
                  ? -goblinHammerWeak
                  : 0,
          stuns: extra(2),
          hurt: backfired ? goblinHammerHurt[step] : 0,
          halvesGuard: backfired && step == 1,
        ),
    };
  }

  /// Fires: the risk drawn with [roll] (0 to 1), every part spent. Null
  /// with nothing to fire.
  GoblinShot? fire(double Function() roll) {
    if (!canFire) return null;
    final shot = shotOf(backfired: roll() * 100 < riskNow);
    parts = 0;
    fired = true;
    lastShot = shot;
    shotSerial++;
    return shot;
  }
}
