import 'goblin_machine.dart' show GoblinKit;
import 'dart:math';

import '../data/tower/tower_oath_terms.dart' show TowerOathTerms;
import '../data/climate.dart' show WeatherKind;
import '../models/story_node.dart';
import 'battlefield_condition.dart';
import 'combat_engine.dart' show zoneTierMultiplier;
import 'enemy_affix.dart';
import 'field_anomaly.dart';
import 'fight_goal.dart';
import 'loot_box.dart';
import 'squad.dart';

/// Per-encounter overrides a caller hands FightScreen alongside the enemy
/// records themselves -- a hunt's named quarry with its forced affixes and
/// guaranteed Gold chest, or an alignment hunter's Silver floor. The
/// default ([EncounterModifiers.none]) is every fight the game ran before
/// these existed: affixes and the chest tier roll normally.
/// A road champion's health over an ordinary Elite's (road_events.dart):
/// with it, a champion lasts about half again as long as a story fight
/// (the playthrough simulator, v1.177).
const double championHealthMultiplier = 1.25;

/// The share of the first enemy's health the lucky die's sign takes when
/// it rolls loose in the story's first fight (see
/// [EncounterModifiers.luckyDieReveal]).
const double luckyDieStrikeShare = 0.4;

/// The most of the player's health the opening blow of the lucky die's
/// fight can take: a first wound, never a crippling one.
const double _luckyDieBlowShare = 0.2;

/// The enemy's opening blow in the lucky die's fight: its own damage, at
/// most [_luckyDieBlowShare] of the player's health, and never enough to
/// knock them down.
int luckyDieOpeningBlow({
  required int enemyDamage,
  required int playerHealth,
  required int playerMaxHealth,
}) {
  final cap = max(1, (playerMaxHealth * _luckyDieBlowShare).round());
  return max(0, min(min(enemyDamage, cap), playerHealth - 1));
}

/// What the lucky die's sign takes off an enemy of [enemyMaxHealth].
int luckyDieStrike(int enemyMaxHealth) =>
    max(1, (enemyMaxHealth * luckyDieStrikeShare).round());

class EncounterModifiers {
  const EncounterModifiers({
    this.forcedAffixes = const [],
    this.namedEnemyName,
    this.chestTierFloor,
    this.rewardMultiplier = 1.0,
    this.healthMultiplier = 1.0,
    this.difficultyMultiplier = 1.0,
    this.damageMultiplier = 1.0,
    this.chapter,
    this.isHunt = false,
    this.isHunterAmbush = false,
    this.isZoneBoss = false,
    this.lossContinues = false,
    this.isTest = false,
    this.forcedCondition,
    this.forcedAnomaly,
    this.forcedStage,
    this.placeId,
    this.forceElite = false,
    this.keepWounds = false,
    this.tutorial = false,
    this.luckyDieReveal = false,
    this.hostFight = false,
    this.forcedGoal,
    this.forcedSquad,
    this.tower = false,
    this.calmOpening = false,
    this.noAmbush = false,
    this.eliteTold = false,
    this.openingDieFaces = const [],
    this.autoFirstRoll = false,
    this.foeDice = false,
    this.foeDiceRead = 0,
    this.foeRealDice = false,
    this.armourMeter = false,
    this.towerCarver = true,
    this.towerKindlerSpells = true,
    this.towerCoreSleeps = false,
    this.towerDecFixes = false,
    this.towerWardRanks = false,
    this.towerRankFloor = false,
    this.towerStunRule = false,
    this.towerOath,
    this.foeHealthTimes = 1.0,
    this.towerBlowCap,
    this.towerPresence = 0,
    this.towerMageMana = 0,
    this.towerFloor = 0,
    this.openingDieAssignments = const {},
    this.sky,
    this.skyStorm = false,
    this.towerSkyPairs = false,
    this.peopleGoblinUses = 0,
    this.goblinMachine = false,
    this.goblinParts = 0,
    this.goblinKit = const GoblinKit(),
    this.goblinCoins = 0,
    this.peopleTrollNight = false,
    this.peopleVoidkinDebt = 0,
    this.conditionTold = false,
    this.practiceFaces = const [],
  });

