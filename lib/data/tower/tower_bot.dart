// The Tower's bot (v1.845): plays whole runs on the headless fight
// (simulateSimFight), for the tests and QA's balance batch (phase 2). It
// moves the run through the same functions the screens will
// (towerAfterFight, towerPick), so what it measures is the Tower itself.
// Its fights are set up as the app's Tower fight sets them (towerBotFight):
// the clans' standings, the floor's affixes and Elite, the die's own
// skills, a die rerolled as a player would. A die gained goes to the bag;
// the bot tries it before it rolls it (towerBotRollBest).

import 'tower_first_legate.dart';
import 'tower_floor9_stall.dart';
import 'tower_upper_slope.dart';
import 'tower_calm_first.dart' show towerStraightAmbush;
import 'tower_grudges.dart' show towerWithPast;
import 'tower_fresh.dart' show TowerBargainDeal;
import 'tower_bargains.dart' show towerBargainDealAt;
import 'tower_pace.dart';
import 'dart:math';

import '../../combat/carver_core.dart' show carverCoreFor;
import '../../combat/inker_core.dart' show inkerCoreFor;
import '../../combat/kindler_core.dart' show kindlerCoreFor;
import '../../combat/starters_by_floor.dart' show starterTowerFloor;
import '../../combat/tracker_core.dart' show trackerCoreFor;
import '../../combat/carver_bastion.dart';
import '../../combat/drawer_rime.dart'
    show drawerRimeFor, rimeSkillsAt, rimeSpells, rimeSpellsAt;
import '../../combat/fight_opening.dart';
import '../../combat/dice_faces.dart' show dieSignatureSkillIds;
import '../../combat/enemy_affix.dart';
import '../../combat/fight_numbers.dart';
import '../../combat/fight_recap.dart' show FightRecapRecorder;
import '../factions.dart' show ClanData;
import '../sim_combat.dart';
import '../sim_growth.dart' show simSkillScore;
import '../training.dart' show statPickForShares;
import 'tower_clans_open.dart' show towerOpenCallingsFor, towerStartPoolFor;
import 'tower_clans.dart';
import 'tower_coins.dart';
import 'tower_dice.dart' show towerChooseDie;
import 'tower_discovery.dart' show towerOathsLateFor;
import 'tower_doors.dart';
import 'tower_events.dart';
import 'tower_floors.dart';
import 'tower_gear_choice.dart' show towerBotGear;
import 'tower_hero.dart';
import 'tower_levelup_loot.dart';
import 'tower_pouch.dart';
import 'tower_progress.dart';
import 'tower_rare_cards.dart';
import 'tower_rare_merchants.dart';
import 'tower_records.dart';
import 'tower_rewards.dart';
import 'tower_rules4.dart';
import 'tower_coin_sink.dart' show towerSmithPriceOf;
import 'tower_presence.dart' show towerPresenceFor;
import 'tower_run.dart';
import 'tower_session.dart' show towerPoliticsOf;
import 'tower_stranger.dart';
import 'tower_stun_rule.dart';
import 'tower_tables.dart';
import '../../combat/battlefield_condition.dart';
import 'tower_condition.dart' show towerFightDrawOf, towerRevisitSalt;
import 'tower_weather.dart' show towerFightWeatherOf;
import 'tower_gentle_start.dart' show towerBlowCapOf, towerFoeDiceReadOf;
import 'tower_skill_face.dart' show towerBotPlaceSkills;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'descent_map.dart' show DescentNode, DescentNodeKind;
import 'descent_stops.dart'
    show
        descentBotStopChoice,
        descentChooseStop,
        descentStopPending,
        descentStoreWaiting;
import 'tower_descent.dart'
    show
        descentFloorOf,
        descentNeedsRoute,
        descentNodeIsElite,
        descentStart,
        descentStep,
        descentWaysOf;

export 'tower_records.dart';

