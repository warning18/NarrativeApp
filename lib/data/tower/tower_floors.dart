// The Tower's floors (v1.845, docs/proposals/tower-mechanics.md §3-4): the
// same seed always builds the same 30 floors, each from its own random
// stream, so a floor's foes never depend on how the floors below it were
// played.

import '../../combat/goblin_machine.dart' show GoblinKit;
import 'tower_oath_terms.dart' show TowerOathTerms;
import 'tower_first_legate.dart' show towerFirstLegateScaleOf;
import 'tower_upper_slope.dart' show towerUpperSlopeOf;
import '../../combat/foe_die.dart' show foeDiceOn;
import 'tower_pace.dart' show towerWardenHealthScale;
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/battlefield_condition.dart';
import '../../combat/combat_engine.dart' show isBossEnemy, isDescentOnlyEnemy;
import '../../combat/encounter.dart';
import '../../combat/enemy_affix.dart';
import 'tower_tables.dart';
import 'tower_weather.dart' show TowerFightWeather;

/// What a random stream of the Tower is for: one stream per floor and
/// purpose ([towerRandom]).
/// (A stream added later goes last: the others keep their draws.)
enum TowerStream {
  foes,
  affix,
  offer,
  fight,
  start,
  oath,
  pick,
  spoils,
  boon,

  /// The bot's trial fights of the dice it owns (tower_bot.dart).
  dieTrial,

  /// The floor events (floor events PR 1,
  /// docs/proposals/tower-snakes-and-ladders.md): which floor holds one,
  /// its fall, its roll (towerEventOf).
  board,

  /// A reroll of a floor's table and a merchant's boon (v2.10.0,
  /// tower_coins.dart): towerRandom(seed, floor x 16 + n, reroll).
  reroll,

  /// Rules 4's gamble and stat-pick cards (tower_rules4.dart): whether a
  /// table holds one, its outcome, what it gives; Old friend's start gear.
  gamble,

  /// Rules 10's rare and fuse cards (tower_rare_cards.dart): whether a Level
  /// Up table deals one, and which.
  rare,

  /// Rules 13's weather (tower_weather.dart): a floor's field anomaly.
  weather,

  /// The coin sink's 2nd and 3rd stall boons (tower_coin_sink.dart):
  /// towerRandom(seed, floor x 4 + n, stallBoon).
  stallBoon,

  /// The Green Descent's map (descent_map.dart): towerRandom(seed, depth,
  /// descentMap) lays out a depth's lanes, edges and node kinds. Appended
  /// last, so every other stream keeps its draws.
  descentMap,

  /// The Green Descent's stops (descent_stops.dart): towerRandom(seed,
  /// depth x 8 + lane, descentStop) draws a node's event and its checks.
  descentStop,

  /// The rare merchants' stalls (tower_rare_merchants.dart, rules 23):
  /// towerRandom(seed, floor x 4 + n, rareMerchant) draws a stall's cards.
  /// Appended last, so every other stream keeps its draws.
  rareMerchant,

  /// The bot's battlefield condition (tower_bot.dart), as the played fight
  /// rolls one: towerRandom(seed, towerBotFightDraw, condition). Appended
  /// last, so every other stream keeps its draws.
  condition,

  /// Whether a lone foe of a Green Descent's Fight node is an Elite, told on
  /// its map (#1860, tower_descent.dart): towerRandom(node's seed, depth,
  /// descentElite). Appended last, so every other stream keeps its draws.
  descentElite,

  /// Rules 33 (TowerRun.eliteTold): whether a Tower floor's lone foe is an
  /// Elite, settled before its fight so the banner tells it:
  /// towerRandom(seed, floor, towerElite). Appended last, so every other
  /// stream keeps its draws.
  towerElite,

  /// A Green Descent's battlefield condition, told on its map (v2.10.541,
  /// tower_descent.dart descentNodeConditionOf): towerRandom(node's seed,
  /// depth, descentCondition). Appended last, so every other stream keeps
  /// its draws.
  descentCondition,