  static const EncounterModifiers none = EncounterModifiers();

  /// Affixes forced onto the FIRST enemy of the fight (the named quarry);
  /// empty rolls affixes normally for every enemy.
  final List<EnemyAffix> forcedAffixes;

  /// A display name replacing the first enemy's own ("Merrick the
  /// Half-Faced" over "Street Bandit").
  final String? namedEnemyName;

  /// The spoils chest is never below this tier.
  final ChestTier? chestTierFloor;

  /// Gold/XP multiplier on every defeated enemy's reward.
  final double rewardMultiplier;

  /// Max-health multiplier on the first enemy (a hunt's quarry is a
  /// tougher specimen of its kind).
  final double healthMultiplier;

  /// Health AND damage multiplier on every enemy of the fight -- a zone's
  /// tier (see [zoneTierMultiplier]); stacks with the chapter curve.
  final double difficultyMultiplier;

  /// A damage-only multiplier on every enemy of the fight, after the curve
  /// (the Tower's early floors on rules 5: the hero's unlock health factor,
  /// towerEarlyDamageFor); 1, the damage as the curve gives it.
  final double damageMultiplier;

  /// The story chapter this fight belongs to, for the chapter difficulty
  /// curve and the chest's loot window; null derives it from the current
  /// story node (every fight launched from the story itself).
  final int? chapter;

  /// A hunt's named-variant fight (see SubNodeEngine's hunt chain).
  final bool isHunt;

  /// An alignment hunter's ambush (see alignment_events.dart).
  final bool isHunterAmbush;

  /// A zone's boss fight, guarding the zone's banked reward (see
  /// ExpeditionScreen and zones.json's `bossEnemyId`).
  final bool isZoneBoss;

  /// A story fight with a defeat branch (see [StoryChoice.loseNextId]):
  /// losing is a scene, not a retreat, and the end button says so.
  final bool lossContinues;

  /// An Edit Mode test fight (see FightLabScreen): a loss never runs the
  /// permadeath flow, whatever the setting.
  final bool isTest;

  /// The battlefield condition this fight is forced into (a sneak gone
  /// wrong is an ambush), instead of rolling one.
  final BattlefieldCondition? forcedCondition;

  /// The ground or sky anomaly this fight is set under (v1.241, see
  /// field_anomaly.dart) instead of rolling one (a test fight rolls none
  /// unless it is forced one); and the stage the fight is drawn on, instead
  /// of the place's own.
  final FieldAnomalyPlan? forcedAnomaly;
  final FightStage? forcedStage;

  /// The place the fight happens in, when it is not where the story stands
  /// (v1.921: an expedition's zone, a land crossing's arrival): a geography
  /// id the fight's background may draw by. It changes no rule: the stage is
  /// still [forcedStage] or the place's own (fight_ground_rule.dart).
  final String? placeId;

  /// A lone enemy that is Elite for certain (a road event's champion, see
  /// road_events.dart), instead of rolling for it.
  final bool forceElite;

  /// A link in a no-healing chain (see [StoryChoice.noHeal]): a level-up,
  /// a potion from the spoils chest or a sign does not mend the party
  /// after it, and a loss leaves the player's wounds as they are.
  final bool keepWounds;

  /// A lesson (see [StoryChoice.tutorialFight]): never Elite, no affixes,
  /// no battlefield condition and no threat.
  final bool tutorial;

  /// The first fight's lucky die (see [StoryChoice.luckyDieReveal]).
  final bool luckyDieReveal;

  /// One of the last battles (v1.196, a `hostFight` choice's fight or its
  /// zone's): the Host the character raised fights beside the party (see
  /// throne.dart's hostEffects).
  final bool hostFight;

  /// The goal this fight is set to (v1.212, see fight_goal.dart) instead of
  /// rolling one; null rolls (or, for a lesson, a boss, a hunt or a test,
  /// asks for nothing but the slaughter).
  final FightGoal? forcedGoal;

  /// The squad roles of the pack, in enemy order (null for a plain
  /// enemy), instead of rolling them (v1.215, see squad.dart).
  final List<SquadRole?>? forcedSquad;