/// [floor] of [run] fought by [hero] on the headless fight, set up as the
/// app's Tower fight sets it (tower_fight_launcher.dart, FightScreen with
/// TowerFloor.modifiersFor, fight_setup.dart's _ensureEnemiesBuilt):
/// - the clans' standings of the Tower's session (towerPoliticsOf), and
///   the main clan's die resonating when it is the one in play;
/// - the skills of the die's own Skill faces (its signature skills, as
///   fight_setup.dart lends them), learned or not;
/// - the Elite: the floor's, else a lone ordinary foe's own roll on a
///   floor that forces no affix ([eliteChance]);
/// - the affixes rolled by rollEncounterAffixes under the foes' doctrine,
///   the floor's forced ones in place of the first foe's;
/// - no goal (a fight whose loss goes on, `lossContinues`, rolls none);
/// - the hero rerolling a weak face, within the round's three rolls;
/// - on rules 5's early floors, the ambush forced (the foes' turn before
///   round 1) and the foes' damage times the hero's unlock health factor
///   (TowerFloor.damageFor, EncounterModifiers.damageMultiplier).
/// - the battlefield condition the screen rolls (fight_setup.dart), from
///   [conditionRandom], a stream of its own so that a fight's other rolls
///   stay the same; none when it is null (the bot's trial fights: a player
///   doesn't know what the next fight brings) or on the calm first fight.
/// Not played (the headless fight has none): the hidden intents of an
/// Ambush and of the Dark (the bot never reads them), momentum, Quick
/// Resolve.
/// [clans], when given, are the clans' records the standings read; else
/// [data]'s (TowerData.clanData).
/// [onRolled], when given, is told the fight's Elite and affixes as rolled
/// (the bot's onFight record); it draws nothing.
/// On rules 10, Spare die's die (towerSpareDieOf) is rolled once as the
/// fight opens. On rules 13 with the weather on, the floor's sky and its
/// anomaly (towerFightWeatherOf) play as the app's fight plays them.
SimFightOutcome towerBotFight({
  required TowerRun run,
  required TowerFloor floor,
  required SimCharacter hero,
  required TowerData data,
  required Random random,
  ClanData? clans,
  void Function(bool elite, List<List<EnemyAffix>> affixes)? onRolled,
  FightRecapRecorder? recap,
  Random? conditionRandom,
}) {
  final clanData = clans ?? data.clanData;
  final politics = towerPoliticsOf(run);
  final enemies = [
    for (final id in floor.enemyIds)
      MapEntry(id, data.enemies[id] as Map<String, dynamic>),
  ];
  // The opening's rolls, the played fight's (fight_opening.dart). The calm
  // first fight (tower_calm_first.dart) rolls none, as the lesson path.
  final elite = !floor.calm &&
      rollFightElite(
          enemies: enemies,
          forceElite: floor.elite,
          forcedAffixes: floor.affixes.isNotEmpty,
          chance: floor.eliteTold ? 0 : eliteChance,
          random: random);
  final opening = rollFightAffixes(
      enemies: enemies,
      elite: elite,
      random: random,
      forcedAffixes: floor.affixes,
      lesson: floor.calm);
  final affixes = opening.affixes;
  onRolled?.call(elite, [for (final a in affixes) List.unmodifiable(a)]);
  // A clan's die with its Resonance lit rolls its low faces one more
  // (clan_dice.dart), for this fight.
  final ownFaces = hero.diceFaces;
  hero.diceFaces = resonatingFaces(
          ownFaces, data.dice[hero.diceId] as Map<String, dynamic>?,
          politics: politics, clans: clanData, raw: data.facesOf(hero.diceId))
      .faces;
  // The die's signature skills, lent for the fight (fight_setup.dart): the
  // headless fight casts only the skills learned.
  final lent = [
    for (final id in dieSignatureSkillIds(
        data.dice[hero.diceId] as Map<String, dynamic>?))
      if (id.isNotEmpty && hero.unlockedSkillIds.add(id)) id,
  ];
  // The Drawer's Rime (drawer_rime.dart): until the orientations are
  // offered, the sweep gives its skills by floor, as the tables would deal
  // their tiers; its spells are lent for the fight.
  final rime = drawerRimeFor(hero.professionId);
  final rimeLent = [
    if (rime)
      for (final id in rimeSpellsAt(floor.floor))
        if (!hero.knownSpells.any((s) => s.id == id)) rimeSpells[id]!,
  ];
  hero.knownSpells.addAll(rimeLent);
  simDrawerBand = floor.floor >= 10 ? 'f10+' : 'f1-9';
  // The starters unlock by floor (starters_by_floor.dart), as the app's.
  starterTowerFloor = floor.floor;
  // The Inker's trial kit (sweep only, until it is built), by floor.
  simInkerKit = {
    if (simInkerVenomFloor > 0 && floor.floor >= simInkerVenomFloor) 'venom',
    if (simInkerSlyFloor > 0 && floor.floor >= simInkerSlyFloor) 'sly',
  };
  // The Carver's Bastion (carver_bastion.dart): until the orientations are
  // chosen at creation, the sweep gives its kit by floor; Tower Face takes
  // the first Guard's place on the die, Bastion Slam the first plain
  // Attack's, for the fight.
  final bastion = carverBastionFor(hero.professionId) && towerCoresOf(run);
  simBastionKit = bastion ? bastionKitAt(floor.floor) : const {};
  simBastionUnbrokenUsed = false;
  if (bastion) {
    hero.diceFaces =
        bastionFaces(hero.diceFaces, hero.diceSkillAssignments, simBastionKit);
    if (simBastionKit.contains(BastionSkill.bastionSlam) &&
        hero.unlockedSkillIds.add(bastionSlamSkillId)) {
      lent.add(bastionSlamSkillId);
    }
  }
  // Rules 10's Spare die (tower_rare_cards.dart): its die rolled once.
  final spare = towerSpareDieOf(run, hero, data);
  // Rules 13's weather (tower_weather.dart): the floor's sky and anomaly.
  final weather = towerFightWeatherOf(run, floor);
  // The played fight's battlefield condition (fight_setup.dart), under the
  // same modifiers.
  final condition = floor.ambush
      ? BattlefieldCondition.ambush
      : conditionRandom == null || floor.calm
          ? null
          : rollBattlefieldCondition(
              enemyCount: enemies.length,
              random: conditionRandom,
              ambush: !floor.modifiersFor(run.professionId).noAmbush);
  // The Carver casts nothing: its Fury row stands where the Spells button is
  // (#1854). A spell card the game deals it is dead in its hand, so the bot
  // holds none in the fight either.
  final carver = carverCoreFor(hero.professionId) && towerCoresOf(run);
  final uncast = [if (carver) ...hero.knownSpells];
  if (carver) hero.knownSpells.clear();
  simFoeRead = towerFoeDiceReadOf(floor.floor);
  final outcome = simulateSimFight(
    // Presence (tower_presence.dart): the foes of an ordinary floor waver
    // sooner, as the app's fight.
    presence: towerPresenceFor(run, hero, floor.kind),
    // Builds and pace (tower_pace.dart), as the app's fight.
    ashWellOpeningMana: towerMageOpeningManaOf(run.mageMana, floor.floor),
    healthMultiplier: floor.topHealthScale *
        towerUpperSlopeOf(
            on: run.upperSlope,
            floor: floor.floor,
            topScale: floor.topHealthScale) *
        (run.shortWardens && floor.kind == TowerFloorKind.warden
            ? towerWardenHealthScale
            : 1.0) *
        towerFirstLegateScaleOf(
            firstLegate: run.firstLegate, floor: floor.floor, kind: floor.kind),
    // The blow cap (tower_gentle_start.dart), as the app's fight.
    blowCapShare: towerBlowCapOf(floor.floor, on: run.blowCap),
    // The foes' own dice (foe_real_dice.dart), as the app's fight.
    foeRealDice: run.foeRealDice,
    armourMeter: run.armourMeter,
    // The Carver (carver_core.dart), as the app's Tower fight.
    carverOn: carver,
    // The Inker, as the app's Tower fight (the same rules).
    inkerOn: inkerCoreFor(hero.professionId) && towerCoreAwakeOf(run),
    // The Kindler, as the app's Tower fight (the same rules).
    kindlerOn: kindlerCoreFor(hero.professionId) && towerCoresOf(run),
    // Rules 24: the Kindler's spells feed the Watchfire.
    kindlerSpells: run.rules >= towerKindlerSpellRules,
    // The Phoenix Sigil holds through the blow's shatter, as the app's
    // Tower fight.
    sigilHoldsShatter: true,
    // The cleric's overheal on purpose, the Tower's bot only (the story's
    // simulator keeps its heal-below-half rule, boss_balance_test).
    kindlerOverheal: kindlerCoreFor(hero.professionId),
    towerRules: true,
    wardRanks: run.wardRanks,
    rankFloor: run.rankFloor,
    // The stun rule and its counterweight, as the app's Tower fight.
    stunRule: run.stunRule,
    foeHealthTimes: towerStunFoeHealthOf(run),
    // The Tracker, as the app's Tower fight (the same rules).
    trackerOn: trackerCoreFor(hero.professionId) && towerCoreAwakeOf(run),

    rimeSkills: rime ? rimeSkillsAt(floor.floor) : const {},
    character: hero,
    enemies: enemies,
    chapter: floor.chapter,
    zoneMultiplier:
        floor.extraFor(run.professionId) * (weather?.foeScale ?? 1.0),
    skills: data.skills,
    items: data.items,
    random: random,
    clashOff: const {'goal'},
    clanStanding: (id) => politics.standingOf(id, clanData),
    affixes: affixes,
    elite: elite,
    rerollWeakFaces: true,
    condition: condition,
    damageMultiplier:
        floor.damageFor(run.raceId, run.professionId, run.unlocksOwned),
    spareFaces: spare == null ? const [] : hero.ownedDice[spare]!,
    spareAssignments: spare == null
        ? const {}
        : towerSpareDiePlaced(hero, spare, data, run: run),
    recap: recap,
    weather: weather?.effects,
    anomaly: weather?.anomaly,
  );
  hero.knownSpells.addAll(uncast);
  hero.diceFaces = ownFaces;
  starterTowerFloor = 0;
  hero.unlockedSkillIds.removeAll(lent);
  hero.knownSpells.removeWhere(rimeLent.contains);
  return outcome;
}

/// Plays one whole run of [seed] with the unlocks of [progress] (none by
/// default, [towerAllUnlocked] for all) and returns it ended: won, or dead
/// on the floor it lost. The race and profession are drawn by the seed
/// among those open, unless given; it starts unsworn ([clanId] swears one
/// from the start) and takes the first oath it is offered ([choice], when
/// given, picks its cards instead: an offer's index, or null to refuse).
/// [events] is the floor events' version the run plays (towerStart; by
/// default towerEventsLive, the app's; 0, none). [heat] is the run's Heat
/// (TowerRun.heat; 0, the plain climb). [perks] are the perks worn (null:
/// those [progress] wears, TowerProgress.wornPerks); [coins] is how the bot
/// spends its coins ([TowerBotCoins]). [rules] is the rules the climb plays
/// (TowerRun.rules; by default towerRulesLive, the app's; 1, the stat picks
/// and the spoils chest): on rules 2 and up the bot takes its loot by
/// [towerBotLootChoice].
///
/// [onFight] and [onEvent] (tower_records.dart, for QA's sweeps) are told
/// each fight the bot plays and each floor event it settles; they only
/// read the run, which plays the same with or without them. [pouchChoice]
/// (rules 7's pouches) is asked at each pouch step which pouch to open
/// (TowerPouchChoice); without it the bot opens its own. [onTable] (the
/// rules-10 measures) is told each table the bot chooses from and the index
/// it takes (null: refused); it only reads.
/// A study's watcher (the memory study, rules 36): told every state the
/// bot's loop passes through and every store it opens. Null in the game.
void Function(TowerRun run)? towerBotStepWatch;

