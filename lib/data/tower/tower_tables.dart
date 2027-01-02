// The Tower's own numbers (v1.845, docs/proposals/tower-mechanics.md): the
// floor budget, the bosses and wardens, the enemy pool's exclusions, the
// reward weights and rarities, the marks and the unlocks. The main game's
// numbers are not read here and none of these is read by it.

import 'tower_floor9_stall.dart' show towerFloor9Stall;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'dart:math' show pow;

/// The share of max health the hero gets back after each floor won, on top
/// of what its levels add. The Tower curve review (fix #5): .15 (was .30),
/// so a hard fight still shows a few floors on (health entering floors 21
/// to 29 about 3/4 of max, was 0.9).
const double towerRecoveryShare = .15;

/// The healing potions the hero carries into each fight (refilled every
/// floor): the fight's Potion button, at the story's own heal.
const int towerFlask = 1;

/// The Tower's foes for each profession, on top of the floor's extra
/// (v1.848, the user's call on QA's #834): alone, the mage was the weakest
/// by far (the top won 1 run in 100) and the cleric, healing itself, the
/// strongest (half the runs with every unlock). v1.860 (the spoils and
/// the boons, fewer skills and dice than the cards gave): the ranger, who
/// leans on them most, at .88 (else 1 run in 25 won the top with every
/// unlock); the rogue, whom the spoils' gear lifts most, at 1.04. The
/// Tower curve review (fix #5), with the harder curve: the mage .72 (was
/// .65: it kept its apprentice die and led), the warrior .90, the rogue .98
/// (the three about even with no unlocks).
const Map<String, double> towerProfessionScale = {
  'mage': .72,
  'cleric': 1.28,
  'ranger': .88,
  'warrior': .90,
  'rogue': .98,
};

/// The Tower's foes for a profession on the warden and boss floors (5,
/// 10, 15, 20, 25, 30), in place of its [towerProfessionScale] there
/// (docs/simulation/tower-cleric-retune.md). The cleric's 1.28 was set
/// when it healed itself through every fight (v1.848); it still wins the
/// ordinary floors as well as the others, but a warden's or boss's long
/// fight at 1.28 outlasted its heals: 43% of the clerics reaching floor 30
/// lost there (10 to 24% for the others) and its top with every unlock was
/// 13.3% (24.0 to 28.9% for the others). At 1.08 on those floors, 23.8%
/// (seeds 1 to 2000; 22.8% over 4,000 seeds, the mage 23.1%).
const Map<String, double> towerProfessionPeakScale = {
  'cleric': 1.08,
};

/// The rules a new climb plays (TowerRun.rules, docs/simulation/
/// tower-levelup-loot.md): 1, the stat picks, the spoils chest, the boon
/// floors and the clans' tables (every climb saved before the field); 2,
/// Tower XP and the Level Up card table, the stat nudges, the loot table;
/// 3, rules 2's systems with the survival curve (docs/simulation/
/// tower-difficulty-survival.md: slower levels, harder foes from floor 1,
/// more health an unlock); 4, rules 3 with the round-2 package
/// (docs/simulation/tower-round2-proposals.md: the gamble card, the perks
/// redesigned, the stat-pick card, the foes 3% more from floor 11). A climb
/// keeps the rules it began with.
///
/// 5, rules 4 with early floors that threaten (docs/simulation/
/// tower-early-floors.md: on floors 1 to 3 the foes strike first, their
/// damage grows with the unlocks' health, a little less health on them and
/// more health back after those floors).
///
/// Set to 4 with UX's rules-4 screens (the gamble card, the stat choice,
/// the pedlar's button), v2.10.37: a new climb plays rules 4. Set to 5 with
/// the early floors (the user's call: "the first fights are too easy"; the
/// app's ambush and fight already exist, no new screen).
///
/// 6, rules 5 with the retune of QA's sweep ([towerRetuneRules],
/// docs/proposals/tower-plan-rules6.md "Now", N1 to N6, the user's yes):
/// the peoples' health per unlock, the wall of floor 4 and the mage's and
/// rogue's first floors, the callings' peaks, the Heat ladder, a spell (no
/// die) in the Level Up table's third place, marks ×1.25. Numbers only, no
/// new screen: a new climb plays rules 6.
///
/// 7, rules 6 with the balance knobs of docs/proposals/
/// tower-clan-pouches.md ([towerKnobRules]: K1 the survival curve of
/// floors 6 to 10, K2 the floor-10 boss for the rogue and the ranger, K3
/// the elf's first floors; K4 and K5 the bot's), and the clan pouches on
/// the Level Up and the loot (tower_pouch.dart) behind their own switch,
/// towerPouchLive (on since v2.10.82).
///
/// 8, rules 7 with a Heat ladder whose Embers and Flame bite
/// ([towerHeatRules]: Embers' foe factor and Flame's Elites; the user's
/// call).
///
/// 9, rules 8 with a Heat ladder whose every step costs about two points of
/// top or more ([towerHeatRules9]: Embers and Flame eased, Pyre's foes as
/// rules 6's, Ash's harder). A new climb plays rules 9.
///
/// 10, rules 9 with three parts of the roguelike round, each behind its own
/// switch (tower_rare_cards.dart: the four rare rule cards, the fuse card,
/// the filler cut), all off: a climb begun on rules 10 saves which were on
/// (TowerRun.rareCards, fuseCards, fillerCut) and with none on plays as
/// rules 9. Not live: the flip sets this to 10 with the switches the user
/// turns on.
///
/// 11, rules 10 with the calling pass ([towerCallingRules], docs/proposals/
/// tower-callings.md): the callings' tops within 2 points, a merchant before
/// the floor-20 boss, the weak gift branches' max health. A new climb plays
/// rules 11; with rules 10's switches off it plays as rules 9 with the
/// calling pass.
///
/// 12, rules 11 with the doors (tower_doors.dart, docs/proposals/
/// tower-doors.md) behind their own switch, towerDoorsLive, off: a climb
/// begun on rules 12 saves whether it plays them (TowerRun.doorsOn) and
/// without them plays as rules 11. Live: a new climb plays rules 12, the
/// doors on.
///
/// 13, the floors' weather (tower_weather.dart, docs/proposals/
/// tower-weather.md): the floor's sky plays in its fight as the day's does
/// in the story (WeatherEffects and the weather's field anomalies), behind
/// its own switch, towerWeatherOn (on): a climb begun on rules 13
/// saves whether it was on (TowerRun.weather) and without it plays as
/// rules 12. Live: a new climb plays rules 13, the doors and the weather.
///
/// 14, the late walls (tower_doors.dart's towerLateWallScale): each
/// calling's deadliest late floor eased, the floors before it harder. A
/// climb begun on rules 13 keeps its numbers. Live: a new climb plays rules
/// 14.
///
/// 16, Heat à la carte (tower_heat_carte.dart): a new climb may pick 2 or
/// 3 Heat rules instead of a ladder level (towerCarteRules); a climb begun
/// before keeps its ladder.
///
/// 17, the loot every 3 floors (towerLootEveryRules, the user's "too
/// much loot: fewer, richer"): one loot table every [towerLootEvery]
/// floors, [towerLootEveryTiers] chest tiers richer, the foes retuned. A
/// climb begun on rules 16 keeps its loot on every floor. Live: a new climb
/// plays rules 17 (16 is the switch back).
///
/// 18, the weather in spells (towerWeatherSpellRules, tower_weather.dart,
/// the user's "make weather an occurrence, like events"): clear is the usual
/// sky, a spell of weather lasts 2 or 3 floors, each climb sees one or two
/// kinds a band, and the storms of floors 5, 10, 15 and 20 come only inside
/// a spell. A climb begun on rules 17 keeps its floor-by-floor sky. Live: a
/// new climb plays rules 18 (17 is the switch back).
///
/// 19, the Hooded Stranger (towerStrangerRules, tower_stranger.dart, the
/// user's yes of 9 December 2026): a merchant met by chance (never a fixed
/// shop's) is his half the time, about one climb in two; his stall sells a
/// rare rule card, sealed gear, a weather charm, a map scrap and the blood
/// price instead of the trader's goods. A climb begun on rules 18 keeps the
/// trader at every stall. Live: a new climb plays rules 19 (18 is the switch
/// back).
///
/// 20, the Markets' keepers (towerMarketKeeperRules, tower_events.dart, the
/// user's "1 merchant, max 2"): a Market keeps the trader alone, the trader
/// and the smith only at the floor-20 shop. A climb begun on rules 19 keeps
/// the smith at the late Market doors. Live: a new climb plays rules 20 (19
/// is the switch back).
///
/// 21, a harder Tower (towerUpperFoeRules, tower_floors.dart, the user's
/// "way too easy, a careful player wins sometimes, not always"): the foes
/// strike 8 % harder from floor 11 and have 8 % more health from floor 21.
/// A climb begun on rules 20 keeps the foes as they were. Live: a new climb
/// plays rules 21 (20 is the switch back).
///
/// 22, quieter first floors and rivals with a reason (towerQuietEarlyRules,
/// tower_grudges.dart, the user's calls of 12 December 2026): no ambush on
/// floors 1 to 3 (the early floors' forced ambush gone, none rolled there);
/// a rival only from floor 4 and only for a reason (a clan antagonised this
/// climb or the last, or the same foe slain towerHunterKills times across
/// climbs); the merchant by the fire more often (towerR22MerchantShare). A
/// climb begun on rules 21 keeps its ambushes, rivals and merchants. Live: a
/// new climb plays rules 22 (21 is the switch back).
///
/// 23, three rare merchants (towerRareMerchantRules,
/// tower_rare_merchants.dart, the user's "3 other merchants like the hooded
/// one... rare to encounter but will provide special items"): a chance
/// merchant at the bonfire is now and then the skill, dice or relic seller,
/// each in his floor band, out of the Stranger's half. A climb begun on
/// rules 22 keeps the Stranger's half whole. Live: a new climb plays rules
/// 23 (22 is the switch back).
///
/// 24, the Kindler's spells (towerKindlerSpellRules, v2.10.427, the user's
/// go, v2.10.443): a spell the Kindler casts feeds the Watchfire (kindler_core.dart's
/// kindlerSpellKindle), and the Kindler's foes are scaled by
/// towerR24ProfessionScale instead of rules 11's. A climb begun on rules 23
/// keeps its Kindler. Live: a new climb plays rules 24 (23 is the switch
/// back).
///
/// 25, one floor to replay (towerReplayOneRules, the user's go of 24
/// December 2026: players met it four times out of five and called it the
/// worst waste): a failed skill test sends the hero back ONE floor, the one
/// it failed on, whatever the fall drawn (1 to towerSetbackMaxFall before).
/// A climb begun on rules 24 keeps its fall. Live: a new climb plays rules
/// 25 (24 is the switch back).
///
/// 26, the giants (towerGiantWardensRules, the user's go of 24 December
/// 2026): floors 15 and 25's guardian is the floor's giant
/// ([towerGiantWardens]) in place of the drawn warden, with the strength of
/// the pool's average warden. A climb begun on rules 25 keeps its warden.
/// Live: a new climb plays rules 26 (25 is the switch back).
///
/// 27, no spell for the Carver (towerCarverNoSpellsRules, the user's go of
/// 24 December 2026, #1854): the Carver, whose Fury row stands where the
/// Spells button is, is dealt no spell card and knows none. A climb begun
/// on rules 26 keeps its deal. Live: a new climb plays rules 27 (26 is the
/// switch back).
///
/// 28, the one Empty Face (towerEmptyFaceRules, the user's go of 24
/// December 2026): the start die has one Empty Face (the starter die's
/// second Strike, the apprentice die's Arcane Jab), a new skill goes there
/// first, the people's technique stays; each calling's foes past floor 5
/// scaled (towerEmptyFaceLateScale). A climb begun on rules 27 keeps its
/// die. Live: a new climb plays rules 28 (27 is the switch back).
///
/// 29, the weather in stretches (towerStretchWeatherRules, the user's go of
/// 24 December 2026): one sky per five floors, told ahead, each with one good
/// and one bad thing (weather_effects.dart's towerSkyPairs), and the fight's
/// condition told before it (tower_condition.dart). A climb begun on rules 28
/// keeps its skies; the Descent keeps today's. Live: a new climb plays rules
/// 29 (28 is the switch back).
///
/// 30, the Descent's correction (towerDescentRetuneRules, the user's go of
/// 25 December 2026): rules 28's Descent scales were measured with a bot
/// that kept the Empty Face; measured again with the bot rerolling it, the
/// warrior's depths ×0.99 and the cleric's ×1.065
/// (towerEmptyFaceDescentScale30). A descent begun before keeps 0.97 and
/// 1.05 (TowerRun.descentRetune); the Tower plays as on rules 29. Live: a
/// new climb plays rules 30 (29 is the switch back).
///
/// 31, a sky foretold (towerForetoldSkyRules, issue #1917): an ordinary
/// floor rolls no field anomaly of its own any more; only the sky the box
/// tells and the guardians' storm. The player sees every weather coming.
/// Balance-neutral (an anomaly fell on either side): every calling within
/// half a point of rules 30. A climb begun before keeps its surprises; a
/// descent begun since has none (TowerRun.descentForetold). Live: a new
/// climb plays rules 31 (30 is the switch back).
///
/// 32, the Descent's update (towerDescentUpdateRules; the user's go,
/// docs/simulation/descent-study-dec26.md): a descent begun on rules 32 or
/// later (TowerRun.descentUpdate) pays its guardians' marks, mastery,
/// favour, tally and perks at its own guardians (6, 12, 18, 24, #1810),
/// meets harder last guardians and a softer depth 19 (#1859), plays its own
/// jungle sky (#1831), tells every Elite on its map (#1860), and meets
/// towerEmptyFaceDescentScale32. The Tower plays as on rules 31. Live: a
/// new climb plays rules 32 (31 is the switch back).
///
/// 33, the Tower's Elite told (QA's floor 2, seed 681102426; the manager's
/// ask): a climb begun on rules 33 or later (TowerRun.eliteTold) settles
/// each floor's Elite before the fight, on the same [eliteChance] drawn from
/// the floor's own stream (towerEliteToldFloorOf), so the banner can say
/// "Elite"; the fight draws none of its own, and the win pays as an Elite's
/// its coins and loot, its XP an ordinary floor's (the user's (b); paid in
/// full it cost half a point a calling). And every rank of a skill gains at
/// least one on its main number (TowerRun.rankFloor, combat_engine.dart's
/// applySkillTier): Channel and Prayer a mana a rank, no strike (r1).
/// Balance-neutral (docs/simulation/elite-told.md). Live: a new climb plays
/// rules 33 (32 is the switch back).
///
/// 34, the stun rule (#1842; the user's yes, tower_stun_rule.dart): on a
/// climb or a descent begun on rules 34 or later (TowerRun.stunRule) a round
/// lost to a stun or a freeze is never followed by another, and from floor
/// or depth 6 on the foes have 1 to 3% more health, by calling, so that wins
/// stay where they were.
///
/// 35, the Descent's Treasure (towerTreasureRules, the user's yes of 27
/// December 2026): a descent begun on rules 35 or later finds a step up for
/// the slot it wears least in a Treasure from depth 7, its foes ×1.035 from
/// there; a Tower climb plays as on 34.
///
/// 36, the encounter memory (towerMemoryRules, the user's yes of 28
/// December 2026; tower_memory.dart): the merchant's keeper (the Stranger
/// and the three rare merchants), the merchant or the bargain, the fork's
/// doors and the Descent's events weigh more the longer the player has not
/// met them; how many are met never changes.
///
/// 37, a quiet start (towerClearStartRules, the user's feedback of 28
/// December 2026, "Rain appear too early, first fight should be
/// standard"): the first stretch of sky is clear (floors 1 to 5; a
/// descent's depths 1 to 6, TowerRun.clearStart), so the first fight is a
/// plain one in clear weather; the later stretches and the forecast as
/// before.
///
/// 38, the oaths' second version (towerOathTermsRules, the user's yes of 29
/// December 2026; tower_oaths.dart): each oath a gain and a cost in the
/// fight, growing at the guardians of floors 15 and 25 (a descent's depths
/// 12 and 18); no half-price stall or free parley any more. Live: a new
/// climb plays rules 38 (37 is the switch back).
///
/// 39, the peoples' skills (towerPeopleSkillsRules, the user's go of 31
/// December 2026; people_core.dart): the starting die's sixth face is a
/// skill of the hero's people and calling (the warrior's five first), each
/// people playing by one rule, and the orcs, dwarves and elves are the
/// Tower's Trolls, Goblins and Nagas. Live since 2.10.565
/// ([towerPeopleSkillsLive]).
///
/// 40, the goblin's machine (towerGoblinMachineRules, goblin_machine.dart):
/// every face a goblin keeps adds parts to a weapon they fire when they
/// choose, every part a bigger risk of a backfire. Live since 2.10.570
/// ([towerGoblinMachineLive]); a climb begun on 39 keeps the old goblins.
const int towerRulesLive = towerGoblinMachineLive
    ? 40
    : towerPeopleSkillsLive
        ? 39
        : 38;