  /// A floor of the Tower (v1.845, lib/data/tower/): no scene behind it, so
  /// no chest, no gold or XP, no threat and no weather, and nothing told to
  /// the story's next scene; the Tower takes the result.
  final bool tower;

  /// A plain opening (the Tower's calm first fight, tower_calm_first.dart):
  /// no Elite, no affix and no doctrine rolled, no battlefield condition.
  final bool calmOpening;

  /// No Ambush in this fight's rolled battlefield condition (the Tower's
  /// floors 1 to 3 from rules 22: "ambushes are random but should not
  /// appear on floors 1 to 3"); the other conditions roll as before.
  final bool noAmbush;

  /// Whether the foe is an Elite was settled before the fight ([forceElite]
  /// says it): the opening rolls none (a Green Descent's Fight node, whose
  /// map tells it, #1860).
  final bool eliteTold;

  /// A second die the player rolls once as the party's first round opens,
  /// before their own (the Tower's rules-10 Spare die,
  /// tower_rare_cards.dart's towerOpeningDieOf): its faces, and the skills
  /// placed on them by face index. Empty, none (every other fight).
  final List<Map<String, dynamic>> openingDieFaces;
  final Map<String, String> openingDieAssignments;

  /// A Tower fight whose rounds open with the dice already rolled (the
  /// climb's TowerRun.autoFirstRoll, F8's A): the first tap is Confirm or
  /// Reroll. False, every other fight.
  final bool autoFirstRoll;

  /// The foes' dice (foe_die.dart, version B): each round opens with the
  /// foes throwing their dice, set on the moves they already rolled. It
  /// shows the roll; it changes no rule.
  final bool foeDice;

  /// The Perception the foes' dice are read with over the party's own (the
  /// Tower's early floors, tower_gentle_start.dart): only the dice's picture
  /// reads it, not the telegraph badges. 0 elsewhere.
  final int foeDiceRead;

  /// The foes' own dice decide their turns (foe_real_dice.dart, the Tower's
  /// trial): each foe's move is its die's roll.
  final bool foeRealDice;

  /// Armour as a fight meter (armour_meter.dart) in a Tower fight: the
  /// climb's switch (TowerRun.armourMeter). A story fight reads
  /// armourMeterStoryOn as it opens instead.
  final bool armourMeter;

  /// The Carver (carver_core.dart) in a Tower fight: false for a climb begun
  /// on rules before [towerCarverRules] (tower_tables.dart), which keeps the
  /// warrior it began with. Read only with [tower].
  final bool towerCarver;

  /// The hero's core sleeps in this fight (an Inker's Edge or a Tracker's
  /// Aim in a gated Green Descent, tower_run.dart's towerCoreSleepsOf): the
  /// fight says so where the core's bar would be. Read only with [tower].
  final bool towerCoreSleeps;

  /// The Kindler's spells feed the Watchfire (kindler_core.dart): false for a
  /// climb begun on rules before towerKindlerSpellRules (tower_tables.dart).
  /// Read only with [tower].
  final bool towerKindlerSpells;

  /// The December review's rule fixes for a climb begun with them
  /// (TowerRun.decFixes): a Hex pays the calling's meter for the face that
  /// stays only, and the sky and the anomaly change a spell's damage, not
  /// its heal or its block. False in the story and on an older climb.
  final bool towerDecFixes;

  /// A ward's rank adds block, not a strike (TowerRun.wardRanks,
  /// combat_engine.dart's applySkillTier). False in the story.
  final bool towerWardRanks;

  /// A rank gains at least one on its skill's main number (rules 33,
  /// TowerRun.rankFloor; combat_engine.dart's applySkillTier). False in the
  /// story and on an older climb.
  final bool towerRankFloor;

  /// The hero never loses two rounds in a row to a stun or a freeze (rules
  /// 34, TowerRun.stunRule). False in the story and on an older climb.
  final bool towerStunRule;

  /// The oath the Tower hero fights under (rules 38, tower_oaths.dart): its
  /// gain at the floor's level and its cost. Null in the story, with no
  /// oath sworn, and on an older climb.
  final TowerOathTerms? towerOath;

