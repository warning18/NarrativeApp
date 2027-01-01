// What the fight page shows of the hero's people (2.10.565, the user's yes of
// 31 December 2026): the troll's day or night, the goblin's next version, the
// naga's swell, the human's promise, the voidkin's debt (2.10.566).
//
// The page only reads this. Core fills it from the fight's own state (its
// names may replace these: the view is UX's reading of Core's rules sheet,
// docs/proposals/peoples-skills-check.md), read from Core's PeopleFight
// (people_core.dart): nothing without a climb that plays the peoples'
// skills (Core's switch, towerPeopleSkillsLive).
import 'package:flutter/foundation.dart';

import '../../combat/people_core.dart' show PeopleSwellExtra;

/// What the fight shows of the hero's people this turn. A field left null
/// (or 0) is not this hero's people.
@immutable
class HeritageView {
  const HeritageView({
    this.trollNight,
    this.trollRollsNow = 0,
    this.trollRollsNext = 0,
    this.trollNightNext,
    this.trollSkyBonus = 0,
    this.trollTurnsLeft = 0,
    this.trollCovered = false,
    this.goblinNextVersion,
    this.goblinNextValue = 0,
    this.swell,
    this.swellHit = 0,
    this.swellExtra = PeopleSwellExtra.none,
    this.wordStreak,
    this.promiseInForce = false,
    this.promiseArmed = false,
    this.promiseArmedTurns = 0,
    this.promiseKept,
    this.promiseBonus = 0,
    this.promiseCost = 0,
    this.wordBonusNext = 0,
    this.promiseTargetKey,
    this.promiseHurt,
    this.promiseHurtCap = 5,
    this.debt = 0,
    this.debtBlow = 0,
    this.debtBack = 0,
    this.debtRepay = 3,
    this.woundLeft = 0,
    this.woundTarget = -1,
  });

  /// A troll: this turn is night (fewer rolls), else day.
  final bool? trollNight;
  final int trollRollsNow, trollRollsNext;

  /// Next turn's sky (Core's nightNext); null: the other one.
  final bool? trollNightNext;

  /// What the sky changes now (the user's rules of 31 December): by day the
  /// guards block this much more, by night the strikes hit this much harder
  /// (0: the older alternating rule, read as "next turn").
  final int trollSkyBonus;

  /// The turns before the sky turns by itself (0: not shown).
  final int trollTurnsLeft;

  /// A card covers the troll's face: the sky turns as each turn opens.
  final bool trollCovered;

  /// A goblin: the version its skill plays next time (1, 2 or 3; 3 may
  /// explode), and that version's figure.
  final int? goblinNextVersion;
  final int goblinNextValue;

  /// A naga: the swell's level (1 to 4), its hit if the face is kept now,
  /// and the sky's small extra on it (the user's yes of 1 January 2027).
  final int? swell;
  final int swellHit;
  final PeopleSwellExtra swellExtra;

  /// A human: the promises kept in a row (null: not a human), a promise in
  /// force (made, to keep next turn), the turn's verdict (kept, broken, or
  /// null) with its bonus or its price, and the next keeping's bonus.
  final int? wordStreak;
  final bool promiseInForce;

  /// The promise is to be kept this turn (made last turn); the mage's
  /// holds two turns, [promiseArmedTurns] of them opened (1 or 2).
  final bool promiseArmed;
  final int promiseArmedTurns;
  final bool? promiseKept;
  final int promiseBonus, promiseCost, wordBonusNext;

  /// The ranger's promise: the enemy it named ("It will be you").
  final String? promiseTargetKey;

  /// The rogue's promise: the health lost so far this turn against the
  /// most it allows ("No one will touch me").
  final int? promiseHurt;
  final int promiseHurtCap;

  /// A voidkin: the health borrowed (0 to 9), the blow it gives now, and
  /// what a won fight just paid back (shown as the fight ends).
  final int debt, debtBlow, debtBack;

  /// What a won fight pays back (3 for the warrior, 1 for the ranger and
  /// the rogue).
  final int debtRepay;

  /// The cleric voidkin's shared wound: what the marked enemy (its index in
  /// the fight's enemies, -1 for none) may still lose of what the hero loses.
  final int woundLeft, woundTarget;
}

/// Pictures and tests only: the view the page reads while Core's half is not
/// in. Never set in the app.
HeritageView? heritageViewForTests;
