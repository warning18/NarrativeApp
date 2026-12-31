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
// - Naga (the elves'): nature answers as the next turn opens, with the
//   sky's own extra.
// - Human: a vow for the next turn. Kept, a bonus; broken, 2 health. A turn
//   lost to a stun does not count (the vow waits), and a vow whose target
//   fell is kept.
// - Voidkin: the skill costs 3 health, given back if a foe falls before the
//   next turn.
//
// This file holds the rules and the numbers; the app's fight
// (fight_screen.dart) and the simulator (sim_fight_party_turn.dart) call
// it, so both play the same. Only a climb begun with the peoples' rules
// (TowerRun.peopleSkills, rules 39) and only a calling whose five skills
// exist ([peopleSkillIds]) has the new face; the others keep their
// people's technique.
import 'dart:math';

import 'package:flutter/foundation.dart' show Listenable, visibleForTesting;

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
  // The ranger's (the manager's answers of 31 December 2026), behind
  // [peopleRangerLive].
  'ranger': {
    'orc': 'ranger_troll_volley',
    'dwarf': 'ranger_goblin_arrows',
    'elf': 'ranger_naga_roots',
    'human': 'ranger_human_mark',
    'voidkin': 'ranger_voidkin_shot',
  },
  // The rogue's (the manager's reading of the approved page, 31 December
  // 2026), behind [peopleRogueLive].
  'rogue': {
    'orc': 'rogue_troll_faces',
    'dwarf': 'rogue_goblin_stink',
    'elf': 'rogue_naga_quicksand',
    'human': 'rogue_human_untouched',
    'voidkin': 'rogue_voidkin_memory',
  },
};

/// The rogue's people skills, off (a study first).
const bool peopleRogueLive = false;

@visibleForTesting
bool debugPeopleRogue = false;

bool get peopleRogueOn => peopleRogueLive || debugPeopleRogue;

/// Study: the rogue human's vow. 0, as approved: no damage before your
/// next turn; 1, judged on the next turn (play a guard then, take no
/// damage in the foes' answer); 2, as approved, the vow face guarding
/// [peopleUntouchedGuard].
@visibleForTesting
int debugRogueVowMode = 0;

/// Study: the rogue voidkin's flat blow may be the Edge strike.
bool debugRogueVoidEdge = false;

/// Study: the bot's weight of the rogue's people faces.
@visibleForTesting
double debugRogueWorth = 1.0;

/// The ranger's people skills, off until their looks are approved: the
/// warriors' may go out alone. When it turns on, a climb begun before must
/// not change: give it its own rules number then.
const bool peopleRangerLive = false;

/// The simulator's studies and the tests turn the ranger's on.
@visibleForTesting
bool debugPeopleRanger = false;

/// Whether the ranger plays its people skill.
bool get peopleRangerOn => peopleRangerLive || debugPeopleRanger;

/// The people skill on the sixth face of a hero of [raceId] and
/// [professionId], or null (that calling keeps its people's technique).
String? peopleSkillFor(String raceId, String professionId) {
  if (professionId == 'ranger' && !peopleRangerOn) return null;
  if (professionId == 'rogue' && !peopleRogueOn) return null;
  return peopleSkillIds[professionId]?[raceId];
}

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

/// The ranger's (the manager's answers of 31 December 2026):
/// - the troll's face lands the hero's plain blow on both sides (the
///   user's yes of 31 December 2026); its night side adds [peopleVolley] to
///   every foe, [peopleVolleyAlone] to a foe that stands alone; its day side
///   readies the next shot (a later turn's): it ignores guard and hits
///   [peopleReadiedShot] harder;
/// - the naga's face lands the hero's plain blow now (the same yes); the
///   roots, as the next turn opens: [peopleRootsHit] to every foe,
///   [peopleRootsAlone] to one that stands alone, the sky's extra on each;
/// - the goblin's arrows: 6 an arrow at a hero of 4 damage, 1, 2 then 4
///   arrows (6 / 12 / 24, skills.json; the same yes);
/// - the human's "It will be you": a vow on one foe; strike it next turn and the
///   blow lands a second time (a plain blow, the Called Shot's ×1.5 left
///   out); a fallen foe keeps it;
/// - the voidkin's shot strikes again as the next turn opens, the same blow
///   at the first foe standing (it never carves Aim, never a Called Shot).
const int peopleVolley = 5;
const int peopleVolleyAlone = 8;
const int peopleReadiedShot = 2;
const int peopleRootsHit = 5;
const int peopleRootsAlone = 8;