/// The switch of rules 39 (the peoples' skills and names): on since
/// 2.10.565 (the looks approved).
const bool towerPeopleSkillsLive = true;

/// The first rules of the peoples' skills (TowerRun.peopleSkills).
const int towerPeopleSkillsRules = 39;

/// The switch of rules 40 (the goblin's machine, goblin_machine.dart): on
/// since 2.10.570 (the user's yes of 2 January 2027).
const bool towerGoblinMachineLive = true;

/// The first rules of the goblin's machine (TowerRun.goblinMachine).
const int towerGoblinMachineRules = 40;

/// The Empty Face's own "skill": no skill of that id, so it fizzles while
/// nothing is set on it; it is no signature face, so a learned skill may
/// be set on it (dice_faces.dart's isTowerEmptyFace).
const String towerBlankSkillId = 'tower_blank';

/// The Empty Face (rules 28): an open Skill face, nothing set, worth 0.
const Map<String, Object> towerEmptyFace = {
  'faceName': 'Empty Face',
  'type': 'Skill',
  'linkedSkillID': towerBlankSkillId,
  'value': 0,
  'weight': 1.0,
};

/// The first rules of the one Empty Face (TowerRun.emptyFace).
const int towerEmptyFaceRules = 28;

/// Rules 28: each calling's foes past floor 5 (Tower floors, Descent
/// depths), health in full and blows about half as much (the curve), so no
/// calling runs away with the Empty Face (the user's targets, 24 December
/// 2026: warrior ~25, rogue ~28, ranger ~24, mage ~23, cleric ~20 % wins,
/// every unlock, Heat 0). The ranger plays today's foes.
const Map<String, double> towerEmptyFaceLateScale = {
  'warrior': 1.045,
  'rogue': 1.015,
  'cleric': 1.05,
  'mage': 1.10,
};

/// Rules 28's foes in the Descent's depths past 5, by calling: the casters
/// take their [towerEmptyFaceLateScale] (unscaled, the Empty Face gave the
/// mage +10 and the cleric +8 points there); the warrior's are a little
/// weaker, to win back what the Empty Face costs it there (every unlock,
/// Heat 0: 33.0 % wins today, 28.2 with the Empty Face, 33.2 with these
/// foes); the rogue and the ranger play today's depths. The user's
/// choices, 24 and 25 December 2026.
const Map<String, double> towerEmptyFaceDescentScale = {
  'mage': 1.10,
  'cleric': 1.05,
  'warrior': 0.97,
};

/// The user's rule of 26 December 2026 (the feedback "missing the white bar
/// before the roll"): in the Tower and the Descent every foe's next move is
/// told, an attack with its number, unless the screen says it is hidden: an
/// Ambush's opening round, a Dark floor, or a sky whose pair hides the foes'
/// moves (fog); a tap on its "?" says which (fight_queries.dart's
/// _shownTierFor, _hiddenWhyKey). Neither guile nor Perception nor dust or
/// snow keeps it unread any more.
bool get towerMovesAlwaysTold => towerMovesAlwaysToldOverride ?? true;

/// The user's go of 26 December 2026: a keen eye sees through what hides a
/// foe's move. The party's best Perception less the foe's guile at
/// [towerSeeThroughFog] or more reads it through fog; at
/// [towerSeeThroughDark] or more on a Dark floor too. An Ambush's opening
/// round stays blind (its rule).
const int towerSeeThroughFog = 5;

/// See [towerSeeThroughFog].
const int towerSeeThroughDark = 8;

/// Tests only: false reads by Perception as before (an attack read at the
/// category tier told in full); null, the rule.
@visibleForTesting
bool? towerMovesAlwaysToldOverride;

/// The first rules of the Descent's correction (TowerRun.descentRetune).
const int towerDescentRetuneRules = 30;

/// The first rules with no anomaly on an ordinary floor (issue #1917): only
/// the sky told ahead and the guardians' storm (tower_weather.dart). A
/// descent begun on these rules or later plays so too
/// (TowerRun.descentForetold).
const int towerForetoldSkyRules = 31;

/// The first rules of the Descent's update (TowerRun.descentUpdate).
const int towerDescentUpdateRules = 32;

/// The first rules on which a Tower floor's Elite is settled before its
/// fight (TowerRun.eliteTold, towerEliteToldFloorOf): the same chance, drawn
/// from the floor's own stream, so the banner tells it and the win pays
/// it as an Elite.
const int towerEliteToldRules = 33;

/// The first rules of the stun rule (TowerRun.stunRule).
const int towerStunRules = 34;

/// The first rules on which a descent's deep Treasure holds a step up for
/// the slot worn least (TowerRun.treasureRule, descentTreasureCards; the
/// user's yes of 27 December 2026), the foes ×[descentTreasureFoeScale]
/// from depth [descentTreasureDepth] its counterweight. Rules 34 is the stun
/// rule's (Core-2).
const int towerTreasureRules = 35;

/// The first rules of the encounter memory (tower_memory.dart; the user's
/// yes of 28 December 2026): a climb or a descent begun on them draws with
/// the weights the record gives as it begins (TowerRun.memory).
const int towerMemoryRules = 36;

/// The first rules whose first stretch of sky is clear (TowerRun.clearStart;
/// tower_weather.dart's towerStretchKindsOf and descentSkyKindsOf).
const int towerClearStartRules = 37;

/// The first rules of the oaths' second version (TowerRun.oathTerms).
const int towerOathTermsRules = 38;

/// The first depth whose Treasure holds the step up, and from which the
/// foes are [descentTreasureFoeScale] times stronger.
const int descentTreasureDepth = 7;

/// The counterweight to the step up: a descent's foes from
/// [descentTreasureDepth] on (rules 35).
const double descentTreasureFoeScale = 1.035;

/// Rules 32: the Descent's scales past depth 5 for a descent begun on rules
/// 32 or later, the counterweight to its update (8,000 descents a calling,
/// every unlock, Heat 0: warrior 33.2, mage 42.6, rogue 24.6, cleric 27.8,
/// ranger 30.2 %, each within 1.5 points of rules 31).
const Map<String, double> towerEmptyFaceDescentScale32 = {
  'mage': 1.15,
  'cleric': 1.08,
  'warrior': 1.02,
  'rogue': 1.02,
};

/// Rules 30: [towerEmptyFaceDescentScale] measured again with the bot
/// rerolling an unset Empty Face as a player does (8,000 descents each,
/// every unlock, Heat 0): the warrior 36.5 % at 0.97 -> 32.7 at 0.99
/// (today 33.0); the cleric 28.0 at 1.05 -> 26.5 at 1.065 (shown 26.1).
/// The mage's stays. A descent begun before keeps the map above.
const Map<String, double> towerEmptyFaceDescentScale30 = {
  'mage': 1.10,
  'cleric': 1.065,
  'warrior': 0.99,
};

/// The first rules whose Carver is dealt no spell (#1854).
const int towerCarverNoSpellsRules = 27;

/// The first rules whose floors 15 and 25 hold the giants.
const int towerGiantWardensRules = 26;

/// The giant guarding a warden floor on rules [towerGiantWardensRules] and
/// up (enemies.json, `towerOnly`): health, damage and guile the pool's
/// average (damage x health kept), one phase as the wardens', one
/// signature skill.
const Map<int, String> towerGiantWardens = {
  15: 'tower_lantern_giant',
  25: 'tower_banner_shroud',
};

/// The wardens a giant replaced, met instead as the lone Elites of the four
/// floors before it (rules [towerGiantWardensRules], the user's yes of 24
/// December 2026): floor 15's pool on floors 11-14, floor 25's on 21-24.
/// Null on any other floor.
List<String>? towerOldWardenPoolOf(int floor) => switch (floor) {
      >= 11 && <= 14 => towerWardens[15],
      >= 21 && <= 24 => towerWardens[25],
      _ => null,
    };

/// Those fights' foes scaled by this, so they play as Elites and not on the
/// wardens' boss curve (fitted on the climbs).
const double towerOldWardenEliteScale = 1.0;

/// Tests and the simulator only: in place of [towerOldWardenEliteScale].
double? towerOldWardenEliteScaleOverride;

/// The same on floors 21-24, where the lone warden takes a pack's place
/// (fitted on 1,000 climbs a calling against main 2.10.462: every average
/// within 0.2, no calling moved by more than 0.8; 1.0 cost up to 1.8, 0.7
/// gave +0.9). Rolled at the floor's own Elite chance, without Heat's.
const double towerOldWardenLateScale = 0.8;

/// Tests and the simulator only: in place of [towerOldWardenLateScale].
double? towerOldWardenLateScaleOverride;

/// The scale of floor [floor]'s old-warden Elite.
double towerOldWardenScaleOf(int floor) => floor >= 21
    ? towerOldWardenLateScaleOverride ?? towerOldWardenLateScale
    : towerOldWardenEliteScaleOverride ?? towerOldWardenEliteScale;

/// The first rules on which a failed test replays one floor.
const int towerReplayOneRules = 25;

/// The first rules on which the Kindler's spells feed the Watchfire.
const int towerKindlerSpellRules = 24;

/// Rules 24: the callings whose foes' scale replaces rules 11's
/// ([towerR11ProfessionScale]). The Kindler: 1.10 → 1.11, its counterweight
/// for the spells it now takes (the user's option A, v2.10.443): 1,000
/// seeds, Heat 0, every unlock, a Kindler who casts its spells 17.0 % and
/// one who also overheals on purpose 20.8 % (20.6 % on rules 23 with the
/// same bot); new climbs with no unlocks lose fewer heroes on floor 10.
const Map<String, double> towerR24ProfessionScale = {'cleric': 1.11};

/// The first rules with no ambush on floors 1 to [towerEarlyFloors] (rules
/// 22): the early floors keep their numbers (towerEarlyScale, the unlock
/// damage, the recovery), not the forced ambush.
const int towerQuietEarlyRules = 22;

/// The first rules on which the warrior plays the Carver (carver_core.dart,
/// v2.10.362): a climb begun before keeps the warrior it began with.
const int towerCarverRules = 22;

/// The newest rules a climb can play (towerStart clamps to it).
const int towerRulesMax = 40;

/// The first rules of the clan-pouch package's balance knobs (docs/
/// proposals/tower-clan-pouches.md, "The knobs"): every `towerR7...` knob
/// below is read behind `rules >= towerKnobRules`, so a climb begun on
/// rules 1 to 6 keeps its numbers. They work with the pouches off.
const int towerKnobRules = 7;

/// K1: the floors of [towerSurvivalScale] that differ on rules 7 (floor ->
/// factor), the wall of floors 8 to 10 with no unlocks (rules 6: 2.1 on
/// floors 6 to 9, 1.8 on the boss). The proposal's 2.0 / 2.0 / 1.95 / 1.9
/// / 1.7 was measured with the pouches; with them off it took the top with
/// every unlock from 12.05 to 13.9 (seeds 1 to 2000, events on). Trimmed
/// to 2.05 / 2.05 / 2.0 / 1.95 / 1.85: the top 12.7 (12.5 on seeds 2001 to
/// 4000), with no unlocks 59.4% of the climbs ending before floor 10 (rules
/// 6: 63.9%). Lowering the boss's 1.8 is what lifts the top most.
const Map<int, double> towerR7SurvivalScale = {
  6: 2.05,
  7: 2.05,
  8: 2.0,
  9: 1.95,
  10: 1.85,
};

/// K2: the floor-10 boss for a calling on rules 7 (on top of its peak
/// scale, _towerRetuneProfessionPeakScale): the rogue and the ranger ended
/// on it far more often than the others (#1241). v2.10.344 (#1617, the
/// user's option 3): the warrior .90 too: with no unlocks it averaged floor
/// 10.6 against the mage's 14.9, the floor-10 boss 23% of the deaths; now
/// 11.4 and 20%, every unlock and the careful player unchanged.
const Map<String, double> towerR7BossScale = {
  'warrior': .90,
  'rogue': .90,
  'ranger': .84,
};

/// K6: every floor of a climb on rules 7, for a calling (on top of the
/// others): K2 and the bot's spells (K4) left the ranger ahead (every
/// unlock, Heat 0, seeds 1 to 4000: top 15.3 against 11.0 to 13.5; with
/// K6, 12.1 and the callings within 2.5 points).
const Map<String, double> towerR7ProfessionScale = {'ranger': 1.05};

/// The floor K2 reads ([towerR7BossScale]).
const int towerR7BossFloor = 10;