TowerRun playTowerRun({
  required int seed,
  required TowerData data,
  TowerProgress progress = const TowerProgress(),
  String? raceId,
  String? professionId,
  String? clanId,
  int? Function(TowerRun run)? choice,
  int events = towerEventsLive,
  int heat = 0,
  Iterable<String>? perks,
  TowerBotCoins coins = TowerBotCoins.full,
  int rules = towerRulesLive,
  TowerFightHook? onFight,
  TowerEventHook? onEvent,
  TowerPouchChoice? pouchChoice,
  void Function(TowerRun run, int? index)? onTable,
  bool descent = false,
}) {
  // A new floor event's result on [after] (TowerRun.lastEvent), reported.
  void reportEvent(TowerRun before, TowerRun after, {int? rounds}) {
    if (onEvent == null) return;
    final result = after.lastEvent;
    if (result == null || identical(result, before.lastEvent)) return;
    final record = _eventRecordOf(result, after, rounds: rounds);
    if (record != null) onEvent(after, record);
  }

  final pick = towerRandom(seed, 0, TowerStream.start);
  T draw<T>(List<T> from) => from[pick.nextInt(from.length)];
  final races = data.races.keys.toList()..sort();
  // The callings open: the record's, or with the callings open every one
  // (tower_clans_open.dart).
  final professions =
      towerOpenCallingsFor(progress, data.professions.keys).toList()..sort();
  // The race drawn first, then the calling (the draws' order kept).
  final race = raceId ?? draw<String>(races);
  final calling = professionId ?? draw<String>(professions);
  // The clans that may offer their oath: the record's, or with the clans
  // open (tower_clans_open.dart) the hero's.
  final clans = towerStartPoolFor(progress, race, calling, data);
  // The Green Descent (tower_descent.dart): the same start on its map.
  final down = descent || (towerBotDescentOverride ?? false);
  var run = down
      ? descentStart(
          seed: seed,
          raceId: race,
          professionId: calling,
          masteryPoints: progress.masteryOf(calling),
          favour: progress.favour,
          clanId: clanId ?? '',
          clanPool: clans,
          startUnlocks: progress.startUnlocks,
          unlocksOwned: progress.unlocksOwned,
          heat: heat,
          perks: perks ?? progress.wornPerks,
          rules: rules,
          data: data,
        )
      : towerStart(
          seed: seed,
          raceId: race,
          professionId: calling,
          masteryPoints: progress.masteryOf(calling),
          favour: progress.favour,
          clanId: clanId ?? '',
          clanPool: clans,
          startUnlocks: progress.startUnlocks,
          unlocksOwned: progress.unlocksOwned,
          // A new player's oaths held back (#1816), as the app's start.
          oathsLate: towerOathsLateFor(progress),
          events: events,
          heat: heat,
          perks: perks ?? progress.wornPerks,
          rules: rules,
          data: data,
        );
  // Rivals with a reason (tower_grudges.dart): the record's past copied in.
  run = towerWithPast(run, progress);
  // The first Legate (tower_first_legate.dart), as the app's start.
  run = run.copyWith(firstLegate: !down && towerFirstLegateFor(progress));
  // Floor 21 as a slope (tower_upper_slope.dart), as the app's start.
  run = run.copyWith(upperSlope: towerUpperSlopeOn);
  // The oath's own pace (tower_run.dart, v2.10.447), as the app's start.
  run = run.copyWith(clanOathPace: towerClanOathPaceOn);
  // The December review's rule fixes, as the app's start.
  run = run.copyWith(decFixes: towerDecFixesOn, wardRanks: towerWardRanksOn);
  // The merchant of floor 9 (tower_floor9_stall.dart), as the app's start.
  run = run.copyWith(floor9Stall: !down && towerFloor9StallOn);
  final floors = towerFloorsFor(seed, data.enemies,
      events: events,
      heat: run.heat,
      rules: run.rules,
      armour: run.armourMeter);
  // The start's dice (its unlocks', a clan sworn at the start) tried
  // against the calling's own.
  final start = towerHeroOf(run, data);
  run = towerBotRollBest(run, data, floors, [
    for (final id in start.ownedDice.keys)
      if (id != start.diceId) id,
  ]);
  while (!run.isOver) {
    towerBotStepWatch?.call(run);
    // A new skill on a face (tower_skill_face.dart, the trial on): the
    // bot's face for each skill waiting, before anything else, an ambush
    // taken straight into its fight included (v2.10.332, as the screen).
    if (run.skillFace) {
      final placed = towerBotPlaceSkills(run, data);
      if (!identical(placed, run)) {
        run = placed;
        continue;
      }
    }
    // Rules 12's doors: the fork's door chosen first (towerBotDoorChoice);
    // a Market's store shopped and left at once.
    if (towerDoorPending(run)) {
      run = towerTakeDoor(run, data, towerBotDoorChoice(run, data));
      if (run.store != null) run = _botStore(run, data, floors, coins, onEvent);
      continue;
    }
    // A descent's fork: the bot's way down (towerBotWayOf).
    if (descentNeedsRoute(run)) {
      run = descentStep(run, towerBotWayOf(run, data).id, data: data);
      continue;
    }
    // A stop node (descent_stops.dart): its choice, no fight.
    if (descentStopPending(run)) {
      final played =
          descentChooseStop(run, data, descentBotStopChoice(run, data));
      if (!identical(played, run)) {
        run = played;
        // The stop's store (a trader, the camp's trade, the pool's
        // bargain; v2.10.452): shopped by the fire before the way down, as
        // the screen opens it (descentStoreWaiting).
        if (descentStoreWaiting(run)) {
          run = _botStore(run, data, floors, coins, onEvent);
        }
        continue;
      }
    }
    if (run.status == TowerStatus.climbing) {
      var hero = towerHeroOf(run, data);
      // A parley (floor events PR 3): talked when hurt (on the oath, passed
      // with no roll). Passed: on to the next floor, its picks taken there.
      if (towerEventKindOf(run) == TowerEventKind.parley &&
          run.parley == null) {
        final floor = run.floor;
        final talk =
            hero.currentHealth < _towerBotParleyHealth * hero.maxHealth;
        final before = run;
        run = towerChooseParley(run, data, talk, hero: hero);
        if (!talk && onEvent != null && run.parley == false) {
          onEvent(run,
              TowerParleyRecord(floor: floor, talked: false, passed: false));
        }
        reportEvent(before, run);
        if (run.floor != floor) {
          run = _botStatPicks(run, data);
          continue;
        }
      }
      // A shortcut (floor events PR 2): taken with health to spare.
      if (towerEventKindOf(run) == TowerEventKind.shortcut &&
          run.shortcut == null) {
        run = towerChooseShortcut(run, data,
            hero.currentHealth >= towerBotShortcutHealth * hero.maxHealth);
        if (onEvent != null && run.shortcut == false) {
          onEvent(run, TowerShortcutRecord(floor: run.floor, taken: false));
        }
        hero = towerHeroOf(run, data);
      }
      // Hexed (rules 4) and behind an Elite door (rules 12) as the app's
      // fight is (towerFloorOf). A descent meets the app's own node
      // (towerFloorOf's descent branch): the Tower's door, band, late-wall
      // and rare-card scales are the Tower's floors', not the Descent's.
      final floor = run.isDescent
          ? towerFloorOf(run, data)
          // Rules 33: the floor's Elite settled ahead, as the app's
          // (towerFloorOf).
          : towerEliteToldFloorOf(
              run,
              towerRareFloorOf(
                  run,
                  towerCallingBandFloorOf(
                      run,
                      towerDoorFloorOf(
                          run,
                          towerHexFloor(
                              run,
                              run.isDescent
                                  // A descent fights its node (descentFloorOf).
                                  ? descentFloorOf(run, data)
                                  : (run.shortcut ?? false) ||
                                          towerDoorEliteOf(run)
                                      ? towerShortcutFloor(
                                          floors[run.floor - 1])
                                      // The calm first fight, as the game's
                                      // (towerFloorOf; v2.10.335).
                                      : run.calmFirst && run.floor == 1
                                          ? floors[0].calmed()
                                          : floors[run.floor - 1])))));
      final maxHealth = hero.maxHealth;
      final healthBefore = hero.currentHealth;
      final potionsBefore = hero.potions;
      var elite = false;
      var affixes = const <List<EnemyAffix>>[];
      final outcome = towerBotFight(
        run: run,
        floor: floor,
        hero: hero,
        data: data,
        random: towerRandom(seed, towerBotFightDraw(run), TowerStream.fight),
        conditionRandom: towerBotConditions
            ? towerRandom(seed, towerBotFightDraw(run), TowerStream.condition)
            : null,
        // The death recap (tower_recap.dart): the blows the hero takes.
        recap: FightRecapRecorder(),
        onRolled: onFight == null
            ? null
            : (e, a) {
                elite = e;
                affixes = a;
              },
      );
      final fought = run;
      run = towerAfterFight(run, data,
          won: outcome.won,
          healthLeft: hero.currentHealth,
          potionsLeft: hero.potions,
          maxHealthBefore: maxHealth,
          rounds: outcome.rounds,
          recap: outcome.recap);
      onFight?.call(
          run,
          TowerFightRecord(
            floor: fought.floor,
            won: outcome.won,
            rounds: outcome.rounds,
            healthBefore: healthBefore,
            healthAfter: outcome.won ? hero.currentHealth : 0,
            potionsBefore: potionsBefore,
            maxHealth: maxHealth,
            potionsUsed: outcome.potionsUsed,
            ambush: floor.ambush,
            elite: elite,
            elitePack: floor.elitePack,
            shortcut: fought.shortcut ?? false,
            hexed: towerHexedOf(fought),
            kind: floor.kind,
            foes: List.unmodifiable(floor.enemyIds),
            affixes: affixes,
            fled: outcome.fled,
          ));
      if (onEvent != null) {
        reportEvent(fought, run, rounds: outcome.rounds);
        if (!outcome.won) {
          // Lost: the rival not outrun, the shortcut's fight lost.
          if (towerEventKindOf(fought) == TowerEventKind.rival) {
            onEvent(
                run,
                TowerRivalRecord(
                    floor: fought.floor,
                    outrun: false,
                    won: false,
                    rounds: outcome.rounds));
          }
          if (fought.shortcut ?? false) {
            onEvent(
                run,
                TowerShortcutRecord(
                    floor: fought.floor, taken: true, won: false));
          }
        }
      }
    }
    if (run.status == TowerStatus.choosing) {
      // The level-up first, as the story's bot takes its picks.
      run = _botStatPicks(run, data);
      // Rules 7's pouches: one opened first (towerBotOpenPouch).
      if (run.atPouchStep) {
        run = pouchChoice == null
            ? towerBotOpenPouch(run, data)
            : _openChosenPouch(run, data, pouchChoice);
      }
      if (coins == TowerBotCoins.full) run = _botReroll(run, data);
      final hero = towerHeroOf(run, data);
      final owned = hero.ownedDice.keys.toSet();
      // Rules 10's rare and fuse cards (tower_rare_cards.dart), last on the
      // table: taken by their own rules, else the plain choice among the
      // others.
      final rare = choice == null && run.offer.any(towerIsRareCard)
          ? towerBotRareChoice(run, hero, data)
          : null;
      final plain = choice == null && run.offer.any(towerIsRareCard)
          ? run.copyWith(offer: [
              for (final c in run.offer)
                if (!towerIsRareCard(c)) c,
            ])
          : run;
      var index = rare ??
          (choice != null
              ? choice(run)
              : plain.pouches && plain.table == TowerTableKind.levelUp
                  ? towerBotPouchCardChoice(plain, hero, data)
                  : plain.pouch == TowerPouchKind.purse.name
                      ? towerBotPurseChoice(plain, hero, data: data)
                      : towerRoundTwoOf(plain.rules)
                          ? towerBotRoundTwoChoice(plain, hero, data)
                          : plain.table == TowerTableKind.loot
                              ? towerBotLootChoice(plain, hero, data)
                              : towerBotChoice(plain, clans: data.clans));
      if (choice == null && rare == null) {
        index = towerBotSpellFirst(plain, hero, index);
      }
      onTable?.call(run, index);
      final card = index != null && index >= 0 && index < run.offer.length
          ? run.offer[index]
          : null;
      final chose = run;
      run = towerPick(run, data, index,
          hero: hero,
          stat: card?.kind == TowerRewardKind.statPick
              ? towerBotStatChoice(hero)
              : null);
      // The gear choice (tower_gear_choice.dart): equipped when it is
      // better, as the automatic rule wears it.
      run = towerBotGear(run, data);
      // The setback's check waiting (the event modal on): rolled at once.
      if (run.checkPending) run = towerResolveCheck(run, data);
      // A skip's landing: the skipped floors' picks, taken there (a
      // shortcut's landing card, if any, is the next pass's choice).
      run = _botStatPicks(run, data);
      // The floor's event settled by the pick, the gear choice or the check
      // (towerAfterEvent): a setback's check, a shortcut's landing.
      reportEvent(chose, run);
      // A die gained (a die card's, an oath's) goes to the bag: tried.
      final gained = switch (card?.kind) {
        TowerRewardKind.die => card!.id,
        TowerRewardKind.clanOath => towerClanDieOf(card!.id, data.dice),
        _ => null,
      };
      if (gained != null && !owned.contains(gained)) {
        run = towerBotRollBest(run, data, floors, [gained]);
      }
      run = _botStore(run, data, floors, coins, onEvent);
    }
  }
  return run;
}