/// The rogue's (the manager's reading of the approved page):
/// - the troll's night side: [peopleTwoFacesHits] hits of [peopleTwoFacesHit]
///   on foes drawn at random, each through guard (the night's +3 once in
///   all); its day side halves the next blow that lands on the hero (once,
///   before the block);
/// - the goblin: poison set to 2 / 3 / 5 on every foe (never lowering a
///   stronger one), the shared explosion;
/// - the naga: the targeted foe's attack halved as the next turn opens, the
///   sky's extra on it;
/// - the human: a vow (see [debugRogueVowMode]); kept, the next hit counts
///   double; broken, 2 health;
/// - the voidkin: one flat blow as hard as the targeted foe's announced
///   move, [peopleMemoryMin] if it does not attack, [peopleMemoryMax] at
///   most; the one voidkin price.
const int peopleTwoFacesHits = 3;
const int peopleTwoFacesHit = 4;
const List<int> peopleStinkPoison = [2, 3, 5];
const int peopleStinkPoisonTurns = 3;
const int peopleQuicksandWeaken = 50;
const int peopleUntouchedGuard = 4;
const int peopleMemoryMin = 4;
const int peopleMemoryMax = 12;

/// The rogue voidkin's blow from the targeted foe's announced move.
int peopleMemoryBlow({required bool attacks, required int damage}) =>
    attacks ? damage.clamp(peopleMemoryMin, peopleMemoryMax) : peopleMemoryMin;

/// The ranger's volley or roots on [foesStanding] foes: each foe's hit.
int peopleVolleyOn(int foesStanding) =>
    foesStanding == 1 ? peopleVolleyAlone : peopleVolley;
int peopleRootsOn(int foesStanding) =>
    foesStanding == 1 ? peopleRootsAlone : peopleRootsHit;

/// The goblin's explosion: its odds on the third version, and what it does
/// to everyone (the hero included).
const double peopleGoblinExplodeChance = 1 / 3;
const int peopleGoblinExplosion = 3;

/// The goblin's versions before it starts over.
const int peopleGoblinVersions = 3;

/// The naga's wave: (the hero's damage + [peopleWaveMod]) ×
/// [peopleWaveMultiplier], Water, as the next turn opens (6 at 4 damage).
const int peopleWaveMod = 2;
const double peopleWaveMultiplier = 1.0;

/// The sky's extra on the wave: rain heals, fog weakens, dust strips the
/// guard, ash burns, snow chills; the guardians' storm strikes a second foe.
const int peopleWaveRainHeal = 2;
const int peopleWaveFogWeaken = 25;
const int peopleWaveAshBurn = 2;
const int peopleWaveSnowChill = 2;

/// The human vow: the bonus on the strike that keeps it, and what breaking
/// it costs.
const int peopleVowBonus = 5;
const int peopleVowBroken = 2;

/// The voidkin's price, given back if a foe falls before the next turn.
const int peopleVoidkinCost = 3;

