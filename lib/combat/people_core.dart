// The peoples' skills (the user's go of 31 December 2026, "approve the 25
// skills and start with the warriors"; docs/proposals/peoples-skills-check.md
// on claude/core-heritage): the starting die's sixth face is a skill of the
// hero's people AND calling, and each people plays by ONE rule.
//
// - Troll (the orcs' Tower name): a sky of Day or Night, turned each time
//   the troll's face lands, carried from fight to fight (a climb opens by
//   day), turning by itself after 3 turns unchanged, and as each turn opens
//   while a card covers the face. By day the hero has one roll more (4) and
//   guards block more; by night one fewer (2) and strikes deal more; the
//   skill has a day side (a guard that readies the next night strike) and
//   a much stronger night side.
// - Goblin (the dwarves'): each use in a fight is the next version, 1, 2
//   then 3 (1 chance in 3 to explode, 3 to everyone, the hero too), then
//   back to 1.
// - Naga (the elves'), the SWELL (the user's yes of 1 January 2027): a
//   level of 1 to 4, 1 as each fight opens, one more as each of the hero's
//   turns opens; keeping the face strikes its foe for the level's hit
//   (4/7/10/13, on top of the face's own blow) and the swell falls back
//   to 1.
// - Human, the WORD: the face showing (kept or rolled away) makes a
//   promise, one at a time, judged on the next turn's face. Kept, +3, then
//   +5, then +7 for promises kept in a row in the fight; broken, 2 health
//   and the streak starts over. A turn lost to a stun does not count (the
//   promise waits), and a promise whose target fell is kept.
// - Voidkin, the DEBT: each use borrows 3 health (never the last point),
//   the debt up to 9 (at 9 the face still strikes, borrowing nothing), and
//   strikes through guard for 7/9/11/13 by the debt before it. A won fight
//   pays 3 back; the rest carries to the next fight (the climb keeps it,
//   the fire leaves it alone).
//
// This file holds the rules and the numbers; the app's fight
// (fight_screen.dart) and the simulator (sim_fight_party_turn.dart) call
// it, so both play the same. Only a climb begun with the peoples' rules
// (TowerRun.peopleSkills, rules 39) and only a calling whose five skills
// exist ([peopleSkillIds]) has the new face; the others keep their
// people's technique.
import 'dart:math';

import 'package:flutter/foundation.dart' show Listenable;

import '../data/climate.dart' show WeatherKind;

/// The peoples' rules, by the hero's people.
enum PeopleRule { troll, goblin, naga, human, voidkin }

/// The people's rule of race [raceId] (the data's ids stay orc, dwarf,
/// elf, human, voidkin).
PeopleRule? peopleRuleOfRace(String? raceId) => switch (raceId) {
      'orc' => PeopleRule.troll,
      'dwarf' => PeopleRule.goblin,
      'elf' => PeopleRule.naga,
      'human' => PeopleRule.human,
      'voidkin' => PeopleRule.voidkin,
      _ => null,
    };

/// The sixth face's skill by calling, then race: only the callings built so
/// far (the warrior first, the user's order).
const Map<String, Map<String, String>> peopleSkillIds = {
  'warrior': {
    'orc': 'warrior_troll_rite',
    'dwarf': 'warrior_goblin_hammer',
    'elf': 'warrior_naga_wave',
    'human': 'warrior_human_vow',
    'voidkin': 'warrior_voidkin_blow',
  },
};

/// The people skill on the sixth face of a hero of [raceId] and
/// [professionId], or null (that calling keeps its people's technique).
String? peopleSkillFor(String raceId, String professionId) =>
    peopleSkillIds[professionId]?[raceId];

/// The rule of the people skill [skillId] ([peopleSkillIds]), or null.
PeopleRule? peopleRuleOfSkillId(String skillId) {
  for (final byRace in peopleSkillIds.values) {
    for (final MapEntry(:key, :value) in byRace.entries) {
      if (value == skillId) return peopleRuleOfRace(key);
    }
  }
  return null;
}