/// The record of [result], the floor event [run] has just settled (its
/// TowerRun.lastEvent); [rounds], the fight's on a rival's floor. Null for
/// a store's (reported as the bot leaves it, _botStore).
TowerEventRecord? _eventRecordOf(TowerEventResult result, TowerRun run,
        {int? rounds}) =>
    switch (result.kind) {
      TowerEventKind.test => TowerCheckRecord(
          floor: result.from,
          ability: result.ability ?? '',
          roll: result.roll ?? 0,
          modifier: result.modifier ?? 0,
          dc: result.dc ?? 0,
          passed: result.passed,
          to: result.to),
      TowerEventKind.rival => TowerRivalRecord(
          floor: result.from,
          outrun: result.passed,
          won: true,
          rounds: rounds ?? 0),
      TowerEventKind.shortcut => TowerShortcutRecord(
          floor: result.from, taken: true, won: true, landedOn: result.to),
      TowerEventKind.parley => TowerParleyRecord(
          floor: result.from,
          talked: true,
          passed: result.passed,
          ability: result.ability,
          roll: result.roll,
          modifier: result.modifier,
          dc: result.dc),
      TowerEventKind.bargain => TowerBargainRecord(
          floor: result.from,
          taken: result.passed,
          cut: run.bargains[result.from] ?? 0),
      TowerEventKind.merchant => null,
    };

/// How the bot spends its Tower coins (v2.10.0, tower_coins.dart): a policy
/// simple enough to measure.
enum TowerBotCoins {
  /// The stall's salve and bundle only, as the bot bought them with marks
  /// before coins (the base the coins' power is measured on).
  stall,

  /// The stall's salve and bundle, its boon whenever the coins are there
  /// (taken as a boon floor's card), and one reroll of a boon table that
  /// deals no new skill (_botReroll). It never banishes: it has no
  /// notion of a card it does not want.
  full,
}

/// [run] after the bot's reroll (TowerBotCoins.full): a boon table with no
/// skill card (only a rank-up, a die or a spell: the bot takes a skill
/// first) is rerolled once, when the coins pay it.
TowerRun _botReroll(TowerRun run, TowerData data) {
  // Rules 4, Free hand: a loot table with no gear upgrade, rerolled when it
  // is free (its first reroll, floors 1 to towerFreeHandFloors).
  if (towerRoundTwoOf(run.rules) &&
      run.table == TowerTableKind.loot &&
      (!run.pouches || run.pouch == TowerPouchKind.gear.name) &&
      towerCanReroll(run) &&
      towerRerollPriceOf(run) == 0 &&
      (run.rerolls[run.floor] ?? 0) == 0) {
    final hero = towerHeroOf(run, data);
    final i = towerBotLootChoice(run, hero, data);
    if (i == null || run.offer[i].kind != TowerRewardKind.gear) {
      return towerReroll(run, data, hero: hero);
    }
  }
  // Rules 2: a Level Up table with no skill card, once a floor.
  if (run.rules >= 2) {
    if (run.table != TowerTableKind.levelUp ||
        (run.rerolls[run.floor] ?? 0) > 0 ||
        run.offer.any((c) => c.kind == TowerRewardKind.skill) ||
        !towerCanReroll(run) ||
        towerRerollPriceOf(run) > run.coins) {
      return run;
    }
    return towerReroll(run, data);
  }
  if (!towerBoonFloorsOf(run.heat).contains(run.floor) ||
      (run.rerolls[run.floor] ?? 0) > 0 ||
      run.offer.any((c) => c.kind == TowerRewardKind.skill) ||
      !towerCanReroll(run) ||
      towerRerollPriceOf(run) > run.coins) {
    return run;
  }
  return towerReroll(run, data);
}