/// What the sixth face is worth to the simulator's bot when it weighs a
/// face to keep or to set a new skill over (sim_policy.dart's
/// simFaceValue), in that function's own scale: a blow is the hero's
/// [damage] plus what a skill adds over a plain blow (simSkillScore: a hit
/// of about 3 as the base), a block 0.8 a point. The rule's true worth, so
/// the bot keeps the face only when it beats the card it would give way to.
///
/// The ranger's ([ranger]) play some rules their own way.
double peopleFaceWorth(PeopleRule rule, int damage,
    {bool ranger = false, bool rogue = false}) {
  const base = 3.0;
  double over(int mod, double mult) => (base + mod) * mult - base;
  if (rogue) {
    return debugRogueWorth *
        switch (rule) {
          // Three hits of 4 by night; a blow taken halved by day (about 3);
          // about half each.
          PeopleRule.troll =>
            (peopleTwoFacesHits * peopleTwoFacesHit * 0.8 + 3.0) / 2,
          // The poison set on every foe for a few turns, the last version's
          // explosion.
          PeopleRule.goblin => 4.0,
          // A foe's attack halved for a turn (about 3).
          PeopleRule.naga => 3.0,
          // Next turn's blow again, kept about half the time.
          PeopleRule.human => damage * 0.5 - peopleVowBroken * 0.5,
          // About 7 on a foe that attacks, half the price given back.
          PeopleRule.voidkin => 7.0 - peopleVoidkinCost / 2,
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
      // Nothing now; next turn's roots on every foe, a little less for the
      // wait.
      PeopleRule.naga => peopleRootsHit * 1.3 * 0.8,
      // Nothing now; next turn's blow again, kept about 3 times in 4.
      PeopleRule.human => damage * 0.75 - peopleVowBroken * 0.25,
      // The shot now and again next turn, about half its price given back;
      // at half its worth: the bot kept it over better faces and paid the
      // price too often (the ranger's round of 31 December 2026).
      PeopleRule.voidkin =>
        (damage + over(1, 1.0) + (damage + 1) * 0.8 - peopleVoidkinCost / 2) *
            0.5,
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
    // A blow now (the user's yes of 31 December 2026), and next turn's
    // wave, a little less for the wait.
    PeopleRule.naga =>
      damage + (damage + over(peopleWaveMod, peopleWaveMultiplier)) * 0.8,
    // Nothing now; next turn's bonus, kept about 4 times in 5.
    PeopleRule.human => peopleVowBonus * 0.8 - peopleVowBroken * 0.2,
    // The blow through the guard, about half its price given back.
    PeopleRule.voidkin => damage + over(2, 1.5) - peopleVoidkinCost / 2,
  };
}

// ---- One fight's state. ----

/// What one hero's people skill holds through a fight: the troll's turn,
/// the goblin's next version, a wave, a vow and a price waiting. The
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

  /// The ranger human's vowed foe (its key in the fight), while the vow
  /// waits.
  String? vowTarget;

  /// The ranger voidkin's shot, to strike again as the next turn opens.
  int strikeAgainPending = 0;

  bool get rogue => calling == 'rogue';

  /// The rogue troll's day side: the next blow that lands is halved.
  bool halveNext = false;

  /// The rogue naga's marked foe (its key in the fight) and the human's
  /// vow: watched (mode 1), the damage taken since it counts, the next hit
  /// doubled.
  String? markTarget;
  bool vowWatching = false;
  int hurtSinceVow = 0;
  bool doubleNext = false;

  /// The hero takes [damage] (a blow, a poison): the rogue human's vow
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

  /// The rogue human's kept vow doubles the next hit of [dealt] (spent).
  int takeDouble(int dealt) {
    if (!doubleNext || dealt <= 0) return 0;
    doubleNext = false;
    return dealt;
  }

  /// The rogue human's vow judged as a turn opens: true kept, false broken,
  /// null none.
  bool? _judgeRogueVow({required bool lost}) {
    if (debugRogueVowMode == 1) {
      if (vowWatching && !lost) {
        vowWatching = false;
        return hurtSinceVow == 0;
      }
      if (vowPending && !lost) {
        vowPending = false;
        vowWatching = true;
        hurtSinceVow = 0;
      }
      return null;
    }
    if (!vowPending) return null;
    vowPending = false;
    return hurtSinceVow == 0;
  }

  /// The turn the shot was readied: its own face's blow does not spend it.
  int readiedOn = -1;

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

  /// The goblin's uses so far in this fight.
  int goblinUses = 0;

  /// Nature's answer waits for the next turn (the naga).
  bool wavePending = false;

  /// A vow made this turn, for the next one (the human).
  bool vowPending = false;

  /// A vow judged on the face this turn plays (a stunned turn keeps it).
  bool vowArmed = false;

  /// The voidkin's price waiting to come back, and the foes standing when
  /// it was paid.
  int refundPending = 0;
  int foesWhenPaid = 0;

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
        PeopleRule.goblin =>
          goblinVersion == 1 ? skillId : '${skillId}_$goblinVersion',
        _ => skillId,
      };

  /// A turn opens for the hero ([lost]: they sit it out, stunned or
  /// frozen). Returns what happens now.
  PeopleTurnOpen openTurn({required int foesStanding, bool lost = false}) {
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
    final wave = wavePending;
    wavePending = false;
    // The price comes back if a foe fell since it was paid (in the foes'
    // turn: a poison, thorns, the fire), else it is gone.
    final refund =
        refundPending > 0 && foesStanding < foesWhenPaid ? refundPending : 0;
    refundPending = 0;
    // The rogue human's vow is judged on the damage taken.
    if (rogue && rule == PeopleRule.human) {
      final kept = _judgeRogueVow(lost: lost);
      if (kept ?? false) doubleNext = true;
      lastVow = switch (kept) {
        true => const PeopleVow.kept(0),
        false => const PeopleVow.broken(peopleVowBroken),
        null => null,
      };
      return PeopleTurnOpen(
        wave: wave,
        refund: refund,
        vowCost: kept == false ? peopleVowBroken : 0,
      );
    }
    // A vow made last turn is judged on this turn's face; a lost turn
    // keeps it for the next.
    if (vowPending) {
      vowPending = false;
      vowArmed = true;
    }
    return PeopleTurnOpen(wave: wave, refund: refund, vowWaits: lost);
  }

  /// The people skill's face resolved this turn (the face's own effect is
  /// the skill's record). [roll] draws the goblin's explosion (0 to 1).
  PeopleCast cast({
    required int foesStanding,
    required double Function() roll,
    int blow = 0,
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
          version: version,
          explosion: explodes ? peopleGoblinExplosion : 0,
          poison: rogue ? peopleStinkPoison[version - 1] : 0,
        );
      case PeopleRule.naga:
        wavePending = true;
        return const PeopleCast(wave: true);
      case PeopleRule.human:
        vowPending = true;
        if (rogue) {
          hurtSinceVow = 0;
          return PeopleCast(
            vow: true,
            guard: debugRogueVowMode == 2 ? peopleUntouchedGuard : 0,
          );
        }
        return const PeopleCast(vow: true);
      case PeopleRule.voidkin:
        refundPending = peopleVoidkinCost;
        foesWhenPaid = foesStanding;
        // The ranger's shot strikes again as the next turn opens.
        if (ranger) strikeAgainPending = blow;
        return const PeopleCast(cost: peopleVoidkinCost);
    }
  }

  /// The voidkin's price comes back now if a foe fell since it was paid
  /// (the blow killed, or a foe fell later in the turn): what to give back.
  int refundNow(int foesStanding) {
    if (refundPending <= 0 || foesStanding >= foesWhenPaid) return 0;
    final back = refundPending;
    refundPending = 0;
    return back;
  }

  /// The armed vow meets the face this turn plays: [strikes] (it deals
  /// damage) keeps it, [targetGone] (every foe it could strike fell) keeps
  /// it too. Null with no vow armed.
  ///
  /// The ranger's vow is on one foe: [onTarget] (the blow struck it) keeps
  /// it, and its bonus is the blow again, [blow] (a plain blow).
  PeopleVow? judgeVow({
    required bool strikes,
    bool targetGone = false,
    bool onTarget = true,
    int blow = 0,
  }) {
    if (!vowArmed) return null;
    vowArmed = false;
    vowTarget = null;
    if (ranger) {
      return lastVow = (strikes && onTarget) || targetGone
          ? PeopleVow.kept(strikes ? blow : 0)
          : const PeopleVow.broken(peopleVowBroken);
    }
    return lastVow = strikes || targetGone
        ? const PeopleVow.kept(peopleVowBonus)
        : const PeopleVow.broken(peopleVowBroken);
  }

  /// The vow judged this turn (kept or broken), for the sign; null once the
  /// next turn opens.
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
  const PeopleTurnOpen({
    this.wave = false,
    this.refund = 0,
    this.vowWaits = false,
    this.vowCost = 0,
  });

  /// The rogue human's vow broken as the turn opens: its price.
  final int vowCost;

  /// The naga's wave breaks now.
  final bool wave;

  /// The voidkin's price given back now.
  final int refund;

  /// The turn is lost and the vow waits.
  final bool vowWaits;
}