/// The people skill whose face [skillId] is ([peopleSkillIds]): itself,
/// or the skill whose side or version it is (`_day`, `_2`, `_3`); null for
/// any other skill.
String? peopleBaseSkillId(String skillId) {
  if (peopleRuleOfSkillId(skillId) != null) return skillId;
  for (final suffix in const ['_day', '_2', '_3']) {
    if (!skillId.endsWith(suffix)) continue;
    final base = skillId.substring(0, skillId.length - suffix.length);
    if (peopleRuleOfSkillId(base) != null) return base;
  }
  return null;
}

/// The rule a skills.json record plays by (its `peopleSkill` field), or
/// null for any other skill.
PeopleRule? peopleRuleOfSkill(Map<dynamic, dynamic>? skill) {
  final name = skill?['peopleSkill']?.toString() ?? '';
  for (final rule in PeopleRule.values) {
    if (rule.name == name) return rule;
  }
  return null;
}

// ---- The numbers (a hero of 4 damage reads them on the card). ----

/// The troll's sky (the user's decision of 31 December 2026): the troll's
/// face turns it, day to night or back, each time it lands (kept or rolled
/// away); it carries from fight to fight in a climb (a climb opens by day);
/// it turns by itself after [peopleTrollSkyHold] turns opened under it; and
/// while a card covers the face it turns as each turn opens.
const int peopleTrollSkyHold = 3;

/// The troll's rolls, fixed as the turn opens: one more by day, one fewer by
/// night (3 is maxRollsPerTurn); never under one.
const int peopleTrollDayRolls = 1;
const int peopleTrollNightRolls = -1;

/// By night each strike deals [peopleTrollNightStrike] more; by day each
/// guard blocks [peopleTrollDayGuard] more; the rite's day side readies the
/// next night strike for [peopleTrollNightPrep] more.
const int peopleTrollNightStrike = 3;
const int peopleTrollDayGuard = 2;
const int peopleTrollNightPrep = 3;

/// The goblin's explosion: its odds on the third version, and what it does
/// to everyone (the hero included).
const double peopleGoblinExplodeChance = 1 / 3;
const int peopleGoblinExplosion = 3;

/// The goblin's versions before it starts over.
const int peopleGoblinVersions = 3;

/// The naga's swell: its hit by level (1 to [peopleSwellTop]), Water, on
/// the foe the face strikes.
const List<int> peopleSwellHits = [4, 7, 10, 13];
const int peopleSwellTop = 4;

/// The human's word: the bonus on the strike that keeps the 1st, 2nd and
/// 3rd (and later) promise in a row, and what breaking one costs.
const List<int> peopleWordBonus = [3, 5, 7];
const int peopleVowBroken = 2;

/// The voidkin's debt: what each use borrows, the most it can owe, the
/// blow through guard by the debt before it (0/3/6/9), and what a won
/// fight pays back.
const int peopleDebtStep = 3;
const int peopleDebtTop = 9;
const List<int> peopleDebtBlows = [7, 9, 11, 13];
const int peopleDebtRepaid = 3;

/// The sky's small extra on the swell's foe (rain none): fog weakens, dust
/// strips the guard, ash burns, snow chills.
enum PeopleSwellExtra { none, fogWeaken, dustStrip, ashBurn, snowChill }

const int peopleSwellFogWeaken = 25;
const int peopleSwellAshBurn = 2;
const int peopleSwellSnowChill = 2;

/// The swell's extra under [sky] (none in a clear, cloudy or rainy sky).
PeopleSwellExtra peopleSwellExtraOf(WeatherKind? sky) => switch (sky) {
      WeatherKind.fog => PeopleSwellExtra.fogWeaken,
      WeatherKind.dust => PeopleSwellExtra.dustStrip,
      WeatherKind.ash => PeopleSwellExtra.ashBurn,
      WeatherKind.snow => PeopleSwellExtra.snowChill,
      _ => PeopleSwellExtra.none,
    };

