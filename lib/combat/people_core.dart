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
// The ranger and the rogue play the same three powers their own way (the
// user's yes of 1 January 2027): the ranger's swell roots every foe, its
// word names one foe, its debt's arrow strikes again next turn; the
// rogue's swell lowers every foe's next attack, its word is kept losing
// [peopleUntouchedLoss] health or less, its debt sends the foe's blow
// back. Their debts pay 1 back a fight won.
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
import 'goblin_machine.dart';

export 'goblin_machine.dart';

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
  // The ranger's and the rogue's (the user's yes of 31 December 2026 and
  // 1 January 2027).
  'ranger': {
    'orc': 'ranger_troll_volley',
    'dwarf': 'ranger_goblin_arrows',
    'elf': 'ranger_naga_roots',
    'human': 'ranger_human_mark',
    'voidkin': 'ranger_voidkin_shot',
  },
  'rogue': {
    'orc': 'rogue_troll_faces',
    'dwarf': 'rogue_goblin_stink',
    'elf': 'rogue_naga_quicksand',
    'human': 'rogue_human_untouched',
    'voidkin': 'rogue_voidkin_memory',
  },
  // The cleric's and the mage's (the user's yes of 1 January 2027).
  'cleric': {
    'orc': 'cleric_troll_song',
    'dwarf': 'cleric_goblin_machine',
    'elf': 'cleric_naga_balm',
    'human': 'cleric_human_protect',
    'voidkin': 'cleric_voidkin_wound',
  },
  'mage': {
    'orc': 'mage_troll_rite',
    'dwarf': 'mage_goblin_spark',
    'elf': 'mage_naga_tide',
    'human': 'mage_human_speak',
    'voidkin': 'mage_voidkin_ink',
  },
};

// ---- The cleric's and the mage's powers (the user's yes of 1 January
// 2027; docs/simulation/people-powers-study.md). ----

/// The cleric naga's swell heals the hero by its level as it breaks.
const List<int> peopleClericSwellHeals = [5, 8, 11, 14];

/// The mage naga's swell fills the ink by its level as it breaks.
const List<int> peopleMageSwellInk = [0, 1, 2, 3];

/// The cleric voidkin's shared wound: what the hero loses until the next
/// turn opens, the marked foe loses too, up to this by the debt's step.
const List<int> peopleClericWoundCaps = [6, 9, 12, 15];

/// The mage voidkin's next spell costs this much less ink, by the debt's
/// step (never under 1, as every spell).
const List<int> peopleMageDebtDiscounts = [2, 3, 3, 4];

/// The mage troll's night: the next spell deals or heals this much more.
const int peopleMageNightSpell = 5;

/// The cleric goblin's machine blown up: everyone healed, the foes too.
const int peopleClericBurst = 3;

/// The mage goblin's spark blown up: the ink lost.
const int peopleMageBurstInk = 2;

/// The mage human's promise holds this many turns (the one it is made in
/// counts as the first).
const int peopleMageWordTurns = 2;

/// The callings and peoples whose old technique stays learnable beside the
/// people skill (the goblin rogue's Stoneskin first; then the goblin,
/// troll and voidkin cleric's and the human mage's).
const Set<String> peopleKeepTechnique = {
  'rogue_dwarf',
  'cleric_dwarf',
  'cleric_orc',
  'cleric_voidkin',
  'mage_human',
};

/// Whether a [professionId] hero of [raceId] keeps its people's technique
/// known beside the people skill.
bool peopleKeepsTechnique(String professionId, String raceId) =>
    peopleKeepTechnique.contains('${professionId}_$raceId');

/// The people skill on the sixth face of a hero of [raceId] and
/// [professionId], or null (that calling keeps its people's technique).
String? peopleSkillFor(String raceId, String professionId) =>
    peopleSkillIds[professionId]?[raceId];