  /// The goblins' clan cards (rules 40, tower_goblin_offers.dart).
  goblinOffer,
}

/// The stream [purpose] of floor [floor] in the run of [seed]. Mixed by
/// hand (Object.hash may change from one launch to the next), so a seed
/// gives the same tower on every device.
Random towerRandom(int seed, int floor, TowerStream purpose) {
  var h = seed & 0x7fffffff;
  h = (h * 1000003 + floor * 7919 + (purpose.index + 1) * 104729) & 0x7fffffff;
  h ^= h >> 13;
  h = (h * 2654435761) & 0x7fffffff;
  return Random(h);
}

/// One floor of the run: what it holds and how it is fought.
/// The first rules of the harder upper Tower (rules 21, the user's "a
/// careful player wins sometimes, not always"): the foes' damage ×
/// [towerUpperFoeDamage] from floor 11, their health × [towerUpperFoeHealth]
/// from floor 21.
const int towerUpperFoeRules = 21;
const double towerUpperFoeDamage = 1.08;
const double towerUpperFoeHealth = 1.08;

/// The sweep's overrides of the two (TOWER_SWEEP_UPPER); null follows the
/// climb's rules.
double? towerUpperDamageScale;
double? towerTopHealthScale;

class TowerFloor {
  const TowerFloor({
    required this.floor,
    required this.kind,
    required this.chapter,
    required this.extra,
    required this.enemyIds,
    this.affixes = const [],
    this.elite = false,
    this.elitePack = false,
    this.eliteTold = false,
    this.eliteXpUnpaid = false,
    this.events = 0,
    this.heat = 0,
    this.rules = 1,
    this.foeScale = 1.0,
    this.calm = false,
    this.armour = false,
    this.quietEarly = false,
    this.lateDamage = 1.0,
  });

  /// The foes' damage from floor 11 when the climb's rules give none
  /// (towerUpperFoeRules): a gated Green Descent's counterweight
  /// (descentLateFoeDamage, v2.10.452: its depths 13 and on). 1, none.
  final double lateDamage;

  /// A gated Green Descent's node (TowerRun.descentGate, v2.10.452): the
  /// first floors quiet whatever its rules, as rules 22 has them (no forced
  /// ambush, none rolled on floors 1 to towerEarlyFloors; #1772).
  final bool quietEarly;

  /// The armour meter of the run it is in (TowerRun.armourMeter): with it on,
  /// the foes read the meter's retune (towerArmourPeacefulFoeScale,
  /// towerArmourProfessionScale).
  final bool armour;

  /// The climb's calm first fight (tower_calm_first.dart): no ambush, no
  /// Elite, no affix, no condition or weather anomaly.
  final bool calm;

  /// This floor as the calm first fight: its foes as drawn, plain.
  TowerFloor calmed() => TowerFloor(
        floor: floor,
        kind: kind,
        chapter: chapter,
        extra: extra,
        enemyIds: enemyIds,
        events: events,
        heat: heat,
        rules: rules,
        foeScale: foeScale,
        calm: true,
        armour: armour,
        quietEarly: quietEarly,
        lateDamage: lateDamage,
      );

  /// 1..[towerTop].
  final int floor;
  final TowerFloorKind kind;

  /// The band the fight runs in (its pool, its curve).
  final int chapter;

  /// The Tower's multiplier on the curve.
  final double extra;

  /// The foes, strongest first (the forced affixes go on the first).
  final List<String> enemyIds;

  /// The affixes forced on the first foe.
  final List<EnemyAffix> affixes;

  /// A lone ordinary foe made an Elite.
  final bool elite;

  /// A pack fought as an Elite pack (a shortcut's, towerShortcutFloor): its
  /// [extra] already carries the Elite's multiplier, so nothing else reads
  /// it but the screens (the Elite chip).
  final bool elitePack;