  /// What every foe's max health is times (rules 34's counterweight,
  /// tower_stun_rule.dart); [healthMultiplier] is the first foe's alone.
  final double foeHealthTimes;

  /// One foe blow's most on the player, a share of their max health (the
  /// Tower's first floors, tower_gentle_start.dart); null, none.
  final double? towerBlowCap;

  /// The Tower hero's Presence on an ordinary floor (fight_length.dart's
  /// waverShareOf; the climb's TowerRun.presence): the foes waver sooner.
  /// 0, every other fight.
  final int towerPresence;

  /// The Tower's Mage mana trial (tower_pace.dart): the Ash Well opens the
  /// fight with this much mana (at most its max), not none.
  final int towerMageMana;

  /// The Tower floor this fight is on (0 outside the Tower): the Drawer's
  /// trial kit follows it (drawer_rime.dart's rimeSpellsAt, rimeSkillsAt).
  final int towerFloor;

  /// The sky a Tower floor's fight is set under (rules 13, tower_weather.dart:
  /// the floor's own, in place of the day's, its WeatherEffects in play),
  /// with its anomaly, if any, in [forcedAnomaly] and none rolled; null, a
  /// Tower fight under no sky (as before rules 13). Read only with [tower].
  final WeatherKind? sky;

  /// The [sky] is a storm (TowerSky.storm): under rain, it puts every Burn
  /// out each round (status_effect.dart's stormDouse).
  final bool skyStorm;

  /// The [sky] gives and takes by the Tower's pairs (rules 29,
  /// weather_effects.dart's towerSkyPairs), not by its elements.
  final bool towerSkyPairs;

  /// The goblin's hammer's uses carried in from the climb's last fight
  /// (rules 39, TowerRun.goblinUses).
  final int peopleGoblinUses;

  /// The goblin's machine plays in place of the versions (rules 40,
  /// TowerRun.goblinMachine), and the parts the climb carried in.
  final bool goblinMachine;
  final int goblinParts;

  /// The clans' cards of the machine, and the climb's coins (a spare part).
  final GoblinKit goblinKit;
  final int goblinCoins;

  /// The troll's sky carried in from the climb's last fight (rules 39,
  /// TowerRun.trollNight): night when true.
  final bool peopleTrollNight;

  /// The voidkin's debt carried in from the climb's last fight (rules 39,
  /// TowerRun.voidkinDebt).
  final int peopleVoidkinDebt;

  /// The battlefield condition was told before the fight (rules 29,
  /// tower_condition.dart): [forcedCondition], or none; the fight rolls no
  /// other.
  final bool conditionTold;

  /// The Tower's practice fight (lib/tutorial/practice_fight.dart): the
  /// hero's first rolls land on these face indices, in order, rerolls
  /// included, so that the lesson shows its payoff (the user's "keep the
  /// fixed first rolls"). Empty in every other fight: the dice are random.
  final List<int> practiceFaces;

  /// Whether this is the Tower's practice fight.
  bool get practice => practiceFaces.isNotEmpty;

  bool get isDefault =>
      forcedAffixes.isEmpty &&
      namedEnemyName == null &&
      chestTierFloor == null &&
      rewardMultiplier == 1.0 &&
      healthMultiplier == 1.0 &&
      foeHealthTimes == 1.0 &&
      difficultyMultiplier == 1.0 &&
      damageMultiplier == 1.0 &&
      chapter == null &&
      !isHunt &&
      !isHunterAmbush &&
      !isZoneBoss &&
      !lossContinues &&
      !isTest &&
      forcedCondition == null &&
      forcedAnomaly == null &&
      forcedStage == null &&
      placeId == null &&
      !forceElite &&
      !keepWounds &&
      !tutorial &&
      !luckyDieReveal &&
      !hostFight &&
      forcedGoal == null &&
      forcedSquad == null &&
      openingDieFaces.isEmpty &&
      sky == null;