/// K3: the foes' damage against a hero of a people on floors 1 to
/// [_towerR7EarlyRaceFloors] on rules 7 (TowerFloor.damageFor): the elf with
/// no unlocks ended before floor 5 in 14 to 20% of its climbs.
const Map<String, double> _towerR7EarlyRaceDamage = {'elf': .85};
const int _towerR7EarlyRaceFloors = 4;

/// The first rules of the calling pass (docs/proposals/tower-callings.md):
/// every `towerR11...` knob below is read behind `rules >= towerCallingRules`,
/// so a climb begun on rules 1 to 10 keeps its numbers. Rules 11 is rules 10
/// (its rare cards, fuse card and filler cut behind their own switches) with
/// the callings evened, a merchant before the floor-20 boss and the weak
/// gift branches' max health.
const int towerCallingRules = 11;

/// Rules 11: every floor of a climb, for a calling (on top of the others).
/// With the merchant of floor 19 and the weak gifts' health the top rose to
/// 19.6 / 14.8 / 16.7 / 21.4 / 17.3 (cleric, mage, ranger, rogue, warrior,
/// every unlock, Heat 0, the same seeds 1 to 2000); with these, 16.0 /
/// 15.45 / 15.3 / 15.75 / 17.1 (rules 9: 18.25 / 13.85 / 12.6 / 18.15 /
/// 13.6), the spread 1.8 points (5.7), and 2.0 with rules 10's switches on.
///
/// v2.10.382: the cleric's 1.10 (was 1.035). The skill pools' guard
/// (towerSkillOfferable) gave the cleric its own picks back, and the careful
/// cleric went to 25 % at Heat 0 (600 seeds, every unlock), over the
/// careful player's ceiling (tower_careful_pin_test); 1.10 brings it to
/// 15.0 % (1.09: 16.7 %, but 16 of the test's 60 seeds).
/// The sweep's hook: wins over [towerR11ProfessionScale] for its callings.
@visibleForTesting
Map<String, double>? towerR11ProfessionScaleOverride;

const Map<String, double> towerR11ProfessionScale = {
  'cleric': 1.10,
  'ranger': 1.018,
  'rogue': 1.042,
  'warrior': 1.045,
};

/// Rules 11: the share of max health each gift of a weak branch adds (a
/// skill card of the clan that sponsors the branch, towerGiftBranchOf), for
/// the rest of the climb. Their skills (small heals) were taken as often as
/// the median branch or less and won no more than the calling's average.
const Map<String, double> towerR11GiftHealth = {
  'ranger_wilds': .10,
  'rogue_trickster': .10,
  'warrior_warlord': .10,
  'warrior_bulwark': .10,
};

/// Rules 11: the floors whose landing always holds a merchant, in place of
/// [towerShopFloors]: one more on floor 19's landing, before the floor-20
/// boss (the wall of the rogue, the warrior and the ranger: 19 to 22% of
/// their climbs ended there), where the coins a climb would die with are
/// spent on a salve, potions or the boon.
const Set<int> towerR11ShopFloors = {10, 19, 20};

/// The floors whose landing always holds a merchant on rules [rules];
/// [floor9], for a climb that has the merchant of floor 9
/// (tower_floor9_stall.dart, TowerRun.floor9Stall).
Set<int> towerShopFloorsOf(int rules, {bool floor9 = false}) => {
      if (floor9) towerFloor9Stall,
      ...rules >= towerCallingRules ? towerR11ShopFloors : towerShopFloors,
    };

/// K3's factor on the foes' damage of [floor] against a hero of [raceId]
/// on rules [rules]: 1 off rules 7's first floors or for another people.
double towerR7EarlyRaceDamageOf(int rules, int floor, String raceId) =>
    rules >= towerKnobRules && floor >= 1 && floor <= _towerR7EarlyRaceFloors
        ? _towerR7EarlyRaceDamage[raceId] ?? 1.0
        : 1.0;

/// The first rules of the sweep's retune (docs/proposals/
/// tower-plan-rules6.md, "Now"). Every knob below named `towerRetune...`
/// (and [_towerEarlyCallingScale], [_towerMarksScale]) is read behind
/// `rules >= towerRetuneRules`, so a later ruleset inherits it and a climb
/// begun on rules 1 to 5 keeps its numbers.
const int towerRetuneRules = 6;

/// Rules 6 (N1, #1240): [towerPeopleHealthPerUnlock] in place of the rules
/// 1 to 5 trim, the share of [towerHealthPerUnlock] (still scaled by
/// [towerSurvivalHealthPerUnlockScale] and the calling's share). The
/// v2.9.4 trim (elf .01, dwarf .015) was set for a flat .03 an unlock;
/// rules 3's ×5.33 made the gap 5.33 times as wide, and with every unlock
/// the elf won the top 2.5% and the human 13.5%. Measured (forced people,
/// every unlock, 1,500 climbs each): 11.1 to 12.9%. The voidkin keeps .03.
const Map<String, double> _towerRetunePeopleHealthPerUnlock = {
  'dwarf': .025,
  'elf': .025,
  'human': .025,
  'orc': .0325,
};

/// Rules 6 (N2, #1242): the floors of [towerSurvivalScale] that differ
/// (floor -> factor): floor 4 at 2.4 (was 3.0), the wall that ended 11.5%
/// of the climbs with no unlocks (4.0% measured).
const Map<int, double> towerRetuneSurvivalScale = {4: 2.4};

/// Rules 6 (N2, the mage's half of #1241): the foes of floors 1 to
/// [_towerEarlyCallingFloors] this much for a calling, on top of the rest:
/// the mage (33% of its climbs with no unlocks ended before floor 5) and
/// the rogue (17.5%).
const Map<String, double> _towerEarlyCallingScale = {
  'mage': .80,
  'rogue': .90,
};
const int _towerEarlyCallingFloors = 4;

/// Rules 6 (N3, #1241): [towerProfessionPeakScale] in place of rules 1 to
/// 5's on the warden and boss floors (the rogue was .98 there, the ranger
/// .88, the cleric 1.08). With every unlock, the callings' top averaged
/// over Heat 0 to 5 within 1.8 points (was 3.0, the rogue last).
const Map<String, double> _towerRetuneProfessionPeakScale = {
  'cleric': 1.03,
  'ranger': .84,
  'rogue': .94,
};

/// Rules 6 (N3): [towerSurvivalProfessionScale] in place of rules 3 to
/// 5's: the ranger 1.00 (was .96; strong on the ordinary floors, weak at
/// the bosses). v2.10.221: the mage 1.00 (was .96), with its health an
/// unlock 1.45 ([towerSurvivalProfessionHealthPerUnlock]): with no unlocks
/// it won the top 3.10% (the rogue 2.17, the warrior 1.60), now 1.77%, so
/// the climbs with no unlocks stay under the 2% cap (2.29% → 1.85%); with
/// every unlock it stays at 22.07% (4,000 seeds a calling, Heat 0).
///
/// v2.10.238 (every calling open for good, the user's "keep 2%"): the
/// cleric 1.00 (was .95) and the ranger 1.03 (was 1.00), with their health
/// an unlock 1.32 and 1.24 ([towerSurvivalProfessionHealthPerUnlock]). With
/// no unlocks all five callings now climb; the cleric won the top 3.60%
/// and the ranger 2.70%, the five 2.38%, now 1.98%, 1.65% and 1.83%; with
/// every unlock the cleric 21.38% and the ranger 23.25% (4,000 seeds a
/// calling, Heat 0).
const Map<String, double> towerRetuneSurvivalProfessionScale = {
  'cleric': 1.00,
  'ranger': 1.03,
  'rogue': .93,
  'mage': 1.00,
  'warrior': 1.04,
};

/// Rules 6 (N6): the marks a climb banks, times this (with Heat's factor,
/// rounded down once): the whole shop in about 22 climbs (was 30.5).
const double _towerMarksScale = 1.25;

/// The first rules of the survival curve (towerRulesLive since it shipped):
/// rules 2 keeps its numbers for the climbs begun on it.
const int towerSurvivalRules = 3;

/// Every foe of a rules-2 climb, on top of the rest (the retune of
/// docs/simulation/tower-levelup-loot.md): the hero no longer grows a stat
/// point a level, so the foes come down to keep today's tops. .85 (the
/// proposal's prototype .82, re-measured with the loot table built: seeds
/// 1 to 2000, the top 14.0% with no unlocks and 22.4% with all, today 11.6%
/// and 24.7%). Rules 3 keeps it.
const double towerLootFoeScale = .85;

/// The calling pass of rules 2 (as [towerProfessionScale], on top of it and
/// of [towerLootFoeScale]): the cleric heals better with gear worn than with
/// stat points; the ranger, with every unlock, led by 4 points; the rogue
/// lost most from the stat picks (its Dexterity and Luck). With every
/// unlock the five within about 5 points (seeds 1 to 2000).
const Map<String, double> towerLootProfessionScale = {
  'cleric': 1.05,
  'ranger': 1.02,
  'rogue': .97,
};

/// The calling pass of rules 3, in place of [towerLootProfessionScale]
/// (docs/simulation/tower-difficulty-survival.md): with no unlocks the
/// mage, the rogue and the warrior within about 3 points at floors 10, 15
/// and 20; the cleric and the ranger (unlocks) set with every unlock.
const Map<String, double> towerSurvivalProfessionScale = {
  'cleric': .95,
  'ranger': .96,
  'rogue': .93,
  'mage': .96,
  'warrior': 1.04,
};

/// The calling pass of rules 3 from floor [towerSurvivalUpperFloor] (the
/// first boss) on, on top of [towerSurvivalProfessionScale]: the warrior
/// fell behind at the first boss and after it, the mage pulled ahead.
const Map<String, double> towerSurvivalProfessionUpperScale = {
  'warrior': .90,
  'mage': 1.04,
};
const int towerSurvivalUpperFloor = 10;

/// The survival curve of rules 3 (the user's call: a roguelike climb, hard
/// from floor 1, harder going up): every foe of floor n (index n - 1) this
/// much more, on top of the floor's extra and the rest. Floors 1 to 4 about
/// 4 rounds a fight (they fell in 1 or 2), floors 6 to 9 a step up, the
/// wardens and bosses peaks. Measured with the slower levels
/// (towerXpCostOf): fewer levels mean foes that grow less
/// (enemyScaledMaxHealth), so the curve is set with them.
const List<double> towerSurvivalScale = [
  3.0, 4.2, 4.5, 3.0, 2.1, // 1-5 (5: warden)
  2.1, 2.1, 2.1, 2.1, 1.8, // 6-10 (10: boss)
  1.5, 1.5, 1.5, 1.5, 1.6, // 11-15 (15: warden)
  1.53, 1.53, 1.53, 1.53, 1.78, // 16-20 (20: boss)
  1.56, 1.56, 1.56, 1.56, 1.66, // 21-25 (25: warden)
  1.56, 1.56, 1.56, 1.56, 1.75, // 26-30 (30: boss)
];

/// The factor rules [rules] put on the foes of floor [floor] for a hero of
/// [professionId]: 1 on rules 1; [towerLootFoeScale] times the calling's
/// [towerLootProfessionScale] on rules 2; on rules 3 [towerLootFoeScale],
/// the calling's [towerSurvivalProfessionScale] (and
/// [towerSurvivalProfessionUpperScale] from [towerSurvivalUpperFloor]) and
/// the floor's [towerSurvivalScale] (none for a [floor] of 0).
///
/// On rules 6 ([towerRetuneRules]): [towerRetuneSurvivalProfessionScale],
/// [towerRetuneSurvivalScale]'s floors and, on floors 1 to
/// [_towerEarlyCallingFloors], the calling's [_towerEarlyCallingScale].
///
/// On rules 7 ([towerKnobRules]): [towerR7SurvivalScale]'s floors (K1) and,
/// on floor [towerR7BossFloor], the calling's [towerR7BossScale] (K2). On
/// rules 11 ([towerCallingRules]): the calling's [towerR11ProfessionScale].
double towerRulesScaleOf(int rules, String professionId,
        {int floor = 0, bool armour = false}) =>
    _towerRulesScaleOf(rules, professionId, floor: floor, armour: armour) *
    (rules >= towerLootEveryRules
        ? (floor >= 1 && floor <= towerLootEveryEarlyFloors
            ? towerLootEveryEarlyScale
            : (towerLootEveryCallingScale[professionId] ?? 1.0) *
                (floor <= towerLootEveryMidFloors
                    ? towerLootEveryMidScale
                    : towerLootEveryLateScale))
        : 1.0);

double _towerRulesScaleOf(int rules, String professionId,
    {int floor = 0, bool armour = false}) {
  if (rules < 2) return 1.0;
  if (rules < towerSurvivalRules) {
    return towerLootFoeScale * (towerLootProfessionScale[professionId] ?? 1.0);
  }
  if (rules >= towerKnobRules) {
    return _survivalScaleOf(
            rules, professionId, floor, towerR7SurvivalScale[floor],
            armour: armour) *
        (floor == towerR7BossFloor
            ? towerR7BossScale[professionId] ?? 1.0
            : 1.0) *
        (towerR7ProfessionScale[professionId] ?? 1.0) *
        (rules >= towerCallingRules
            ? (towerR11ProfessionScaleOverride?[professionId] ??
                (rules >= towerKindlerSpellRules
                    ? towerR24ProfessionScale[professionId]
                    : null) ??
                towerR11ProfessionScale[professionId] ??
                1.0)
            : 1.0);
  }
  return _survivalScaleOf(rules, professionId, floor, null, armour: armour);
}

double _survivalScaleOf(int rules, String professionId, int floor, double? knob,
    {bool armour = false}) {
  final retune = rules >= towerRetuneRules;
  return towerLootFoeScale *
      ((retune && armour ? towerArmourProfessionScale[professionId] : null) ??
          (retune
              ? towerRetuneSurvivalProfessionScale
              : towerSurvivalProfessionScale)[professionId] ??
          1.0) *
      (floor >= towerSurvivalUpperFloor
          ? towerSurvivalProfessionUpperScale[professionId] ?? 1.0
          : 1.0) *
      (floor >= 1 && floor <= towerSurvivalScale.length
          ? knob ??
              (retune ? towerRetuneSurvivalScale[floor] : null) ??
              towerSurvivalScale[floor - 1]
          : 1.0) *
      (rules >= towerRoundTwoRules && floor >= _towerRoundTwoUpperFloor
          ? _towerRoundTwoUpperScale
          : 1.0) *
      (towerEarlyFloorOf(rules, floor) ? towerEarlyScale : 1.0) *
      (retune && floor >= 1 && floor <= _towerEarlyCallingFloors
          ? _towerEarlyCallingScale[professionId] ?? 1.0
          : 1.0);
}