/// The calling whose people skill [skillId] is (its base, a side or a
/// version), or null.
String? peopleCallingOfSkillId(String skillId) {
  final base = peopleBaseSkillId(skillId);
  for (final MapEntry(key: calling, value: byRace) in peopleSkillIds.entries) {
    if (byRace.containsValue(base)) return calling;
  }
  return null;
}

/// The rule of the people skill [skillId] ([peopleSkillIds]), or null.
PeopleRule? peopleRuleOfSkillId(String skillId) {
  for (final byRace in peopleSkillIds.values) {
    for (final MapEntry(:key, :value) in byRace.entries) {
      if (value == skillId) return peopleRuleOfRace(key);
    }
  }
  return null;
}

/// The goblin's face as rules 40 set it (`_hit`, its machine's record) as
/// its plain id; any other skill as it is.
String peopleHeldSkillId(String skillId) =>
    skillId.endsWith('_hit') ? peopleBaseSkillId(skillId) ?? skillId : skillId;

/// The people skill whose face [skillId] is ([peopleSkillIds]): itself,
/// or the skill whose side or version it is (`_day`, `_2`, `_3`); null for
/// any other skill.
String? peopleBaseSkillId(String skillId) {
  if (peopleRuleOfSkillId(skillId) != null) return skillId;
  for (final suffix in const ['_day', '_2', '_3', '_hit']) {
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

/// The ranger's (the manager's answers of 31 December 2026):
/// - the troll's face lands the hero's plain blow on both sides (the
///   user's yes of 31 December 2026); its night side adds [peopleVolley] to
///   every foe, [peopleVolleyAlone] to a foe that stands alone; its day side
///   readies the next shot (a later turn's): it ignores guard and hits
///   [peopleReadiedShot] harder;
/// - the naga's swell (the user's yes of 1 January 2027): the face lands
///   the hero's plain blow, and the roots strike every foe for
///   [peopleRangerSwellHits] by level, holding each (a turn stunned, a boss
///   never) at [peopleRangerSwellHold];
/// - the goblin's arrows: 6 an arrow at a hero of 4 damage, 1, 2 then 4
///   arrows (6 / 12 / 24, skills.json; the same yes);
/// - the human's word, "It will be you": the promise names the foe the die
///   strikes as the face shows; the next turn's blow on it keeps it (a
///   fallen foe too), +3/+5/+7 as the warrior's;
/// - the voidkin's debt: the arrow strikes again as the next turn opens, at
///   the first foe standing, for [peopleRangerDebtBlows] by the debt before
///   it (it never carves Aim, never a Called Shot).
const int peopleVolley = 7;
const int peopleVolleyAlone = 11;
const int peopleReadiedShot = 2;
const List<int> peopleRangerSwellHits = [2, 3, 5, 7];
const int peopleRangerSwellHold = 4;
const List<int> peopleRangerDebtBlows = [4, 6, 8, 10];

/// The ranger voidkin's arrow again at a debt of [debt].
int peopleRangerDebtBlowAt(int debt) =>
    peopleRangerDebtBlows[min(debt, peopleDebtTop) ~/ peopleDebtStep];

/// The rogue's (the manager's reading of the approved page; the user's yes
/// of 31 December 2026: every face also lands the hero's plain hit, but the
/// troll's night side):
/// - the troll's night side: [peopleTwoFacesHits] hits of [peopleTwoFacesHit]
///   on foes drawn at random, each through guard (the night's +3 once in
///   all); its day side halves the next blow that lands on the hero (once,
///   before the block);
/// - the goblin: poison set to 2 / 3 / 5 on every foe (never lowering a
///   stronger one), the shared explosion;
/// - the naga's swell (the user's yes of 1 January 2027): every foe's next
///   attack lowered by [peopleRogueSwellWeak] (%) by level;
/// - the human's word, "No one will touch me": the promise made as the face
///   shows is kept losing [peopleUntouchedLoss] health or less before the
///   next turn, its +3/+5/+7 on the next strike; broken, 2 health;
/// - the voidkin's debt: one blow as hard as the targeted foe's announced
///   move ([peopleMemoryMin] if it does not attack, [peopleMemoryMax] at
///   most), times [peopleRogueDebtTimes] by the debt before it.
const int peopleTwoFacesHits = 3;
const int peopleTwoFacesHit = 4;
const List<int> peopleStinkPoison = [2, 3, 5];
const int peopleStinkPoisonTurns = 3;
const List<int> peopleRogueSwellWeak = [30, 45, 60, 75];
const int peopleUntouchedLoss = 5;
const int peopleMemoryMin = 4;
const int peopleMemoryMax = 12;
const List<double> peopleRogueDebtTimes = [0.75, 1.0, 1.25, 1.5];

/// The rogue voidkin's blow from the targeted foe's announced move, at a
/// debt of [debt].
int peopleMemoryBlow(
    {required bool attacks, required int damage, int debt = 0}) {
  final blow = attacks
      ? damage.clamp(peopleMemoryMin, peopleMemoryMax)
      : peopleMemoryMin;
  final times =
      peopleRogueDebtTimes[min(debt, peopleDebtTop) ~/ peopleDebtStep];
  return max(peopleMemoryMin, (blow * times).round());
}

/// The ranger's volley or roots on [foesStanding] foes: each foe's hit.
int peopleVolleyOn(int foesStanding) =>
    foesStanding == 1 ? peopleVolleyAlone : peopleVolley;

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

/// The warrior's kept promises: +4, +6, +8 in a row (the user's call of
/// 1 January 2027; the other callings keep [peopleWordBonus]).
const List<int> peopleWarriorWordBonus = [4, 6, 8];
const int peopleVowBroken = 2;

/// The voidkin's debt: what each use borrows, the most it can owe, the
/// blow through guard by the debt before it (0/3/6/9), and what a won
/// fight pays back (the warrior's; the ranger's and the rogue's
/// [peopleDebtRepaidLight]).
const int peopleDebtStep = 3;
const int peopleDebtTop = 9;
const List<int> peopleDebtBlows = [7, 9, 11, 13];
const int peopleDebtRepaid = 3;
const int peopleDebtRepaidLight = 1;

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
///
/// The ranger's ([ranger]) play some rules their own way.
double peopleFaceWorth(PeopleRule rule, int damage,
    {bool ranger = false,
    bool rogue = false,
    bool cleric = false,
    bool mage = false}) {
  const base = 3.0;
  double over(int mod, double mult) => (base + mod) * mult - base;
  // The cleric's and the mage's: a heal 0.7 a point, a block 0.8, an ink
  // 2, a burn half its total (the values the study was measured with).
  if (cleric) {
    return switch (rule) {
      PeopleRule.troll => damage + (6 * 0.7 + over(1, 1.0) + 3) / 2,
      PeopleRule.goblin => (3 + 5 + 8) / 3 * 0.7,
      PeopleRule.naga => damage + 5 * 0.7,
      PeopleRule.human => damage.toDouble(),
      PeopleRule.voidkin => damage + over(1, 1.25) + 4 - peopleDebtStep / 2,
    };
  }
  if (mage) {
    return switch (rule) {
      PeopleRule.troll => (4 * 0.8 + 2 + damage + 1 + 3) / 2,
      PeopleRule.goblin =>
        damage + (over(2, 1) + over(4, 1.5) + over(6, 2)) / 3,
      PeopleRule.naga => damage + 2 * 2.0,
      PeopleRule.human => damage.toDouble(),
      PeopleRule.voidkin => damage + 3.0,
    };
  }
  if (rogue) {
    return switch (rule) {
      // Three hits of 4 by night; a blow taken halved by day (about 3);
      // about half each.
      PeopleRule.troll =>
        (peopleTwoFacesHits * peopleTwoFacesHit * 0.8 + 3.0) / 2,
      // The poison set on every foe for a few turns, the last version's
      // explosion.
      PeopleRule.goblin => 4.0,
      // The worths the swell, the word and the debt were measured and
      // approved with (the user's yes of 1 January 2027).
      PeopleRule.naga => 3.0,
      PeopleRule.human => damage * 0.5 - peopleVowBroken * 0.5,
      PeopleRule.voidkin => 7.0 - peopleDebtStep / 2,
    };
  }
  if (ranger) {
    return switch (rule) {
      // The volley by night (alone, its most), the readied shot by day
      // (its 2 and the guard ignored); about half each. The numbers the
      // ranger's round was measured with (31 December 2026).
      PeopleRule.troll => (peopleVolleyAlone + peopleReadiedShot + 1.0) / 2,
      // One, two then four arrows in turn; the last may cost 3 (1 in 3).
      PeopleRule.goblin => damage +
          (over(-1, 1.0) + over(2, 1.0) + over(2, 2.0)) / peopleGoblinVersions -
          peopleGoblinExplosion *
              peopleGoblinExplodeChance /
              peopleGoblinVersions,
      // The worths the swell, the word and the debt were measured and
      // approved with (the user's yes of 1 January 2027).
      PeopleRule.naga => 5 * 1.3 * 0.8,
      PeopleRule.human => damage * 0.75 - peopleVowBroken * 0.25,
      PeopleRule.voidkin =>
        (damage + over(1, 1.0) + (damage + 1) * 0.8 - peopleDebtStep / 2) * 0.5,
    };
  }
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
    PeopleRule.human => 6 * 0.8 - peopleVowBroken * 0.2,
    // The blow through the guard, about half the 3 borrowed.
    PeopleRule.voidkin => damage + over(2, 1.5) - peopleDebtStep / 2,
  };
}

// ---- One fight's state. ----

/// What one hero's people skill holds through a fight: the troll's turn,
/// the goblin's next version, the swell, a promise and the debt. The
/// screens read it (read only); the fights move it.
class PeopleFight {
  PeopleFight(this.rule, {this.calling = 'warrior'});

  /// The hero's calling (the warrior's and the ranger's people skills play
  /// some rules their own way).
  final String calling;
  bool get ranger => calling == 'ranger';

  /// The ranger troll's day side readied the next shot (it ignores guard
  /// and hits [peopleReadiedShot] harder).
  bool readied = false;

  /// The ranger's promised foe (its key in the fight), while the promise
  /// waits.
  String? vowTarget;

  /// The ranger voidkin's arrow, to strike again as the next turn opens.
  int strikeAgainPending = 0;

  bool get rogue => calling == 'rogue';

  /// The cleric and the mage.
  bool get cleric => calling == 'cleric';
  bool get mage => calling == 'mage';

  /// The cleric voidkin's shared wound: what the hero loses the marked foe
  /// loses, up to [woundLeft], until the next turn opens.
  int woundLeft = 0;
  int woundTarget = -1;

  /// The mage's next spell: stronger (the troll's night, the word kept),
  /// cheaper (the debt).
  int spellBonusPending = 0;
  int spellDiscountPending = 0;

  /// The cleric's word: a spell cast while the promise is armed keeps it.
  bool castWhileArmed = false;

  /// The cleric's promise kept on a guard: its bonus on this turn's guard
  /// (the app's fight takes it once, [takeVowGuard]).
  int vowGuard = 0;

  int takeVowGuard() {
    final guard = vowGuard;
    vowGuard = 0;
    return guard;
  }

  /// Turns opened since the mage's promise was armed, and the bonus it put
  /// on the next spell.
  int armedTurns = 0;
  int armedBonus = 0;

  /// The rogue troll's day side: the next blow that lands is halved.
  bool halveNext = false;

  /// The rogue's promise: the health lost since it was made, and the bonus
  /// a kept one left for the next strike.
  int hurtSinceVow = 0;
  int wordBonusPending = 0;

  /// The hero takes [damage] (a blow, a poison): the rogue's promise
  /// counts it.
  void hurt(int damage) {
    if (damage > 0) hurtSinceVow += damage;
  }

  /// The next blow that lands on the hero: halved (spent) by the rogue
  /// troll's day side.
  bool takeHalve() {
    if (!halveNext) return false;
    halveNext = false;
    return true;
  }

  /// The rogue's kept promise: its bonus on the next strike of [dealt]
  /// (spent).
  int takeWordBonus(int dealt) {
    if (wordBonusPending <= 0 || dealt <= 0) return 0;
    final bonus = wordBonusPending;
    wordBonusPending = 0;
    return bonus;
  }

  /// The rogue's promise judged as a turn opens: true kept, false broken,
  /// null none.
  bool? _judgeRogueVow() {
    if (!vowPending) return null;
    vowPending = false;
    return hurtSinceVow <= peopleUntouchedLoss;
  }

  /// The turn the shot was readied: its own face's blow does not spend it.
  int readiedOn = -1;

  /// The readied shot waits for this turn's blow (not the face that
  /// readied it): it ignores guard and hits [peopleReadiedShot] harder.
  bool get readiedNow => readied && readiedOn != turn;

  /// The readied shot meets a blow of [dealt]: true when it rides it (spent).
  /// The face that readies it never does: the next shot, a later turn's.
  bool takeReadied(int dealt) {
    if (!readied || dealt <= 0 || readiedOn == turn) return false;
    readied = false;
    return true;
  }

  /// The voidkin's second strike, taken as the turn opens (0: none).
  int takeStrikeAgain() {
    final again = strikeAgainPending;
    strikeAgainPending = 0;
    return again;
  }

  /// The hero's people's rule.
  final PeopleRule rule;

  /// The hero's turns opened so far in this fight.
  int turn = 0;

  /// The goblin's machine (rules 40), or null: the versions of rules 39.
  GoblinMachine? machine;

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
  int get swellHitNow => rule != PeopleRule.naga
      ? 0
      : ranger
          ? peopleRangerSwellHits[swell - 1]
          : rogue
              ? 0
              : peopleSwellHits[swell - 1];

  /// The rogue's swell: every foe's next attack lowered by this (%) if
  /// the face is kept now; 0 for another.
  int get swellWeakNow =>
      rule == PeopleRule.naga && rogue ? peopleRogueSwellWeak[swell - 1] : 0;

  /// The ranger's swell holds every foe (a boss never) if kept now.
  bool get swellHoldsNow =>
      rule == PeopleRule.naga && ranger && swell >= peopleRangerSwellHold;

  /// A promise waits for the next turn, or is judged this turn.
  bool get promisePending => vowPending;
  bool get promiseArmed => vowArmed;

  /// The step the next promise kept pays (0, 1, 2), and its bonus.
  int get wordStep => min(wordStreak, peopleWordBonus.length - 1);
  int get wordBonusNext => (calling == 'warrior'
      ? peopleWarriorWordBonus
      : peopleWordBonus)[wordStep];

  /// The voidkin's blow if the face is kept now (through guard), and what
  /// it would borrow (0 at the top; the last point is never taken: see
  /// [borrow]).
  /// The ranger's is its arrow again next turn; the rogue's depends on
  /// the foe's move (peopleMemoryBlow), 0 here.
  int get debtBlowNow => rule != PeopleRule.voidkin || rogue
      ? 0
      : ranger
          ? peopleRangerDebtBlowAt(debt)
          : peopleDebtBlowAt(debt);

  /// What a won fight pays back (the ranger and the rogue 1, the cleric
  /// all of it, the others 3).
  int get debtRepaidWon => cleric
      ? debt
      : ranger || rogue
          ? peopleDebtRepaidLight
          : peopleDebtRepaid;
  int get debtBorrowNext => rule == PeopleRule.voidkin && debt < peopleDebtTop
      ? min(peopleDebtStep, peopleDebtTop - debt)
      : 0;

  /// This turn's rolls for a hero whose rolls are [rolls] otherwise: the
  /// troll's day and night; never under one.
  int rollsFor(int rolls) => rule != PeopleRule.troll
      ? rolls
      : max(
          1,
          rolls + (openedNight ? peopleTrollNightRolls : peopleTrollDayRolls),
        );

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
        // The machine's face lands the plain hit.
        PeopleRule.goblin when machine != null => '${skillId}_hit',
        PeopleRule.goblin =>
          goblinVersion == 1 ? skillId : '${skillId}_$goblinVersion',
        _ => skillId,
      };

  /// A turn opens for the hero ([lost]: they sit it out, stunned or
  /// frozen). Returns what happens now.
  PeopleTurnOpen openTurn({bool lost = false}) {
    turn++;
    machine?.openTurn();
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
    woundLeft = 0;
    // The mage's promise holds two turns, its bonus on the next spell as
    // it is armed; kept at the first spell cast ([spellCast]), broken when
    // both turns pass without one.
    if (mage && rule == PeopleRule.human) {
      var cost = 0;
      if (vowArmed) {
        if (armedTurns >= peopleMageWordTurns) {
          vowArmed = false;
          wordStreak = 0;
          spellBonusPending = max(0, spellBonusPending - armedBonus);
          armedBonus = 0;
          lastVow = const PeopleVow.broken(peopleVowBroken);
          cost = peopleVowBroken;
        } else {
          armedTurns++;
        }
      }
      if (vowPending && !vowArmed) {
        vowPending = false;
        vowArmed = true;
        armedTurns = 1;
        armedBonus = wordBonusNext;
        spellBonusPending += armedBonus;
      }
      return PeopleTurnOpen(vowCost: cost, vowWaits: lost);
    }
    // The rogue's word is judged on the health lost since it was made
    // ([peopleUntouchedLoss] or less keeps it); kept, its bonus waits for
    // the next strike.
    if (rogue && rule == PeopleRule.human) {
      final kept = _judgeRogueVow();
      switch (kept) {
        case true:
          wordBonusPending = wordBonusNext;
          wordStreak++;
          lastVow = PeopleVow.kept(wordBonusPending);
        case false:
          wordStreak = 0;
          wordBonusPending = 0;
          lastVow = const PeopleVow.broken(peopleVowBroken);
        case null:
          break;
      }
      return PeopleTurnOpen(vowCost: kept == false ? peopleVowBroken : 0);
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
    hurtSinceVow = 0;
    return true;
  }

  /// The people skill's face resolved this turn (the face's own effect is
  /// the skill's record). [roll] draws the goblin's explosion (0 to 1).
  PeopleCast cast({
    required double Function() roll,
    int foesStanding = 1,
  }) {
    switch (rule) {
      case PeopleRule.troll:
        if (rogue) {
          // By night three hits on foes at random; by day the next blow
          // taken halved.
          if (night) {
            return const PeopleCast(night: true, hits: peopleTwoFacesHits);
          }
          halveNext = true;
          return const PeopleCast();
        }
        if (ranger) {
          // The ranger's: by night a volley on every foe, by day the next
          // shot readied.
          if (night) {
            return PeopleCast(
              night: true,
              volley: peopleVolleyOn(foesStanding),
            );
          }
          readied = true;
          readiedOn = turn;
          return const PeopleCast();
        }
        // The cleric's night burns (its record), its day heals; the
        // mage's night readies the next spell.
        if (cleric) return PeopleCast(night: night);
        if (mage) {
          // Once: two nights without a spell still give +5, as the card
          // says.
          if (night) {
            spellBonusPending = max(spellBonusPending, peopleMageNightSpell);
          }
          return PeopleCast(night: night);
        }
        // The day side readies the next night strike.
        if (!night) nightPrep = peopleTrollNightPrep;
        return PeopleCast(night: night);
      case PeopleRule.goblin:
        // The machine's parts join as the turn's face is kept (the fights).
        if (machine != null) return const PeopleCast();
        final version = goblinVersion;
        // The count stays in 0..2: back to the first version after the
        // third, exploded or not.
        goblinUses = (goblinUses + 1) % peopleGoblinVersions;
        final explodes = version == peopleGoblinVersions &&
            roll() < peopleGoblinExplodeChance;
        return PeopleCast(
          version: version,
          explosion: explodes && !cleric ? peopleGoblinExplosion : 0,
          poison: rogue ? peopleStinkPoison[version - 1] : 0,
          healBurst: explodes && cleric ? peopleClericBurst : 0,
          inkLoss: explodes && mage ? peopleMageBurstInk : 0,
        );
      case PeopleRule.naga:
        // The swell breaks and falls back to 1: the warrior's on the
        // face's foe, the ranger's roots every foe, the rogue's lowers every
        // foe's next attack (the fights play the level).
        final level = swell;
        swell = 1;
        return PeopleCast(
            swellHit: ranger || rogue || cleric || mage
                ? 0
                : peopleSwellHits[level - 1],
            swellLevel: level);
      case PeopleRule.human:
        // The promise was made as the face showed (makePromise).
        return const PeopleCast();
      case PeopleRule.voidkin:
        // The ranger's arrow strikes again as the next turn opens, by the
        // debt; the rogue sends the foe's blow back (the fight works it
        // out: peopleMemoryBlow); the warrior's blow lands now.
        if (ranger) {
          strikeAgainPending = peopleRangerDebtBlowAt(debt);
          return const PeopleCast(debtBorrow: true);
        }
        if (rogue) return const PeopleCast(debtBorrow: true);
        final step = min(debt, peopleDebtTop) ~/ peopleDebtStep;
        if (cleric) {
          return PeopleCast(
              debtBorrow: true, woundCap: peopleClericWoundCaps[step]);
        }
        if (mage) {
          spellDiscountPending = peopleMageDebtDiscounts[step];
          return const PeopleCast(debtBorrow: true);
        }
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

  /// A fight won: the debt pays [debtRepaidWon] back. Returns what is
  /// paid back (the health to give, up to the hero's maximum: what the
  /// maximum cuts off is lost, the debt is paid all the same).
  int repayWon() {
    if (rule != PeopleRule.voidkin || debt <= 0) return 0;
    final back = min(debt, debtRepaidWon);
    debt -= back;
    return back;
  }

  /// A spell the hero cast (the app's and the simulator's): the mage's
  /// next-spell bonus and discount spent, the mage's armed promise kept
  /// (its bonus rode this spell), the cleric's armed promise noted (a spell
  /// keeps it). The mage's promise kept now, or null.
  PeopleVow? spellCast() {
    if (cleric && vowArmed) castWhileArmed = true;
    if (!mage) return null;
    PeopleVow? kept;
    if (vowArmed && rule == PeopleRule.human) {
      vowArmed = false;
      wordStreak++;
      kept = lastVow = PeopleVow.kept(armedBonus);
      armedBonus = 0;
    }
    spellBonusPending = 0;
    spellDiscountPending = 0;
    return kept;
  }

  /// The armed promise meets the face this turn plays: [strikes] (it deals
  /// damage) keeps it, [targetGone] (every foe it could strike fell) keeps
  /// it too. Kept, the streak's bonus and the streak grows; broken, its
  /// price and the streak starts over. Null with no promise armed.
  ///
  /// The ranger's promise names one foe: [onTarget] (the blow struck it)
  /// keeps it.
  PeopleVow? judgeVow({
    required bool strikes,
    bool targetGone = false,
    bool onTarget = true,
    bool guards = false,
    bool heals = false,
  }) {
    if (!vowArmed || mage) return null;
    vowArmed = false;
    vowTarget = null;
    // The cleric's is kept by a guard, a heal or a spell cast.
    final keeps = cleric
        ? guards || heals || castWhileArmed
        : (strikes && onTarget) || targetGone;
    castWhileArmed = false;
    if (keeps) {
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
  const PeopleTurnOpen({this.vowWaits = false, this.vowCost = 0});

  /// The rogue's promise broken as the turn opens: its price.
  final int vowCost;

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
    this.debtBorrow = false,
    this.volley = 0,
    this.hits = 0,
    this.poison = 0,
    this.healBurst = 0,
    this.inkLoss = 0,
    this.woundCap = 0,
  });

  /// The cleric goblin's burst (heals everyone, foes too), the
  /// mage goblin's ink lost, the cleric voidkin's shared wound's cap.
  final int healBurst;
  final int inkLoss;
  final int woundCap;

  /// The rogue troll's hits at random; the rogue goblin's poison on every
  /// foe.
  final int hits;
  final int poison;

  /// The ranger troll's volley: each foe's hit (0: none).
  final int volley;

  /// The troll's side.
  final bool night;

  /// The goblin's version played (1 to 3), and its explosion (0: none).
  final int version;
  final int explosion;

  /// The naga's swell breaking now: its hit and the level it broke at (0:
  /// none).
  final int swellHit;
  final int swellLevel;

  /// The voidkin's blow through guard now (0: none), and the face's
  /// borrowing (the ranger's and the rogue's, whose blows come apart).
  final int debtBlow;
  final bool debtBorrow;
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
/// What the hero's face as it shows now adds beside its blow, as the
/// fight's preview counts it (rules 39): its heal, its guard and its ink
/// (the face's own and the people rule's: the cleric's heals and kept
/// promise, the mage's ink), what the hero pays himself (a debt borrowed, a
/// promise broken).
typedef PeopleHeroPreview = ({int heal, int guard, int ink, int selfCost});

class PeopleFightApi {
  const PeopleFightApi({
    required this.state,
    required this.changes,
    required this.rollsNow,
    required this.rollsNext,
    required this.goblinNextFigure,
    required this.targetKey,
    required this.swellExtra,
    this.heroPreview = _noHeroPreview,
    this.canFire = _never,
    this.fire = _nothing,
    this.canBuyPart = _never,
    this.buyPart = _nothing,
  });

  static bool _never() => false;
  static void _nothing() {}

  static PeopleHeroPreview? _noHeroPreview() => null;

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

  /// The hero's face now, as the preview counts it; null before a throw.
  /// The mage's next spell: [PeopleFight.spellBonusPending] on its figure,
  /// [PeopleFight.spellDiscountPending] off its cost (the spell buttons
  /// count both already).
  final PeopleHeroPreview? Function() heroPreview;

  /// The goblin's machine (rules 40, [PeopleFight.machine]): whether the
  /// hero may fire now (their turn, no roll moving, a part at least, not
  /// fired yet), and firing: the whole shot.
  final bool Function() canFire;
  final void Function() fire;

  /// Spare Parts (the clans' card, GoblinMachine.kit): whether the hero may
  /// buy a part now for [goblinPartPrice] coins (once a fight), and buying.
  final bool Function() canBuyPart;
  final void Function() buyPart;
}

/// Set by the fight screen while a fight with a people skill is open.
PeopleFightApi? peopleFightApi;

/// The goblin's hammer's uses as the last fight left them (the fight
/// screen writes it, the climb keeps it: TowerRun.goblinUses); null with
/// no goblin fight since it was taken.
int? peopleGoblinUsesLeft;

/// The goblin's machine's parts as the last fight left them (rules 40; the
/// fight screen writes it, the climb keeps it: TowerRun.goblinParts); null
/// with no machine since it was taken.
int? goblinPartsLeft;

/// The coins the last fight's spare part cost; 0 with none.
int goblinCoinsSpent = 0;

/// [goblinCoinsSpent], taken (it is cleared).
int takeGoblinSpent() {
  final spent = goblinCoinsSpent;
  goblinCoinsSpent = 0;
  return spent;
}

/// [goblinPartsLeft], taken (it is cleared).
int? takeGoblinParts() {
  final left = goblinPartsLeft;
  goblinPartsLeft = null;
  return left;
}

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