/// The voidkin's blow at a debt of [debt].
int peopleDebtBlowAt(int debt) =>
    peopleDebtBlows[min(debt, peopleDebtTop) ~/ peopleDebtStep];

/// What the sixth face is worth to the simulator's bot when it weighs a
/// face to keep or to set a new skill over (sim_policy.dart's
/// simFaceValue), in that function's own scale: a blow is the hero's
/// [damage] plus what a skill adds over a plain blow (simSkillScore: a hit
/// of about 3 as the base), a block 0.8 a point. The rule's true worth, so
/// the bot keeps the face only when it beats the card it would give way to.
double peopleFaceWorth(PeopleRule rule, int damage) {
  const base = 3.0;
  double over(int mod, double mult) => (base + mod) * mult - base;
  return switch (rule) {
    // A block of 4 by day, the night's blow; about half each (the sky's
    // bonuses left out: they come with the sky, the face or not).
    PeopleRule.troll => (4 * 0.8 + damage + over(4, 1.4)) / 2,
    // The versions 1, 2 and 3 in turn; the third may cost 3 (1 in 3).
    PeopleRule.goblin => damage +
        (0 + over(4, 1.0) + over(4, 1.6)) / peopleGoblinVersions -
        peopleGoblinExplosion *
            peopleGoblinExplodeChance /
            peopleGoblinVersions,
    // The worths the swell, the word and the debt were measured and
    // approved with (the user's yes of 1 January 2027): an honest worth
    // for each moves the win rates by 2 to 3 points (the voidkin's to
    // today +3), so the bot keeps these until a study changes them.
    // A blow now and the swell, a little less for the wait.
    PeopleRule.naga => damage + (damage + over(2, 1.0)) * 0.8,
    // The promise made as the face shows, kept about 4 times in 5.
    PeopleRule.human => 5 * 0.8 - peopleVowBroken * 0.2,
    // The blow through the guard, about half the 3 borrowed.
    PeopleRule.voidkin => damage + over(2, 1.5) - peopleDebtStep / 2,
  };
}

// ---- One fight's state. ----

/// What one hero's people skill holds through a fight: the troll's turn,
/// the goblin's next version, the swell, a promise and the debt. The
/// screens read it (read only); the fights move it.
class PeopleFight {
  PeopleFight(this.rule);

  /// The hero's people's rule.
  final PeopleRule rule;

  /// The hero's turns opened so far in this fight.
  int turn = 0;

  /// The goblin's uses so far in this fight.
  int goblinUses = 0;

  /// The naga's swell (1 to [peopleSwellTop]): 1 as the fight opens.
  int swell = 1;

  /// A promise made this turn, for the next one (the human).
  bool vowPending = false;

  /// A promise judged on the face this turn plays (a stunned turn keeps
  /// it).
  bool vowArmed = false;

  /// Promises kept in a row in this fight (the human).
  int wordStreak = 0;

  /// The voidkin's debt (0 to [peopleDebtTop]): it opens as the last fight
  /// left it.
  int debt = 0;

  /// The troll's sky now: night (true) or day. It opens as the last fight
  /// left it (by day the first fight of a climb).
  bool skyNight = false;

  /// The sky the turn opened under (its rolls).
  bool openedNight = false;

  /// Turns opened in a row under this sky (the troll).
  int skyHeld = 0;

  /// A card covers the troll's face this fight: the sky turns as each turn
  /// opens.
  bool covered = false;

  /// The rite's day side readied the next night strike for this much.
  int nightPrep = 0;

  /// Night for a troll, as the sky stands now. False for every other people.
  bool get night => rule == PeopleRule.troll && skyNight;

  /// Day for a troll.
  bool get day => rule == PeopleRule.troll && !night;