/// [run] after the store open on its landing, as the bot shops (floor
/// events PR 4; in coins from v2.10.0): at a merchant, the salve under
/// [_towerBotSalveHealth] of its health, then (TowerBotCoins.full) the boon
/// when the coins are there, its card taken as a boon floor's
/// (towerBotChoice) and a die gained tried, then the bundle with
/// [_towerBotBundlePotions] potions or fewer in the bag (each within the
/// coins left); a bargain always taken. Then it leaves.
/// [onEvent], when given, is told the pedlar's potions, the merchant's
/// sales (as the bot leaves) and the bargain's choice.
TowerRun _botStore(
    TowerRun run, TowerData data, List<TowerFloor> floors, TowerBotCoins coins,
    [TowerEventHook? onEvent]) {
  towerBotStepWatch?.call(run);
  // Rules 4, Purse's pedlar: a potion while the bag holds fewer than
  // [_towerBotBundlePotions] and the coins pay it.
  // Not on an ambush taken straight into its fight (tower_calm_first.dart).
  final pedlar = run;
  while (!towerStraightAmbush(run) &&
      run.potions < _towerBotBundlePotions &&
      towerCanBuyPotion(run)) {
    run = towerBuyPotion(run);
  }
  if (onEvent != null && run.potions != pedlar.potions) {
    onEvent(
        run,
        TowerPedlarRecord(
            floor: run.floor,
            potions: run.potions - pedlar.potions,
            coinsBefore: pedlar.coins,
            coinsAfter: run.coins));
  }
  final entered = run;
  switch (towerStoreKindOf(run)) {
    case TowerEventKind.merchant
        when towerStrangerAt(run, run.store!) ||
            towerRareKeeperAt(run, run.store!) != null:
      run = towerStrangerAt(run, run.store!)
          ? _botStranger(run, data, coins)
          : _botRare(run, data, coins, floors);
      if (onEvent != null) {
        final floor = run.store!;
        onEvent(
            run,
            TowerStoreRecord(
                floor: floor,
                bought: List.unmodifiable(run.bought[floor] ?? const []),
                coinsBefore: entered.coins,
                coinsAfter: run.coins,
                healed: 0));
      }
    case TowerEventKind.merchant:
      final hero = towerHeroOf(run, data);
      if (hero.currentHealth < _towerBotSalveHealth * hero.maxHealth) {
        run = towerBuy(run, data, 'salve', hero: hero);
      }
      if (coins == TowerBotCoins.full) {
        final bought = towerBuy(run, data, towerStallBoonId);
        if (!identical(bought, run) && bought.stallOffer.isNotEmpty) {
          run = _botTakeBoon(bought, hero, data, floors);
        }
      }
      if (run.potions <= _towerBotBundlePotions) {
        run = towerBuy(run, data, 'potions');
      }
      // The coin sink (tower_coin_sink.dart): the 2nd and 3rd boons while
      // [_towerBotSinkReserve] coins are left after them, then a hone of the
      // best Attack face of the die rolled (its best, towerBotRollBest).
      if (coins == TowerBotCoins.full && run.coinSink) {
        for (var n = 0; n < 2; n++) {
          final price = towerExtraBoonPrice(run);
          if (price == null || run.coins < price + _towerBotSinkReserve) break;
          final hero = towerHeroOf(run, data);
          final bought = towerBuyExtraBoon(run, data, hero: hero);
          if (identical(bought, run) || bought.stallOffer.isEmpty) break;
          run = _botTakeBoon(bought, hero, data, floors);
        }
        if (towerSmithOffered(run) &&
            !towerSmithUsedHere(run) &&
            run.coins >= towerSmithPriceOf(run)) {
          final hero = towerHeroOf(run, data);
          final face = _botBestAttackFace(run, data, hero);
          if (face != null) run = towerSmith(run, data, 0, face, hero: hero);
        }
      }
      if (onEvent != null) {
        final floor = run.store!;
        final sold = run.lastEvent;
        onEvent(
            run,
            TowerStoreRecord(
                floor: floor,
                bought: List.unmodifiable(run.bought[floor] ?? const []),
                coinsBefore: entered.coins,
                coinsAfter: run.coins,
                healed: sold != null &&
                        !identical(sold, entered.lastEvent) &&
                        sold.kind == TowerEventKind.merchant &&
                        sold.from == floor
                    ? sold.healed
                    : 0));
      }
    case TowerEventKind.bargain:
      run = towerChooseBargain(run, data, towerBotTakesBargain(run, data));
      if (onEvent != null) {
        final result = run.lastEvent;
        if (result != null && !identical(result, entered.lastEvent)) {
          final record = _eventRecordOf(result, run);
          if (record != null) onEvent(run, record);
        }
      }
    default:
      return run;
  }
  return towerLeaveStore(run);
}

/// The boon [bought] just opened (its stall offer): the card the bot picks
/// (a spell first, else its best) taken, and a new die rolled at once; [hero]
/// is the hero before the buy.
TowerRun _botTakeBoon(TowerRun bought, SimCharacter hero, TowerData data,
    List<TowerFloor> floors) {
  final index = towerBotSpellFirst(
          bought,
          hero,
          towerBotChoice(bought.copyWith(offer: bought.stallOffer),
              clans: data.clans),
          offer: bought.stallOffer) ??
      0;
  final card = bought.stallOffer[index];
  final run = towerTakeStallBoon(bought, index);
  if (card.kind == TowerRewardKind.die &&
      !hero.ownedDice.keys.toSet().contains(card.id)) {
    return towerBotRollBest(run, data, floors, [card.id]);
  }
  return run;
}

/// The face of the die in play the bot hones: the Attack face of the most
/// value with a hone left, or null.
int? _botBestAttackFace(TowerRun run, TowerData data, SimCharacter hero) {
  final faces = [
    for (final f in towerSmithableFaces(run, data, 0, hero: hero))
      if (f.type == 'Attack' && f.honesLeft > 0) f,
  ]..sort((a, b) => b.value.compareTo(a.value));
  return faces.isEmpty ? null : faces.first.face;
}

/// The bot at the Hooded Stranger's stall (rules 19, tower_stranger.dart),
/// with every coin to spend (TowerBotCoins.full; on the stall's base it buys
/// nothing): the rare card, then the sealed gear, each when the coins are
/// there; the blood price over [_towerBotBloodHealth] of its health, on
/// the best Attack face of the die it rolls first; the weather charm while
/// [_towerBotSinkReserve] coins are left after it. Never the map scrap (it
/// shows, it changes no fight).
TowerRun _botStranger(TowerRun run, TowerData data, TowerBotCoins coins) {
  if (coins != TowerBotCoins.full) return run;
  final floor = run.store!;
  final wares = towerStrangerWaresOf(run.seed, floor);
  for (final kind in const [
    TowerStockKind.rareCard,
    TowerStockKind.sealedGear,
  ]) {
    if (wares.contains(kind)) {
      run = towerBuy(run, data, towerStrangerWareId(kind));
    }
  }
  if (wares.contains(TowerStockKind.bloodPrice)) {
    final hero = towerHeroOf(run, data);
    if (hero.currentHealth >= _towerBotBloodHealth * hero.maxHealth) {
      final face = _botBestAttackFace(run, data, hero);
      if (face != null) run = towerBloodHone(run, data, 0, face, hero: hero);
    }
  }
  if (wares.contains(TowerStockKind.weatherCharm) &&
      run.coins >= towerStrangerCharmPrice + _towerBotSinkReserve) {
    run = towerBuy(run, data, towerStrangerWareId(TowerStockKind.weatherCharm));
  }
  return run;
}

/// The bot at a rare merchant's stall (rules 23, tower_rare_merchants.dart),
/// with every coin to spend (TowerBotCoins.full; on the stall's base it buys
/// nothing): his wares dearest first, each one the coins pay that has
/// something for the hero; a choice of cards taken as a boon's
/// (_botTakeBoon); the true cut on the best Attack face of the die it rolls
/// first.
TowerRun _botRare(TowerRun run, TowerData data, TowerBotCoins coins,
    List<TowerFloor> floors) {
  if (coins != TowerBotCoins.full) return run;
  final floor = run.store!;
  final keeper = towerRareKeeperAt(run, floor);
  if (keeper == null) return run;
  final wares = [...towerRareWaresOf(keeper)]
    ..sort((a, b) => towerRarePriceOf(b).compareTo(towerRarePriceOf(a)));
  for (final kind in wares) {
    if (run.coins < towerRarePriceOf(kind)) continue;
    final hero = towerHeroOf(run, data);
    if (kind == TowerStockKind.trueCut) {
      final face = _botBestAttackFace(run, data, hero);
      if (face != null) run = towerTrueCut(run, data, 0, face, hero: hero);
      continue;
    }
    final bought = towerBuy(run, data, towerRareWareId(kind), hero: hero);
    if (identical(bought, run)) continue;
    run = bought.stallOffer.isNotEmpty
        ? _botTakeBoon(bought, hero, data, floors)
        : bought;
  }
  return run;
}

/// The health share over which the bot pays the Stranger's blood price.
const double _towerBotBloodHealth = .60;

/// [run] with the level-up picks it waits on taken as the bot takes them
/// (the story's bot's shares). Each step's hero built once and handed on
/// (towerHeroOf replays the whole run).
TowerRun _botStatPicks(TowerRun run, TowerData data) {
  while (towerPendingPicks(run) > 0) {
    final hero = towerHeroOf(run, data);
    final offer = towerStatPickOffer(run, data, hero: hero);
    if (offer.isEmpty) break;
    run = towerTakeStatPick(
        run,
        data,
        statPickForShares(
            offer,
            simBuildShares[run.professionId] ?? {hero.preferredStat: 1.0},
            hero.pickedPoints),
        offer: offer);
  }
  return run;
}