/// The first rules of the early floors (docs/simulation/
/// tower-early-floors.md, approved by the user): on floors 1 to
/// [towerEarlyFloors] the foes strike first (the app's ambush), their
/// damage grows with the hero's unlock health ([towerEarlyDamageFor]),
/// their health is [towerEarlyScale] of the curve's, and the hero gets
/// [towerEarlyRecoveryShare] of max health back after the floor. Floor 4
/// and up as rules 4.
const int towerEarlyRules = 5;

/// The last floor of the early floors (floors 1 to 3).
const int towerEarlyFloors = 3;

/// The early floors' foes' health on top of the curve (rules 5): 3.0 / 4.2
/// / 4.5 become 2.55 / 3.57 / 3.83, so that with the ambush and the damage
/// the climb keeps its survival curve.
const double towerEarlyScale = .85;

/// The power of the hero's unlock health factor on the early floors' foes'
/// damage (rules 5): the foes' damage times the factor to this power. ×1
/// with no unlocks; with all ten, a human warrior's 2.36 health gives ×2.17
/// (×1.35 to ×2.56 over the peoples and callings). The proposal's 1.0, on
/// the real code, left every unlock a little harder than its prototype
/// (seeds 1 to 2000: floor 10 79.2%, the top 8.8%, 4.3% of climbs ending
/// before floor 5; Heat 3 the top 3.65%); at .9, 80.2%, 9.15%, 3.15% and
/// 3.9% (the proposal's 80.3%, 9.15%, 3.4% and 3.75%), floors 1 to 3 still
/// 21.7% of max health a fight won (21.9% with no unlocks).
const double towerEarlyUnlockDamage = .9;

/// The share of max health back after an early floor won (rules 5), at
/// every Heat (was .10, .05 from Heat 3).
const double towerEarlyRecoveryShare = .25;

/// Whether [floor] of a climb on rules [rules] is an early floor (rules 5,
/// floors 1 to [towerEarlyFloors]).
bool towerEarlyFloorOf(int rules, int floor) =>
    rules >= towerEarlyRules && floor >= 1 && floor <= towerEarlyFloors;

/// Whether [floor] of a climb on rules [rules] opens with the forced ambush:
/// an early floor (towerEarlyFloorOf) before rules [towerQuietEarlyRules].
bool towerForcedAmbushOf(int rules, int floor) =>
    towerEarlyFloorOf(rules, floor) && rules < towerQuietEarlyRules;

/// Whether a fight on [floor] of a climb on rules [rules] may roll an
/// Ambush (a battlefield condition): not on floors 1 to [towerEarlyFloors]
/// from rules [towerQuietEarlyRules].
bool towerAmbushRollOf(int rules, int floor) =>
    rules < towerQuietEarlyRules || floor > towerEarlyFloors;

/// The early floors' foes' damage factor for a hero of [raceId] and
/// [professionId] owning [unlocksOwned] unlocks, on [floor] of a climb on
/// rules [rules]: the hero's unlock health factor (towerHero's
/// `1 + towerHealthPerUnlockFor × unlocksOwned`) to the power
/// [towerEarlyUnlockDamage]; 1 off the early floors.
double towerEarlyDamageFor(int rules, int floor,
    {required String raceId,
    required String professionId,
    required int unlocksOwned,
    bool armour = false}) {
  if (!towerEarlyFloorOf(rules, floor) || unlocksOwned <= 0) return 1.0;
  final health = 1 +
      towerHealthPerUnlockFor(raceId, professionId,
              rules: rules, armour: armour) *
          unlocksOwned;
  return pow(health, towerEarlyUnlockDamage).toDouble();
}

/// The first rules of the round-2 package (docs/simulation/
/// tower-round2-proposals.md, approved by the user): the gamble card, the
/// perks redesigned, the stat-pick card (tower_rules4.dart) and the offset
/// below. Every knob of it is read behind `rules >= towerRoundTwoRules`.
const int towerRoundTwoRules = 4;

/// Rules 4's offset: every foe from floor [_towerRoundTwoUpperFloor] on this
/// much more (on top of [towerSurvivalScale]), so every unlock with any one
/// perk wins the top 9 to 11% (12 to 14% without it).
const double _towerRoundTwoUpperScale = 1.03;
const int _towerRoundTwoUpperFloor = 11;

/// The max health an unlock gives on rules 3: [towerHealthPerUnlockOf]
/// this many times (the marks' unlocks make the top reachable: about 10%
/// with all of them, under 0.5% with none), and the calling's share of it
/// ([towerSurvivalProfessionHealthPerUnlock]; the mage 1.45 since
/// v2.10.221, was 1.15: its foes 1.00 in
/// [towerRetuneSurvivalProfessionScale], paid back to the unlocked).
const double towerSurvivalHealthPerUnlockScale = 5.33;
const Map<String, double> towerSurvivalProfessionHealthPerUnlock = {
  // v2.10.238: the cleric 1.32 (was .90), the ranger 1.24 (was 1.0, the
  // default), paying back their foes' rise to the unlocked.
  'cleric': 1.32,
  'ranger': 1.24,
  'rogue': .75,
  'mage': 1.45,
  'warrior': .85,
};

/// The share of max health a hero of [raceId] and [professionId] gains per
/// unlock owned on rules [rules] (rules 1 and 2: [towerHealthPerUnlockOf];
/// rules 6: the people's [_towerRetunePeopleHealthPerUnlock]).
double towerHealthPerUnlockFor(String raceId, String professionId,
        {required int rules, bool armour = false}) =>
    (rules >= towerRetuneRules
        ? _towerRetunePeopleHealthPerUnlock[raceId] ?? towerHealthPerUnlock
        : towerHealthPerUnlockOf(raceId)) *
    (rules >= towerSurvivalRules
        ? (armour
            ? towerArmourHealthPerUnlockScale *
                (towerArmourProfessionHealthPerUnlock[professionId] ?? 1.0)
            : towerSurvivalHealthPerUnlockScale *
                (towerSurvivalProfessionHealthPerUnlock[professionId] ?? 1.0))
        : 1.0) *
    (rules >= towerLootEveryRules ? towerLootEveryHealthPerUnlock : 1.0);

/// The share of max health back after a floor won on rules 3 (rules 1 and
/// 2: [towerRecoveryShare]): HP is the climb's resource. Heat 3 and up
/// keep [towerHeatRecoveryShare].
const double towerSurvivalRecoveryShare = .10;

/// The share of max health back after [floor] won at [heat] on rules
/// [rules] (rules 1 and 2: [towerRecoveryShareOf]; rules 5's early floors:
/// [towerEarlyRecoveryShare] at every Heat).
double towerRecoveryShareFor(int heat, {required int rules, int floor = 0}) =>
    rules < towerSurvivalRules
        ? towerRecoveryShareOf(heat)
        : towerEarlyFloorOf(rules, floor)
            ? towerEarlyRecoveryShare
            : towerHeatHas(heat, towerHeatFlame)
                ? towerHeatRecoveryShare
                : towerSurvivalRecoveryShare;

/// The foes' scale for [professionId] (1 for the others; on a warden's or
/// boss's floor, [peak], its [towerProfessionPeakScale] if it has one),
/// with the Tower's own [towerFoeScale], [towerEventsFoeScale] in a run
/// playing the floor events ([events] 1 or more, TowerRun.events), or
/// [towerPeacefulFoeScale] in one playing the floors without a fight too
/// ([towerPeacefulEvents] or more). On rules [rules] 6 and up the peak
/// scale is [_towerRetuneProfessionPeakScale].
double towerProfessionScaleOf(String professionId,
        {int events = 0,
        bool peak = false,
        int rules = 1,
        bool armour = false}) =>
    ((peak
            ? (rules >= towerRetuneRules
                ? _towerRetuneProfessionPeakScale
                : towerProfessionPeakScale)[professionId]
            : null) ??
        towerProfessionScale[professionId] ??
        1.0) *
    (events >= towerPeacefulEvents
        ? (rules >= towerLootEveryRules
                ? towerLootEveryFoeScale
                : towerPeacefulFoeScale) *
            (armour ? towerArmourPeacefulFoeScale / towerPeacefulFoeScale : 1.0)
        : events >= 1
            ? towerEventsFoeScale
            : towerFoeScale);

/// Every foe of the Tower, on top of the floors' extras (v1.857): the
/// level-up's stat picks are the player's, the main game's way, and spread
/// their points as the story's builds do (less into the damage stat than
/// the point a level gave before), so the foes come down to keep the
/// climb as hard as it was. v1.865: 1.02 (was 0.95), as full chests
/// (rollLootBox's gearAndPotionsOnly) gave the hero much more gear. The
/// Tower curve review (fix #5): 1.14 (was 1.02), with the floors' extras
/// re-spread (towerBudgets): the dice gone to the bag had taken the top
/// with no unlocks to 22%. v1.922: 1.18 (was 1.14), with the humans' and
/// voidkin's start (towerPeoplePoints): the top with no unlocks back near
/// the curve review's (12.6%; 17.9% with the start alone).
/// 1.24 since the clans' offers (v2.6.0): the payback B (+0.06) on every
/// version's foes, so a run with the floor events off is paid back too.
const double towerFoeScale = 1.24;

/// Every foe of the Tower in a run with the floor events on (floor events
/// PR 2, docs/proposals/tower-snakes-and-ladders.md, TowerRun.events 1 or
/// more): the curve with them on. The shortcut, the setback and the rival
/// at [towerFoeScale] took the top to 10.2% with no unlocks, 22.1% with
/// all (seeds 1 to 2000); at 1.14, with [towerEventsExtras], 13.5% and
/// 25.3% (the events cost the unlocked runs more: no one scale gives back
/// both 12.6% and 26.8%). The live curve since v1.944 (events version 1).
/// 1.16 since a pack's shortcut is an Elite pack (towerShortcutFloor, no
/// foe added): 13.2% and 24.9%, every ordinary floor under 9%.
/// 1.22 since the clans' offers (v2.6.0, the payback B's +0.06).
const double towerEventsFoeScale = 1.22;

/// The floor events' version that adds the floors without a fight (floor
/// events PR 3 and 4, docs/proposals/tower-peaceful-floors-and-stores.md:
/// the parley, the merchant and the bargain). A run plays them only when
/// its TowerRun.events is this or more, so switching the setback, the
/// rival and the shortcut on (towerEventsLive 1) leaves them off.
const int towerPeacefulEvents = 2;

/// Every foe of the Tower in a run playing the floors without a fight
/// ([towerPeacefulEvents]): 1.15, set for the whole set (the events, the
/// parley, the merchant and the bargain: 14.0% and 24.8%, seeds 1 to 2000);
/// 1.17 since the shortcut's Elite pack (v1.961), which made 1.15 give
/// 16.1% and 28.2%: with [towerPeacefulExtras], 14.25% and 26.55%, every
/// ordinary floor under 9% (seeds 1 to 2000).
/// 1.23 since the clans' offers (v2.6.0, the user's payback B): their gifts
/// had taken the top to 16.0% and 31.2% (seeds 1 to 2000); at 1.23, 11.3%
/// and 23.75%, about the v2.4.0 curve.
const double towerPeacefulFoeScale = 1.23;

/// The armour meter's retune (v2.10.239, the unified armour: one rule for
/// every calling, armour_meter.dart): a climb with the meter on
/// (TowerRun.armourMeter) reads these in place of [towerPeacefulFoeScale],
/// [towerSurvivalHealthPerUnlockScale], [towerSurvivalProfessionHealthPerUnlock]
/// and, for the callings listed, [towerRetuneSurvivalProfessionScale]; a
/// climb with it off is as before. With them, 4,000 seeds a calling, Heat 0:
/// no unlocks 1.74% (was 1.83% off), every unlock the cleric 22.02%, the
/// mage 22.10%, the ranger 23.15%, the rogue 23.40%, the warrior 23.80%
/// (off: 21.38, 22.07, 23.25, 23.00, 25.68).
/// v2.10.24x: the warrior .93 (was .87): 23.80% sat at the edge of its band
/// (25.68 ± 2); now 25.27%, and at Heat 3 11.50% (was 10.50).
const double towerArmourPeacefulFoeScale = 1.25;
const double towerArmourHealthPerUnlockScale = 5.9;
const Map<String, double> towerArmourProfessionHealthPerUnlock = {
  'cleric': 1.50,
  'ranger': 1.50,
  'rogue': .98,
  'mage': 1.45,
  'warrior': .93,
};
const Map<String, double> towerArmourProfessionScale = {
  'ranger': 1.06,
  'rogue': .96,
};

/// The floors' extras that differ in a run with the floor events on
/// (floor -> extra, in place of its [towerBudgets] one): the floor-20 boss
/// .30 (was .29: at [towerEventsFoeScale] alone it killed 9.4%, under its
/// 10 to 15%; now 13.5% / 11.9%) and the floor-30 boss .35 (was .34: 17.9%
/// alone, now 24.6% / 21.3%).
const Map<int, double> towerEventsExtras = {20: .30, 30: .35};

/// The floors' extras that differ again in a run playing the floors without
/// a fight ([towerPeacefulEvents] or more; read before [towerEventsExtras]):
/// the floor-25 warden .42 (was .43) and the floor-30 boss .34 (was .35),
/// so that at [towerPeacefulFoeScale] they end about as many climbs as in
/// version 1 (13.8% and 27.5% of those reaching them, against 13.5% and
/// 26.2%; at .43 and .35, 15.4% and 29.9%). The user's option 2, v1.963.
const Map<int, double> towerPeacefulExtras = {25: .42, 30: .34};

/// The climb above floor 10 made harder (v2.4.0, docs/simulation/
/// tower-roguelike-briefs.md brief 1, the user's option B): every floor's
/// extra ×1.08 on floors 11 to 20 and ×1.06 on 21 to 29 and on the
/// floor-30 boss (the user's pick of the late-floor variants), the first
/// ten floors as they were. The top had been won by 14.3% of runs with no
/// unlocks and 26.9% with all, over the design's 5 to 12% and 15 to 25%;
/// now 11.95% and 23.65% (seeds 1 to 2000).
double towerClimbScale(int floor) => floor >= 11 && floor <= 20
    ? 1.08
    : floor >= 21 && floor <= 29
        ? 1.06
        : floor == 30
            ? 1.06
            : 1.0;

/// What the unlocks owned give a run (v1.848, the user's call: unlocks give
/// some power, not options only). Each one owned at the start: this share
/// more max health. (Start levels were tried first and made the Tower
/// harder: the foes grow with the hero's level.) v1.860: .04 (was .02):
/// the cards the unlocked runs took most are gone, and the top with every
/// unlock had fallen to 7% (the design asks 15 to 25%). The Tower curve
/// review (fix #5): .03 (the top with every unlock 31% to 29%).
const double towerHealthPerUnlock = .03;

