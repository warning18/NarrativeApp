// What the fight page shows of the hero's people (2.10.565, the user's yes of
// 31 December 2026): the troll's day or night, the goblin's next version, the
// naga's coming wave, the human's vow, the voidkin's lent health.
//
// The page only reads this. Core fills it from the fight's own state (its
// names may replace these: the view is UX's reading of Core's rules sheet,
// docs/proposals/peoples-skills-check.md), read from Core's PeopleFight
// (people_core.dart): nothing without a climb that plays the peoples'
// skills (Core's switch, towerPeopleSkillsLive).
import 'package:flutter/foundation.dart';

import '../../combat/people_core.dart' show PeopleWaveExtra;

/// The vow of a human, the turn it is made, then the turn it resolves.
enum HeritageVow { made, kept, broken }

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
    this.nagaTargetKey,
    this.nagaTargetKeys = const [],
    this.nagaEveryFoe = false,
    this.nagaNextValue = 0,
    this.nagaRainHeal = 0,
    this.nagaExtra = PeopleWaveExtra.none,
    this.vow,
    this.vowBonus = 0,
    this.vowPrice = 0,
    this.voidkinLent = 0,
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

  /// A naga: the foe its wave hits next turn ([nagaEveryFoe]: all of them),
  /// the wave's figure, and what the rain heals the hero as it lands.
  final String? nagaTargetKey;

  /// Every foe the wave strikes (the guardians' storm adds a second).
  final List<String> nagaTargetKeys;
  final bool nagaEveryFoe;
  final int nagaNextValue, nagaRainHeal;

  /// The sky's extra on the wave (Core's PeopleWaveExtra).
  final PeopleWaveExtra nagaExtra;

  /// A human: the vow made, then kept or broken (only the turn it resolves),
  /// with its bonus and its price in health.
  final HeritageVow? vow;
  final int vowBonus, vowPrice;

  /// A voidkin: the health spent that comes back if a foe falls before the
  /// hero's next turn.
  final int voidkinLent;

  /// Whether the wave strikes the foe [key].
  bool nagaHits(String key) =>
      nagaEveryFoe || nagaTargetKey == key || nagaTargetKeys.contains(key);

  bool get naga =>
      nagaNextValue > 0 &&
      (nagaTargetKey != null || nagaTargetKeys.isNotEmpty || nagaEveryFoe);
}

/// Pictures and tests only: the view the page reads while Core's half is not
/// in. Never set in the app.
HeritageView? heritageViewForTests;