/// The bot's door at [run]'s door step (rules 12, the proposal's bot): a
/// Rest under [towerBotDoorRestHealth] of its health; an Elite over
/// [towerBotDoorEliteHealth] before a floor that is no gate; a merchant
/// with [towerBotDoorMarketCoins] coins or more; else the Event door when
/// its event is a shortcut it would take (towerBotShortcutHealth) or a
/// parley it would talk at (hurt, _towerBotParleyHealth); else the first
/// safe door (a Market or a Rest), else the first.
int towerBotDoorChoice(TowerRun run, TowerData data, {SimCharacter? hero}) {
  final offer = towerDoorOfferOf(run);
  if (offer.isEmpty) return 0;
  hero ??= towerHeroOf(run, data);
  final share = hero.currentHealth / max(1, hero.maxHealth);
  final rest = offer.indexOf('rest');
  if (share < towerBotDoorRestHealth && rest >= 0) return rest;
  // Fresher doors: the Shrine as a Rest (and when hexed), the Cache as a
  // safe door.
  final shrine = offer.indexOf('shrine');
  if (shrine >= 0 && (share < towerBotDoorRestHealth || towerHexedOf(run))) {
    return shrine;
  }
  final elite = offer.indexOf('elite');
  if (share > towerBotDoorEliteHealth &&
      elite >= 0 &&
      towerBudgetOf(run.floor).kind == TowerFloorKind.fight) {
    return elite;
  }
  final merchant = offer.indexOf('merchant');
  if (run.coins >= towerBotDoorMarketCoins && merchant >= 0) return merchant;
  final shortcut = offer.indexOf('shortcut');
  if (shortcut >= 0 && share >= towerBotShortcutHealth) return shortcut;
  final parley = offer.indexOf('parley');
  if (parley >= 0 && share < _towerBotParleyHealth) return parley;
  final safe = offer.indexWhere((id) =>
      towerDoorKindOf(id) == TowerDoorKind.market ||
      towerDoorKindOf(id) == TowerDoorKind.rest ||
      towerDoorKindOf(id) == TowerDoorKind.cache ||
      towerDoorKindOf(id) == TowerDoorKind.shrine);
  return safe >= 0 ? safe : 0;
}

/// The bot's door thresholds (towerBotDoorChoice).

/// The coins the bot keeps after a coin sink's extra boon.
const int _towerBotSinkReserve = 10;
const double towerBotDoorRestHealth = .50;
const double towerBotDoorEliteHealth = .80;
const int towerBotDoorMarketCoins = 15;

/// How far apart a floor's refights draw on the fight stream: a floor met
/// again after the run's nth setback draws floor + n x this (floor events
/// PR 1, as the proposal's harness drew them), so a refight is a fresh
/// fight, not the one won before.
const int towerBotRevisitSalt = towerRevisitSalt;

/// Whether the bot's climbs roll the battlefield conditions the played
/// fight rolls (Ambush, Dark, Cramped, High Ground, Shrine). A measure may
/// put it off to compare; put it back after.
bool towerBotConditions = true;

/// The fight stream's index of [run]'s fight (towerRandom's floor): its
/// floor, or on a floor met again (at or below TowerRun.crest) its floor
/// salted by the setbacks taken, so a refight is a fresh fight.
int towerBotFightDraw(TowerRun run) => towerFightDrawOf(run);

/// The health share at which the bot takes a shortcut (floor events PR 2;
/// the proposal measured 70, 80 and 90%: at 80% it took 57 to 64% of the
/// offers and won 91 to 92%).
const double towerBotShortcutHealth = .80;

/// The health share under which the bot talks at a parley (floor events
/// PR 3; the proposal measured under 50%, under 70% and always: under 70%
/// it gets past about 0.3 floors a run, the top within the noise). On the
/// oath it passes with no roll, under the same share.
const double _towerBotParleyHealth = .70;

/// The health share under which the bot buys a merchant's salve, and the
/// potions in the bag at or under which it buys the bundle (floor events
/// PR 4, the proposal's policy).
const double _towerBotSalveHealth = .60;
const int _towerBotBundlePotions = 3;

/// The trial fights the bot gives each die it tries ([towerBotRollBest]).
const int _towerBotDieTrialFights = 4;

/// The most dice the bot tries at once: the one in play, those just gained,
/// then the others owned.
const int _towerBotDiceTried = 3;

/// [run] rolling the die its bot would choose after gaining [gained] (a
/// player's sensible choice, as the story's competent player tries a die
/// before it rolls it): each die tried ([_towerBotDiceTried] at most) fights
/// [run]'s next floor [_towerBotDieTrialFights] times at full health, on the
/// Tower's own trial stream; the most wins is rolled, the die in play
/// keeping a tie. [run] as it is when it is over, saved before the bag, or
/// has nothing to try.
TowerRun towerBotRollBest(TowerRun run, TowerData data, List<TowerFloor> floors,
    Iterable<String> gained) {
  if (run.isOver || run.dieChoice == null) return run;
  final hero = towerHeroOf(run, data);
  final current = hero.diceId;
  final tried = <String>[current];
  for (final id in [...gained, ...hero.ownedDice.keys.toList()..sort()]) {
    if (tried.length >= _towerBotDiceTried) break;
    if (hero.ownedDice.containsKey(id) && !tried.contains(id)) tried.add(id);
  }
  if (tried.length < 2) return run;
  final floor = towerHexFloor(
      run, run.isDescent ? descentFloorOf(run, data) : floors[run.floor - 1]);
  var best = current, bestWins = -1;
  for (final id in tried) {
    final trial = run.copyWith(dieChoice: id);
    final rolled = towerHeroOf(trial, data);
    var wins = 0;
    for (var i = 0; i < _towerBotDieTrialFights; i++) {
      final fighter = rolled.copy()..currentHealth = rolled.maxHealth;
      if (towerBotFight(
        run: trial,
        floor: floor,
        hero: fighter,
        data: data,
        random: towerRandom(run.seed, run.floor * _towerBotDieTrialFights + i,
            TowerStream.dieTrial),
      ).won) {
        wins++;
      }
    }
    if (wins > bestWins) {
      best = id;
      bestWins = wins;
    }
  }
  return towerChooseDie(run, data, best);
}

/// The card the bot takes from [run]'s offer: the first of a clan's oath
/// (a player's habit); else, among the clans' gifts (docs/simulation/
/// tower-clan-offers.md), the gift of the clan it stands best with
/// (towerStandingFrom over [run]'s cards, with [clans]' relations, the
/// TowerData.clans of the climb's tables; a tie, the first dealt), so it
/// climbs toward an oath as the plan's bot did; else a skill or a rank-up
/// (a boon's first: the measure of v1.860, a die first left the ranger at
/// 1 top in 70), a die, a spell.
int? towerBotChoice(TowerRun run, {required TowerClanTables clans}) {
  if (run.offer.isEmpty) return null;
  int? find(bool Function(TowerReward r) test) {
    for (var i = 0; i < run.offer.length; i++) {
      if (test(run.offer[i])) return i;
    }
    return null;
  }

  final oath = find((r) => r.kind == TowerRewardKind.clanOath);
  if (oath != null) return oath;
  if (run.offer.any((r) => r.clan.isNotEmpty)) {
    final standing =
        towerStandingFrom(towerStandingCardsOf(run), clans, heat: run.heat);
    int? best;
    for (var i = 0; i < run.offer.length; i++) {
      final clan = run.offer[i].clan;
      if (clan.isEmpty) continue;
      if (best == null ||
          (standing[clan] ?? 0) > (standing[run.offer[best].clan] ?? 0)) {
        best = i;
      }
    }
    if (best != null) return best;
  }
  return find((r) =>
          r.kind == TowerRewardKind.skill ||
          r.kind == TowerRewardKind.rankUp) ??
      find((r) => r.kind == TowerRewardKind.die) ??
      find((r) => r.kind == TowerRewardKind.spell) ??
      0;
}

/// The loot card the bot takes from [run]'s loot table (rules 2), [hero] as
/// it stands: the piece of gear that most improves its slot (towerGearScore
/// over the piece worn there, an empty slot counting 0); else, with
/// [_towerBotBundlePotions] potions or fewer in the bag, the bundle with the
/// most potions; else the purse; else the first card.
int? towerBotLootChoice(TowerRun run, SimCharacter hero, TowerData data) {
  if (run.offer.isEmpty) return null;
  int? gear;
  var gain = 0;
  for (var i = 0; i < run.offer.length; i++) {
    final card = run.offer[i];
    if (card.kind != TowerRewardKind.gear) continue;
    final slot = (data.items[card.id] as Map?)?['equipSlot']?.toString() ?? '';
    final worn = hero.equippedBySlot[slot];
    final better = towerGearScore(card.id, data) -
        (worn == null ? 0 : towerGearScore(worn, data));
    if (better > gain || (worn == null && gear == null && better >= 0)) {
      if (better > gain) gain = better;
      gear = i;
    }
  }
  if (gear != null) return gear;
  int? bundle;
  for (var i = 0; i < run.offer.length; i++) {
    final card = run.offer[i];
    if (card.kind != TowerRewardKind.bundle) continue;
    if (bundle == null ||
        towerBundleOf(card.id).potions >
            towerBundleOf(run.offer[bundle].id).potions) {
      bundle = i;
    }
  }
  if (bundle != null && run.potions <= _towerBotBundlePotions) return bundle;
  for (var i = 0; i < run.offer.length; i++) {
    if (run.offer[i].kind == TowerRewardKind.purse) return i;
  }
  return bundle ?? 0;
}