  /// The same modifiers stamped with a fight's chapter and/or zone-tier
  /// multiplier (an expedition applies its zone's to every draw), or made
  /// one of the last battles ([hostFight]).
  EncounterModifiers copyWith(
          {int? chapter,
          double? difficultyMultiplier,
          bool? hostFight,
          FightStage? forcedStage,
          String? placeId}) =>
      EncounterModifiers(
        forcedAffixes: forcedAffixes,
        namedEnemyName: namedEnemyName,
        chestTierFloor: chestTierFloor,
        rewardMultiplier: rewardMultiplier,
        healthMultiplier: healthMultiplier,
        difficultyMultiplier: difficultyMultiplier ?? this.difficultyMultiplier,
        damageMultiplier: damageMultiplier,
        chapter: chapter ?? this.chapter,
        isHunt: isHunt,
        isHunterAmbush: isHunterAmbush,
        isZoneBoss: isZoneBoss,
        lossContinues: lossContinues,
        isTest: isTest,
        forcedCondition: forcedCondition,
        forcedAnomaly: forcedAnomaly,
        forcedStage: forcedStage ?? this.forcedStage,
        placeId: placeId ?? this.placeId,
        forceElite: forceElite,
        calmOpening: calmOpening,
        eliteTold: eliteTold,
        noAmbush: noAmbush,
        keepWounds: keepWounds,
        tutorial: tutorial,
        luckyDieReveal: luckyDieReveal,
        hostFight: hostFight ?? this.hostFight,
        forcedGoal: forcedGoal,
        forcedSquad: forcedSquad,
        openingDieFaces: openingDieFaces,
        openingDieAssignments: openingDieAssignments,
        autoFirstRoll: autoFirstRoll,
        foeDice: foeDice,
        foeDiceRead: foeDiceRead,
        foeRealDice: foeRealDice,
        armourMeter: armourMeter,
        towerCarver: towerCarver,
        towerKindlerSpells: towerKindlerSpells,
        towerCoreSleeps: towerCoreSleeps,
        towerDecFixes: towerDecFixes,
        towerWardRanks: towerWardRanks,
        towerRankFloor: towerRankFloor,
        towerStunRule: towerStunRule,
        towerOath: towerOath,
        foeHealthTimes: foeHealthTimes,
        towerBlowCap: towerBlowCap,
        towerPresence: towerPresence,
        towerMageMana: towerMageMana,
        towerFloor: towerFloor,
        sky: sky,
        skyStorm: skyStorm,
        towerSkyPairs: towerSkyPairs,
        peopleGoblinUses: peopleGoblinUses,
        goblinMachine: goblinMachine,
        goblinParts: goblinParts,
        goblinKit: goblinKit,
        goblinCoins: goblinCoins,
        peopleTrollNight: peopleTrollNight,
        peopleVoidkinDebt: peopleVoidkinDebt,
        conditionTold: conditionTold,
        practiceFaces: practiceFaces,
      );

  /// A zone boss: never below a Gold chest, half again the reward, at the
  /// zone's own chapter and tier.
  factory EncounterModifiers.zoneBoss({
    required int chapter,
    double difficultyMultiplier = 1.0,
  }) =>
      EncounterModifiers(
        chestTierFloor: ChestTier.gold,
        rewardMultiplier: 1.5,
        difficultyMultiplier: difficultyMultiplier,
        chapter: chapter,
        isZoneBoss: true,
      );

  /// The modifiers a generated story choice carries (see
  /// [StoryChoice.huntName] and friends); [none] for an ordinary choice.
  /// A choice marked [StoryChoice.hostFight] makes its fight one of the
  /// last battles.
  /// The edge each way in to a nemesis's champion gives (its choice's
  /// road event): the champion's health, and its health and damage.
  static const Map<String, ({double health, double difficulty})>
      nemesisWayEdges = {
    'nemesis_force': (health: 0.80, difficulty: 1.0),
    'nemesis_guile': (health: 1.0, difficulty: 0.9),
    'nemesis_mercy': (health: 0.9, difficulty: 1.0),
  };

  factory EncounterModifiers.fromChoice(StoryChoice choice) {
    final modifiers = EncounterModifiers._ofChoice(choice);
    return choice.hostFight ? modifiers.copyWith(hostFight: true) : modifiers;
  }