/// The share of [towerHealthPerUnlock] a people takes, in place of it
/// (docs/simulation/tower-race-trim.md, the user's call: trim the two
/// ahead, lift no one). With every unlock the dwarf (28.7%) and the elf
/// (28.0%) won the top far more than the human (24.0%), the orc (22.7%)
/// and the voidkin (20.7%): with most runs reaching floor 20, the long
/// fights of floors 21 to 30 decide, and there their health and armour
/// (dwarf) and dexterity, perception and luck (elf) hold. The unlocks' extra
/// health is what keeps them standing longest: half of it for the dwarf
/// (×1.15 with every unlock, was ×1.30), a third for the elf (×1.10).
/// Over 4,000 seeds the top with every unlock: dwarf 23.6%, elf 23.5%,
/// human 24.3%, orc 22.2%, voidkin 20.2%. No unlocks: unchanged.
const Map<String, double> towerPeopleHealthPerUnlock = {
  'dwarf': .015,
  'elf': .01,
};

/// The max health a hero of [raceId] gains per unlock owned
/// ([towerPeopleHealthPerUnlock], else [towerHealthPerUnlock]).
double towerHealthPerUnlockOf(String raceId) =>
    towerPeopleHealthPerUnlock[raceId] ?? towerHealthPerUnlock;

/// The Tower's start for a people (the difficulty review's finding 3, a
/// Tower-only start): this many points in the calling's damage stat, with
/// what they bring (its base damage). Human and voidkin climbed about half
/// as well as the others (no unlocks, the top: human 8%, voidkin 6%
/// against dwarf and elf 20%): their races' bonuses go to stats the
/// Tower's fights barely read. The story's races are unchanged (their
/// 800-run spread is under 5 points).
const Map<String, int> towerPeoplePoints = {
  'human': 2,
  'voidkin': 3,
};

/// Every this many unlocks owned at the start: one more potion carried into
/// each fight.
const int towerUnlocksPerPotion = 5;

/// The top floor: winning it wins the run.
const int towerTop = 30;

/// What a floor holds.
enum TowerFloorKind {
  /// One fight drawn from the band's pool.
  fight,

  /// A lighter boss (floors 5, 15, 25), from its pool.
  warden,

  /// A boss (floors 10, 20, 30), always the same one.
  boss,
}

/// One floor's budget (§3 of the note): the chapter whose pool and curve
/// it fights in, the Tower's extra on top of the curve, how many foes,
/// how often a pack, the affixes forced on its strongest foe, how often a
/// lone foe is an Elite, and the hero's level once it is cleared.
class TowerBudget {
  const TowerBudget(
    this.chapter,
    this.extra, {
    this.minFoes = 1,
    this.maxFoes = 1,
    this.packChance = 0,
    this.minAffixes = 0,
    this.maxAffixes = 0,
    this.eliteChance = 0,
    required this.levelAfter,
    this.kind = TowerFloorKind.fight,
  });

  final int chapter;
  final double extra;
  final int minFoes;
  final int maxFoes;
  final double packChance;
  final int minAffixes;
  final int maxAffixes;
  final double eliteChance;
  final int levelAfter;
  final TowerFloorKind kind;
}

/// Floors 1 to 30, in order ([towerBudgetOf] reads it). The extras are
/// the Tower's own and far below the story's 1.0: the Tower's hero climbs
/// alone, with no companion, no shop and no rest, so its foes stand at
/// about a third of the story's curve, bosses and wardens lower again
/// (the bot's batch, v1.845: no unlocks, median floor 14, floor 20 reached
/// by 26%, the top by 8%; every unlock, the top by 18%). The levels follow
/// the story's own pace by chapter. The Tower curve review (fix #5): the
/// deaths spread evenly over the ordinary floors (chapter 5's floors 17 to
/// 19 had killed 12% of those who reached them, the floors around 5%), the
/// bosses and wardens made peaks (floor 10 about 9% of those who reach it,
/// floor 20 12%, floor 30 23%; it had been 1%). Floor events PR 2 (QA's
/// finding on v1.922: floor 28 killed 10.6%, over the 10% an ordinary
/// floor may): floors 27 and 28 at .31 (were .32 and .34), every run;
/// with the events off the worst ordinary floor 9.3% (f28), the top 12.9%
/// with no unlocks, 27.4% with all (was 12.6%, 26.8%).
const List<TowerBudget> towerBudgets = [
  TowerBudget(1, 0.30, levelAfter: 2),
  TowerBudget(1, 0.30, levelAfter: 2),
  TowerBudget(1, 0.30, levelAfter: 3),
  TowerBudget(2, 0.30,
      maxFoes: 2, packChance: .30, eliteChance: .12, levelAfter: 3),
  TowerBudget(2, 0.62, levelAfter: 4, kind: TowerFloorKind.warden),
  TowerBudget(2, 0.36,
      maxFoes: 2,
      packChance: .30,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 4),
  TowerBudget(2, 0.36,
      maxFoes: 2,
      packChance: .30,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 5),
  TowerBudget(3, 0.34,
      maxFoes: 2,
      packChance: .30,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 5),
  TowerBudget(3, 0.34,
      maxFoes: 2,
      packChance: .30,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 6),
  TowerBudget(3, 0.52, levelAfter: 7, kind: TowerFloorKind.boss),
  TowerBudget(4, 0.31,
      maxFoes: 2,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 7),
  TowerBudget(4, 0.31,
      maxFoes: 2,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 8),
  TowerBudget(4, 0.33,
      maxFoes: 2,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 8),
  TowerBudget(4, 0.33,
      maxFoes: 2,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .12,
      levelAfter: 9),
  TowerBudget(4, 0.50,
      minAffixes: 1,
      maxAffixes: 1,
      levelAfter: 10,
      kind: TowerFloorKind.warden),
  TowerBudget(4, 0.34,
      maxFoes: 3,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .15,
      levelAfter: 10),
  TowerBudget(5, 0.26,
      maxFoes: 3,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .15,
      levelAfter: 11),
  TowerBudget(5, 0.26,
      maxFoes: 3,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .15,
      levelAfter: 11),
  TowerBudget(5, 0.28,
      maxFoes: 3,
      packChance: .50,
      minAffixes: 1,
      maxAffixes: 1,
      eliteChance: .15,
      levelAfter: 12),
  TowerBudget(5, 0.29, levelAfter: 13, kind: TowerFloorKind.boss),
  TowerBudget(6, 0.30,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 1,
      maxAffixes: 2,
      eliteChance: .20,
      levelAfter: 13),
  TowerBudget(6, 0.31,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 1,
      maxAffixes: 2,
      eliteChance: .20,
      levelAfter: 14),
  TowerBudget(6, 0.33,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 1,
      maxAffixes: 2,
      eliteChance: .20,
      levelAfter: 14),
  TowerBudget(6, 0.32,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 1,
      maxAffixes: 2,
      eliteChance: .20,
      levelAfter: 15),
  TowerBudget(7, 0.43,
      minAffixes: 1,
      maxAffixes: 1,
      levelAfter: 16,
      kind: TowerFloorKind.warden),
  TowerBudget(7, 0.30,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 2,
      maxAffixes: 2,
      eliteChance: .25,
      levelAfter: 16),
  TowerBudget(7, 0.31,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 2,
      maxAffixes: 2,
      eliteChance: .25,
      levelAfter: 17),
  TowerBudget(8, 0.31,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 2,
      maxAffixes: 2,
      eliteChance: .25,
      levelAfter: 17),
  TowerBudget(8, 0.30,
      minFoes: 2,
      maxFoes: 3,
      packChance: .70,
      minAffixes: 2,
      maxAffixes: 2,
      eliteChance: .25,
      levelAfter: 18),
  TowerBudget(8, 0.34, levelAfter: 18, kind: TowerFloorKind.boss),
];

/// Floor [floor]'s budget (1..[towerTop]).
TowerBudget towerBudgetOf(int floor) => towerBudgets[floor - 1];

/// The boss of each boss floor (Narrative's picks, the-tower-names.md).
const Map<int, String> towerBosses = {
  10: 'inquisition_legate',
  20: 'claimant_morrow',
  30: 'void_sovereign',
};

/// The warden pools of floors 5, 15 and 25: one is drawn by the seed.
const Map<int, List<String>> towerWardens = {
  5: [
    'rat_matriarch',
    'dock_overseer',
    'smuggler_captain',
    'plague_hound',
    'kroll_the_branded',
    'brine_jack',
  ],
  15: [
    'hollow_court_zealot',
    'hollow_court_inquisitor',
    'knell_keeper',
    'horn_taker',
    'purifier_vell',
  ],
  25: [
    'strand_colossus',
    'glass_shepherd',
    'white_admiral',
    'tear_spawn',
    'void_manifestation',
    'inquisition_penitent',
  ],
};

/// Foes never drawn on an ordinary floor: story duels and the story's own
/// fights, besides every `*_turned` companion, every boss and every
/// `hunterOnly` record (see towerPoolOf).
const Set<String> towerExcludedEnemies = {
  'inquisition_legate',
  'claimant_vane',
  'claimant_morrow',
  'claimant_tallis',
  'tear_herald',
  'aurel_vane',
  'masked_penitent',
  'den_bouncer',
  'den_looter',
  'sore_loser',
  'kraken_arm',
};

/// A floor met within this many floors is not drawn again while the pool
/// has another.
const int towerNoRepeatFloors = 3;

/// What a reward card gives: a boon's skill, die or spell (v1.860), or
/// [clanOath], a clan offering itself (v1.855, the user's call): sworn, the
/// hero holds its standing and its die (see [towerOathChance]). The item,
/// heal and clan-gift cards of v1.845 are gone (v1.867): an old save's are
/// brought up to date as it loads (TowerRun.fromJson).
///
/// [rankUp] (v2.4.0, brief 2): a skill card whose skill would sit on no
/// face of the die in play becomes a tier for the best skill on it
/// (combat_engine's applySkillTier, up to maxSkillTier): its id is that
/// skill's.
///
/// The value of [values] named [name], or [fallback] when none is (a save
/// from a later version, or a name since retired): a Tower save never
/// fails on an enum's name.
T towerEnumOr<T extends Enum>(List<T> values, Object? name, T fallback) =>
    towerEnumOrNull(values, name) ?? fallback;