  /// The Elite is settled before the fight ([elite] says it): the fight's
  /// opening makes no Elite roll of its own (a Descent's Fight node, #1860).
  final bool eliteTold;

  /// Rules 33's settled Elite (the user's (b)): its win pays its coins and
  /// loot as an Elite's, its Tower XP as an ordinary floor's (paying both
  /// cost about half a point a calling, docs/simulation/elite-told.md).
  final bool eliteXpUnpaid;

  /// Whether the win pays its Tower XP as an Elite's: [elite], but for rules
  /// 33's settled Elite ([eliteXpUnpaid]).
  bool get elitePaysXp => elite && !eliteXpUnpaid;

  /// The floor events' version of the run it is in (TowerRun.events): with
  /// them on, the foes' scale is towerEventsFoeScale and [extra] reads
  /// towerEventsExtras (floor events PR 2).
  final int events;

  /// The Heat of the run it is in (TowerRun.heat): its curses are already
  /// in [extra], [affixes] and [elite]; the screens read it.
  final int heat;

  /// The rules of the run it is in (TowerRun.rules): on rules 2 and 3 its
  /// foes take towerRulesScaleOf (the retune of the Level Up and loot rules;
  /// on rules 3 the survival curve by floor too).
  final int rules;

  /// What the run put on this floor's foes for this fight, on top of all
  /// the rest (rules 4's Hex, towerHexFloor: 1.15); 1 otherwise.
  final double foeScale;

  bool get isPack => enemyIds.length > 1;

  /// The multiplier on the curve the fight of a hero of [professionId] runs
  /// at: the floor's extra and the profession's scale (its peak scale on a
  /// warden's or boss's floor, towerProfessionPeakScale), and [foeScale].
  double extraFor(String professionId) =>
      extra *
      towerProfessionScaleOf(professionId,
          events: events,
          peak: kind != TowerFloorKind.fight,
          rules: rules,
          armour: armour) *
      towerRulesScaleOf(rules, professionId, floor: floor, armour: armour) *
      foeScale;

  /// This floor with its foes [scale] times stronger (on top of [foeScale]).
  TowerFloor scaledBy(double scale) => TowerFloor(
        floor: floor,
        kind: kind,
        chapter: chapter,
        extra: extra,
        enemyIds: enemyIds,
        affixes: affixes,
        elite: elite,
        elitePack: elitePack,
        eliteTold: eliteTold,
        eliteXpUnpaid: eliteXpUnpaid,
        events: events,
        heat: heat,
        rules: rules,
        foeScale: foeScale * scale,
        calm: calm,
        armour: armour,
        quietEarly: quietEarly,
        lateDamage: lateDamage,
      );

  /// This floor with its Elite settled ([eliteTold]): [elite], or as drawn;
  /// [xpUnpaid]: a drawn Elite's XP an ordinary floor's ([eliteXpUnpaid]).
  TowerFloor withEliteTold(bool elite, {bool xpUnpaid = false}) => TowerFloor(
        floor: floor,
        kind: kind,
        chapter: chapter,
        extra: extra,
        enemyIds: enemyIds,
        affixes: affixes,
        elite: elite,
        elitePack: elitePack,
        eliteTold: true,
        eliteXpUnpaid: xpUnpaid && elite && !this.elite,
        events: events,
        heat: heat,
        rules: rules,
        foeScale: foeScale,
        calm: calm,
        armour: armour,
        quietEarly: quietEarly,
        lateDamage: lateDamage,
      );

  /// Whether the foes strike first here (rules 5's early floors,
  /// towerEarlyFloorOf, until rules 22: towerForcedAmbushOf): the app's
  /// ambush, forced.
  bool get ambush =>
      !calm &&
      towerForcedAmbushOf(quietEarly ? towerQuietEarlyRules : rules, floor);