/// What the people skill's face does besides its record.
class PeopleCast {
  const PeopleCast({
    this.night = false,
    this.version = 0,
    this.explosion = 0,
    this.wave = false,
    this.vow = false,
    this.cost = 0,
    this.volley = 0,
    this.hits = 0,
    this.poison = 0,
    this.guard = 0,
  });

  /// The rogue troll's hits at random; the rogue goblin's poison on every
  /// foe; the rogue human's vow face guarding (a study).
  final int hits;
  final int poison;
  final int guard;

  /// The ranger troll's volley: each foe's hit (0: none).
  final int volley;

  /// The troll's side.
  final bool night;

  /// The goblin's version played (1 to 3), and its explosion (0: none).
  final int version;
  final int explosion;

  /// The naga's wave set for next turn; the human's vow made.
  final bool wave;
  final bool vow;

  /// The voidkin's price paid now.
  final int cost;
}

/// A vow judged.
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

/// The naga's wave at a hero of [damage]: its blow before the foe's
/// defences.
int peopleWaveDamage(int damage) =>
    ((damage + peopleWaveMod) * peopleWaveMultiplier).round();

/// The sky's extra on the wave.
enum PeopleWaveExtra {
  none,
  rainHeal,
  fogWeaken,
  dustStrip,
  ashBurn,
  snowChill,
}