/// The value of [values] named [name], or null when none is.
T? towerEnumOrNull<T extends Enum>(List<T> values, Object? name) {
  for (final value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// The loot cards of rules 2 (TowerRun.rules, tower_levelup_loot.dart): a
/// piece of gear ([TowerReward.id] the item), a bundle of potions and
/// antidotes ([TowerReward.id] its contents, towerBundleOf) and a purse of
/// coins ([TowerReward.amount] the coins). Added last, so a save's names
/// keep their meaning.
enum TowerRewardKind {
  die,
  skill,
  spell,
  clanOath,
  rankUp,
  gear,
  bundle,
  purse,

  /// Rules 4 (tower_rules4.dart): a card dealt face down on a loot or a
  /// Level Up table, its outcome kept apart (TowerRun.gambleOutcome); and
  /// "+1 to a stat of your choice" on a Level Up table ([TowerReward.id] the
  /// stat once taken).
  gamble,
  statPick,

  /// Rules 10 (tower_rare_cards.dart): a rare rule card on a Level Up table
  /// ([TowerReward.id] one of towerRareCardIds), at most one taken a climb;
  /// and the fuse card ([TowerReward.id] a skill_merges.json recipe): its
  /// two skills replaced by the recipe's result.
  rare,
  fuse,

  /// Rules 40 (tower_goblin_offers.dart): a clan's card for the goblin's
  /// machine ([TowerReward.id] one of towerGoblinOffers').
  goblin,
}

/// What lies under rules 4's gamble card (tower_rules4.dart): on a loot
/// table [gilded], [twin], [hoard], [dud], [wound] or [spill]; on a Level Up
/// table [bright], [twin], [dud], [wound] or [hex]. Saved by name: a value
/// added later goes last.
enum TowerGambleOutcome {
  /// The best piece of gear of a loot draw one chest tier up.
  gilded,

  /// Both other cards of the table (on a Level Up table each with its nudge).
  twin,

  /// Coins: 4, 6, 8 by band.
  hoard,

  /// Nothing.
  dud,

  /// 20% of max health lost (never below 1).
  wound,

  /// A potion of the bag lost (none in it: 10% of max health).
  spill,

  /// A skill card one rarity step up, with its nudge.
  bright,

  /// The next floor's foes 15% stronger.
  hex,
}

/// What the back of a gamble card tells a hero (towerGambleHintOf): nothing,
/// good, bad, or what it is (TowerRun.gambleOutcome).
enum TowerGambleHint { none, good, bad, kind }

/// The table on a rules-2 run's floor won (TowerRun.table): the loot table,
/// a Level Up table, or a clan's oath alone (tower_levelup_loot.dart).
enum TowerTableKind { loot, levelUp, oath }

/// A clan's offer on the table (v1.855; since the clans' offers their gifts,
/// docs/simulation/tower-clan-offers.md): always on the first floor won,
/// then on this share of the other floors (not a boon's, v1.860).
const double towerOathChance = 0.35;

/// The clans' offers (docs/simulation/tower-clan-offers.md §1): at
/// most this many suitors a floor, each a different clan of the run's pool.
const int towerSuitorsPerOffer = 3;

/// Standing with a clan in a run: 0 to [towerOathStep], rebuilt from the
/// cards taken (towerStandingOf). A gift taken gives its clan
/// [towerGiftStanding], each of its allies (relations.json step
/// [towerAllyRelationStep] or more) [towerAllyStanding], and takes
/// [towerRivalStanding] from each rival (step [towerRivalRelationStep] or
/// less). At [towerOathStep] the clan's oath is dealt (the user's call: 6).
const int towerOathStep = 6;
const int towerGiftStanding = 2;
const int towerAllyStanding = 1;
const int towerRivalStanding = 1;
const int towerAllyRelationStep = 6;
const int towerRivalRelationStep = 3;

/// From this floor won (#1153, the user's call: "floor-15 oath only"), a
/// climb with no oath sworn and none due by standing is offered one anyway:
/// the oath of its highest-standing clan (towerPityOathClan), on every
/// floor won that is not a boon's until one is sworn (still one a run).
/// Floor 15 is itself a boon floor ([towerBoonFloors]), so the first such
/// offer comes after floor 16.
const int towerPityOathFloor = 15;

/// The floors whose win offers a boon (v1.860, the main game's earning
/// offers): a choose-one of a skill, a die and a spell. The other floors
/// give their spoils only, and a clan's oath when one comes.
/// v2.4.0 (brief 3, option B): three more late, on 13, 23 and 28.
const Set<int> towerBoonFloors = {5, 10, 13, 15, 20, 23, 25, 28};

/// What a boon's three cards are, one of each while each has one to give.
const List<TowerRewardKind> towerBoonKinds = [
  TowerRewardKind.skill,
  TowerRewardKind.die,
  TowerRewardKind.spell,
];

/// The spoils chest's potions in the bag, as the story counts them
/// (PlayerSessionNotifier: a major potion is two).
const Map<String, int> towerSpoilsPotions = {
  'potion_minor': 1,
  'potion_major': 2,
};

/// The chest's antidote.
const String towerSpoilsAntidote = 'antidote';

/// The most potions the bag holds (v1.865, the user's pick): what a chest
/// gives past it is drunk at once, each healing the story's potion
/// (fight_numbers.dart's potionHealAmount), so a climb never ends on a
/// hoard of 20.
const int towerBagCap = 5;

/// The floor events' version new runs start with (floor events PR 1,
/// docs/proposals/tower-snakes-and-ladders.md; TowerRun.events): 1, the
/// setback, the rival and the shortcut, switched on by the user's call of
/// 12 November 2026 once UX-2's cards had shipped (v1.944); 2
/// ([towerPeacefulEvents]: the parley, the merchant and the bargain too)
/// since the user's call of 12 November 2026 (option 2 of Core's switch
/// review, v1.963). A run saved before keeps the version it started with
/// (0 plays as before the events).
const int towerEventsLive = 2;

/// The share of ordinary floors that hold a rival (floor events PR 1, the
/// proposal's "Others"): win the floor's fight within [towerRivalRounds]
/// rounds and the next floor is skipped. Only where a skip fits: the floor
/// skipped and the one landed on both ordinary floors, so a skip never
/// passes a warden or a boss.
const double towerRivalShare = .10;

/// The rounds a rival's fight is won within to skip the next floor.
const int towerRivalRounds = 3;

/// The share of ordinary floors that hold a setback (floor events PR 1,
/// the proposal's option (a), cap 1): after the win and the card, the
/// story's d20 check. Pass, a potion; fail, down 1 to 3 floors (drawn and
/// shown before the roll), never below the floor after the last gate
/// beaten. Measured: passed 71% of the time, about a point off the top.
const double towerSetbackShare = .20;

/// The setbacks a run may take: with none left, the test is not offered.
const int towerSetbacksPerRun = 1;

/// The ability each setback's check reads, by floor in turn (floor 1
/// strength, 2 dexterity, 3 wisdom, 4 strength...).
const List<String> towerSetbackAbilities = ['strength', 'dexterity', 'wisdom'];

/// The setback check's DC: this on floors 1 to 6, one more every
/// [towerSetbackDcFloors] floors (10 to 14).
const int towerSetbackDcBase = 10;
const int towerSetbackDcFloors = 6;

/// The most floors a setback falls (1 to this, drawn).
const int towerSetbackMaxFall = 3;

/// The share of ordinary floors that hold a shortcut (floor events PR 2,
/// the proposal's "Shortcut floors" and recommended set): before the fight,
/// fight the floor's foe as an Elite (a pack one foe more) and skip 1 to
/// [towerSetbackMaxFall] floors (drawn, shown), never past the floor before
/// the next gate; won, the floor's spoils and card and a card on landing;
/// lost, the run ends. Only where a skip fits.
const double towerShortcutShare = .15;

/// The draw of the floors you may get past without fighting, and of the
/// stores (floor events PR 3, docs/proposals/tower-peaceful-floors-and-stores.md):
/// one more draw per floor on the board stream, at this index plus the
/// floor (towerRandom), so no draw of the floor events moves. Only on an
/// ordinary floor from [towerPeacefulFirstFloor] to the one below the top
/// that holds no floor event. Its ranges, in this order: a parley under
/// [towerParleyShare] (0 to .15), a merchant in the next
/// [towerMerchantShare] (.15 to .20), a bargain in the next
/// [towerBargainShare] (.20 to .30; floor events PR 4); nothing above.
/// Only in a run playing [towerPeacefulEvents] or more.
const int towerPeacefulDraw = 3000;

/// The first floor the draw above may hold one (floor 1 deals the first
/// oath).
const int towerPeacefulFirstFloor = 2;

/// The share of those floors that hold a parley (floor events PR 3): before
/// the fight, a guardian of a clan (drawn from [towerClans]) bars the way.
/// Talk, the setback's d20 check (its DC, [towerParleyAbilities] by floor),
/// or pass with no roll when sworn to the guardian's clan: past the floor,
/// its level and its marks given (by height), its spoils, its card and its
/// recovery given up. A talk failed, or a fight chosen: the floor's fight.
const double towerParleyShare = .15;

/// The ability each parley's talk reads, by floor in turn (floor 1
/// charisma, 2 wisdom, 3 dexterity, 4 charisma...).
const List<String> towerParleyAbilities = ['charisma', 'wisdom', 'dexterity'];

/// The share of those floors whose landing holds a merchant (floor events
/// PR 4): on the landing after the floor's win and its card, before the
/// next fight, a merchant of a clan (drawn from [towerClans]) sells its
/// stock ([towerSalvePrice], [towerBundlePrice], towerBoonPrice) for the
/// run's Tower coins (v2.10.0; TowerRun.coins; before, its marks), at half price
/// (rounded up) to a hero sworn to its clan. It takes no floor of its own.
const double towerMerchantShare = .05;

/// The merchant's share from rules 22 (the user's "show him more often",
/// 12 December 2026): .15 of those floors, about 2.35 merchants by the fire
/// in a full climb (.78 at .05), the fixed shops of floors 10, 19 and 20
/// besides. The bargain keeps its [towerBargainShare] after it.
const double towerR22MerchantShare = .15;

/// The merchant's share of the peaceful draw on rules [rules].
double towerMerchantShareOf(int rules) =>
    rules >= towerQuietEarlyRules ? towerR22MerchantShare : towerMerchantShare;

/// The share of those floors whose landing holds a bargain (floor events
/// PR 4): [towerBargainHealthShare] of the max health, for the rest of the
/// run, for [towerBargainPoints] to the calling's damage stat. Taken or
/// refused, once.
const double towerBargainShare = .10;

/// The floors whose landing always holds a merchant (floor events PR 4: a
/// shop room after each boss below the top). Its clan is drawn on the
/// floor's own index of the peaceful draw ([towerPeacefulDraw] + floor),
/// which a gate floor never otherwise reads.
const Set<int> towerShopFloors = {10, 20};

/// The merchant's salve: its price in coins (v2.10.0, brief 6's option A:
/// the stall takes Tower coins, TowerRun.coins; it was 3 marks) and the
/// share of the max health it heals.
const int towerSalvePrice = 4;
const double towerSalveShare = .40;

/// The merchant's potion bundle: its price in coins (v2.10.0; it was 4
/// marks) and the potions it puts in the bag (up to the bag's cap,
/// towerBagCapOf).
const int towerBundlePrice = 5;
const int towerBundlePotions = 2;

/// The bargain's price, a share of the max health as it stands when it is
/// taken (at least 1), cut for the rest of the run, and the points it gives
/// the calling's damage stat.
const double towerBargainHealthShare = .10;
const int towerBargainPoints = 1;

/// The rarity steps, lowest first, and each band's odds (floors 1-9,
/// 11-19, 21-29); a boss or warden floor draws one step up.
const List<List<double>> towerRarityOdds = [
  [.60, .35, .05, 0],
  [.25, .45, .27, .03],
  [.05, .35, .50, .10],
];

/// skills.json's rarities by step: the top step holds epic and legendary.
/// The skills no Tower card may offer, by the field that marks them in
/// skills.json: the foes' own moves (enemyOnly), a clan's secret
/// (hiddenClan), a sub-clan's skill (subclanId), a fusion (fusionOf), an
/// ascension (ascendsSkillID) and a legendary only a merge makes
/// (unlockedViaMergeOnly). Each is earned another way, or never by a hero.
const List<String> towerSkillNeverOffered = [
  'enemyOnly',
  'hiddenClan',
  'subclanId',
  'fusionOf',
  'ascendsSkillID',
  'unlockedViaMergeOnly',
  // The peoples' skills (2.10.565): the starting die's sixth face, never a
  // card nor a rank-up (people_core.dart).
  'peopleSkill',
];

/// Whether [skill] (a skills.json record) may be offered on a Tower card at
/// all (v2.10.382: before it, the pools read only rarity, calling, people and
/// prerequisite, so a foe's Plague Bite could be dealt): none of
/// [towerSkillNeverOffered], and not a basic face's skill (its calling
/// "basic", tower_basic_skills.dart). The calling, people, rarity and
/// prerequisite are the pools' own checks.
bool towerSkillOfferable(Map<dynamic, dynamic> skill) {
  if (skill['restrictedProfessionID'] == 'basic') return false;
  for (final field in towerSkillNeverOffered) {
    final v = skill[field];
    if (v == null || v == false || v == '' || (v is List && v.isEmpty)) {
      continue;
    }
    return false;
  }
  return true;
}

/// Whether a held [skill] may still be raised by a rank-up card (v2.10.385):
/// not one a hero never earns in the Tower at all (a foe's, a clan secret, a
/// sub-clan's, a fusion, an ascension), which an old save may hold from
/// before v2.10.382. A merge-only legendary is earned in the Tower (the fuse
/// card, tower_rare_cards.dart) and is raised as any skill.
bool towerSkillRaisable(Map<dynamic, dynamic> skill) {
  for (final field in towerSkillNeverOffered) {
    if (field == 'unlockedViaMergeOnly') continue;
    final v = skill[field];
    if (v == null || v == false || v == '' || (v is List && v.isEmpty)) {
      continue;
    }
    return false;
  }
  return true;
}

const List<List<String>> towerSkillRarities = [
  ['common'],
  ['uncommon'],
  ['rare'],
  ['epic', 'legendary'],
];

/// Dice never offered: the companions' own, and calling mastery's
/// sidegrade dice (tower_mastery.dart: earned, never drawn).
const Set<String> towerExcludedDice = {
  'liora_die',
  'vess_die',
  'grosh_die',
  'tobin_die',
  'malrik_die',
  'warrior_mastery_die',
  'rogue_mastery_die',
  'ranger_mastery_die',
  'mage_mastery_die',
  'cleric_mastery_die',
};

/// Marks: a floor cleared, a warden beaten, a boss beaten (10, 20), the
/// top, an offer refused.
const int towerMarksPerFloor = 1;
const int towerMarksPerWarden = 2;
const int towerMarksPerBoss = 5;
const int towerMarksForTop = 15;
const int towerMarksPerRefusal = 1;

/// The coins a card table refused pays at once (v2.10.220, the user's call:
/// refusing earns coins during the climb, not a mark at its end); a small
/// purse's worth, so taking a card stays the better choice.
const int towerCoinsPerRefusal = 2;

/// The six main clans a run may be sworn to.
const List<String> towerClans = [
  'dominion',
  'vigil',
  'compact',
  'mire',
  'crows',
  'penitents',
];

/// Open before any unlock.
const Set<String> towerStartProfessions = {'warrior', 'mage', 'rogue'};
const Set<String> towerStartClans = {'dominion', 'mire', 'penitents'};

/// The clans a run may be offered before any is unlocked, in order.
const List<String> towerStartClanPool = ['dominion', 'mire', 'penitents'];

/// What an unlock opens.
enum TowerUnlockKind { startDie, clan, startItem, profession }

/// One entry of the unlock tree.
class TowerUnlock {
  const TowerUnlock(this.id, this.kind, this.value, this.cost, {this.needs});

  /// Its id, the save's and the screen's.
  final String id;
  final TowerUnlockKind kind;

  /// The die, clan, item or profession it opens.
  final String value;
  final int cost;

  /// The unlock it needs bought first, if any.
  final String? needs;
}

/// The first unlock tree (Narrative's ten, the-tower-names.md), cheapest
/// first. The Shield first at 10, the Flame Die at 15 (v2.10.326, the
/// user's "Shield first and cheaper": the Shield is the step a player
/// feels, +4 floors; the Flame Die under 1).
const List<TowerUnlock> towerUnlocks = [
  TowerUnlock('shield_t5', TowerUnlockKind.startItem, 'shield_t5', 10),
  TowerUnlock('crows', TowerUnlockKind.clan, 'crows', 10),
  TowerUnlock('flame_die', TowerUnlockKind.startDie, 'flame_die', 15),
  TowerUnlock('cleric', TowerUnlockKind.profession, 'cleric', 15),
  TowerUnlock('tide_die', TowerUnlockKind.startDie, 'tide_die', 20,
      needs: 'flame_die'),
  TowerUnlock('vigil', TowerUnlockKind.clan, 'vigil', 20, needs: 'crows'),
  TowerUnlock('sword_t4', TowerUnlockKind.startItem, 'sword_t4', 25,
      needs: 'shield_t5'),
  TowerUnlock('ranger', TowerUnlockKind.profession, 'ranger', 25,
      needs: 'cleric'),
  TowerUnlock('compact', TowerUnlockKind.clan, 'compact', 30, needs: 'vigil'),
  TowerUnlock('tearglass_die', TowerUnlockKind.startDie, 'tearglass_die', 40,
      needs: 'tide_die'),
];

/// What the first unlock a player buys costs, whichever it is (v2.10.326):
/// a first climb's marks pay it, so the first unlock comes after one climb.
const int towerFirstUnlockCost = 6;

/// The unlock [id], or null.
TowerUnlock? towerUnlockOf(String id) {
  for (final u in towerUnlocks) {
    if (u.id == id) return u;
  }
  return null;
}

/// The Tower's own faces of its three dice unlocks (the Tower review,
/// docs/proposals/tower-mechanics-review.md §2.1 (c)): each a side-grade of
/// the starter die, where the game's (dice.json, sold in the story's shops
/// and left as they are) were all worse. Each face is one of the die's own
/// (`from`, by its name: its name, element and keywords kept) with its
/// type, value or weight changed; the die keeps its size. Only the Tower
/// reads them ([towerDiceTable], TowerData.dice).
/// - flame d8, a mage's: six Skill and Attack faces of eight, no heal;
/// - tide d8, a cleric's: a big heal, a guard, two strikes;
/// - tearglass d12: bigger values, one Defend and one Heal face.
const Map<String, List<Map<String, Object>>> towerDieFaces = {
  'flame_die': [
    {'from': 'Fireball', 'weight': 1.0},
    {'from': 'Ember Slash', 'value': 3},
    {'from': 'Profession Technique', 'weight': 1.0},
    {'from': 'Meteor', 'weight': 0.8},
    {'from': 'Profession Technique', 'weight': 1.0},
    {'from': 'Profession Technique', 'weight': 1.0},
    {'from': 'Strike', 'value': 3},
    {'from': 'Profession Technique', 'weight': 1.0},
  ],
  'tide_die': [
    {'from': 'Cleansing Wave', 'value': 5, 'weight': 0.6},
    {'from': 'Riptide Slash', 'value': 3},
    {'from': 'Tide Wall', 'value': 3, 'weight': 0.6},
    {'from': 'Holy Light', 'weight': 0.8},
    {'from': 'Purify', 'weight': 0.4},
    {'from': 'Heavy Strike', 'weight': 0.8},
    {'from': 'Strike', 'value': 3},
    {'from': 'Profession Technique', 'weight': 1.0},
  ],
  'tearglass_die': [
    {'from': 'Glass Edge', 'value': 6},
    {'from': 'Guard', 'value': 3, 'weight': 0.5},
    {'from': 'Riftcut', 'weight': 0.8},
    {'from': 'Seal the Crack', 'value': 5, 'weight': 0.5},
    {'from': 'Blank Facet', 'weight': 1.0},
    {'from': 'Final Shard', 'weight': 0.6},
    {'from': 'Strike', 'value': 6},
    {'from': 'Glass Edge', 'value': 6},
    {'from': 'Blank Facet', 'weight': 1.0},
    {'from': 'Strike', 'value': 6},
    {'from': 'Glass Edge', 'value': 6},
    {'from': 'Strike', 'value': 6},
  ],
};

/// [dice] (dice.json's records) as the Tower rolls them: the dice of
/// [towerDieFaces] with their Tower faces, the others as they are, and every
/// Steady face plain and worth [towerSteadyFaceBonus] more ([towerPlainSteadyFace],
/// v2.10.442). [dice] itself is left as it is.
Map<String, dynamic> towerDiceTable(Map<String, dynamic> dice) {
  final faced = !towerDieFaces.keys.any(dice.containsKey)
      ? dice
      : {
          for (final MapEntry(:key, :value) in dice.entries)
            key: switch ((towerDieFaces[key], value)) {
              (final List<Map<String, Object>> faces, final Map die) => {
                  ...die.cast<String, dynamic>(),
                  'faces': [
                    for (final face in faces)
                      {
                        ...?towerFaceNamed(die, face['from']),
                        for (final MapEntry(:key, :value) in face.entries)
                          if (key != 'from') key: value,
                      },
                  ],
                },
              _ => value,
            },
        };
  if (!faced.values.any(_holdsSteady)) return faced;
  return {
    for (final MapEntry(:key, :value) in faced.entries)
      key: value is Map && _holdsSteady(value)
          ? {
              ...value.cast<String, dynamic>(),
              'faces': [
                for (final face in (value['faces'] as List?) ?? const [])
                  face is Map ? towerPlainSteadyFace(face) : face,
              ],
            }
          : value,
  };
}

/// What a Steady face was worth more (face_keywords.dart's steadyBonus),
/// kept by the Tower's plain faces (towerPlainSteadyFace).
const int towerSteadyFaceBonus = 1;

bool _holdsSteady(Object? die) =>
    die is Map &&
    ((die['faces'] as List?) ?? const []).any((f) => f is Map && _isSteady(f));

bool _isSteady(Map face) =>
    ((face['keywords'] as List?) ?? const []).contains('steady');

/// A Tower die's [face] (v2.10.442, QA's play of 2.10.411): a Steady face
/// locks itself as it lands and ends a lone die's rerolls (the clans' dice,
/// the iron, bulwark, headsman and chorus dice), so in the Tower it is a plain
/// face worth [towerSteadyFaceBonus] more, which a player may still roll away. The
/// story's Steady is unchanged. Any other face as it is.
Map<String, dynamic> towerPlainSteadyFace(Map face) {
  final out = face.cast<String, dynamic>();
  if (!_isSteady(face)) return out;
  return {
    ...out,
    'keywords': [
      for (final k in (face['keywords'] as List?) ?? const [])
        if (k != 'steady') k,
    ],
    'value': ((face['value'] as num?)?.toInt() ?? 0) + towerSteadyFaceBonus,
  };
}

/// A copy of the face of [die] named [name] (faceName), or null.
Map<String, dynamic>? towerFaceNamed(Map die, Object? name) {
  for (final face in (die['faces'] as List?) ?? const []) {
    if (face is Map && face['faceName'] == name) {
      return {...face.cast<String, dynamic>()};
    }
  }
  return null;
}

/// The foes as the Tower fights them, where the story's were retuned after
/// the Tower's curve was set (v1.926, the story difficulty review's findings
/// 5 to 7, enemies.json): the Tower keeps their stats as they were, so the
/// story's walls coming down does not move the climb (v1.922's curve). Each
/// entry: the fields replaced, and `moves` the chance of each skill move
/// (skillID -> chance). Only the Tower reads them ([towerEnemyRecord],
/// TowerData.enemies, the floor's fight).
const Map<String, Map<String, Object>> towerEnemyStats = {
  'inquisition_soldier': {
    'maxHealth': 30,
    'moves': {'brace': 25},
  },
  'inquisition_auxiliary': {'maxHealth': 24},
  'drowned_pilgrim': {'maxHealth': 33, 'damage': 4},
  'void_hound': {
    'maxHealth': 27,
    'guile': 4,
    'moves': {'pack_howl': 20},
  },
  'dock_overseer': {'maxHealth': 22, 'damage': 3, 'guile': 2},
  'hollow_court_inquisitor': {'maxHealth': 46},
};

/// [record], foe [id]'s (enemies.json, localized or not), as the Tower
/// fights it: its [towerEnemyStats] put back, the rest as it is. [record]
/// itself is left as it is.
Map<String, dynamic> towerEnemyRecord(String id, Map<String, dynamic> record) {
  final stats = towerEnemyStats[id];
  if (stats == null) return record;
  final moves = stats['moves'] as Map<String, int>?;
  return {
    ...record,
    for (final MapEntry(:key, :value) in stats.entries)
      if (key != 'moves') key: value,
    if (moves != null && record['skillMoves'] is List)
      'skillMoves': [
        for (final move in record['skillMoves'] as List)
          if (move is Map && moves[move['skillID']] != null)
            {...move.cast<String, dynamic>(), 'chance': moves[move['skillID']]}
          else
            move,
      ],
  };
}

/// [enemies] (enemies.json's records) as the Tower fights them
/// ([towerEnemyRecord]). [enemies] itself is left as it is.
Map<String, dynamic> towerEnemyTable(Map<String, dynamic> enemies) {
  if (!towerEnemyStats.keys.any(enemies.containsKey)) return enemies;
  return {
    for (final MapEntry(:key, :value) in enemies.entries)
      key: value is Map<String, dynamic> ? towerEnemyRecord(key, value) : value,
  };
}

// Heat (v2.9.0, docs/simulation/tower-heat.md, the user's call on Core's
// docs/proposals/tower-heat.md): five named curses a climb may carry, each
// level adding one to those below it. A run's heat is TowerRun.heat, fixed
// for the climb; heat 0 is the plain climb, every number as it was.

/// One level of Heat: its number (1..[towerHeatMax]), its id, and the keys
/// of its name and curse line in app_strings.dart (`tower_heat_<id>`,
/// `tower_heat_<id>_line`).
class TowerHeatLevel {
  const TowerHeatLevel(this.heat, this.id);

  final int heat;
  final String id;

  String get nameKey => 'tower_heat_$id';
  String get lineKey => 'tower_heat_${id}_line';
}

/// The five levels, in order (Narrative's names).
const List<TowerHeatLevel> towerHeatLevels = [
  TowerHeatLevel(_towerHeatEmbers, 'embers'),
  TowerHeatLevel(_towerHeatSmoke, 'smoke'),
  TowerHeatLevel(towerHeatFlame, 'flame'),
  TowerHeatLevel(towerHeatPyre, 'pyre'),
  TowerHeatLevel(_towerHeatAsh, 'ash'),
];

/// The level of Heat [heat] (1..[towerHeatMax]), or null (0, the plain
/// climb, has none).
TowerHeatLevel? towerHeatLevelOf(int heat) =>
    !towerIsCarte(heat) && heat >= 1 && heat <= towerHeatMax
        ? towerHeatLevels[heat - 1]
        : null;

/// The plain climb's name and line keys (heat 0, the picker's first step).
const String towerHeatPlainKey = 'tower_heat_plain';
const String towerHeatPlainLineKey = 'tower_heat_plain_line';

/// The level each curse comes in at (a run at that heat or above has it).
/// Embers: every foe [towerHeatFoeScale].
const int _towerHeatEmbers = 1;

/// Smoke: [_towerHeatPeakAffixes] more forced affix on every warden and boss
/// (floors 5, 10, 15, 20, 25, 30).
const int _towerHeatSmoke = 2;

/// Flame: [towerHeatRecoveryShare] of max health back after a floor (was
/// towerRecoveryShare), and an Elite [_towerHeatEliteBonus] more often on
/// the ordinary floors from [towerHeatUpperFloor] to 29.
const int towerHeatFlame = 3;

/// Pyre: the foes [towerHeatPyreFoeScale] from [towerHeatUpperFloor] up,
/// the floors of [towerHeatCutBoons] give nothing (no boon, no
/// clan's offer in its place), the late oath from
/// [towerHeatPityOathFloor] (was towerPityOathFloor).
const int towerHeatPyre = 4;

/// Ash: the foes [towerHeatAshFoeScale] from [towerHeatUpperFloor] up (in
/// place of Embers' factor there), and a gift takes
/// [towerHeatRivalStanding] from each rival (was towerRivalStanding).
const int _towerHeatAsh = 5;

/// The highest level.
const int towerHeatMax = _towerHeatAsh;

/// Heat à la carte (tower_heat_carte.dart; the user's go of 3 December
/// 2026, H2): a climb picks 2 or 3 of the five Heat rules instead of a
/// ladder level, fixed for the whole climb. Its TowerRun.heat is then
/// [towerCarteBase] plus one bit a rule picked (bit [level] - 1), so every
/// floor, save and cache keyed by the heat stays as it is; a ladder heat is
/// 0 to [towerHeatMax].
const int towerCarteBase = 100;

/// Whether [heat] is an à la carte climb's ([towerCarteBase] and its bits).
bool towerIsCarte(int heat) => heat > towerCarteBase;

/// Whether the rule of Heat level [level] (1 Embers ... 5 Ash) is in force
/// at [heat]: on the ladder, from its level up; à la carte, when picked.
bool towerHeatHas(int heat, int level) => towerIsCarte(heat)
    ? (heat - towerCarteBase) & (1 << (level - 1)) != 0
    : heat >= level;

/// The fewest and the most rules an à la carte climb picks.
const int towerCartePicksMin = 2;
const int towerCartePicksMax = 3;

/// The first rules an à la carte climb may be begun on (towerStart reads
/// a carte heat on older rules as the plain climb); climbs begun before
/// keep their ladder.
const int towerCarteRules = 16;

/// Whether [heat] is a ladder level (0..[towerHeatMax]) or a well-formed
/// à la carte climb ([towerCartePicksMin] to [towerCartePicksMax] rules).
bool towerHeatValid(int heat) {
  if (heat >= 0 && heat <= towerHeatMax) return true;
  final mask = heat - towerCarteBase;
  if (mask <= 0 || mask >= 1 << towerHeatMax) return false;
  var picks = 0;
  for (var m = mask; m != 0; m >>= 1) {
    picks += m & 1;
  }
  return picks >= towerCartePicksMin && picks <= towerCartePicksMax;
}

/// [heat] as a run keeps it: a ladder level clamped to 0..[towerHeatMax],
/// a valid à la carte heat as it is, any other the plain climb (0).
int towerHeatKept(int heat) => towerIsCarte(heat)
    ? (towerHeatValid(heat) ? heat : 0)
    : heat.clamp(0, towerHeatMax);

/// Embers' factor on every foe, every floor (brief 7's ×1.05, measured).
const double towerHeatFoeScale = 1.05;

/// Ash's factor on the foes of floors [towerHeatUpperFloor] to 30. The
/// note's 1.10 left the top at 8.4% with every unlock (seeds 1 to 2000,
/// over its 3 to 7% band); 1.12, with Flame's [towerHeatRecoveryShare],
/// 6.8% (1.14 gave 6.2% and floor 26 over 13%).
const double towerHeatAshFoeScale = 1.12;

/// Pyre's factor on the foes of floors [towerHeatUpperFloor] to 30, on top
/// of Embers' (and of Ash's at Heat 5): the user's power lever beside
/// option (a). Every unlock, seeds 1 to 2000: 1.03 cost 2.6 points of top
/// (Heat 3 10.8% to 8.3%), 1.04 3.5 (7.35%; 4.2 on seeds 10001 to 12000),
/// with Ash at 4.6%.
const double towerHeatPyreFoeScale = 1.04;

/// The first floor of the upper Tower, where Flame's Elites and Ash's
/// factor begin (floors 1 to 10 stay gentle).
const int towerHeatUpperFloor = 11;

/// Smoke's affixes added on a warden's or boss's floor.
const int _towerHeatPeakAffixes = 1;

/// Flame's share of max health back after a floor won. The note's .08 cost
/// 2.8 points of top (15.4% to 12.6% with every unlock, seeds 1 to 2000,
/// under the 3-point band); .05, 11.8%.
const double towerHeatRecoveryShare = .05;

/// Flame's Elite chance added on an ordinary floor of the upper Tower.
const double _towerHeatEliteBonus = .05;

/// Rules 6's Heat ladder (N4, docs/proposals/tower-plan-rules6.md), in place
/// of the five above on a climb of rules [towerRetuneRules] or more: Embers
/// cost 3.5 points of top and Smoke and Flame barely moved it; measured
/// with every unlock, Heat 0 to 5: 12.05 / 10.2 / 8.05 / 6.1 / 3.9 / 1.45%.
const double towerRetuneHeatFoeScale = 1.02;
const int _towerRetuneHeatPeakAffixes = 2;
const double _towerRetuneHeatEliteBonus = .10;
const double towerRetuneHeatPyreFoeScale = 1.03;
const double towerRetuneHeatAshFoeScale = 1.09;

/// Rules 8's Heat (the user's call on the pouch proposal): Embers and
/// Flame each cost 3 to 4 points of top against the step before (on rules
/// 7 they cost 2.4 and 1.95 with the pouches off, 1.7 and 0.8 with them
/// on, QA's sweep), by their own knobs only. Read behind `rules >=
/// towerHeatRules`: a climb begun on rules 1 to 7 keeps its ladder.
/// Measured with the pouches off, every unlock, seeds 1 to 4000 pooled,
/// Heat 0 to 5: rules 7 11.95 / 9.55 / 7.20 / 5.25 / 3.23 / 1.48%; rules 8
/// 11.95 / 8.85 / 6.25 / 3.17 / 1.68 / 0.97% (seeds 1 to 2000: 11.90 /
/// 8.50 / 6.80 / 3.15 / 1.60 / 0.95%).
const int towerHeatRules = 8;

/// Rules 8's Embers: every foe this factor (rules 6 and 7:
/// [towerRetuneHeatFoeScale], 1.02). Heat 1's top, seeds 1 to 2000: 9.50%
/// at 1.02, 8.50% at 1.035 (this), 6.75% at 1.045, 5.95% at 1.055.
const double towerR8HeatFoeScale = 1.035;

/// Rules 8's Flame: the Elite chance added on an ordinary floor of the
/// upper Tower (rules 6 and 7: [_towerRetuneHeatEliteBonus], .10). With
/// rules 8's Embers, Heat 3's top (seeds 1 to 2000, Heat 2 6.80%): 4.80%
/// at .10, 4.75% at .20, 4.35% at .30, 3.50% at .50; seeds 1 to 4000
/// (Heat 2 6.25%): 3.42% at .50, 3.17% at .60 (this), 2.60% at .70.
/// Flame's other knob, the health back after a floor (.05), moved less:
/// 4.50% at .03, 3.95% at 0.
const double towerR8HeatEliteBonus = .60;

/// Rules 9's Heat (the Manager's brief after QA's re-sweep, docs/qa/
/// tower-pouch-2.10.72.md: Smoke, Pyre and Ash cheap): every step costs at
/// least two points of top, with every unlock and the pouches off. Rules
/// 8 cost 3.10 / 2.60 / 3.08 / 1.49 / 0.71 points from Embers to Ash
/// (11.95 / 8.85 / 6.25 / 3.17 / 1.68 / 0.97%, seeds 1 to 4000 pooled), so
/// Ash had nothing left to take: the top of the first steps is raised and
/// the last made harder. Read behind `rules >= towerHeatRules9`: a climb
/// begun on rules 1 to 8 keeps its ladder; Heat 0 is rules 8's.
/// Measured (the same seeds): 11.95 / 9.62 / 7.05 / 4.83 / 2.60 / 0.23%,
/// steps 2.33 / 2.57 / 2.22 / 2.23 / 2.37. Tried: Embers 1.025, Flame
/// .30, Pyre 1.06, Ash 1.20: 9.22 / 6.65 / 4.42 / 1.80 / 0.30 (Ash 1.50);
/// Flame .25, Pyre 1.05, Ash 1.24: Heat 3 to 5 4.47 / 1.88 / 0.28 (the
/// Pyre factor moves little: its cost is the boons it cuts).
const int towerHeatRules9 = 9;

/// Rules 9's Embers: every foe this factor (rules 8: [towerR8HeatFoeScale]).
const double towerR9HeatFoeScale = 1.022;

/// Rules 9's Flame: the Elite chance added on an ordinary floor of the
/// upper Tower (rules 8: [towerR8HeatEliteBonus]).
const double towerR9HeatEliteBonus = .25;

/// Rules 9's Pyre: the upper Tower's foes this factor (rules 6 to 8:
/// [towerRetuneHeatPyreFoeScale], the same).
const double towerR9HeatPyreFoeScale = 1.03;

/// Rules 9's Ash: the upper Tower's foes this factor in place of Embers'
/// (rules 6 to 8: [towerRetuneHeatAshFoeScale], 1.09).
const double towerR9HeatAshFoeScale = 1.30;

/// Rules 15's Heat (the user's answer to Core's deep review, 3 December
/// 2026: ease both): read behind `rules >= towerHeatRules15`, a climb begun
/// on rules 14 or before keeps its ladder.
/// - Smoke: the floor-10 boss takes [towerR15SmokeFirstBossAffixes] more
///   affix, not rules 6's two (it was Smoke's wall: about 10% of climbs died
///   there, against 2 to 3% at the other Heats); the wardens and the later
///   bosses keep two.
/// - Ash: the upper Tower's foes [towerR15HeatAshFoeScale] in place of rules
///   9's 1.30 (the top was 0.2%), and Ash's own rule on floors 1 to 10, so
///   the climb is Ash from its first floor: their foes
///   [towerR15AshLowerFoeScale] on top of Embers'. Aimed at 1 to 2% of
///   wins with every unlock.
const int towerHeatRules15 = 15;

/// The floor of the first boss, Smoke's eased one on rules 15.
const int towerR15SmokeBossFloor = 10;

/// Rules 15's Smoke: the affixes added to the floor-10 boss.
const int towerR15SmokeFirstBossAffixes = 1;

/// Rules 15's Ash: the upper Tower's foes this factor (rules 9:
/// [towerR9HeatAshFoeScale]).
///
/// With every unlock at Heat 5, seeds 1 to 2000, every calling: 1.20 left
/// 1.31% of wins, 1.15 2.16%; 1.18 sits between (rules 9's 1.30: 0.2%).
const double towerR15HeatAshFoeScale = 1.18;

/// Rules 15's Ash on floors 1 to 10: their foes this factor on top of
/// Embers'.
const double towerR15AshLowerFoeScale = 1.05;

/// Pyre's boon floors taken away. Since v2.9.x (the user's option (a),
/// docs/simulation/tower-heat.md) they give nothing at all: with the clans'
/// offer dealt in the boon's place, Pyre cost 0.7 points of top.
const Set<int> towerHeatCutBoons = {13, 23};

/// Pyre's late oath floor.
const int towerHeatPityOathFloor = 18;

/// Ash's standing a gift takes from each rival clan.
const int towerHeatRivalStanding = 2;

/// The marks a run banks, raised this share a level of Heat (rounded down,
/// [towerHeatMarksOf]).
const double towerHeatMarks = .25;

/// The factor on floor [floor]'s foes at [heat] (1 at heat 0): Embers'
/// (Ash's on the upper Tower), times Pyre's on the upper Tower; on rules
/// [rules] 6 and up, rules 6's ([towerRetuneHeatFoeScale] ...); on rules 8
/// Embers' is [towerR8HeatFoeScale].
double towerHeatScaleOf(int heat, int floor, {int rules = 1}) =>
    _towerHeatScaleOf(heat, floor, rules: rules) *
    (rules >= towerLootEveryRules
        ? (towerHeatHas(heat, _towerHeatEmbers)
                ? towerLootEveryEmbersScale
                : 1.0) *
            (towerHeatHas(heat, _towerHeatSmoke)
                ? towerLootEverySmokeScale
                : 1.0)
        : 1.0);

/// Rules 17's own Embers and Smoke on every foe (their loot every 3 floors
/// left Heat 1 and 2 too close to the plain climb: 0.36 and 0.29 floors,
/// QA's heat ladder asks 0.4 a step).
const double towerLootEveryEmbersScale = 1.03;
const double towerLootEverySmokeScale = 1.03;

double _towerHeatScaleOf(int heat, int floor, {int rules = 1}) {
  final retune = rules >= towerRetuneRules;
  final nine = rules >= towerHeatRules9;
  final fifteen = rules >= towerHeatRules15;
  return (towerHeatHas(heat, _towerHeatAsh) && floor >= towerHeatUpperFloor
          ? (fifteen
              ? towerR15HeatAshFoeScale
              : nine
                  ? towerR9HeatAshFoeScale
                  : retune
                      ? towerRetuneHeatAshFoeScale
                      : towerHeatAshFoeScale)
          : towerHeatHas(heat, _towerHeatEmbers)
              ? (nine
                  ? towerR9HeatFoeScale
                  : rules >= towerHeatRules
                      ? towerR8HeatFoeScale
                      : retune
                          ? towerRetuneHeatFoeScale
                          : towerHeatFoeScale)
              : 1.0) *
      (fifteen &&
              towerHeatHas(heat, _towerHeatAsh) &&
              floor < towerHeatUpperFloor
          ? towerR15AshLowerFoeScale
          : 1.0) *
      (towerHeatHas(heat, towerHeatPyre) && floor >= towerHeatUpperFloor
          ? (nine
              ? towerR9HeatPyreFoeScale
              : retune
                  ? towerRetuneHeatPyreFoeScale
                  : towerHeatPyreFoeScale)
          : 1.0);
}

/// The affixes added to a floor of [kind] at [heat] (rules 6:
/// [_towerRetuneHeatPeakAffixes]; rules 15: the floor-10 boss
/// [towerR15SmokeFirstBossAffixes]). [floor], the floor's number.
int towerHeatAffixesOf(int heat, TowerFloorKind kind,
        {int rules = 1, int floor = 0}) =>
    towerHeatHas(heat, _towerHeatSmoke) && kind != TowerFloorKind.fight
        ? (rules >= towerHeatRules15 &&
                kind == TowerFloorKind.boss &&
                floor == towerR15SmokeBossFloor
            ? towerR15SmokeFirstBossAffixes
            : rules >= towerRetuneRules
                ? _towerRetuneHeatPeakAffixes
                : _towerHeatPeakAffixes)
        : 0;

/// The share of max health back after a floor won at [heat].
double towerRecoveryShareOf(int heat) => towerHeatHas(heat, towerHeatFlame)
    ? towerHeatRecoveryShare
    : towerRecoveryShare;

/// The Elite chance of a lone foe on floor [floor] (its budget's [base])
/// at [heat]: Flame's [_towerHeatEliteBonus] on the ordinary floors from
/// [towerHeatUpperFloor] (the top boss's floor has no Elite; rules 6:
/// [_towerRetuneHeatEliteBonus]; rules 8: [towerR8HeatEliteBonus]).
double towerEliteChanceOf(int heat, int floor, double base, {int rules = 1}) =>
    towerHeatHas(heat, towerHeatFlame) &&
            floor >= towerHeatUpperFloor &&
            floor < towerTop
        ? base +
            (rules >= towerHeatRules9
                ? towerR9HeatEliteBonus
                : rules >= towerHeatRules
                    ? towerR8HeatEliteBonus
                    : rules >= towerRetuneRules
                        ? _towerRetuneHeatEliteBonus
                        : _towerHeatEliteBonus)
        : base;

/// The floors whose win offers a boon at [heat].
Set<int> towerBoonFloorsOf(int heat) => towerHeatHas(heat, towerHeatPyre)
    ? towerBoonFloors.difference(towerHeatCutBoons)
    : towerBoonFloors;

/// The floors whose win offers nothing at all at [heat] (Pyre's
/// [towerHeatCutBoons]: no boon, no clan's offer, no oath).
Set<int> towerHeatEmptyFloorsOf(int heat) =>
    towerHeatHas(heat, towerHeatPyre) ? towerHeatCutBoons : const {};

/// The late oath's floor at [heat].
int towerPityOathFloorOf(int heat) => towerHeatHas(heat, towerHeatPyre)
    ? towerHeatPityOathFloor
    : towerPityOathFloor;

/// The standing a gift takes from each rival clan at [heat].
int towerRivalStandingOf(int heat) => towerHeatHas(heat, _towerHeatAsh)
    ? towerHeatRivalStanding
    : towerRivalStanding;

/// The marks multiplier at [heat]: 1, 1.25, 1.5 ... 2.25 (for the screens'
/// "Marks ×1.25"; [towerHeatMarksOf] pays them); à la carte, 1 plus the
/// picked rules' weights ([towerCarteWeights]).
double towerHeatMarksFactor(int heat) => towerIsCarte(heat)
    ? 1 +
        [
          for (var level = 1; level <= towerHeatMax; level++)
            if (towerHeatHas(heat, level)) towerCarteWeights[level - 1],
        ].fold<double>(0, (sum, w) => sum + w)
    : 1 + towerHeatMarks * heat;

/// Heat à la carte's marks weight of each rule, Embers to Ash (the user's
/// go of 3 December 2026 on Core's sketch).
const List<double> towerCarteWeights = [.20, .20, .25, .25, .40];

/// [marks] raised for [heat] ([towerHeatMarks] a level, rounded down); on
/// rules [rules] 6 and up times [_towerMarksScale] too, rounded down once.
int towerHeatMarksOf(int marks, int heat, {int rules = 1}) =>
    rules >= towerRetuneRules
        ? (marks * towerHeatMarksFactor(heat) * _towerMarksScale).floor()
        : heat <= 0
            ? marks
            : (marks * towerHeatMarksFactor(heat)).floor();

/// The curses in force at [heat], lowest first (the curse list's rows: its
/// levels' line keys; the last is the one [heat] added).
List<TowerHeatLevel> towerHeatCursesOf(int heat) => [
      for (final level in towerHeatLevels)
        if (towerHeatHas(heat, level.heat)) level,
    ];

/// The loot table every [towerLootEvery] floors (the user's "too many card
/// rewards, make them each 3 floors", 7 December 2026): its pouches and
/// cards come on floors 1, 4, 7...; the floors between pay their coins and
/// health as before, and the Level Up and clan offers keep their own pace.
const int towerLootEvery = 3;

/// The first floor whose win deals the loot table (then every
/// [towerLootEvery] floors).
const int towerLootEveryFirst = 1;

/// The chest tiers a loot table every [towerLootEvery] floors is raised by
/// (fewer, richer: the user's pick B).
const int towerLootEveryTiers = 2;

/// With the loot every [towerLootEvery] floors: the foes of floors 1 to
/// [towerLootEveryEarlyFloors] times [towerLootEveryEarlyScale] (the climb's
/// first floors with less gear), and above them each calling's foes times
/// its [towerLootEveryCallingScale].
const int towerLootEveryEarlyFloors = 10;
const double towerLootEveryEarlyScale = 0.88;

/// Floors [towerLootEveryEarlyFloors] + 1 to [towerLootEveryMidFloors] times
/// [towerLootEveryMidScale] (the climbs with no unlocks back near 1.8% of
/// tops), the floors above times [towerLootEveryLateScale] (the climbs with
/// every unlock kept near 23%).
const int towerLootEveryMidFloors = 20;
const double towerLootEveryMidScale = 0.88;
const double towerLootEveryLateScale = 0.97;

/// The health an unlock gives on [towerLootEveryRules], times this (the
/// climbs with every unlock kept near 23% while the eased floors bring
/// the climbs with none back).
const double towerLootEveryHealthPerUnlock = 0.70;
const Map<String, double> towerLootEveryCallingScale = {
  'warrior': 1.05,
  'mage': 0.94,
  'ranger': 0.99,
};

/// The first rules of the loot every [towerLootEvery] floors.
const int towerLootEveryRules = 17;

/// Every foe of a climb on [towerLootEveryRules] playing the floors without
/// a fight too ([towerPeacefulEvents]): in place of [towerPeacefulFoeScale]
/// (1.23). With the floors' scales below and [towerLootEveryHealthPerUnlock]
/// (1,000 seeds a calling, Heat 0, the greedy bot): every unlock 23.48%
/// (the cleric 22.6, the mage 25.5, the ranger 21.2, the rogue 23.8, the
/// warrior 24.3; rules 16: about 23), no unlocks 1.72% (rules 16: 1.83).
const double towerLootEveryFoeScale = 1.12;

/// Whether [floor]'s win deals the loot table on a climb of [rules].
bool towerLootFloorOf(int rules, int floor) =>
    rules < towerLootEveryRules ||
    floor % towerLootEvery == towerLootEveryFirst % towerLootEvery;