  /// The multiplier on the foes' damage alone for a hero of [raceId] and
  /// [professionId] owning [unlocksOwned] unlocks (TowerRun.unlocksOwned):
  /// on rules 5's early floors the hero's unlock health factor
  /// (towerEarlyDamageFor); 1 elsewhere. On rules 7 the people's factor of
  /// its first floors too (K3, towerR7EarlyRaceDamageOf).
  double damageFor(String raceId, String professionId, int unlocksOwned) {
    final early = towerEarlyDamageFor(rules, floor,
        raceId: raceId,
        professionId: professionId,
        unlocksOwned: unlocksOwned,
        armour: armour);
    final scaled = floor < 11
        ? 1.0
        : towerUpperDamageScale ??
            (rules >= towerUpperFoeRules ? towerUpperFoeDamage : lateDamage);
    return scaled *
        (rules >= towerKnobRules
            ? early * towerR7EarlyRaceDamageOf(rules, floor, raceId)
            : early);
  }

  /// The foes' health scale on this floor: [towerUpperFoeHealth] from floor
  /// 21 on [towerUpperFoeRules] (the sweep's [towerTopHealthScale] first).
  double get topHealthScale => floor < 21
      ? 1.0
      : towerTopHealthScale ??
          (rules >= towerUpperFoeRules ? towerUpperFoeHealth : 1.0);

  /// What the fight screen is handed for this floor, for a hero of
  /// [professionId] (the Tower's context: no scene, no chest, no gold or
  /// XP, wounds carried, a loss handed back to the Tower rather than the
  /// death screen). On rules 5's early floors the foes strike first (the
  /// ambush forced) and their damage is [damageFor] the hero of [raceId]
  /// with [unlocksOwned] unlocks (none given: ×1). [openingDieFaces] and
  /// [openingDieAssignments]: rules 10's Spare die (towerOpeningDieOf).
  /// [weather]: rules 13's (towerFightWeatherOf), the floor's sky and its
  /// anomaly; null, no sky (the fight as before rules 13). [condition]:
  /// rules 29's, told before the fight (towerConditionOf) when
  /// [conditionTold].
  EncounterModifiers modifiersFor(String professionId,
          {String raceId = '',
          int unlocksOwned = 0,
          List<Map<String, dynamic>> openingDieFaces = const [],
          Map<String, String> openingDieAssignments = const {},
          TowerFightWeather? weather,
          BattlefieldCondition? condition,
          bool conditionTold = false,
          bool autoFirstRoll = false,
          int presence = 0,
          int mageMana = 0,
          bool shortWardens = false,
          bool firstLegate = false,
          bool upperSlope = false,
          double? blowCap,
          int foeDiceRead = 0,
          bool foeRealDice = false,
          bool armourMeter = false,
          bool carver = true,
          bool kindlerSpells = true,
          bool coreSleeps = false,
          bool decFixes = false,
          bool wardRanks = false,
          bool rankFloor = false,
          bool stunRule = false,
          TowerOathTerms? oath,
          double foeHealthTimes = 1.0,
          int peopleGoblinUses = 0,
          bool goblinMachine = false,
          int goblinParts = 0,
          GoblinKit goblinKit = const GoblinKit(),
          int goblinCoins = 0,
          bool peopleTrollNight = false,
          int peopleVoidkinDebt = 0}) =>
      EncounterModifiers(
        chapter: chapter,
        difficultyMultiplier:
            extraFor(professionId) * (weather?.foeScale ?? 1.0),
        damageMultiplier: damageFor(raceId, professionId, unlocksOwned),
        forcedCondition: ambush ? BattlefieldCondition.ambush : condition,
        conditionTold: conditionTold,
        forcedAffixes: affixes,
        forceElite: elite,
        eliteTold: eliteTold,
        // The calm first fight: no Elite or affix rolled, no condition.
        calmOpening: calm,
        // Rules 22: no Ambush rolled on floors 1 to 3 (towerAmbushRollOf).
        noAmbush: !towerAmbushRollOf(
            quietEarly ? towerQuietEarlyRules : rules, floor),
        keepWounds: true,
        lossContinues: true,
        tower: true,
        openingDieFaces: openingDieFaces,
        openingDieAssignments: openingDieAssignments,
        autoFirstRoll: autoFirstRoll,
        // The foes' dice (foe_die.dart): a picture of their rolls.
        foeDice: foeDiceOn,
        foeRealDice: foeRealDice,
        // Armour as a fight meter (the climb's switch, armour_meter.dart).
        armourMeter: armourMeter,
        // The Carver, for a climb on its rules (tower_tables.dart).
        towerCarver: carver,
        towerKindlerSpells: kindlerSpells,
        towerCoreSleeps: coreSleeps,
        // The December review's rule fixes (TowerRun.decFixes).
        towerDecFixes: decFixes,
        towerWardRanks: wardRanks,
        towerRankFloor: rankFloor,
        towerStunRule: stunRule,
        towerOath: oath,
        foeHealthTimes: foeHealthTimes,
        peopleGoblinUses: peopleGoblinUses,
        goblinMachine: goblinMachine,
        goblinParts: goblinParts,
        goblinKit: goblinKit,
        goblinCoins: goblinCoins,
        peopleTrollNight: peopleTrollNight,
        peopleVoidkinDebt: peopleVoidkinDebt,
        // A gentler start (tower_gentle_start.dart).
        foeDiceRead: foeDiceRead,
        towerBlowCap: blowCap,
        // Presence on an ordinary floor only: never a warden or a boss.
        towerPresence: kind == TowerFloorKind.fight ? presence : 0,
        // Builds and pace (tower_pace.dart).
        towerMageMana: mageMana,
        // The Drawer's trial kit, dealt by floor as the sweeps grant it.
        towerFloor: floor,
        healthMultiplier: topHealthScale *
            towerUpperSlopeOf(
                on: upperSlope, floor: floor, topScale: topHealthScale) *
            (shortWardens && kind == TowerFloorKind.warden
                ? towerWardenHealthScale
                : 1.0) *
            towerFirstLegateScaleOf(
                firstLegate: firstLegate, floor: floor, kind: kind),
        sky: weather?.sky.kind,
        skyStorm: weather?.effects.storm ?? false,
        towerSkyPairs: weather?.pairs ?? false,
        forcedAnomaly: weather?.anomaly,
      );
}