/// The wave's extra under [sky] (none in a clear or cloudy sky, or none at
/// all); [storm]: the guardians' storm, which also strikes a second foe.
PeopleWaveExtra peopleWaveExtraOf(WeatherKind? sky) => switch (sky) {
      WeatherKind.rain => PeopleWaveExtra.rainHeal,
      WeatherKind.fog => PeopleWaveExtra.fogWeaken,
      WeatherKind.dust => PeopleWaveExtra.dustStrip,
      WeatherKind.ash => PeopleWaveExtra.ashBurn,
      WeatherKind.snow => PeopleWaveExtra.snowChill,
      _ => PeopleWaveExtra.none,
    };

/// The open fight's people skill, for the screens (read only): its state
/// (PeopleFight: day or night, the goblin's next version, a vow, a wave or
/// a price waiting) and a tick each time it changes. Null with no fight
/// open or no people skill on the hero's die.
class PeopleFightApi {
  const PeopleFightApi({
    required this.state,
    required this.changes,
    required this.rollsNow,
    required this.rollsNext,
    required this.goblinNextFigure,
    required this.waveFigure,
    required this.waveTargetKey,
    required this.waveTargetKeys,
    required this.waveExtra,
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

  /// The naga's wave: its blow at the hero's damage now (before the foe's
  /// defences), the foe it will strike (its key in the fight; null with
  /// none standing), and the sky's extra on it.
  final int Function() waveFigure;
  final String? Function() waveTargetKey;

  /// Every foe the wave will strike: [waveTargetKey]'s, and a second one
  /// under the guardians' storm.
  final List<String> Function() waveTargetKeys;
  final PeopleWaveExtra Function() waveExtra;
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