  /// The goblin's next version (1 to 3).
  int get goblinVersion => goblinUses % peopleGoblinVersions + 1;

  /// The swell's hit if the face is kept now (before the foe's
  /// defences); 0 for every other people.
  int get swellHitNow =>
      rule == PeopleRule.naga ? peopleSwellHits[swell - 1] : 0;

  /// A promise waits for the next turn, or is judged this turn.
  bool get promisePending => vowPending;
  bool get promiseArmed => vowArmed;

  /// The step the next promise kept pays (0, 1, 2), and its bonus.
  int get wordStep => min(wordStreak, peopleWordBonus.length - 1);
  int get wordBonusNext => peopleWordBonus[wordStep];

  /// The voidkin's blow if the face is kept now (through guard), and what
  /// it would borrow (0 at the top; the last point is never taken: see
  /// [borrow]).
  int get debtBlowNow =>
      rule == PeopleRule.voidkin ? peopleDebtBlowAt(debt) : 0;
  int get debtBorrowNext => rule == PeopleRule.voidkin && debt < peopleDebtTop
      ? min(peopleDebtStep, peopleDebtTop - debt)
      : 0;

  /// This turn's rolls for a hero whose rolls are [rolls] otherwise: the
  /// troll's day and night; never under one.
  int rollsFor(int rolls) => rule != PeopleRule.troll
      ? rolls
      : max(1,
          rolls + (openedNight ? peopleTrollNightRolls : peopleTrollDayRolls));

  /// The troll's face lands (kept or rolled away): the sky turns. True when
  /// it did (a troll's).
  bool turnSky() {
    if (rule != PeopleRule.troll) return false;
    skyNight = !skyNight;
    return true;
  }

  /// Turns the sky has left before it turns by itself as a turn opens
  /// (1: the next turn opens under the other sky, unless the face turns it
  /// first). Null for every other people.
  int? get skyTurnsLeft => rule != PeopleRule.troll
      ? null
      : max(1, peopleTrollSkyHold - skyHeld + 1);

  /// The troll's bonus on a strike now (by night, the readied part in), and
  /// on a guard now (by day). Zero for every other people.
  int get nightStrikeNow => night ? peopleTrollNightStrike + nightPrep : 0;
  int get dayGuardNow => day ? peopleTrollDayGuard : 0;

  /// A strike of [dealt] lands under the troll's sky: what it adds (the
  /// readied part spent). Zero by day, or for a blow that deals nothing.
  int strikeBonus(int dealt) {
    if (!night || dealt <= 0) return 0;
    final bonus = peopleTrollNightStrike + nightPrep;
    nightPrep = 0;
    return bonus;
  }

  /// The skill the face [skillId] casts this turn: the troll's day side
  /// (`_day`), the goblin's version 2 or 3 (`_2`, `_3`); [skillId] itself
  /// else (the troll's night, the goblin's first).
  String faceSkillId(String skillId) => switch (rule) {
        PeopleRule.troll => night ? skillId : '${skillId}_day',
        PeopleRule.goblin =>
          goblinVersion == 1 ? skillId : '${skillId}_$goblinVersion',
        _ => skillId,
      };

  /// A turn opens for the hero ([lost]: they sit it out, stunned or
  /// frozen). Returns what happens now.
  PeopleTurnOpen openTurn({bool lost = false}) {
    turn++;
    if (rule == PeopleRule.troll) {
      // A covered face: the sky turns as each turn opens (not the first).
      if (covered && turn > 1) skyNight = !skyNight;
      skyHeld = turn > 1 && skyNight == openedNight ? skyHeld + 1 : 1;
      // Held too long: it turns by itself.
      if (skyHeld > peopleTrollSkyHold) {
        skyNight = !skyNight;
        skyHeld = 1;
      }
      openedNight = skyNight;
    }
    lastVow = null;
    // The swell rises as each turn opens (not the first).
    if (rule == PeopleRule.naga && turn > 1) {
      swell = min(peopleSwellTop, swell + 1);
    }
    // A promise made last turn is judged on this turn's face; a lost turn
    // keeps it for the next.
    if (vowPending && !vowArmed) {
      vowPending = false;
      vowArmed = true;
    }
    return PeopleTurnOpen(vowWaits: lost && vowArmed);
  }