/// The ordinary foes of band [chapter] (§3): in the chapter or before it,
/// not a boss, not a hunter's own, not the story's.
List<String> towerPoolOf(int chapter, Map<String, dynamic> enemies) => [
      for (final MapEntry(:key, :value) in enemies.entries)
        if (value is Map<String, dynamic> &&
            ((value['minChapter'] as num?)?.toInt() ?? 1) <= chapter &&
            !isBossEnemy(key, value) &&
            value['hunterOnly'] != true &&
            !isDescentOnlyEnemy(value) &&
            !key.endsWith('_turned') &&
            !towerExcludedEnemies.contains(key))
          key,
    ]..sort();

int _healthOf(String id, Map<String, dynamic> enemies) =>
    ((enemies[id] as Map?)?['maxHealth'] as num?)?.toInt() ?? 0;

/// The 30 floors of the run of [seed], against `enemies.json`, for a run
/// playing the floor events' version [events] (TowerRun.events: their
/// extras and foes' scale; the foes drawn are the same), at Heat [heat]
/// (TowerRun.heat: its factor, Smoke's affixes, Flame's Elites; the same
/// draws, so the same foes), on rules [rules] (TowerRun.rules: the foes'
/// scale only, TowerFloor.extraFor).
///
/// Built once for each set of arguments and kept ([_floorsKept] sets, the
/// last used kept longest): a climb asks for its floors 17 to 37 times
/// (docs/proposals/tower-round-core.md, item 1). The list and each floor's
/// foes and affixes are unmodifiable, so no caller can change what the
/// next one reads.
List<TowerFloor> towerFloorsFor(int seed, Map<String, dynamic> enemies,
    {int events = 0, int heat = 0, int rules = 1, bool armour = false}) {
  for (var i = 0; i < _floorsBuilt.length; i++) {
    final kept = _floorsBuilt[i];
    if (identical(kept.enemies, enemies) &&
        kept.seed == seed &&
        kept.events == events &&
        kept.heat == heat &&
        kept.rules == rules &&
        kept.armour == armour) {
      if (i > 0) _floorsBuilt.insert(0, _floorsBuilt.removeAt(i));
      return kept.floors;
    }
  }
  final floors = <TowerFloor>[];
  // The foes each floor drew before an old warden took a lone Elite's place
  // (rules 26), so the no-repeat window, and every later floor, is as on 25.
  final drawn = <List<String>>[];
  for (var floor = 1; floor <= towerTop; floor++) {
    final recent = {
      for (final ids in drawn.reversed.take(towerNoRepeatFloors)) ...ids,
    };
    final out = <String>[];
    floors.add(_floorOf(
        seed, floor, enemies, recent, events, heat, rules, armour, out));
    drawn.add(out.isEmpty ? floors.last.enemyIds : out);
  }
  final built = List<TowerFloor>.unmodifiable(floors);
  _floorsBuilt.insert(0, (
    enemies: enemies,
    seed: seed,
    events: events,
    heat: heat,
    rules: rules,
    armour: armour,
    floors: built,
  ));
  if (_floorsBuilt.length > _floorsKept) _floorsBuilt.removeLast();
  return built;
}