  factory EncounterModifiers._ofChoice(StoryChoice choice) {
    // What any choice may carry whatever its fight's kind (v1.201.2): the
    // loss branch, a forced condition, kept wounds, the lesson and the
    // lucky die's reveal hold for a road's champion, an ambush and a hunt
    // too (a hunt with a loss branch is no permadeath).
    final own = EncounterModifiers(
      lossContinues: choice.hasLossBranch,
      forcedCondition: battlefieldConditionFromName(choice.forcedCondition),
      forcedAnomaly: forcedFieldAnomaly(choice.forcedAnomaly),
      forcedStage: fightStageFromName(choice.forcedStage),
      keepWounds: choice.noHeal,
      tutorial: choice.tutorialFight,
      luckyDieReveal: choice.luckyDieReveal,
    );
    if (choice.roadEvent == 'elite') {
      // A road's champion (road_events.dart): an Elite a quarter tougher
      // still, and an ambush when the party failed to slip past it.
      return own._asKind(
        forceElite: true,
        chestTierFloor: ChestTier.silver,
        rewardMultiplier: 1.25,
        healthMultiplier: championHealthMultiplier,
      );
    }
    // The way in to a nemesis's champion (nemesis.dart): Force breaks
    // through its guard (less health), Guile catches it off its feet
    // (weaker all round), Mercy finds it half spent (less health).
    final way = nemesisWayEdges[choice.roadEvent];
    if (way != null) {
      return EncounterModifiers(
        lossContinues: own.lossContinues,
        forcedCondition: own.forcedCondition,
        forcedAnomaly: own.forcedAnomaly,
        forcedStage: own.forcedStage,
        placeId: own.placeId,
        keepWounds: own.keepWounds,
        tutorial: own.tutorial,
        luckyDieReveal: own.luckyDieReveal,
        healthMultiplier: way.health,
        difficultyMultiplier: way.difficulty,
      );
    }
    if (choice.isHunterAmbush) {
      return own._asKind(
        chestTierFloor: ChestTier.silver,
        rewardMultiplier: 1.25,
        isHunterAmbush: true,
      );
    }
    final huntName = choice.huntName;
    if (huntName != null && huntName.isNotEmpty) {
      return own._asKind(
        forcedAffixes: [
          for (final name in choice.huntAffixes)
            if (affixFromName(name) != null) affixFromName(name)!,
        ],
        namedEnemyName: huntName,
        chestTierFloor: chestTierFromName(choice.chestFloor) ?? ChestTier.gold,
        rewardMultiplier: 1.5,
        healthMultiplier: 1.2,
        isHunt: true,
      );
    }
    return own.isDefault ? none : own;
  }

  /// These modifiers made a fight of one kind (a champion, an ambush, a
  /// hunt), keeping what the choice itself carries.
  EncounterModifiers _asKind({
    List<EnemyAffix>? forcedAffixes,
    String? namedEnemyName,
    ChestTier? chestTierFloor,
    double? rewardMultiplier,
    double? healthMultiplier,
    bool? isHunt,
    bool? isHunterAmbush,
    bool? forceElite,
  }) =>
      EncounterModifiers(
        forcedAffixes: forcedAffixes ?? this.forcedAffixes,
        namedEnemyName: namedEnemyName ?? this.namedEnemyName,
        chestTierFloor: chestTierFloor ?? this.chestTierFloor,
        rewardMultiplier: rewardMultiplier ?? this.rewardMultiplier,
        healthMultiplier: healthMultiplier ?? this.healthMultiplier,
        difficultyMultiplier: difficultyMultiplier,
        damageMultiplier: damageMultiplier,
        chapter: chapter,
        isHunt: isHunt ?? this.isHunt,
        isHunterAmbush: isHunterAmbush ?? this.isHunterAmbush,
        isZoneBoss: isZoneBoss,
        lossContinues: lossContinues,
        isTest: isTest,
        forcedCondition: forcedCondition,
        forcedAnomaly: forcedAnomaly,
        forcedStage: forcedStage,
        placeId: placeId,
        forceElite: forceElite ?? this.forceElite,
        keepWounds: keepWounds,
        tutorial: tutorial,
        luckyDieReveal: luckyDieReveal,
        hostFight: hostFight,
        forcedGoal: forcedGoal,
        forcedSquad: forcedSquad,
      );
}