  /// The human's face shows (kept or rolled away): a promise for the next
  /// turn, if none waits or is being judged. True when one was made.
  bool makePromise() {
    if (rule != PeopleRule.human || vowPending || vowArmed) return false;
    vowPending = true;
    return true;
  }

  /// The people skill's face resolved this turn (the face's own effect is
  /// the skill's record). [roll] draws the goblin's explosion (0 to 1).
  PeopleCast cast({required double Function() roll}) {
    switch (rule) {
      case PeopleRule.troll:
        // The day side readies the next night strike.
        if (!night) nightPrep = peopleTrollNightPrep;
        return PeopleCast(night: night);
      case PeopleRule.goblin:
        final version = goblinVersion;
        // The count stays in 0..2: back to the first version after the
        // third, exploded or not.
        goblinUses = (goblinUses + 1) % peopleGoblinVersions;
        final explodes = version == peopleGoblinVersions &&
            roll() < peopleGoblinExplodeChance;
        return PeopleCast(
            version: version, explosion: explodes ? peopleGoblinExplosion : 0);
      case PeopleRule.naga:
        // The swell breaks on the face's foe and falls back to 1.
        final level = swell;
        swell = 1;
        return PeopleCast(
            swellHit: peopleSwellHits[level - 1], swellLevel: level);
      case PeopleRule.human:
        // The promise was made as the face showed (makePromise).
        return const PeopleCast();
      case PeopleRule.voidkin:
        return PeopleCast(debtBlow: peopleDebtBlowAt(debt));
    }
  }

  /// The voidkin's face struck: it borrows from [health] (up to 3, never
  /// the last point, nothing at the top). Returns what was borrowed (the
  /// health to take).
  int borrow(int health) {
    if (rule != PeopleRule.voidkin || debt >= peopleDebtTop) return 0;
    final taken =
        max(0, min(min(peopleDebtStep, peopleDebtTop - debt), health - 1));
    debt += taken;
    return taken;
  }

  /// A fight won: the debt pays [peopleDebtRepaid] back. Returns what is
  /// paid back (the health to give, up to the hero's maximum: what the
  /// maximum cuts off is lost, the debt is paid all the same).
  int repayWon() {
    if (rule != PeopleRule.voidkin || debt <= 0) return 0;
    final back = min(debt, peopleDebtRepaid);
    debt -= back;
    return back;
  }

  /// The armed promise meets the face this turn plays: [strikes] (it deals
  /// damage) keeps it, [targetGone] (every foe it could strike fell) keeps
  /// it too. Kept, the streak's bonus and the streak grows; broken, its
  /// price and the streak starts over. Null with no promise armed.
  PeopleVow? judgeVow({required bool strikes, bool targetGone = false}) {
    if (!vowArmed) return null;
    vowArmed = false;
    if (strikes || targetGone) {
      final bonus = wordBonusNext;
      wordStreak++;
      return lastVow = PeopleVow.kept(bonus);
    }
    wordStreak = 0;
    return lastVow = const PeopleVow.broken(peopleVowBroken);
  }

  /// The promise judged this turn (kept or broken), for the sign; null
  /// once the next turn opens.
  PeopleVow? lastVow;

  /// Night as the next turn opens for a troll, as things stand now (the
  /// face landing again, or a covered face, turns it).
  bool get nightNext {
    if (rule != PeopleRule.troll) return false;
    var next = skyNight;
    if (covered) next = !next;
    final held = next == openedNight ? skyHeld + 1 : 1;
    return held > peopleTrollSkyHold ? !next : next;
  }
}