/// A batch of [seeds] runs (QA's balance report): each run's floor
/// reached, and whether it won. [events] and [rules] as [playTowerRun]'s
/// (the live ones by default).
List<TowerRun> playTowerBatch(Iterable<int> seeds, TowerData data,
        {TowerProgress progress = const TowerProgress(),
        int events = towerEventsLive,
        int heat = 0,
        Iterable<String>? perks,
        TowerBotCoins coins = TowerBotCoins.full,
        int rules = towerRulesLive,
        TowerFightHook? onFight,
        TowerEventHook? onEvent,
        TowerPouchChoice? pouchChoice}) =>
    [
      for (final seed in seeds)
        playTowerRun(
            seed: seed,
            data: data,
            progress: progress,
            events: events,
            heat: heat,
            perks: perks,
            coins: coins,
            rules: rules,
            onFight: onFight,
            onEvent: onEvent,
            pouchChoice: pouchChoice),
    ];

/// The card the bot takes from a rules-4 table (tower_rules4.dart), [hero]
/// as it stands: an oath first; then a stat-pick card (its point to the
/// damage stat, towerBotStatChoice); then the gamble card when its back
/// reads good (a good hint, or a good outcome shown), left when it reads
/// bad, and with no hint taken on a loot table whose other cards hold no
/// gear upgrade (it would have taken a bundle or a purse), left on a Level
/// Up table; else its plain choice among the other cards
/// ([towerBotLootChoice], [towerBotChoice]).
int? towerBotRoundTwoChoice(TowerRun run, SimCharacter hero, TowerData data) {
  int? plain(TowerRun r) => r.table == TowerTableKind.loot
      ? towerBotLootChoice(r, hero, data)
      : towerBotChoice(r, clans: data.clans);
  final special = [
    for (var i = 0; i < run.offer.length; i++)
      if (run.offer[i].kind == TowerRewardKind.gamble ||
          run.offer[i].kind == TowerRewardKind.statPick)
        i,
  ];
  if (special.isEmpty) return plain(run);
  final rest = [
    for (var i = 0; i < run.offer.length; i++)
      if (!special.contains(i)) i,
  ];
  int? restChoice;
  if (rest.isNotEmpty) {
    final j = plain(run.copyWith(offer: [for (final i in rest) run.offer[i]]));
    restChoice = j == null ? null : rest[j];
  }
  final oath = run.offer.indexWhere((c) => c.kind == TowerRewardKind.clanOath);
  if (oath >= 0) return oath;
  for (final i in special) {
    if (run.offer[i].kind == TowerRewardKind.statPick) return i;
  }
  for (final i in special) {
    if (run.offer[i].kind != TowerRewardKind.gamble) continue;
    // Rules 10's Hexborn: its worst is a Dud or a Hex that pays.
    if (towerBotGamblesFreely(run)) return i;
    final outcome = run.gambleOutcome;
    final hint = towerGambleHintOf(run, hero);
    if (hint != TowerGambleHint.none) {
      final good = hint == TowerGambleHint.good ||
          (hint == TowerGambleHint.kind &&
              outcome != null &&
              towerGambleIsGood(outcome));
      if (good) return i;
      break;
    }
    if (run.table == TowerTableKind.loot &&
        (restChoice == null ||
            run.offer[restChoice].kind != TowerRewardKind.gear)) {
      return i;
    }
  }
  return restChoice ?? special.first;
}

// ---------------------------------------------------------------------------
// Rules 7 (docs/proposals/tower-clan-pouches.md): the bot's rules K4 and K5,
// and the pouch bot.

/// The spells under which the bot takes a spell before a skill (K4).
const int towerBotSpellsWanted = 2;

/// The Kindler's (v2.10.427): its spells feed the Watchfire, and it starts
/// with two, so it wants more of them (preferring spells lifted it 11.3 to
/// 15.4 % in the mechanics report's sweep).
const int towerBotKindlerSpellsWanted = 4;

/// The sweep's hook: the Kindler's wanted spells.
@visibleForTesting
int? towerBotKindlerSpellsWantedOverride;

/// The spells under which the bot takes a spell before a skill, for a hero
/// of [professionId].
int towerBotSpellsWantedFor(String professionId) => kindlerCoreFor(professionId)
    ? towerBotKindlerSpellsWantedOverride ?? towerBotKindlerSpellsWanted
    : towerBotSpellsWanted;

/// The health share under which a bargain's cut would leave the bot: it
/// refuses it (K5).
const double _towerBotBargainHealth = .50;

/// K4 (rules 7): [index], the card the bot chose from [offer] ([run]'s
/// table when not given), or a spell of it in its place when the bot chose
/// a skill or a rank-up and [hero] knows fewer than [towerBotSpellsWanted]
/// spells. [index] as it is on rules 1 to 6.
int? towerBotSpellFirst(TowerRun run, SimCharacter hero, int? index,
    {List<TowerReward>? offer}) {
  final cards = offer ?? run.offer;
  if (run.rules < towerKnobRules ||
      index == null ||
      index < 0 ||
      index >= cards.length ||
      hero.knownSpells.length >= towerBotSpellsWantedFor(hero.professionId)) {
    return index;
  }
  final kind = cards[index].kind;
  if (kind != TowerRewardKind.skill && kind != TowerRewardKind.rankUp) {
    return index;
  }
  final spell = cards.indexWhere((c) => c.kind == TowerRewardKind.spell);
  return spell >= 0 ? spell : index;
}

/// K5 (rules 7): whether the bot takes the bargain open on [run]'s landing:
/// always on rules 1 to 6; on rules 7 not when its cut would leave the hero
/// under [_towerBotBargainHealth] of its max health.
bool towerBotTakesBargain(TowerRun run, TowerData data) {
  if (run.rules < towerKnobRules) return true;
  final hero = towerHeroOf(run, data);
  // Fresher Bargains (tower_bargains.dart): the Ember Sister when hurt, the
  // Courtier while healthy (his Hex), the Croupier and the Smith always;
  // the Cup-Factor as the Tally-Clerk (a cut).
  final share = hero.maxHealth <= 0 ? 0.0 : hero.currentHealth / hero.maxHealth;
  switch (towerBargainDealAt(run, run.store ?? run.floor - 1)) {
    case TowerBargainDeal.ember:
      return share < towerBotDoorRestHealth;
    case TowerBargainDeal.courtier:
      return share >= towerBotDoorRestHealth;
    case TowerBargainDeal.croupier:
    case TowerBargainDeal.smith:
      return true;
    case TowerBargainDeal.tally:
    case TowerBargainDeal.broker:
      break;
  }
  final max = hero.maxHealth - towerBargainCostOf(hero);
  return hero.currentHealth.clamp(0, max) >= _towerBotBargainHealth * max;
}

/// The pouch bot's rank of [card] for [hero] (lower first): a stat card of
/// its damage stat; on rules 7 a spell while it knows fewer than
/// [towerBotSpellsWanted] (K4); a skill or a rank-up; the clan's die; a gear
/// upgrade; a spell; another stat card; other gear.
int towerBotPouchRank(
    TowerReward card, SimCharacter hero, TowerData data, int rules) {
  switch (card.kind) {
    case TowerRewardKind.statPick:
      return card.id == hero.preferredStat ? 0 : 6;
    case TowerRewardKind.spell:
      return rules >= towerKnobRules &&
              hero.knownSpells.length <
                  towerBotSpellsWantedFor(hero.professionId)
          ? 1
          : 5;
    case TowerRewardKind.skill || TowerRewardKind.rankUp:
      return 2;
    case TowerRewardKind.die:
      return 3;
    case TowerRewardKind.gear:
      final slot =
          (data.items[card.id] as Map?)?['equipSlot']?.toString() ?? '';
      final worn = hero.equippedBySlot[slot];
      return worn == null ||
              towerGearScore(card.id, data) > towerGearScore(worn, data)
          ? 4
          : 7;
    default:
      return 8;
  }
}