/// The floors built so far ([towerFloorsFor]), the last used first. The
/// enemies table is matched by identity: the Tower's tables are read once
/// and never changed.
final List<
    ({
      Map<String, dynamic> enemies,
      int seed,
      int events,
      int heat,
      int rules,
      bool armour,
      List<TowerFloor> floors,
    })> _floorsBuilt = [];

/// The most sets of floors [towerFloorsFor] keeps: a climb asks for at
/// most three (its own, the spoils' and the shortcut preview's arguments).
const int _floorsKept = 6;

/// Forgets the floors [towerFloorsFor] built (a test that changes an
/// enemies table in place).
@visibleForTesting
void towerForgetFloors() => _floorsBuilt.clear();

TowerFloor _floorOf(int seed, int floor, Map<String, dynamic> enemies,
    Set<String> recent, int events, int heat, int rules, bool armour,
    [List<String>? drawnOut]) {
  final budget = towerBudgetOf(floor);
  final climb = towerClimbScale(floor) *
      (events >= towerPeacefulEvents
          ? towerPeacefulExtras[floor] ??
              towerEventsExtras[floor] ??
              budget.extra
          : events >= 1
              ? towerEventsExtras[floor] ?? budget.extra
              : budget.extra);
  final extra =
      heat > 0 ? climb * towerHeatScaleOf(heat, floor, rules: rules) : climb;
  // Smoke: one affix more on a warden's or a boss's floor.
  final more =
      towerHeatAffixesOf(heat, budget.kind, rules: rules, floor: floor);
  final random = towerRandom(seed, floor, TowerStream.foes);
  final affixRandom = towerRandom(seed, floor, TowerStream.affix);
  List<EnemyAffix> affixes(bool pack) {
    final count = budget.minAffixes +
        more +
        affixRandom.nextInt(budget.maxAffixes - budget.minAffixes + 1);
    final pool = [
      for (final a in EnemyAffix.values)
        if (pack || a != EnemyAffix.packLeader) a,
    ];
    final picked = <EnemyAffix>[];
    while (picked.length < count && pool.isNotEmpty) {
      picked.add(pool.removeAt(affixRandom.nextInt(pool.length)));
    }
    return picked;
  }

  switch (budget.kind) {
    case TowerFloorKind.boss:
      return TowerFloor(
          floor: floor,
          kind: budget.kind,
          chapter: budget.chapter,
          extra: extra,
          events: events,
          heat: heat,
          rules: rules,
          armour: armour,
          enemyIds: List<String>.unmodifiable([towerBosses[floor]]),
          affixes: more > 0 ? List.unmodifiable(affixes(false)) : const []);
    case TowerFloorKind.warden:
      final pool = towerWardens[floor]!;
      return TowerFloor(
          floor: floor,
          kind: budget.kind,
          chapter: budget.chapter,
          extra: extra,
          events: events,
          heat: heat,
          rules: rules,
          armour: armour,
          // The draw is made whatever the rules, so every other floor of
          // the climb stays the same; rules 26 puts the giant in its place.
          enemyIds: List.unmodifiable([
            switch (pool[random.nextInt(pool.length)]) {
              final drawn when rules >= towerGiantWardensRules =>
                towerGiantWardens[floor] ?? drawn,
              final drawn => drawn,
            }
          ]),
          affixes: List.unmodifiable(affixes(false)));
    case TowerFloorKind.fight:
      final pool = towerPoolOf(budget.chapter, enemies);
      final fresh = pool.where((id) => !recent.contains(id)).toList();
      final drawFrom = fresh.isEmpty ? pool : fresh;
      final packs = drawFrom
          .where((id) => (enemies[id] as Map?)?['packEligible'] == true)
          .toList();
      final size =
          budget.minFoes + random.nextInt(budget.maxFoes - budget.minFoes + 1);
      final pack = size > 1 &&
          packs.isNotEmpty &&
          (budget.minFoes > 1 || random.nextDouble() < budget.packChance);
      final List<String> ids;
      if (pack) {
        ids = [
          for (var i = 0; i < size; i++) packs[random.nextInt(packs.length)],
        ];
      } else {
        ids = [drawFrom[random.nextInt(drawFrom.length)]];
      }
      ids.sort(
          (a, b) => _healthOf(b, enemies).compareTo(_healthOf(a, enemies)));
      final elite = !pack &&
          random.nextDouble() <
              towerEliteChanceOf(heat, floor, budget.eliteChance, rules: rules);
      // Rules 26: a lone Elite on the floors leading to a giant is one of
      // the wardens the giant replaced (towerOldWardenPoolOf), drawn last
      // from this floor's own stream so nothing else moves.
      // Floors 21-24 hold only packs, so the Elite roll is made there after
      // the pack's draw, and a hit puts the old warden in the pack's place.
      final packElite = pack &&
          budget.minFoes > 1 &&
          rules >= towerGiantWardensRules &&
          towerOldWardenPoolOf(floor) != null &&
          // The floor's own Elite chance, without Heat's: the old warden
          // comes about as often at every Heat, as floor 25's did.
          random.nextDouble() < budget.eliteChance;
      final oldPool = (elite || packElite) && rules >= towerGiantWardensRules
          ? towerOldWardenPoolOf(floor)
          : null;
      if (oldPool != null) drawnOut?.addAll(ids);
      final fought = oldPool == null
          ? TowerFloor(
              floor: floor,
              kind: budget.kind,
              chapter: budget.chapter,
              extra: extra,
              events: events,
              heat: heat,
              rules: rules,
              armour: armour,
              enemyIds: List.unmodifiable(ids),
              affixes: List.unmodifiable(affixes(pack)),
              elite: elite)
          : TowerFloor(
              floor: floor,
              kind: budget.kind,
              chapter: budget.chapter,
              extra: extra,
              events: events,
              heat: heat,
              rules: rules,
              armour: armour,
              enemyIds:
                  List.unmodifiable([oldPool[random.nextInt(oldPool.length)]]),
              affixes: List.unmodifiable(affixes(false)),
              elite: true);
      final scale = towerOldWardenScaleOf(floor);
      return oldPool == null || scale == 1.0 ? fought : fought.scaledBy(scale);
  }
}