/// What opens with a turn.
class PeopleTurnOpen {
  const PeopleTurnOpen({this.vowWaits = false});

  /// The turn is lost and the promise waits.
  final bool vowWaits;
}

/// What the people skill's face does besides its record.
class PeopleCast {
  const PeopleCast({
    this.night = false,
    this.version = 0,
    this.explosion = 0,
    this.swellHit = 0,
    this.swellLevel = 0,
    this.debtBlow = 0,
  });

  /// The troll's side.
  final bool night;

  /// The goblin's version played (1 to 3), and its explosion (0: none).
  final int version;
  final int explosion;

  /// The naga's swell breaking now: its hit and the level it broke at (0:
  /// none).
  final int swellHit;
  final int swellLevel;

  /// The voidkin's blow through guard now (0: none).
  final int debtBlow;
}

/// A promise judged.
class PeopleVow {
  const PeopleVow.kept(this.bonus)
      : kept = true,
        cost = 0;
  const PeopleVow.broken(this.cost)
      : kept = false,
        bonus = 0;

  final bool kept;

  /// The strike's bonus (kept) or the health lost (broken).
  final int bonus;
  final int cost;
}

/// The open fight's people skill, for the screens (read only): its state
/// (PeopleFight: day or night, the goblin's next version, the swell, a
/// promise, the debt) and a tick each time it changes. Null with no fight
/// open or no people skill on the hero's die.
class PeopleFightApi {
  const PeopleFightApi({
    required this.state,
    required this.changes,
    required this.rollsNow,
    required this.rollsNext,
    required this.goblinNextFigure,
    required this.targetKey,
    required this.swellExtra,
  });

  final PeopleFight state;
  final Listenable changes;

  /// The hero's rolls this turn and next (the troll's day and night, the
  /// Dominion's roll fewer, a bonus roll in).
  final int Function() rollsNow;
  final int Function() rollsNext;

  /// The goblin's next version's blow at the hero's damage now (its card
  /// figure: 8 / 12 / 19 at 4 damage); 0 for another people.
  final int Function() goblinNextFigure;

  /// The foe the hero's face strikes now (its key in the fight; null with
  /// none standing): the swell's and the debt's blow land on it. Their
  /// figures: [PeopleFight.swellHitNow], [PeopleFight.debtBlowNow].
  final String? Function() targetKey;

  /// The sky's small extra on the swell's foe.
  final PeopleSwellExtra Function() swellExtra;
}

/// Set by the fight screen while a fight with a people skill is open.
PeopleFightApi? peopleFightApi;

/// The goblin's hammer's uses as the last fight left them (the fight
/// screen writes it, the climb keeps it: TowerRun.goblinUses); null with
/// no goblin fight since it was taken.
int? peopleGoblinUsesLeft;

/// The troll's sky as the last fight left it (night: true); the fight
/// screen writes it, the climb keeps it (TowerRun.trollNight); null with no
/// troll fight since it was taken.
bool? peopleTrollNightLeft;

/// The voidkin's debt as the last fight left it (the fight screen writes
/// it, the climb keeps it: TowerRun.voidkinDebt); null with no voidkin
/// fight since it was taken.
int? peopleVoidkinDebtLeft;

/// [peopleVoidkinDebtLeft], taken (it is cleared).
int? takePeopleVoidkinDebt() {
  final left = peopleVoidkinDebtLeft;
  peopleVoidkinDebtLeft = null;
  return left;
}

/// [peopleTrollNightLeft], taken (it is cleared).
bool? takePeopleTrollNight() {
  final left = peopleTrollNightLeft;
  peopleTrollNightLeft = null;
  return left;
}

/// [peopleGoblinUsesLeft], taken (it is cleared).
int? takePeopleGoblinUses() {
  final left = peopleGoblinUsesLeft;
  peopleGoblinUsesLeft = null;
  return left;
}