/// K6 (rules 7's pouches): the value the pouch bot puts on [card] between
/// two clans' pouches whose best cards rank alike (towerBotPouchRank): a
/// skill's or a rank-up's simSkillScore, 0 for any other card. As built the
/// bot broke a tie to the higher standing, then the pool's first: the
/// clan it opened first (Dominion, first of towerStartClanPool) gained the
/// standing that won it the next tie. Dominion was opened 38% of the clan
/// pouches against 19% of those dealt, the Penitents 5% against 15%; by
/// value, then the lower standing, 27% against 18% and 11% against 15%
/// (the clans' pouches alone, every unlock, Heat 0, seeds 1 to 4000; the
/// top 9.78% to 12.32%, the bot taking better skills).
///
/// On rules 11 a gift that adds max health (towerGiftHealthOf) is worth
/// [towerBotGiftHealthValue] more: the bot reads the whole card.
double towerBotPouchCardValue(TowerReward card, TowerData data,
    {int rules = 1}) {
  if (card.kind != TowerRewardKind.skill &&
      card.kind != TowerRewardKind.rankUp) {
    return 0.0;
  }
  return simSkillScore(data.skills[card.id] as Map<String, dynamic>?) +
      (towerGiftHealthOf(card, data.clans, rules) > 0
          ? towerBotGiftHealthValue
          : 0);
}

/// What a gift's max health (rules 11) adds to its value in
/// [towerBotPouchCardValue]: about a skill's heal of 4 (simSkillScore's .7
/// a point) more, so the bot opens the pouch of a weak branch's gift over
/// another of the same rank about twice as often (pick rate 3 to 20% to 10
/// to 37%).
const double towerBotGiftHealthValue = 4;

/// The card the pouch bot takes from [run]'s opened clan pouch: the first
/// of the lowest [towerBotPouchRank].
int? towerBotPouchCardChoice(TowerRun run, SimCharacter hero, TowerData data) {
  int? best;
  var rank = 1 << 20;
  for (var i = 0; i < run.offer.length; i++) {
    // Rules 10's rare and fuse cards (the same in every pouch of the table)
    // go by their own rules (towerBotRareChoice).
    if (towerIsRareCard(run.offer[i])) continue;
    final r = towerBotPouchRank(run.offer[i], hero, data, run.rules);
    if (r < rank) {
      rank = r;
      best = i;
    }
  }
  return best;
}

/// [run] with the pouch the bot opens at the pouch step (TowerRun
/// .atPouchStep): on a Level Up, the clan's pouch whose best card ranks
/// first (towerBotPouchRank), a tie to the better card
/// (towerBotPouchCardValue, K6), then the lower standing, then the first;
/// on the loot, the Gear pouch when it holds an upgrade, the Gamble pouch
/// when the bot would take its face-down card or an upgrade in it, the
/// Supplies with [_towerBotBundlePotions] potions or fewer in the bag, else
/// the Purse.
TowerRun towerBotOpenPouch(TowerRun run, TowerData data) {
  final hero = towerHeroOf(run, data);
  final index = towerBotPouchIndex(run, data, built: hero);
  return index == null ? run : towerOpenPouch(run, data, index, hero: hero);
}

/// The index of the pouch [towerBotOpenPouch] opens on [run]'s pouch step;
/// null when no pouch is shown. [built], when given, is [run]'s hero built.
int? towerBotPouchIndex(TowerRun run, TowerData data, {SimCharacter? built}) {
  final hero = built ?? towerHeroOf(run, data);
  final pouches = towerPouchesOf(run, data, hero: hero);
  if (pouches.isEmpty) return null;
  TowerRun open(int i) => towerOpenPouch(run, data, i, hero: hero);
  if (run.table == TowerTableKind.levelUp) {
    var best = 0, bestRank = 1 << 20, bestStanding = 1 << 20;
    var bestValue = -1.0;
    for (var i = 0; i < pouches.length; i++) {
      final opened = open(i);
      final choice = towerBotPouchCardChoice(opened, hero, data);
      final rank = choice == null
          ? 1 << 19
          : towerBotPouchRank(opened.offer[choice], hero, data, run.rules);
      final value = choice == null
          ? 0.0
          : towerBotPouchCardValue(opened.offer[choice], data,
              rules: run.rules);
      if (rank < bestRank ||
          (rank == bestRank && value > bestValue) ||
          (rank == bestRank &&
              value == bestValue &&
              pouches[i].standing < bestStanding)) {
        best = i;
        bestRank = rank;
        bestValue = value;
        bestStanding = pouches[i].standing;
      }
    }
    return best;
  }
  int at(TowerPouchKind kind) => pouches.indexWhere((p) => p.kind == kind);
  bool upgrade(TowerRun opened, int? i) {
    if (i == null || i < 0 || i >= opened.offer.length) return false;
    final card = opened.offer[i];
    if (card.kind != TowerRewardKind.gear) return false;
    return towerBotPouchRank(card, hero, data, run.rules) == 4;
  }

  final gear = at(TowerPouchKind.gear);
  if (gear >= 0) {
    final opened = open(gear);
    if (upgrade(opened, towerBotLootChoice(opened, hero, data))) return gear;
  }
  final gamble = at(TowerPouchKind.gamble);
  if (gamble >= 0) {
    final opened = open(gamble);
    final i = towerBotRoundTwoChoice(opened, hero, data);
    if (i != null &&
        i >= 0 &&
        i < opened.offer.length &&
        (opened.offer[i].kind == TowerRewardKind.gamble ||
            upgrade(opened, i))) {
      return gamble;
    }
  }
  final supplies = at(TowerPouchKind.supplies);
  if (supplies >= 0 && run.potions <= _towerBotBundlePotions) {
    return supplies;
  }
  final purse = at(TowerPouchKind.purse);
  if (purse >= 0) return purse;
  return supplies >= 0 ? supplies : 0;
}

/// [run] with the pouch [choice] picks opened (playTowerRun's
/// pouchChoice): told the pouches shown and the bot's own index; an index
/// out of range opens the bot's.
TowerRun _openChosenPouch(
    TowerRun run, TowerData data, TowerPouchChoice choice) {
  final hero = towerHeroOf(run, data);
  final pouches = towerPouchesOf(run, data, hero: hero);
  final bot = towerBotPouchIndex(run, data, built: hero);
  if (bot == null) return run;
  final picked = choice(run, pouches, bot);
  final index = picked >= 0 && picked < pouches.length ? picked : bot;
  return towerOpenPouch(run, data, index, hero: hero);
}

/// The health share from which the bot takes the Purse pouch's large purse
/// and its catch.
const double _towerBotPurseCatchHealth = .60;

/// The purse the bot takes from [run]'s opened Purse pouch: the large one
/// (its catch) with [_towerBotPurseCatchHealth] of its health or more, else
/// the largest without a catch; with [data], a piece of gear first when it
/// is an upgrade.
int? towerBotPurseChoice(TowerRun run, SimCharacter hero, {TowerData? data}) {
  // A piece of gear in the pouch (towerPursePieces): taken when it is an
  // upgrade, as on the loot table (towerBotLootChoice).
  if (data != null && run.offer.any((c) => c.kind == TowerRewardKind.gear)) {
    final i = towerBotLootChoice(run, hero, data);
    if (i != null && run.offer[i].kind == TowerRewardKind.gear) return i;
  }
  int? best;
  final healthy =
      hero.currentHealth >= _towerBotPurseCatchHealth * hero.maxHealth;
  for (var i = 0; i < run.offer.length; i++) {
    final card = run.offer[i];
    if (card.kind != TowerRewardKind.purse) continue;
    if (!healthy && card.id == towerPurseCatchId) continue;
    if (best == null || card.amount > run.offer[best].amount) best = i;
  }
  return best ?? (run.offer.isEmpty ? null : 0);
}

/// Test hook (the sweep's TOWER_SWEEP_DESCENT): every bot run is a descent.
@visibleForTesting
bool? towerBotDescentOverride;

/// The way down the bot takes at a descent's fork (descentWaysOf): each node
/// scored by its kind against the hero's state, a rest when hurt, an elite
/// when healthy, a shop with coins to spend, a treasure always welcome; the
/// best, the first lane on a tie.
DescentNode towerBotWayOf(TowerRun run, TowerData data) {
  final ways = descentWaysOf(run);
  final hero = towerHeroOf(run, data);
  final health =
      hero.maxHealth <= 0 ? 1.0 : hero.currentHealth / hero.maxHealth;
  // The kind the map shows: a Fight node that is an Elite has its skull.
  double score(DescentNode n) => switch (
          n.kind == DescentNodeKind.fight && descentNodeIsElite(run, n, data)
              ? DescentNodeKind.elite
              : n.kind) {
        DescentNodeKind.rest => health < 0.5 ? 6 : (health < 0.8 ? 3 : 1),
        DescentNodeKind.elite => health > 0.75 ? 4 : 0,
        DescentNodeKind.shop => run.coins >= 20 ? 3.5 : 1,
        DescentNodeKind.treasure => 3,
        DescentNodeKind.event => 2,
        _ => 2,
      };
  var best = ways.first;
  for (final n in ways.skip(1)) {
    if (score(n) > score(best)) best = n;
  }
  return best;
}
