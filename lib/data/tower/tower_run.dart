// A run of the Tower (v1.845, docs/proposals/tower-mechanics.md §2, §7):
// what the save holds, the three moves a run makes (a fight's result, a
// card picked or refused, leaving) and the marks it earns. Pure: the
// screens and the bot both move a run through these functions.

import 'tower_oath_terms.dart' show debugNoOaths, towerOathsSetAside;
import 'tower_clan_rank.dart' show towerClanRankOn, towerClanRanksFor;
import 'tower_mastery.dart' show towerMasteryDieFor, towerMasteryOn;
import 'tower_fresh.dart';
import 'tower_early.dart';
import 'tower_pace.dart';
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/fight_numbers.dart' show eliteChance, potionHealAmount;
import '../../combat/fight_opening.dart' show rollFightElite;
import '../../combat/fight_recap.dart' show FightRecap;
import '../../combat/inker_core.dart' show inkerCallingId;
import '../../combat/stat_rules.dart' show levelStatPicks;
import '../../combat/tracker_core.dart' show trackerCallingId;
import '../sim_combat.dart' show SimCharacter;
import '../training.dart' show StatPickOffer;
import 'tower_clans.dart';
import 'tower_coins.dart';
import 'tower_doors.dart'
    show
        towerCallingBandFloorOf,
        towerDoorEliteOf,
        towerDoorFloorOf,
        towerDoorRules,
        towerDoorsOn;
import 'tower_events.dart';
import 'tower_floors.dart';
import 'tower_hero.dart';
import 'tower_levelup_loot.dart';
import 'tower_recap.dart' show TowerKiller, towerKillerOf;
import 'tower_pouch.dart'
    show towerLootPouchOn, towerPouchOathPaceOn, towerPouchOn, towerPouchRules;
import 'tower_rare_cards.dart'
    show
        towerEmptyFaceFloorOf,
        towerFillerCutOn,
        towerFuseCardOn,
        towerMergeRulesOn,
        towerRareCardsOn,
        towerRareFloorOf,
        towerRareRules;
import 'tower_weather.dart' show towerWeatherOn, towerWeatherRules;
import 'tower_rewards.dart';
import 'tower_coin_sink.dart' show towerCoinSinkOn;
import 'tower_presence.dart' show towerPresenceOn;
import 'tower_rules4.dart';
import 'tower_grudges.dart' show towerNoteSlain;
import 'tower_tables.dart';
import 'tower_gentle_start.dart' show towerBlowCapOn;
import 'tower_calm_first.dart' show towerCalmFirstOn;
import '../../combat/armour_meter.dart' show armourMeterOn;
import 'tower_basic_skills.dart' show basicSkillsOn;
import '../../combat/foe_real_dice.dart' show foeRealDiceOn;
import 'tower_descent.dart' show descentFloorOf, towerTopOf;
import 'tower_skill_face.dart' show towerDieKeepsOn, towerSkillFaceOn;

/// Where a run stands.
/// The mode a run plays: the Tower's climb, or the Green Descent's way down
/// its map (tower_descent.dart).
enum TowerMode { tower, descent }

enum TowerStatus {
  /// The next fight is floor [TowerRun.floor].
  climbing,

  /// Floor [TowerRun.floor] is won; its cards wait on [TowerRun.offer].
  choosing,

  /// A fight was lost: the run is over.
  dead,

  /// Floor 30 is won: the run is over.
  won,

  /// The player left the Tower: the run is over, its marks earned.
  abandoned,
}

/// One run: its start, where it stands and what it took. The hero is
/// never saved; [towerHeroOf] rebuilds it from this.
class TowerRun {
  const TowerRun({
    required this.seed,
    required this.raceId,
    required this.professionId,
    this.clanPool = towerStartClanPool,
    this.startUnlocks = const [],
    this.unlocksOwned = 0,
    this.floor = 1,
    required this.health,
    this.status = TowerStatus.climbing,
    this.taken = const {},
    this.refused = const {},
    this.offer = const [],
    this.statPicks = const [],
    this.spoils = const {},
    this.potions = 0,
    this.antidotes = 0,
    this.dieChoice,
    this.seenDieIds = const {},
    this.crest = 0,
    this.events = 0,
    this.setbacks = 0,
    this.lastEvent,
    this.shortcut,
    this.parley,
    this.marksSpent = 0,
    this.bought = const {},
    this.store,
    this.bargains = const {},
    this.fightBegun = false,
    this.fightRestarts = 0,
    this.checkPending = false,
    this.heat = 0,
    this.coins = 0,
    this.coinsEarned = 0,
    this.rerolls = const {},
    this.banished = const {},
    this.perks = const [],
    this.friend = '',
    this.stallBoons = const {},
    this.stallOffer = const [],
    this.rules = 1,
    this.xp = const {},
    this.levelUps = const {},
    this.loot = const {},
    this.table,
    this.gambleOutcome,
    this.lastGamble,
    this.gambles = const {},
    this.startGear,
    this.pendingGear,
    this.gearKept = const {},
    this.twinGearKept = const {},
    this.pouches = false,
    this.lootPouches = false,
    this.pouch,
    this.gambleOutcomes = const [],
    this.tableKey,
    this.tableRerolls = 0,
    this.tableBanished = false,
    this.leftAtTable = false,
    this.mode = TowerMode.tower,
    this.path = const [],
    this.descentRules = 0,
    this.rareCards = false,
    this.fuseCards = false,
    this.descentGate = false,
    this.descentConditionTold = false,
    this.descentConditionsShut = false,
    this.emptyFace = false,
    this.descentRetune = false,
    this.descentForetold = false,
    this.descentUpdate = false,
    this.eliteTold = false,
    this.stunRule = false,
    this.treasureRule = false,
    this.memoryRule = false,
    this.clearStart = false,
    this.oathTerms = false,
    this.peopleSkills = false,
    this.goblinUses = 0,
    this.goblinMachine = false,
    this.goblinParts = 0,
    this.goblinCards = const [],
    this.trollNight = false,
    this.voidkinDebt = 0,
    this.memory = const {},
    this.seen = const {},
    this.mergeRules = false,
    this.fillerCut = false,
    this.doorsOn = false,
    this.doors = const [],
    this.doorOffer,
    this.skippedFloors = const [],
    this.weather = false,
    this.riskyGamble = false,
    this.presence = false,
    this.mageMana = false,
    this.earlyDie = false,
    this.oneStatCard = false,
    this.shortWardens = false,
    this.blowCap = false,
    this.skillFace = false,
    this.dieKeeps = false,
    this.calmFirst = false,
    this.oathsLate = false,
    this.firstLegate = false,
    this.upperSlope = false,
    this.clanOathPace = false,
    this.decFixes = false,
    this.wardRanks = false,
    this.floor9Stall = false,
    this.armourMeter = false,
    this.basicSkills = false,
    this.foeRealDice = false,
    this.skillPlaced = const [],
    this.earlyEmbers = false,
    this.cheapMerchant = false,
    this.freshBargains = false,
    this.freshDoors = false,
    this.mastery = false,
    this.masteryDie = '',
    this.clanRank = false,
    this.clanRanks = const {},
    this.slain = const {},
    this.antagonised = const {},
    this.parleyClans = const {},
    this.pastKills = const {},
    this.pastAntagonised = const {},
    this.bargainDeals = const {},
    this.descentStops = const {},
    this.bargainTaken = const {},
    this.doorTiers = const {},
    this.coinSink = false,
    this.refusalCoins = false,
    this.stallExtra = const {},
    this.smithed = const {},
    this.smithAt = const {},
    this.pedlarAsked = const {},
    this.skyClearUntil = 0,
    this.mapUntil = 0,
    this.bloodCuts = const {},
    this.killer,
    this.held,
    this.fightOpen = false,
    this.autoFirstRoll = false,
  });

  /// A saved run. A save from an older version is brought up to date once,
  /// here (v1.867), so nothing else reads the old shapes: a clan sworn at
  /// the start (before v1.855) is its oath on floor 0; a run with no
  /// level-up picks (before v1.857) takes the calling's for each one its
  /// levels earned; the old cards (before v1.860) become what the Tower
  /// gives now (an item card's gear among that floor's spoils, a clan's die
  /// a die card), and a heal card or a gift's stat point, nothing (the run's
  /// health is saved apart).
  factory TowerRun.fromJson(Map<String, dynamic> json) {
    final spoils = <int, List<String>>{
      for (final MapEntry(:key, :value)
          in ((json['spoils'] as Map?) ?? const {}).entries)
        if (_floorKey(key) case final f?)
          f: [for (final id in value as List) id.toString()],
    };
    final taken = <int, TowerReward>{};
    for (final MapEntry(:key, :value)
        in ((json['taken'] as Map?) ?? const {}).entries) {
      final floor = _floorKey(key);
      if (floor == null) continue;
      final card = value as Map<String, dynamic>;
      final id = card['id']?.toString() ?? '';
      switch (card['kind']) {
        case 'item':
          spoils[floor] = [...?spoils[floor], if (id.isNotEmpty) id];
        case 'clanGift':
          if (id.isNotEmpty) {
            taken[floor] = TowerReward(TowerRewardKind.die, id: id);
          }
        case 'heal':
          break;
        default:
          // A kind this version doesn't know: the card is dropped.
          if (TowerReward.tryFromJson(card) case final reward?) {
            taken[floor] = reward;
          }
      }
    }
    final startClan = json['clan']?.toString() ?? '';
    if (startClan.isNotEmpty) {
      taken[0] = TowerReward(TowerRewardKind.clanOath, id: startClan);
    }
    final run = TowerRun(
      seed: (json['seed'] as num).toInt(),
      raceId: json['race'] as String,
      professionId: json['profession'] as String,
      clanPool: [
        for (final c in (json['pool'] as List?) ?? towerStartClanPool)
          c.toString(),
      ],
      startUnlocks: [
        for (final u in (json['unlocks'] as List?) ?? const []) u.toString(),
      ],
      unlocksOwned: (json['owned'] as num?)?.toInt() ?? 0,
      floor: (json['floor'] as num?)?.toInt() ?? 1,
      health: (json['health'] as num?)?.toInt() ?? 0,
      // A status this version doesn't know (or none): climbing.
      status: towerEnumOr(
        TowerStatus.values,
        json['status'],
        TowerStatus.climbing,
      ),
      taken: taken,
      refused: {
        for (final f in (json['refused'] as List?) ?? const [])
          (f as num).toInt(),
      },
      offer: [
        for (final r in (json['offer'] as List?) ?? const [])
          if (!_oldCards.contains((r as Map)['kind']))
            if (TowerReward.tryFromJson(r) case final card?) card,
      ],
      statPicks: [
        for (final p in (json['picks'] as List?) ?? const [])
          (p as num).toInt(),
      ],
      spoils: spoils,
      potions: (json['potions'] as num?)?.toInt() ?? 0,
      antidotes: (json['antidotes'] as num?)?.toInt() ?? 0,
      dieChoice: json['die']?.toString(),
      seenDieIds: {
        for (final id in (json['seen'] as List?) ?? const []) id.toString(),
      },
      crest: (json['crest'] as num?)?.toInt() ?? 0,
      events: (json['events'] as num?)?.toInt() ?? 0,
      setbacks: (json['setbacks'] as num?)?.toInt() ?? 0,
      lastEvent: TowerEventResult.tryFromJson(json['last']),
      shortcut: json['shortcut'] as bool?,
      parley: json['parley'] as bool?,
      marksSpent: (json['spent'] as num?)?.toInt() ?? 0,
      bought: {
        for (final MapEntry(:key, :value)
            in ((json['bought'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?)
            f: [for (final id in value as List) id.toString()],
      },
      store: (json['store'] as num?)?.toInt(),
      bargains: {
        for (final MapEntry(:key, :value)
            in ((json['bargains'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?) f: (value as num).toInt(),
      },
      fightBegun: json['fighting'] == true,
      // The times its fight started again after the app closed (v2.10.436):
      // absent, none.
      fightRestarts: (json['fightRestarts'] as num?)?.toInt() ?? 0,
      // The setback's check left for the player (the event modal): absent
      // in a run saved before, read as none.
      checkPending: json['checkPending'] == true,
      heat: towerHeatKept((json['heat'] as num?)?.toInt() ?? 0),
      // Coins and perks (v2.10.0, docs/simulation/tower-coins.md): absent in
      // a run saved before, read as none.
      coins: (json['coins'] as num?)?.toInt() ?? 0,
      coinsEarned: (json['coinsEarned'] as num?)?.toInt() ?? 0,
      rerolls: {
        for (final MapEntry(:key, :value)
            in ((json['rerolls'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?) f: (value as num).toInt(),
      },
      banished: {
        for (final MapEntry(:key, :value)
            in ((json['banished'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?) f: value.toString(),
      },
      perks: [
        for (final p in (json['perks'] as List?) ?? const [])
          if (towerPerkOf(p.toString()) != null) p.toString(),
      ],
      friend: json['friend']?.toString() ?? '',
      stallBoons: {
        for (final MapEntry(:key, :value)
            in ((json['stallBoons'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?)
            if (TowerReward.tryFromJson(value) case final card?) f: card,
      },
      stallOffer: [
        for (final r in (json['stallOffer'] as List?) ?? const [])
          if (TowerReward.tryFromJson(r) case final card?) card,
      ],
      // Rules 2 (docs/simulation/tower-levelup-loot.md): a climb saved
      // before the field plays out on rules 1.
      rules: (json['rules'] as num?)?.toInt() ?? 1,
      xp: {
        for (final MapEntry(:key, :value)
            in ((json['xp'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?) f: (value as num).toInt(),
      },
      levelUps: {
        for (final MapEntry(:key, :value)
            in ((json['levelUps'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?)
            f: [
              for (final c in value as List)
                c == null ? null : TowerReward.tryFromJson(c),
            ],
      },
      loot: {
        for (final MapEntry(:key, :value)
            in ((json['loot'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?)
            if (TowerReward.tryFromJson(value) case final card?) f: card,
      },
      table: towerEnumOrNull(TowerTableKind.values, json['table']),
      // Rules 4 (tower_rules4.dart): absent in a run saved before, none.
      gambleOutcome: _gambleOutcomeOf(json['gamble']),
      lastGamble: _gambleOutcomeOf(json['lastGamble']),
      gambles: {
        for (final MapEntry(:key, :value)
            in ((json['gambles'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?)
            f: [
              for (final c in value as List)
                if (TowerReward.tryFromJson(c) case final card?) card,
            ],
      },
      startGear: TowerReward.tryFromJson(json['startGear']),
      // The gear choice (tower_gear_choice.dart): absent in a run saved
      // before, none waiting and every piece worn by the automatic rule.
      pendingGear: TowerPendingGear.fromJson(json['pendingGear']),
      gearKept: {
        for (final MapEntry(:key, :value)
            in ((json['gearKept'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?) f: value == true,
      },
      // A Twin's second piece (#1822): absent in a run saved before, worn by
      // the automatic rule.
      twinGearKept: {
        for (final MapEntry(:key, :value)
            in ((json['twinGearKept'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?) f: value == true,
      },
      // The clan pouches (rules 7, tower_pouch.dart): absent in a run saved
      // before, none.
      pouches: json['pouches'] == true,
      lootPouches: json['lootPouches'] == true,
      pouch: json['pouch']?.toString(),
      gambleOutcomes: [
        for (final o in (json['gambleOutcomes'] as List?) ?? const [])
          if (_gambleOutcomeOf(o) case final outcome?) outcome,
      ],
      // Rules 7's rerolls and banish counted by table (towerTableKeyOf):
      // absent in a run saved before, no table counted yet.
      tableKey: json['tableKey']?.toString(),
      tableRerolls: (json['tableRerolls'] as num?)?.toInt() ?? 0,
      tableBanished: json['tableBanished'] == true,
      // #1423: absent in a run saved before, not left at a table.
      leftAtTable: json['leftAtTable'] == true,
      // The Green Descent (tower_descent.dart): absent, a Tower climb.
      mode: json['mode'] == TowerMode.descent.name
          ? TowerMode.descent
          : TowerMode.tower,
      path: [
        if (json['path'] case final List<dynamic> path)
          for (final id in path) id.toString(),
      ],
      descentRules: (json['descentRules'] as num?)?.toInt() ?? 0,
      // Rules 10 (tower_rare_cards.dart): absent in a run saved before, off.
      rareCards: json['rareCards'] == true,
      fuseCards: json['fuseCards'] == true,
      // The Descent's gate (v2.10.452): absent, off.
      descentGate: json['descentGate'] == true,
      descentConditionTold: json['descentConditionTold'] == true,
      descentConditionsShut: json['descentConditionsShut'] == true,
      emptyFace: json['emptyFace'] == true,
      descentRetune: json['descentRetune'] == true,
      descentForetold: json['descentForetold'] == true,
      descentUpdate: json['descentUpdate'] == true,
      eliteTold: json['eliteTold'] == true,
      stunRule: json['stunRule'] == true,
      treasureRule: json['treasureRule'] == true,
      memoryRule: json['memoryRule'] == true,
      clearStart: json['clearStart'] == true,
      oathTerms: json['oathTerms'] == true,
      peopleSkills: json['peopleSkills'] == true,
      goblinUses: (json['goblinUses'] as num?)?.toInt() ?? 0,
      goblinMachine: json['goblinMachine'] == true,
      goblinParts: (json['goblinParts'] as num?)?.toInt() ?? 0,
      goblinCards: [
        for (final id in (json['goblinCards'] as List?) ?? const []) '$id',
      ],
      trollNight: json['trollNight'] == true,
      voidkinDebt: (json['voidkinDebt'] as num?)?.toInt() ?? 0,
      memory: {
        for (final MapEntry(:key, :value)
            in ((json['memory'] as Map?) ?? const {}).entries)
          if (value is num) key.toString(): value.toDouble(),
      },
      seen: {
        for (final id in (json['metIds'] as List?) ?? const []) id.toString(),
      },
      // The merges' rules (tower_rare_cards.dart, v2.10.449): absent, off.
      mergeRules: json['mergeRules'] == true,
      fillerCut: json['fillerCut'] == true,
      // Rules 12's doors (tower_doors.dart): absent in a run saved before,
      // off, none taken.
      doorsOn: json['doorsOn'] == true,
      // The floors skipped: absent in a run saved before, none.
      skippedFloors: _skippedFloorsFrom(json['skipped']),
      // The card taken and not yet confirmed, and the fight's screen open
      // (resumed where the player left): absent in a run saved before, none.
      held: json['held'] is Map
          ? TowerReward.fromJson((json['held'] as Map).cast<String, dynamic>())
          : null,
      fightOpen: json['fightOpen'] == true,
      autoFirstRoll: json['autoRoll'] == true,
      doors: [
        for (final id in (json['doors'] as List?) ?? const []) id.toString(),
      ],
      doorOffer: json['doorOffer'] is List
          ? [for (final id in json['doorOffer'] as List) id.toString()]
          : null,
      // Rules 13 (tower_weather.dart): absent in a run saved before, off.
      weather: json['weather'] == true,
      riskyGamble: json['riskyGamble'] == true,
      presence: json['presence'] == true,
      // Builds and pace (tower_pace.dart): absent in a run saved before, off.
      mageMana: json['mageMana'] == true,
      earlyDie: json['earlyDie'] == true,
      oneStatCard: json['oneStatCard'] == true,
      shortWardens: json['shortWardens'] == true,
      blowCap: json['blowCap'] == true,
      skillFace: json['skillFace'] == true,
      dieKeeps: json['dieKeeps'] == true,
      calmFirst: json['calmFirst'] == true,
      oathsLate: json['oathsLate'] == true,
      // The first Legate (tower_first_legate.dart): absent, off.
      firstLegate: json['firstLegate'] == true,
      // Floor 21 as a slope (tower_upper_slope.dart): absent, off.
      upperSlope: json['upperSlope'] == true,
      // The oath's own pace (towerClanOathPaceOn, v2.10.447): absent, off.
      clanOathPace: json['oathPace'] == true,
      // The December review's rules (towerDecFixesOn): absent, off.
      decFixes: json['decFixes'] == true,
      // A ward's rank adds block (towerWardRanksOn): absent, off.
      wardRanks: json['wardRanks'] == true,
      // The merchant of floor 9 (tower_floor9_stall.dart): absent, none.
      floor9Stall: json['floor9Stall'] == true,
      armourMeter: json['armourMeter'] == true,
      basicSkills: json['basicSkills'] == true,
      // The foes' own dice (foe_real_dice.dart): absent, off.
      foeRealDice: json['foeRealDice'] == true,
      skillPlaced: [
        for (final p in (json['skillPlaced'] as List?) ?? const [])
          p.toString(),
      ],
      // Heat and coins earlier (tower_early.dart): absent before, off.
      earlyEmbers: json['earlyEmbers'] == true,
      cheapMerchant: json['cheapMerchant'] == true,
      // Fresher doors and Bargains (tower_fresh.dart): absent before, off.
      freshBargains: json['freshBargains'] == true,
      freshDoors: json['freshDoors'] == true,
      mastery: json['mastery'] == true,
      masteryDie: json['masteryDie'] as String? ?? '',
      clanRank: json['clanRank'] == true,
      clanRanks: {
        for (final MapEntry(:key, :value)
            in ((json['clanRanks'] as Map?) ?? const {}).entries)
          if (value is num) key.toString(): value.toInt(),
      },
      slain: {
        for (final MapEntry(:key, :value)
            in ((json['slain'] as Map?) ?? const {}).entries)
          if (value is num) key.toString(): value.toInt(),
      },
      antagonised: {
        for (final c in (json['antagonised'] as List?) ?? const [])
          c.toString(),
      },
      pastKills: {
        for (final MapEntry(:key, :value)
            in ((json['pastKills'] as Map?) ?? const {}).entries)
          if (value is num) key.toString(): value.toInt(),
      },
      parleyClans: {
        for (final MapEntry(:key, :value)
            in ((json['parleyClans'] as Map?) ?? const {}).entries)
          if (value is num) key.toString(): value.toInt(),
      },
      pastAntagonised: {
        for (final c in (json['pastAntagonised'] as List?) ?? const [])
          c.toString(),
      },
      bargainDeals: {
        for (final MapEntry(:key, :value)
            in ((json['bargainDeals'] as Map?) ?? const {}).entries)
          if (int.tryParse(key.toString()) case final f?) f: value.toString(),
      },
      descentStops: {
        for (final MapEntry(:key, :value)
            in ((json['descentStops'] as Map?) ?? const {}).entries)
          if (int.tryParse(key.toString()) case final f?) f: value.toString(),
      },
      bargainTaken: {
        for (final f in (json['bargainTaken'] as List?) ?? const [])
          if (f is num) f.toInt(),
      },
      doorTiers: {
        for (final MapEntry(:key, :value)
            in ((json['doorTiers'] as Map?) ?? const {}).entries)
          if ((int.tryParse(key.toString()), value)
              case (final int f, final num t))
            f: t.toInt(),
      },
      coinSink: json['coinSink'] == true,
      refusalCoins: json['refusalCoins'] == true,
      stallExtra: {
        for (final MapEntry(:key, :value)
            in ((json['stallExtra'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?)
            f: [
              for (final r in (value as List?) ?? const [])
                if (TowerReward.tryFromJson(r) case final card?) card,
            ],
      },
      smithed: {
        for (final MapEntry(:key, :value)
            in ((json['smithed'] as Map?) ?? const {}).entries)
          if (value is num) key.toString(): value.toInt(),
      },
      smithAt: {
        for (final f in (json['smithAt'] as List?) ?? const [])
          if (f is num) f.toInt(),
      },
      // The pedlar's question (tower_one_choice.dart): absent in a run saved
      // before, asked on no floor.
      pedlarAsked: {
        for (final f in (json['pedlarAsked'] as List?) ?? const [])
          if (f is num) f.toInt(),
      },
      // The Hooded Stranger's wares (rules 19, tower_stranger.dart): absent
      // in a run saved before, none bought.
      skyClearUntil: (json['skyClearUntil'] as num?)?.toInt() ?? 0,
      mapUntil: (json['mapUntil'] as num?)?.toInt() ?? 0,
      bloodCuts: {
        for (final MapEntry(:key, :value)
            in ((json['bloodCuts'] as Map?) ?? const {}).entries)
          if (_floorKey(key) case final f?) f: (value as num).toInt(),
      },
      // The death recap (tower_recap.dart): absent in a run saved before,
      // or not lost in a fight, none.
      killer: TowerKiller.fromJson(json['killer']),
    );
    if (json.containsKey('picks')) return run;
    final earned = (towerLevelAfter(run.floorsCleared) - 1) * levelStatPicks;
    return run.copyWith(statPicks: List.filled(max(0, earned), 0));
  }

  /// A floor's key in a saved map, or null when it is not a number (the
  /// entry is skipped).
  static int? _floorKey(Object? key) => int.tryParse(key.toString());

  static TowerGambleOutcome? _gambleOutcomeOf(Object? name) {
    for (final o in TowerGambleOutcome.values) {
      if (o.name == name) return o;
    }
    return null;
  }

  /// The cards no longer dealt (before v1.860), as a save names them.
  static const Set<String> _oldCards = {'item', 'heal', 'clanGift'};

  /// The seed every floor and offer is drawn from.
  final int seed;
  final String raceId;
  final String professionId;

  /// The clans that may offer their oath on this run (the player's open
  /// clans, TowerProgress.clans, when it began).
  final List<String> clanPool;

  /// The clans sworn, in the order they were: each oath taken, floor by
  /// floor (one sworn at the start is floor 0's). The first is the main
  /// clan (the story's rule: one main clan, its die's Resonance, its
  /// patron's standing).
  List<String> get clanIds => [
        for (final f in taken.keys.toList()..sort())
          if (taken[f]!.kind == TowerRewardKind.clanOath) taken[f]!.id,
      ];

  /// Whether the old oath's perks hold with [clanId]'s stall and parley
  /// (half price, a free pass): sworn to it, on a run begun before rules 38
  /// (oathTerms: the oath's gain and cost in the fight instead).
  bool oathPerksWith(String clanId) => !oathTerms && clanIds.contains(clanId);

  /// The main clan: the first sworn, '' while none is.
  String get mainClanId => clanIds.isEmpty ? '' : clanIds.first;

  /// The clans still to swear to: none once one is sworn (one oath a run,
  /// the user's call with the clans' offers), else the pool.
  List<String> get oathsLeft => clanIds.isNotEmpty ? const [] : clanPool;

  /// The clans whose oath may be offered: the pool, less on rules 38 the
  /// oaths set aside (towerOathsSetAside), and the Penitents' (spells for
  /// health) for a hero who casts no spells.
  List<String> get oathPool => debugNoOaths
      ? const []
      : !oathTerms
          ? clanPool
          : [
              for (final c in clanPool)
                if (!towerOathsSetAside.contains(c) &&
                    (c != 'penitents' || towerCastsSpells(professionId, rules)))
                  c,
            ];

  /// The unlocks the run started with (its start dice and items).
  final List<String> startUnlocks;

  /// How many unlocks the player owned when the run began: their power
  /// (towerHealthPerUnlock, towerUnlocksPerPotion) for the whole run.
  final int unlocksOwned;

  /// The floor to fight next, or, [TowerStatus.choosing], the one just won.
  final int floor;

  /// The hero's health now.
  final int health;
  final TowerStatus status;

  /// The card taken after each floor (floor -> card).
  final Map<int, TowerReward> taken;

  /// The floors whose cards were refused.
  final Set<int> refused;

  /// The cards on the table ([TowerStatus.choosing]); empty otherwise.
  final List<TowerReward> offer;

  /// The stat picks taken (v1.857, the main game's level-up): for each pick
  /// earned, in order, the offer taken (0..2 of towerStatPickDraw's three).
  final List<int> statPicks;

  /// The spoils chest of each floor won (v1.860, floor -> its items): its
  /// gear worn when better than what the hero wears, its potions in the
  /// bag.
  final Map<int, List<String>> spoils;

  /// The bag (v1.860): the spoils' potions and antidotes the hero carries
  /// from floor to floor, on top of the flask that fills every floor
  /// ([towerFlask]).
  final int potions;
  final int antidotes;

  /// The die in play, the player's choice: a die gained goes to
  /// the bag ([towerHeroOf]), the player rolls the one it chose
  /// (towerChooseDie). Null, a run saved before: the die gained is rolled
  /// at once when the simulator's worth rates it higher, as it was.
  final String? dieChoice;

  /// The dice the player has seen in the bag (towerDiceOf's `isNew`): the
  /// die in play at the start, and each one chosen or looked at
  /// (towerMarkDieSeen). A run saved before [dieChoice] reads as all seen.
  final Set<String> seenDieIds;

  /// The highest floor cleared (floor events PR 1,
  /// docs/proposals/tower-snakes-and-ladders.md), kept when a setback sends
  /// the hero down, raised when a rival's skip lands. 0 on a run that never
  /// fell or skipped (a run saved before).
  final int crest;

  /// The floor events' version the run plays (towerEventsLive when it
  /// began): 0, none, the run plays as before them (a run saved before).
  final int events;

  /// The setbacks the run has taken (towerSetbacksPerRun at most).
  final int setbacks;

  /// How the last event ended (tower_events.dart), shown until the next
  /// fight ends; null when none is to show.
  final TowerEventResult? lastEvent;

  /// The choice on this floor's shortcut (floor events PR 2,
  /// towerChooseShortcut): taken, declined, or null until chosen (and on
  /// every floor without one). Cleared when the run moves on.
  final bool? shortcut;

  /// The choice on this floor's parley (floor events PR 3,
  /// towerChooseParley): talked (true: a talk failed, the fight follows; a
  /// talk passed moves the run on, clearing it), the fight chosen (false),
  /// or null until chosen (and on every floor without one). Cleared when
  /// the run moves on.
  final bool? parley;

  /// The marks spent in the stores (floor events PR 4, towerBuy): they come
  /// off what the run banks ([marks]).
  final int marksSpent;

  /// What each floor's store sold (floor events PR 4, floor -> the stock's
  /// ids, towerStockIds, in the order bought).
  final Map<int, List<String>> bought;

  /// The floor whose store is open on its landing (floor events PR 4: a
  /// merchant or a bargain, towerStoreKindOf), or null. Cleared by
  /// towerLeaveStore or the next fight.
  final int? store;

  /// Each floor's bargain (floor events PR 4, towerChooseBargain): floor ->
  /// the max health it cut (towerBargainHealthShare of the max health then;
  /// towerHeroOf replays the cut, and the stat point, after the levels), or
  /// 0 when it was refused.
  final Map<int, int> bargains;

  /// The floor's fight has begun and not yet ended (towerBeginFight, saved
  /// at its first round): a run loaded with it set was left mid-fight (the
  /// app closed) and counts as having lost it (towerFightLost). Cleared by
  /// towerAfterFight. False on a run saved before.
  final bool fightBegun;

  /// The times the floor's fight started again as it began because the app
  /// closed during it (towerResumeFight, v2.10.436): at most
  /// [towerFightRestartsMax], then a close counts as the fight lost.
  /// Cleared when the fight ends (towerAfterFight). 0 on a run saved before.
  final int fightRestarts;

  /// The setback's check of [floor] waits for the player (the event modal,
  /// towerEventModalOn, tower_events.dart): the floor is won and its picks
  /// and cards are done, the run stands [TowerStatus.choosing] on it with
  /// no cards on the table, and nothing of the check is applied yet
  /// (towerResolveCheck rolls it, from the seed, and moves on). False on a
  /// run saved before, and always with the modal off.
  final bool checkPending;

  /// The run's Heat (v2.9.0, docs/simulation/tower-heat.md): 0, the plain
  /// climb; 1..[towerHeatMax], the curses of towerHeatLevels up to it, all
  /// in force (tower_tables.dart's towerHeat*). Chosen at the start, fixed
  /// for the climb. 0 on a run saved before.
  final int heat;

  /// The Tower coins in hand (v2.10.0, brief 6, docs/simulation/
  /// tower-coins.md): earned on each floor won for the first time
  /// (towerCoinsFor), spent on rerolls, banishes and the stall, lost when
  /// the run ends (never marks). 0 on a run saved before.
  final int coins;

  /// The coins earned this run (the end tally; a perk's start purse is not
  /// earned).
  final int coinsEarned;

  /// The rerolls bought on each floor's table (floor -> count): the next
  /// reroll's price and its draw (towerReroll).
  final Map<int, int> rerolls;

  /// The card banished on each floor's table (floor -> its id, one a
  /// table, towerBanishesPerRun a run): never offered again this run.
  final Map<int, String> banished;

  /// The perks worn this climb (tower_coins.dart's towerPerks, at most
  /// towerPerkSlots), chosen at the door, fixed for the climb.
  final List<String> perks;

  /// Old friend's clan (one of [clanPool]): it starts the climb as if it
  /// had given one gift. '' when the perk is not worn.
  final String friend;

  /// The boon bought at a merchant's stall, by the store's floor
  /// (towerTakeStallBoon): replayed after that floor's own card.
  final Map<int, TowerReward> stallBoons;

  /// The stall's boon cards bought and not yet chosen (towerBuy 'boon'):
  /// one is taken with towerTakeStallBoon; empty otherwise.
  final List<TowerReward> stallOffer;

  /// The rules the climb plays (docs/simulation/tower-levelup-loot.md,
  /// towerRulesLive for a new climb): 1, the stat picks, the spoils chest,
  /// the boon floors and the clans' tables; 2, Tower XP, the Level Up card
  /// table, the loot table; 3, rules 2's with the survival curve
  /// (towerSurvivalRules). A save without it reads as 1.
  final int rules;

  /// Rules 2: the Tower XP each floor paid (floor -> XP, towerXpFor), on its
  /// first win or, for a floor skipped, on the landing.
  final Map<int, int> xp;

  /// Rules 2: the Level Up cards taken on each floor's landing (floor -> one
  /// entry a Level Up, in order; null a Level Up whose card was refused or
  /// whose place an oath took).
  final Map<int, List<TowerReward?>> levelUps;

  /// Rules 2: the loot card taken on each floor (floor -> card).
  final Map<int, TowerReward> loot;

  /// Rules 2: what [offer] is ([TowerStatus.choosing]): the loot table, a
  /// Level Up table or an oath alone; null otherwise.
  final TowerTableKind? table;

  /// Rules 4: what lies under the gamble card on [offer] (drawn when the
  /// table was dealt, on TowerStream.gamble, so a reload deals the same);
  /// null when the table holds none. Never shown by the card itself
  /// (TowerReward(gamble) has no id): read it through towerGambleHintOf.
  final TowerGambleOutcome? gambleOutcome;

  /// Rules 4: the gamble card's outcome when the last pick took it (the
  /// screen's reveal); null after any other pick.
  final TowerGambleOutcome? lastGamble;

  /// What killed the run, when it was lost in a fight (the death recap,
  /// tower_recap.dart: towerAfterFight's [FightRecap]); null otherwise.
  final TowerKiller? killer;

  /// Rules 4: what a gamble gave on a floor beyond [loot] and [levelUps]
  /// (floor -> cards): a Twin's second card (replayed by towerHeroOf with
  /// its nudge) and Hex's mark (TowerReward(gamble, id: 'hex'): the next
  /// floor's foes, towerHexFloor).
  final Map<int, List<TowerReward>> gambles;

  /// Rules 4, Old friend: the piece of gear the friend gave at the start
  /// (towerOldFriendGearFor), worn from floor 1; null otherwise.
  final TowerReward? startGear;

  /// The gear choice (tower_gear_choice.dart, towerGearChoiceOn): the
  /// loot card's piece of gear taken and not yet equipped or discarded
  /// (towerEquip, towerDiscard). While it waits, the floor's next table is
  /// not dealt and towerPick does nothing; the hero does not wear it.
  final TowerPendingGear? pendingGear;

  /// The gear choice: each floor's loot gear equipped (true, worn whatever
  /// its score) or discarded (false, never worn), by floor. A floor absent
  /// wears its gear by the automatic rule (towerGearScore, as every run
  /// saved before).
  final Map<int, bool> gearKept;

  /// The same for a Twin gamble's second piece (TowerRun.gambles), asked for
  /// after the first (#1822).
  final Map<int, bool> twinGearKept;

  /// Rules 7 (tower_pouch.dart): the climb deals its tables as pouches
  /// (towerPouchOn when it began, kept for the climb). False on a run saved
  /// before and on rules 1 to 6.
  final bool pouches;

  /// Rules 7: the loot table dealt as pouches too (towerLootPouchOn when the
  /// climb began, with [pouches]). False on a run saved before.
  final bool lootPouches;

  /// The pouch opened on [table] (towerOpenPouch): a clan's id on a Level
  /// Up table, the loot pouch's kind on the loot table ('gear',
  /// 'supplies', 'purse', 'gamble'); null at the pouch step (the pouches
  /// shown, none opened: [atPouchStep]) and off a table.
  final String? pouch;

  /// The Gamble pouch with every card face down (towerGambleLayout
  /// threeFaceDown): each card's outcome, in [offer]'s order; empty
  /// otherwise ([gambleOutcome] holds a lone face-down card's).
  final List<TowerGambleOutcome> gambleOutcomes;

  /// Rules 7: the table [tableRerolls] and [tableBanished] count for
  /// (towerTableKeyOf when they were set); null before any. On another
  /// table they read 0 and false (tower_coins.dart's towerTableRerollsOf):
  /// the first reroll of each table and its banish are its own, as Free
  /// hand's line says (rules 4 to 6 count them by floor).
  final String? tableKey;
  final int tableRerolls;
  final bool tableBanished;

  /// The run was left (towerAbandon) standing at a table, its floor won and
  /// its card not taken (#1423): that floor counts as cleared.
  final bool leftAtTable;

  /// The mode the run plays (the Green Descent, tower_descent.dart): the
  /// Tower's climb, or a descent through its map.
  final TowerMode mode;

  /// A descent's way so far: the node ids taken, the way in first
  /// (descent_map.dart). Empty on a Tower climb.
  final List<String> path;

  /// The map rules a descent was laid out under (descentMapOf), so a saved
  /// descent replays the map it began on. 0 on a Tower climb.
  final int descentRules;

  /// Whether the run is a descent.
  bool get isDescent => mode == TowerMode.descent;

  /// Rules 10 (tower_rare_cards.dart): the climb deals the rare rule cards
  /// (towerRareCardsOn), the fuse card (towerFuseCardOn) and plays the
  /// filler cut (towerFillerCutOn), as each switch stood when it began on
  /// rules 10 or more. False on a run saved before and on rules 1 to 9.
  final bool rareCards;
  final bool fuseCards;
  final bool fillerCut;

  /// The Green Descent's gate (v2.10.452, the user's option A): a descent
  /// begun with it plays the callings' cores (Fury, Edge, Fire, Aim, the
  /// Bastion; [towerCoresOf]) and quiet first depths (no forced ambush,
  /// TowerFloor.quietEarly) whatever its rules (the Descent keeps rules 16).
  /// False on a Tower climb and on a descent begun before.
  final bool descentGate;

  /// A Green Descent's battlefield condition told before the fight
  /// (v2.10.541, the user's yes; descentNodeConditionOf): an Ambush or the
  /// Dark on its map as the fight then plays it. A descent begun before
  /// rolls its own as each fight opens.
  final bool descentConditionTold;

  /// A descent begun in 2.10.541 to 2.10.545 with the battlefield conditions
  /// still shut on the story's feature ladder: none told on its map, none
  /// fought. Since 2.10.546 (the user's yes of 28 December 2026) every new
  /// descent tells and plays them, as the Tower does; such a save keeps it.
  final bool descentConditionsShut;

  /// Rules 28's dice (towerEmptyFaceRules, the user's go of 24 December
  /// 2026): the start die's one Empty Face (towerEmptyFaceOf) and each
  /// calling's foes past floor 5 (towerEmptyFaceLateScale). On for a climb
  /// begun on rules 28 and for a descent begun since; a climb begun before
  /// keeps its die.
  final bool emptyFace;

  /// Rules 30's Descent scales (towerDescentRetuneRules, the user's go of
  /// 25 December 2026): a descent begun on rules 30 or later meets
  /// towerEmptyFaceDescentScale30; one begun before keeps rules 28's
  /// towerEmptyFaceDescentScale. False on a Tower climb.
  final bool descentRetune;

  /// Rules 31's foretold sky (towerForetoldSkyRules, issue #1917): a descent
  /// begun on rules 31 or later rolls no anomaly on an ordinary depth, only
  /// its storms; one begun before keeps its surprises. False on a Tower
  /// climb (its rules say it).
  final bool descentForetold;

  /// Rules 32's Descent update (towerDescentUpdateRules): a descent begun on
  /// rules 32 or later pays at its own guardians (towerRewardKindOf), meets
  /// its harder last guardians, its own sky and its Elites told on the map,
  /// and towerEmptyFaceDescentScale32. False on a Tower climb.
  final bool descentUpdate;

  /// Rules 33's Elite told (towerEliteToldRules): a climb begun on rules 33
  /// or later settles each floor's Elite before its fight
  /// (towerEliteToldFloorOf), so the banner tells it and the win pays it.
  /// False on a descent (its own map tells its Elites, rules 32).
  final bool eliteTold;

  /// Rules 33's rank floor, begun with the Elite told (the same climb rules):
  /// every rank of a skill gains at least one on its main number
  /// (combat_engine.dart's applySkillTier), Channel and Prayer a mana.
  bool get rankFloor => eliteTold;

  /// Rules 34's stun rule (tower_stun_rule.dart): the hero never loses two
  /// rounds in a row to a stun or a freeze, and the foes from floor or depth
  /// 6 on have a little more health. Begun with the climb or the descent.
  final bool stunRule;

  /// Rules 35's Treasure (towerTreasureRules, a descent begun on rules 35 or
  /// later): from depth 7 a Treasure's gear pouch holds a step up for the
  /// slot worn least (descentTreasureCards), and the foes are a little
  /// stronger from there (descentTreasureFoeScale). False on a Tower climb.
  final bool treasureRule;

  /// Rules 36's encounter memory (tower_memory.dart): a descent begun on
  /// rules 36 or later keeps it (a Tower climb reads its rules). Its
  /// [memory], the weights the record gave as it began (towerWithPast),
  /// frozen for the whole run and saved: an element id to its weight, only
  /// those not 1 (none: today's draws exactly). [seen], the elements this
  /// run has shown (towerNoteSeen), counted once as it ends
  /// (TowerProgress.afterRun).
  final bool memoryRule;
  final Map<String, double> memory;

  /// Rules 37's quiet start: the first stretch of sky is clear (a climb's
  /// floors 1 to 5, a descent's depths 1 to 6). A climb begun on rules 37
  /// or later, or a descent begun since; older saves keep their skies.
  final bool clearStart;

  /// Rules 38's oaths (tower_oaths.dart): a sworn oath plays its gain and
  /// its cost in the fight, and no longer halves its clan's stall or opens
  /// its parley. A climb begun on rules 38 or later, or a descent begun
  /// since; older saves keep the old oath.
  final bool oathTerms;

  /// Rules 39's peoples' skills (people_core.dart, 2.10.565): the starting
  /// die's sixth face is the skill of the hero's people and calling (the
  /// callings built so far), played by its people's rule, and the peoples
  /// bear their Tower names. A climb or a descent begun on rules 39 or
  /// later; older saves keep the people's technique.
  final bool peopleSkills;

  /// The goblin's hammer, its uses carried from fight to fight in the climb
  /// (the user's yes of 31 December 2026; people_core.dart): the next
  /// fight's first swing is version [goblinUses] % 3 + 1. 0 with none.
  final int goblinUses;

  /// Rules 40's goblins (goblin_machine.dart): the machine in place of the
  /// versions, and its parts carried from fight to fight in the climb. A
  /// climb or a descent begun on rules 40 or later; older saves keep the
  /// versions.
  final bool goblinMachine;
  final int goblinParts;

  /// The clans' cards its machine was given (tower_goblin_offers.dart), in
  /// order: apart from [levelUps], for they come on top of a Level Up's card.
  final List<String> goblinCards;

  /// The troll's sky, carried from fight to fight in the climb (the user's
  /// yes of 31 December 2026; people_core.dart): the next fight opens under
  /// it, night when true. A climb, and an older save, opens by day.
  final bool trollNight;

  /// The voidkin's debt, carried from fight to fight in the climb (the
  /// user's yes of 1 January 2027; people_core.dart): the next fight opens
  /// owing it. The fire leaves it alone; a climb opens with none.
  final int voidkinDebt;
  final Set<String> seen;

  /// The merges' rules (tower_rare_cards.dart, v2.10.449), as the climb
  /// began (towerMergeRulesOn, with the fuse card): the fuse card dealt on
  /// every Level Up table once both halves are held, the second half on a
  /// quarter of the skill draws, the merged skill on every face its halves
  /// held, and the Tower's own numbers (skills.json's towerOf rows). False
  /// on a climb saved before: as before.
  final bool mergeRules;

  /// Rules 12 (tower_doors.dart): the climb plays the doors (towerDoorsOn
  /// when it began on rules 12 or more). False on a run saved before.
  final bool doorsOn;

  /// Rules 12: the door taken at each fork (towerForkFloors), in fork
  /// order, by id (towerDoorIds; an id this version does not know reads as
  /// a rest, towerDoorKindOf). A fork the climb skipped past holds
  /// towerDoorSkipped.
  final List<String> doors;

  /// Rules 12: the three doors on the fork's landing while the player
  /// chooses (towerDoorOfferOf); null otherwise.
  final List<String>? doorOffer;

  /// The floors the climb jumped over without standing on them, in
  /// ascending order (tower_events.dart's _land): the floor after a rival
  /// beaten in time, the floors a shortcut won skips (a door's rival or
  /// shortcut too). Their spoils and cards were lost, their levels counted
  /// in [crest]. A fall's floors (passed going down) and a parley passed
  /// (its floor was stood on) are not in it. A floor leaves it once a
  /// later fall brings the climb back to it and its fight is won
  /// (towerAfterFight): it was played. Empty on a run saved before.
  final List<int> skippedFloors;

  /// The table's card taken and waiting on its Confirm or its gear question
  /// (the floor screen's held card), saved so that leaving and coming back
  /// shows the same question (the flow note's resume fix). The card itself,
  /// not its place: a table changed since (a reroll) finds it no more, and
  /// nothing is held. Null when none; never set by the bot.
  final TowerReward? held;

  /// The floor's fight screen is open and its first round not begun (the
  /// pre-battle screen): Continue opens it again. False otherwise.
  final bool fightOpen;

  /// Whether this climb's fights open each round with the dice rolled (the
  /// player's setting as the climb began, towerAutoFirstRollProvider; F8's
  /// A). Saved with the climb, like its rules.
  final bool autoFirstRoll;

  /// Rules 13 (tower_weather.dart): the floor's sky plays in its fight (its
  /// WeatherEffects and its anomaly), as towerWeatherOn stood when the climb
  /// began on rules 13 or more. False on a run saved before and on rules 1
  /// to 12.
  final bool weather;

  /// Whether this climb plays the riskier gamble (tower_rules4.dart's
  /// towerRiskyGambleOn as it began): saved with it.
  final bool riskyGamble;

  /// Whether this climb plays Presence (tower_presence.dart's
  /// towerPresenceOn as it began): saved with it.
  final bool presence;

  /// Builds and pace (tower_pace.dart), each trial as the climb began:
  /// the Mage's opening mana, a second die earlier, one stat card a hand,
  /// shorter Wardens. Saved with it.
  final bool mageMana;
  final bool earlyDie;
  final bool oneStatCard;
  final bool shortWardens;

  /// The blow cap (tower_gentle_start.dart), as the climb began: one foe
  /// blow on floors 1 to 10 takes at most a share of max health. Saved
  /// with it.
  final bool blowCap;

  /// A new skill on a face the player chooses (tower_skill_face.dart): the
  /// trial, as the climb began, and each choice made, in order
  /// (TowerSkillPlacement's `die|face|skill|replaced`). Saved with it.
  final bool skillFace;
  final List<String> skillPlaced;

  /// A new skill set on a face takes that face alone (#1795): the other
  /// skills stay on the die, a rank-up never brings one back, and the one it
  /// replaced, the calling's or the people's too, stays off it. For a climb
  /// begun since; saved with it.
  final bool dieKeeps;

  /// The climb's first fight a plain one and its ambushes straight into
  /// their fight (tower_calm_first.dart): the trial, as the climb began.
  /// Saved with it.
  final bool calmFirst;

  /// The clans' oaths held back until floor towerOathsOpenFloor is won (the
  /// discovery, tower_discovery.dart: a player whose climbs have not gone
  /// past it yet). A climb saved before it is false: as before.
  final bool oathsLate;

  /// The floor-10 boss softened (tower_first_legate.dart): a player who had
  /// not gone past floor 10 when the climb began. A climb saved before it is
  /// false: as before.
  final bool firstLegate;

  /// The upper foes' extra health over floors 21 to 24
  /// (tower_upper_slope.dart), as the climb began. A climb saved before it
  /// is false: as before.
  final bool upperSlope;

  /// The oath at its own pace (v2.10.447, the user's go on the clans
  /// study), as the climb began: gifts count double towards the oath
  /// ([towerOathStandingOf]) while the clans' skills keep today's pace
  /// ([towerStandingOf], 0 to 6, the dice at 5 as before); the oath at
  /// [towerOathStepFast] ([towerOathStepOf]); the free oath on floor 15 as
  /// before; and a fourth clan for the heroes the story backs with three
  /// (towerFourthClans). A climb saved before it is false: as before.
  final bool clanOathPace;

  /// The December review's rule fixes that can cost a hero something
  /// ([towerDecFixesOn]), as the climb began: a foe's Hex pays the calling's
  /// meter for the face that stays only, and a sky or an anomaly changes a
  /// spell's damage, not its heal or its block. A climb saved before it is
  /// false: as before.
  final bool decFixes;

  /// Whether a ward's rank-up adds a block and never a strike
  /// ([towerWardRanksOn], combat_engine.dart's applySkillTier), as the climb
  /// began. A climb saved before it is false: as before.
  final bool wardRanks;

  /// The merchant of floor 9 (tower_floor9_stall.dart), as the climb began.
  /// A climb saved before it is false: as before.
  final bool floor9Stall;

  /// Armour as a fight meter (combat/armour_meter.dart): the switch, as the
  /// climb began, so a climb never changes its rules halfway. A climb saved
  /// before has none (the flat cut, as then). Saved with it.
  final bool armourMeter;

  /// The basic faces as skills (tower_basic_skills.dart): each Attack,
  /// Defend, Heal and Mana face worth its number plus its basic skill's
  /// rank, and rank-up cards may raise them. The switch, as the climb
  /// began; a climb saved before has none. Saved with it.
  final bool basicSkills;

  /// The foes' own dice decide their turns (foe_real_dice.dart, a trial):
  /// set as the climb begins, saved only when on.
  final bool foeRealDice;

  /// Heat and coins earlier (tower_early.dart), each trial as the climb
  /// began: Embers opened by the floor-10 boss, the early merchants at half
  /// price. Saved with it.
  final bool earlyEmbers;
  final bool cheapMerchant;

  /// Fresher doors and Bargains (tower_fresh.dart), each trial as the climb
  /// began. Saved with it.
  final bool freshBargains;
  final bool freshDoors;

  /// Calling mastery (tower_mastery.dart): its rewards played, as the climb
  /// began, and the sidegrade die it took (rank 2; '' none), in the bag
  /// from floor 0. Saved with it.
  final bool mastery;
  final String masteryDie;

  /// Clan rank (tower_clan_rank.dart): its rewards played, as the climb
  /// began, and each clan's rank then (1 to 5; a clan at none is absent),
  /// kept for the climb. Saved with it.
  final bool clanRank;
  final Map<String, int> clanRanks;

  /// Rivals with a reason (tower_grudges.dart, rules 22): the foes this
  /// climb has slain, by enemy id ([slain], added at each fight won); the
  /// clans it has antagonised ([antagonised], towerAntagonisedOf, kept up
  /// as its cards are taken); and, copied from the record as it began
  /// (towerWithPast), the foes slain in every climb before ([pastKills])
  /// and the clans the last climb antagonised ([pastAntagonised]). Saved.
  final Map<String, int> slain;
  final Set<String> antagonised;
  final Map<String, int> pastKills;
  final Set<String> pastAntagonised;

  /// The guardians talked past this climb, by their clan (towerFavourOf's,
  /// #1817): empty on a run saved before.
  final Map<String, int> parleyClans;

  /// Fresher Bargains: each Bargain's character, by its store's floor,
  /// drawn as the store opened ('broker', 'ember', ...; absent: the
  /// Tally-Clerk), and once taken what it did (`smith:<die>:<weak>:<best>`,
  /// `courtier:<health>`). [bargainTaken]: the floors whose fresh Bargain
  /// was taken (the Tally-Clerk's and the Cup-Factor's cuts stay in
  /// [bargains]).
  final Map<int, String> bargainDeals;

  /// A Green Descent's stops (Descent PR 5, descent_stops.dart): by depth,
  /// what its event, rest or shop node gave (`<stop>:<choice>[:pass|fail]`,
  /// as descentStopOf reads it back). Empty on a Tower climb.
  final Map<int, String> descentStops;
  final Set<int> bargainTaken;

  /// The chest tiers the doors earned, by the floor won that earned them
  /// (an Elite door's floor, the floor after a skill test passed; the
  /// December review; a hexed floor's with Hexborn): the next loot table
  /// pays them (towerDoorTiersOf),
  /// on that floor or a later one.
  final Map<int, int> doorTiers;

  /// Whether this climb plays the coin sink (tower_coin_sink.dart's
  /// towerCoinSinkOn as it began): a stall's 2nd and 3rd boon, and the late
  /// stores' Smith a face. Saved with it.
  final bool coinSink;

  /// Whether a table refused pays [towerCoinsPerRefusal] coins at once
  /// rather than a mark at the end (v2.10.220): true for a climb begun since;
  /// a climb saved before keeps its marks for refusals. Saved with it.
  final bool refusalCoins;

  /// The 2nd and 3rd boons bought at a stall, by the store's floor, in the
  /// order taken (towerHeroOf replays them after [stallBoons]' first).
  final Map<int, List<TowerReward>> stallExtra;

  /// The faces honed at the late stores: "dieId:faceIndex" -> hones
  /// (towerHeroOf adds them to the die's face, face_smithing.dart's rule).
  final Map<String, int> smithed;

  /// The stores' floors whose hone was bought (one a stall).
  final Set<int> smithAt;

  /// The landings whose pedlar was answered (Purse's potion, asked once a
  /// landing: tower_one_choice.dart's TowerLandingStep.pedlar), bought or
  /// declined. It steers the screens only; no rule reads it.
  final Set<int> pedlarAsked;

  /// The Hooded Stranger's weather charm (rules 19, tower_stranger.dart):
  /// the floors up to this one are clear (towerRunSkyOf); 0, none.
  final int skyClearUntil;

  /// The Hooded Stranger's map scrap: the floors up to this one are shown
  /// ahead (towerMapScrapOf); 0, none.
  final int mapUntil;

  /// The Hooded Stranger's blood price: the stall's floor -> the max health
  /// it cut (towerHeroOf replays it, after the levels, as a bargain's).
  final Map<int, int> bloodCuts;

  /// The pouch step (rules 7's pouches): a loot or Level Up table is due,
  /// its pouches shown (towerPouchesOf), none opened, no card on the table.
  bool get atPouchStep =>
      pouches &&
      status == TowerStatus.choosing &&
      pouch == null &&
      offer.isEmpty &&
      (table == TowerTableKind.loot || table == TowerTableKind.levelUp) &&
      pendingGear == null &&
      !checkPending;

  /// A table waits on the player: cards on it, or its pouches.
  bool get hasTable => offer.isNotEmpty || atPouchStep;

  /// The ids banished ([banished]'s cards).
  Set<String> get banishedIds => banished.values.toSet();

  /// Whether perk [id] is worn this climb.
  bool wears(String id) => perks.contains(id);

  /// The height cleared: the levels, the stat picks earned, the hero's
  /// replay (towerHeroOf) and the marks read it, so a fall never takes a
  /// level or a mark away.
  int get heightCleared => max(floorsCleared, crest);

  bool get isOver =>
      status == TowerStatus.dead ||
      status == TowerStatus.won ||
      status == TowerStatus.abandoned;

  /// Floors won: at a table, or left at one ([leftAtTable]), the floor
  /// just won counts.
  int get floorsCleared => switch (status) {
        TowerStatus.won => towerTopOf(this),
        TowerStatus.choosing => floor,
        TowerStatus.abandoned when leftAtTable => floor,
        _ => floor - 1,
      };

  /// The highest floor reached (fought, won or lost; a floor fallen from
  /// counts).
  int get floorReached =>
      status == TowerStatus.won ? towerTopOf(this) : max(floor, crest);

  /// The marks the run has earned so far (§7), paid by the height cleared,
  /// before the stores (floor events PR 4), raised for its [heat]
  /// (towerHeatMarksOf).
  int get marksEarned =>
      towerMarksOf(heightCleared, refusalCoins ? 0 : refused.length,
          heat: heat,
          rules: rules,
          kindOf: descentUpdate ? (f) => towerRewardKindOf(this, f) : null);

  /// The marks the run banks when it ends: those it earned, less those it
  /// spent in the stores ([marksSpent]). Also what a store may still take.
  int get marks => max(0, marksEarned - marksSpent);

  /// A copy with the fields given. [lastEvent], [shortcut], [parley] and
  /// [store] can't be cleared by passing null: [clearLastEvent],
  /// [clearShortcut], [clearParley] and [clearStore] clear them.
  TowerRun copyWith({
    int? goblinUses,
    int? goblinParts,
    List<String>? goblinCards,
    bool? trollNight,
    int? voidkinDebt,
    int? floor,
    int? health,
    TowerStatus? status,
    Map<int, TowerReward>? taken,
    Set<int>? refused,
    List<TowerReward>? offer,
    List<int>? statPicks,
    Map<int, List<String>>? spoils,
    int? potions,
    int? antidotes,
    String? dieChoice,
    Set<String>? seenDieIds,
    int? crest,
    int? events,
    int? setbacks,
    TowerEventResult? lastEvent,
    bool clearLastEvent = false,
    bool? shortcut,
    bool clearShortcut = false,
    bool? parley,
    bool clearParley = false,
    int? marksSpent,
    Map<int, List<String>>? bought,
    int? store,
    bool clearStore = false,
    Map<int, int>? bargains,
    bool? fightBegun,
    int? fightRestarts,
    bool? checkPending,
    int? coins,
    int? coinsEarned,
    Map<int, int>? rerolls,
    Map<int, String>? banished,
    Map<int, TowerReward>? stallBoons,
    List<TowerReward>? stallOffer,
    Map<int, int>? xp,
    Map<int, List<TowerReward?>>? levelUps,
    Map<int, TowerReward>? loot,
    TowerTableKind? table,
    bool clearTable = false,
    TowerGambleOutcome? gambleOutcome,
    bool clearGamble = false,
    TowerGambleOutcome? lastGamble,
    bool clearLastGamble = false,
    Map<int, List<TowerReward>>? gambles,
    TowerPendingGear? pendingGear,
    bool clearPendingGear = false,
    Map<int, bool>? gearKept,
    Map<int, bool>? twinGearKept,
    String? pouch,
    bool clearPouch = false,
    List<TowerGambleOutcome>? gambleOutcomes,
    String? tableKey,
    int? tableRerolls,
    bool? tableBanished,
    bool? leftAtTable,
    TowerMode? mode,
    List<String>? path,
    int? descentRules,
    List<String>? doors,
    List<String>? doorOffer,
    bool clearDoorOffer = false,
    List<int>? skippedFloors,
    TowerKiller? killer,
    TowerReward? held,
    bool clearHeld = false,
    bool? fightOpen,
    bool? autoFirstRoll,
    bool? riskyGamble,
    bool? presence,
    bool? mageMana,
    bool? earlyDie,
    bool? oneStatCard,
    bool? shortWardens,
    bool? blowCap,
    bool? skillFace,
    bool? dieKeeps,
    bool? calmFirst,
    bool? oathsLate,
    bool? firstLegate,
    bool? upperSlope,
    bool? clanOathPace,
    bool? decFixes,
    bool? wardRanks,
    bool? floor9Stall,
    bool? descentConditionsShut,
    bool? armourMeter,
    bool? basicSkills,
    bool? foeRealDice,
    List<String>? skillPlaced,
    bool? earlyEmbers,
    bool? cheapMerchant,
    bool? freshBargains,
    bool? freshDoors,
    bool? mastery,
    String? masteryDie,
    bool? clanRank,
    Map<String, int>? clanRanks,
    Map<String, int>? slain,
    Set<String>? antagonised,
    Map<String, int>? pastKills,
    Set<String>? pastAntagonised,
    Map<String, double>? memory,
    Set<String>? seen,
    Map<String, int>? parleyClans,
    Map<int, String>? bargainDeals,
    Map<int, String>? descentStops,
    Set<int>? bargainTaken,
    Map<int, int>? doorTiers,
    bool? coinSink,
    bool? refusalCoins,
    Map<int, List<TowerReward>>? stallExtra,
    Map<String, int>? smithed,
    Set<int>? smithAt,
    Set<int>? pedlarAsked,
    int? skyClearUntil,
    int? mapUntil,
    Map<int, int>? bloodCuts,
  }) =>
      TowerRun(
        seed: seed,
        raceId: raceId,
        professionId: professionId,
        clanPool: clanPool,
        startUnlocks: startUnlocks,
        unlocksOwned: unlocksOwned,
        floor: floor ?? this.floor,
        health: health ?? this.health,
        status: status ?? this.status,
        taken: taken ?? this.taken,
        refused: refused ?? this.refused,
        offer: offer ?? this.offer,
        statPicks: statPicks ?? this.statPicks,
        spoils: spoils ?? this.spoils,
        potions: potions ?? this.potions,
        antidotes: antidotes ?? this.antidotes,
        dieChoice: dieChoice ?? this.dieChoice,
        seenDieIds: seenDieIds ?? this.seenDieIds,
        crest: crest ?? this.crest,
        events: events ?? this.events,
        setbacks: setbacks ?? this.setbacks,
        lastEvent: clearLastEvent ? null : lastEvent ?? this.lastEvent,
        shortcut: clearShortcut ? null : shortcut ?? this.shortcut,
        parley: clearParley ? null : parley ?? this.parley,
        marksSpent: marksSpent ?? this.marksSpent,
        bought: bought ?? this.bought,
        store: clearStore ? null : store ?? this.store,
        bargains: bargains ?? this.bargains,
        fightBegun: fightBegun ?? this.fightBegun,
        fightRestarts: fightRestarts ?? this.fightRestarts,
        checkPending: checkPending ?? this.checkPending,
        heat: heat,
        coins: coins ?? this.coins,
        coinsEarned: coinsEarned ?? this.coinsEarned,
        rerolls: rerolls ?? this.rerolls,
        banished: banished ?? this.banished,
        perks: perks,
        friend: friend,
        stallBoons: stallBoons ?? this.stallBoons,
        stallOffer: stallOffer ?? this.stallOffer,
        rules: rules,
        xp: xp ?? this.xp,
        levelUps: levelUps ?? this.levelUps,
        loot: loot ?? this.loot,
        table: clearTable ? null : table ?? this.table,
        gambleOutcome: clearGamble ? null : gambleOutcome ?? this.gambleOutcome,
        lastGamble: clearLastGamble ? null : lastGamble ?? this.lastGamble,
        gambles: gambles ?? this.gambles,
        startGear: startGear,
        pendingGear: clearPendingGear ? null : pendingGear ?? this.pendingGear,
        gearKept: gearKept ?? this.gearKept,
        twinGearKept: twinGearKept ?? this.twinGearKept,
        pouches: pouches,
        lootPouches: lootPouches,
        pouch: clearPouch ? null : pouch ?? this.pouch,
        gambleOutcomes: gambleOutcomes ?? this.gambleOutcomes,
        tableKey: tableKey ?? this.tableKey,
        tableRerolls: tableRerolls ?? this.tableRerolls,
        tableBanished: tableBanished ?? this.tableBanished,
        leftAtTable: leftAtTable ?? this.leftAtTable,
        mode: mode ?? this.mode,
        path: path ?? this.path,
        descentRules: descentRules ?? this.descentRules,
        rareCards: rareCards,
        fuseCards: fuseCards,
        descentGate: descentGate,
        descentConditionTold: descentConditionTold,
        descentConditionsShut:
            descentConditionsShut ?? this.descentConditionsShut,
        emptyFace: emptyFace,
        descentRetune: descentRetune,
        descentForetold: descentForetold,
        descentUpdate: descentUpdate,
        eliteTold: eliteTold,
        stunRule: stunRule,
        treasureRule: treasureRule,
        memoryRule: memoryRule,
        clearStart: clearStart,
        oathTerms: oathTerms,
        peopleSkills: peopleSkills,
        goblinUses: goblinUses ?? this.goblinUses,
        goblinMachine: goblinMachine,
        goblinParts: goblinParts ?? this.goblinParts,
        goblinCards: goblinCards ?? this.goblinCards,
        trollNight: trollNight ?? this.trollNight,
        voidkinDebt: voidkinDebt ?? this.voidkinDebt,
        memory: memory ?? this.memory,
        seen: seen ?? this.seen,
        mergeRules: mergeRules,
        fillerCut: fillerCut,
        doorsOn: doorsOn,
        doors: doors ?? this.doors,
        doorOffer: clearDoorOffer ? null : doorOffer ?? this.doorOffer,
        skippedFloors: skippedFloors ?? this.skippedFloors,
        weather: weather,
        riskyGamble: riskyGamble ?? this.riskyGamble,
        presence: presence ?? this.presence,
        mageMana: mageMana ?? this.mageMana,
        earlyDie: earlyDie ?? this.earlyDie,
        oneStatCard: oneStatCard ?? this.oneStatCard,
        shortWardens: shortWardens ?? this.shortWardens,
        blowCap: blowCap ?? this.blowCap,
        skillFace: skillFace ?? this.skillFace,
        dieKeeps: dieKeeps ?? this.dieKeeps,
        calmFirst: calmFirst ?? this.calmFirst,
        oathsLate: oathsLate ?? this.oathsLate,
        firstLegate: firstLegate ?? this.firstLegate,
        upperSlope: upperSlope ?? this.upperSlope,
        clanOathPace: clanOathPace ?? this.clanOathPace,
        decFixes: decFixes ?? this.decFixes,
        wardRanks: wardRanks ?? this.wardRanks,
        floor9Stall: floor9Stall ?? this.floor9Stall,
        armourMeter: armourMeter ?? this.armourMeter,
        basicSkills: basicSkills ?? this.basicSkills,
        foeRealDice: foeRealDice ?? this.foeRealDice,
        skillPlaced: skillPlaced ?? this.skillPlaced,
        earlyEmbers: earlyEmbers ?? this.earlyEmbers,
        cheapMerchant: cheapMerchant ?? this.cheapMerchant,
        freshBargains: freshBargains ?? this.freshBargains,
        freshDoors: freshDoors ?? this.freshDoors,
        mastery: mastery ?? this.mastery,
        masteryDie: masteryDie ?? this.masteryDie,
        clanRank: clanRank ?? this.clanRank,
        clanRanks: clanRanks ?? this.clanRanks,
        slain: slain ?? this.slain,
        antagonised: antagonised ?? this.antagonised,
        pastKills: pastKills ?? this.pastKills,
        pastAntagonised: pastAntagonised ?? this.pastAntagonised,
        parleyClans: parleyClans ?? this.parleyClans,
        bargainDeals: bargainDeals ?? this.bargainDeals,
        descentStops: descentStops ?? this.descentStops,
        bargainTaken: bargainTaken ?? this.bargainTaken,
        doorTiers: doorTiers ?? this.doorTiers,
        coinSink: coinSink ?? this.coinSink,
        refusalCoins: refusalCoins ?? this.refusalCoins,
        stallExtra: stallExtra ?? this.stallExtra,
        smithed: smithed ?? this.smithed,
        smithAt: smithAt ?? this.smithAt,
        pedlarAsked: pedlarAsked ?? this.pedlarAsked,
        skyClearUntil: skyClearUntil ?? this.skyClearUntil,
        mapUntil: mapUntil ?? this.mapUntil,
        bloodCuts: bloodCuts ?? this.bloodCuts,
        killer: killer ?? this.killer,
        held: clearHeld ? null : held ?? this.held,
        fightOpen: fightOpen ?? this.fightOpen,
        autoFirstRoll: autoFirstRoll ?? this.autoFirstRoll,
      );

  Map<String, dynamic> toJson() => {
        'seed': seed,
        'race': raceId,
        'profession': professionId,
        'pool': clanPool,
        if (startUnlocks.isNotEmpty) 'unlocks': startUnlocks,
        if (unlocksOwned != 0) 'owned': unlocksOwned,
        'floor': floor,
        'health': health,
        'status': status.name,
        if (taken.isNotEmpty)
          'taken': {
            for (final MapEntry(:key, :value) in taken.entries)
              '$key': value.toJson(),
          },
        if (refused.isNotEmpty) 'refused': (refused.toList()..sort()),
        if (offer.isNotEmpty) 'offer': [for (final r in offer) r.toJson()],
        'picks': statPicks,
        if (spoils.isNotEmpty)
          'spoils': {
            for (final MapEntry(:key, :value) in spoils.entries) '$key': value,
          },
        if (potions != 0) 'potions': potions,
        if (antidotes != 0) 'antidotes': antidotes,
        if (dieChoice != null) 'die': dieChoice,
        if (seenDieIds.isNotEmpty) 'seen': (seenDieIds.toList()..sort()),
        if (crest != 0) 'crest': crest,
        if (events != 0) 'events': events,
        if (setbacks != 0) 'setbacks': setbacks,
        if (lastEvent != null) 'last': lastEvent!.toJson(),
        if (shortcut != null) 'shortcut': shortcut,
        if (parley != null) 'parley': parley,
        if (marksSpent != 0) 'spent': marksSpent,
        if (bought.isNotEmpty)
          'bought': {
            for (final MapEntry(:key, :value) in bought.entries) '$key': value,
          },
        if (store != null) 'store': store,
        if (bargains.isNotEmpty)
          'bargains': {
            for (final MapEntry(:key, :value) in bargains.entries)
              '$key': value,
          },
        if (fightBegun) 'fighting': true,
        if (fightRestarts > 0) 'fightRestarts': fightRestarts,
        if (checkPending) 'checkPending': true,
        if (heat != 0) 'heat': heat,
        if (coins != 0) 'coins': coins,
        if (coinsEarned != 0) 'coinsEarned': coinsEarned,
        if (rerolls.isNotEmpty)
          'rerolls': {
            for (final MapEntry(:key, :value) in rerolls.entries) '$key': value,
          },
        if (banished.isNotEmpty)
          'banished': {
            for (final MapEntry(:key, :value) in banished.entries)
              '$key': value,
          },
        if (perks.isNotEmpty) 'perks': perks,
        if (friend.isNotEmpty) 'friend': friend,
        if (stallBoons.isNotEmpty)
          'stallBoons': {
            for (final MapEntry(:key, :value) in stallBoons.entries)
              '$key': value.toJson(),
          },
        if (stallOffer.isNotEmpty)
          'stallOffer': [for (final r in stallOffer) r.toJson()],
        if (rules != 1) 'rules': rules,
        if (xp.isNotEmpty)
          'xp': {
            for (final MapEntry(:key, :value) in xp.entries) '$key': value
          },
        if (levelUps.isNotEmpty)
          'levelUps': {
            for (final MapEntry(:key, :value) in levelUps.entries)
              '$key': [for (final c in value) c?.toJson()],
          },
        if (loot.isNotEmpty)
          'loot': {
            for (final MapEntry(:key, :value) in loot.entries)
              '$key': value.toJson(),
          },
        if (table != null) 'table': table!.name,
        if (gambleOutcome != null) 'gamble': gambleOutcome!.name,
        if (lastGamble != null) 'lastGamble': lastGamble!.name,
        if (gambles.isNotEmpty)
          'gambles': {
            for (final MapEntry(:key, :value) in gambles.entries)
              '$key': [for (final c in value) c.toJson()],
          },
        if (startGear != null) 'startGear': startGear!.toJson(),
        if (pendingGear != null) 'pendingGear': pendingGear!.toJson(),
        if (gearKept.isNotEmpty)
          'gearKept': {
            for (final MapEntry(:key, :value) in gearKept.entries)
              '$key': value,
          },
        if (twinGearKept.isNotEmpty)
          'twinGearKept': {
            for (final MapEntry(:key, :value) in twinGearKept.entries)
              '$key': value,
          },
        if (pouches) 'pouches': true,
        if (lootPouches) 'lootPouches': true,
        if (pouch != null) 'pouch': pouch,
        if (gambleOutcomes.isNotEmpty)
          'gambleOutcomes': [for (final o in gambleOutcomes) o.name],
        if (tableKey != null) 'tableKey': tableKey,
        if (tableRerolls != 0) 'tableRerolls': tableRerolls,
        if (tableBanished) 'tableBanished': true,
        if (leftAtTable) 'leftAtTable': true,
        if (isDescent) ...{
          'mode': mode.name,
          'path': path,
          'descentRules': descentRules,
        },
        if (rareCards) 'rareCards': true,
        if (fuseCards) 'fuseCards': true,
        if (descentGate) 'descentGate': true,
        if (descentConditionTold) 'descentConditionTold': true,
        if (descentConditionsShut) 'descentConditionsShut': true,
        if (emptyFace) 'emptyFace': true,
        if (descentRetune) 'descentRetune': true,
        if (descentForetold) 'descentForetold': true,
        if (descentUpdate) 'descentUpdate': true,
        if (eliteTold) 'eliteTold': true,
        if (stunRule) 'stunRule': true,
        if (treasureRule) 'treasureRule': true,
        if (memoryRule) 'memoryRule': true,
        if (clearStart) 'clearStart': true,
        if (oathTerms) 'oathTerms': true,
        if (peopleSkills) 'peopleSkills': true,
        if (goblinUses != 0) 'goblinUses': goblinUses,
        if (goblinMachine) 'goblinMachine': true,
        if (goblinParts != 0) 'goblinParts': goblinParts,
        if (goblinCards.isNotEmpty) 'goblinCards': goblinCards,
        if (trollNight) 'trollNight': true,
        if (voidkinDebt != 0) 'voidkinDebt': voidkinDebt,
        if (memory.isNotEmpty)
          'memory': {
            for (final k in memory.keys.toList()..sort()) k: memory[k],
          },
        if (seen.isNotEmpty) 'metIds': (seen.toList()..sort()),
        if (mergeRules) 'mergeRules': true,
        if (fillerCut) 'fillerCut': true,
        if (doorsOn) 'doorsOn': true,
        if (doors.isNotEmpty) 'doors': doors,
        if (doorOffer != null) 'doorOffer': doorOffer,
        if (skippedFloors.isNotEmpty) 'skipped': skippedFloors,
        if (weather) 'weather': true,
        if (riskyGamble) 'riskyGamble': true,
        if (presence) 'presence': true,
        if (mageMana) 'mageMana': true,
        if (earlyDie) 'earlyDie': true,
        if (oneStatCard) 'oneStatCard': true,
        if (shortWardens) 'shortWardens': true,
        if (blowCap) 'blowCap': true,
        if (skillFace) 'skillFace': true,
        if (dieKeeps) 'dieKeeps': true,
        if (calmFirst) 'calmFirst': true,
        if (oathsLate) 'oathsLate': true,
        if (firstLegate) 'firstLegate': true,
        if (upperSlope) 'upperSlope': true,
        if (clanOathPace) 'oathPace': true,
        if (decFixes) 'decFixes': true,
        if (wardRanks) 'wardRanks': true,
        if (floor9Stall) 'floor9Stall': true,
        if (armourMeter) 'armourMeter': true,
        if (basicSkills) 'basicSkills': true,
        if (foeRealDice) 'foeRealDice': true,
        if (skillPlaced.isNotEmpty) 'skillPlaced': skillPlaced,
        if (earlyEmbers) 'earlyEmbers': true,
        if (cheapMerchant) 'cheapMerchant': true,
        if (freshBargains) 'freshBargains': true,
        if (freshDoors) 'freshDoors': true,
        if (mastery) 'mastery': true,
        if (masteryDie.isNotEmpty) 'masteryDie': masteryDie,
        if (clanRank) 'clanRank': true,
        if (clanRanks.isNotEmpty)
          'clanRanks': {
            for (final k in clanRanks.keys.toList()..sort()) k: clanRanks[k],
          },
        if (slain.isNotEmpty)
          'slain': {
            for (final k in slain.keys.toList()..sort()) k: slain[k],
          },
        if (antagonised.isNotEmpty)
          'antagonised': (antagonised.toList()..sort()),
        if (pastKills.isNotEmpty)
          'pastKills': {
            for (final k in pastKills.keys.toList()..sort()) k: pastKills[k],
          },
        if (parleyClans.isNotEmpty) 'parleyClans': parleyClans,
        if (pastAntagonised.isNotEmpty)
          'pastAntagonised': (pastAntagonised.toList()..sort()),
        if (bargainDeals.isNotEmpty)
          'bargainDeals': {
            for (final f in bargainDeals.keys.toList()..sort())
              '$f': bargainDeals[f],
          },
        if (descentStops.isNotEmpty)
          'descentStops': {
            for (final f in descentStops.keys.toList()..sort())
              '$f': descentStops[f],
          },
        if (bargainTaken.isNotEmpty)
          'bargainTaken': (bargainTaken.toList()..sort()),
        if (doorTiers.isNotEmpty)
          'doorTiers': {
            for (final f in doorTiers.keys.toList()..sort()) '$f': doorTiers[f],
          },
        if (coinSink) 'coinSink': true,
        if (refusalCoins) 'refusalCoins': true,
        if (stallExtra.isNotEmpty)
          'stallExtra': {
            for (final MapEntry(:key, :value) in stallExtra.entries)
              '$key': [for (final r in value) r.toJson()],
          },
        if (smithed.isNotEmpty) 'smithed': smithed,
        if (smithAt.isNotEmpty) 'smithAt': (smithAt.toList()..sort()),
        if (pedlarAsked.isNotEmpty)
          'pedlarAsked': (pedlarAsked.toList()..sort()),
        if (skyClearUntil != 0) 'skyClearUntil': skyClearUntil,
        if (mapUntil != 0) 'mapUntil': mapUntil,
        if (bloodCuts.isNotEmpty)
          'bloodCuts': {
            for (final MapEntry(:key, :value) in bloodCuts.entries)
              '$key': value,
          },
        if (killer != null) 'killer': killer!.toJson(),
        if (held != null) 'held': held!.toJson(),
        if (fightOpen) 'fightOpen': true,
        if (autoFirstRoll) 'autoRoll': true,
      };
}

/// The floors skipped a save holds ([json], TowerRun.skippedFloors'
/// 'skipped'): ascending, each once; none when absent or not a list.
List<int> _skippedFloorsFrom(Object? json) => json is List
    ? ({
        for (final f in json)
          if (f is num) f.toInt(),
      }.toList()
      ..sort())
    : const [];

/// The piece of gear a loot card gave, waiting for the player's choice
/// (TowerRun.pendingGear): the floor it was taken on and its item id, and
/// whether it is a Twin gamble's second piece ([twin], #1822).
class TowerPendingGear {
  const TowerPendingGear(
      {required this.floor, required this.itemId, this.twin = false});

  /// A saved one; null when [json] holds none.
  static TowerPendingGear? fromJson(Object? json) {
    if (json is! Map) return null;
    final floor = (json['floor'] as num?)?.toInt();
    final item = json['item']?.toString();
    if (floor == null || item == null || item.isEmpty) return null;
    return TowerPendingGear(
        floor: floor, itemId: item, twin: json['twin'] == true);
  }

  final int floor;
  final String itemId;
  final bool twin;

  Map<String, dynamic> toJson() =>
      {'floor': floor, 'item': itemId, if (twin) 'twin': true};

  @override
  bool operator ==(Object other) =>
      other is TowerPendingGear &&
      other.floor == floor &&
      other.itemId == itemId &&
      other.twin == twin;

  @override
  int get hashCode => Object.hash(floor, itemId, twin);
}

/// The marks of a run that cleared [floorsCleared] floors and refused
/// [refusals] offers (§7): 1 a floor, 2 a warden, 5 a boss of 10 or 20, 15
/// the top, 1 a refusal. A won run: 61 and its refusals. At Heat [heat],
/// raised [towerHeatMarks] a level, rounded down (towerHeatMarksOf); on
/// rules [rules] 6 and up times towerMarksScale too.
int towerMarksOf(
  int floorsCleared,
  int refusals, {
  int heat = 0,
  int rules = 1,
  TowerFloorKind Function(int floor)? kindOf,
}) {
  var marks =
      floorsCleared * towerMarksPerFloor + refusals * towerMarksPerRefusal;
  for (var floor = 1; floor <= floorsCleared; floor++) {
    final kind = kindOf?.call(floor) ?? towerBudgetOf(floor).kind;
    if (kind == TowerFloorKind.warden) marks += towerMarksPerWarden;
    if (kind == TowerFloorKind.boss) {
      marks += floor == towerTop ? towerMarksForTop : towerMarksPerBoss;
    }
  }
  return towerHeatMarksOf(marks, heat, rules: rules);
}

/// A new run of [seed]: floor 1, the hero at full health, with the power
/// of the [unlocksOwned] unlocks (TowerProgress.unlocksOwned), rolling its
/// calling's own die (the start's dice in the bag, [TowerRun.dieChoice]). It is sworn
/// to no clan (v1.855): the clans of [clanPool] (TowerProgress.clans)
/// offer their oaths on the way up. A [clanId] swears one from the start:
/// its oath taken on floor 0 (the bot's and the tests'). [events] is the
/// floor events' version it plays (TowerRun.events; by default
/// towerEventsLive, the app's), 0 none. [heat] is its Heat (TowerRun.heat, clamped
/// to 0..towerHeatMax, or an à la carte climb's on rules towerCarteRules or
/// later, towerHeatKept; the caller checks it is open,
/// TowerProgress.heatOpen, towerCarteOpen). [perks] are the perks worn (tower_coins.dart,
/// the first towerPerkSlots known ones kept): Purse's coins in hand, Old
/// friend's clan ([friend], one of the pool; else the pool's clan the seed
/// points to). On rules 4 (tower_rules4.dart) Purse's coins are
/// towerRoundTwoPurseCoins and Old friend gives a piece of gear too
/// (TowerRun.startGear, towerOldFriendGearFor). [rules] is clamped to
/// 1..towerRulesMax, towerRulesLive (the app's) by default. On rules 7 the
/// climb deals pouches (TowerRun.pouches) when towerPouchOn says so as it
/// begins; on rules 10 the rare cards, the fuse card and the filler cut
/// (tower_rare_cards.dart) when their switches say so; on rules 12 the
/// doors (tower_doors.dart) when towerDoorsOn says so.
/// (tower_rare_cards.dart) when their switches say so; on rules 13 the
/// floors' weather (tower_weather.dart) when towerWeatherOn says so.
TowerRun towerStart({
  required int seed,
  required String raceId,
  required String professionId,
  String clanId = '',
  Iterable<String> clanPool = towerStartClanPool,
  Iterable<String> startUnlocks = const [],
  int unlocksOwned = 0,
  int events = towerEventsLive,
  int heat = 0,
  Iterable<String> perks = const [],
  String friend = '',
  int rules = towerRulesLive,
  int masteryPoints = 0,
  Map<String, int> favour = const {},
  bool oathsLate = false,
  required TowerData data,
}) {
  // À la carte (towerCarteRules): a new climb's, on its rules or later.
  heat = towerIsCarte(heat) && rules.clamp(1, towerRulesMax) < towerCarteRules
      ? 0
      : towerHeatKept(heat);
  final worn = towerWornPerks(perks);
  final unlocks = [
    for (final id in startUnlocks)
      if (towerUnlockOf(id)?.kind
          case TowerUnlockKind.startDie || TowerUnlockKind.startItem)
        id,
  ];
  final hero = towerFreshHero(
    raceId,
    professionId,
    unlocks,
    data,
    unlocksOwned: unlocksOwned,
    bag: true,
    rules: rules,
    armour: armourMeterOn,
  );
  // The die in play: the calling's own; the start's dice wait in
  // the bag.
  final die = hero.diceId;
  final pool = [
    for (final c in towerClans)
      if (clanPool.contains(c)) c,
  ];
  return TowerRun(
    seed: seed,
    raceId: raceId,
    professionId: professionId,
    taken: {
      // No oath sworn at the start while the oaths are held back.
      // Rules 38: never an oath set aside (towerOathsSetAside), even one
      // picked before.
      if (clanId.isNotEmpty &&
          !oathsLate &&
          !(rules.clamp(1, towerRulesMax) >= towerOathTermsRules &&
              towerOathsSetAside.contains(clanId)))
        0: TowerReward(TowerRewardKind.clanOath, id: clanId),
    },
    clanPool: pool,
    startUnlocks: unlocks,
    unlocksOwned: unlocksOwned,
    health: hero.maxHealth,
    dieChoice: die,
    seenDieIds: {die},
    events: events,
    heat: heat,
    perks: worn,
    coins: worn.contains(towerPerkPurse) ? towerPurseCoinsFor(rules) : 0,
    friend: worn.contains(towerPerkOldFriend) && pool.isNotEmpty
        ? (pool.contains(friend) ? friend : pool[seed.abs() % pool.length])
        : '',
    rules: rules.clamp(1, towerRulesMax),
    emptyFace: rules.clamp(1, towerRulesMax) >= towerEmptyFaceRules,
    eliteTold: rules.clamp(1, towerRulesMax) >= towerEliteToldRules,
    stunRule: rules.clamp(1, towerRulesMax) >= towerStunRules,
    memoryRule: rules.clamp(1, towerRulesMax) >= towerMemoryRules,
    clearStart: rules.clamp(1, towerRulesMax) >= towerClearStartRules,
    oathTerms: rules.clamp(1, towerRulesMax) >= towerOathTermsRules,
    peopleSkills: rules.clamp(1, towerRulesMax) >= towerPeopleSkillsRules,
    goblinMachine: rules.clamp(1, towerRulesMax) >= towerGoblinMachineRules,
    pouches: rules.clamp(1, towerRulesMax) >= towerPouchRules && towerPouchOn,
    lootPouches: rules.clamp(1, towerRulesMax) >= towerPouchRules &&
        towerPouchOn &&
        towerLootPouchOn,
    rareCards:
        rules.clamp(1, towerRulesMax) >= towerRareRules && towerRareCardsOn,
    fuseCards:
        rules.clamp(1, towerRulesMax) >= towerRareRules && towerFuseCardOn,
    mergeRules: rules.clamp(1, towerRulesMax) >= towerRareRules &&
        towerFuseCardOn &&
        towerMergeRulesOn,
    fillerCut:
        rules.clamp(1, towerRulesMax) >= towerRareRules && towerFillerCutOn,
    doorsOn: rules.clamp(1, towerRulesMax) >= towerDoorRules &&
        events >= towerPeacefulEvents &&
        towerDoorsOn,
    weather:
        rules.clamp(1, towerRulesMax) >= towerWeatherRules && towerWeatherOn,
    riskyGamble: towerRiskyGambleOn,
    presence: towerPresenceOn,
    mageMana: towerMageManaOn,
    earlyDie: towerEarlyDieOn,
    oneStatCard: towerOneStatCardOn,
    shortWardens: towerShortWardensOn,
    blowCap: towerBlowCapOn,
    skillFace: towerSkillFaceOn,
    dieKeeps: towerDieKeepsOn,
    calmFirst: towerCalmFirstOn,
    oathsLate: oathsLate,
    armourMeter: armourMeterOn,
    basicSkills: basicSkillsOn,
    foeRealDice: foeRealDiceOn,
    earlyEmbers: towerEarlyEmbersOn,
    cheapMerchant: towerCheapMerchantOn,
    freshBargains: towerFreshBargainsOn,
    freshDoors: towerFreshDoorsOn,
    mastery: towerMasteryOn,
    masteryDie:
        towerMasteryDieFor(professionId, masteryPoints, on: towerMasteryOn),
    clanRank: towerClanRankOn,
    clanRanks: towerClanRanksFor(favour, on: towerClanRankOn),
    coinSink: towerCoinSinkOn,
    refusalCoins: true,
    startGear: towerRoundTwoOf(rules) && worn.contains(towerPerkOldFriend)
        ? towerOldFriendGearFor(
            seed,
            professionId,
            hero,
            data,
            events: events,
            heat: heat,
            rules: rules,
          )
        : null,
  );
}

/// The floor [run] fights next (its foes, its fight settings): with its
/// shortcut taken (TowerRun.shortcut, floor events PR 2), the tougher
/// fight of towerShortcutFloor; on rules 4, hexed (towerHexFloor: a Hex
/// taken on the floor below, its foes stronger); on rules 12, behind the
/// Elite door (towerDoorEliteOf), the tougher fight of towerShortcutFloor
/// too. The app's fight (tower_fight_launcher.dart, TowerFloor.modifiersFor)
/// reads this.
TowerFloor towerFloorOf(TowerRun run, TowerData data) {
  // A descent fights its node (tower_descent.dart).
  // Its Hex too (#1757), for a descent begun with the December fixes.
  if (run.isDescent) {
    final node = descentFloorOf(run, data);
    // Rules 28's foes too, as the bot's descent meets them
    // (towerRareFloorOf).
    return towerEmptyFaceFloorOf(
        run, run.decFixes ? towerHexFloor(run, node) : node);
  }
  final floor = towerFloorsFor(
    run.seed,
    data.enemies,
    events: run.events,
    heat: run.heat,
    rules: run.rules,
    armour: run.armourMeter,
  )[run.floor - 1];
  final built = towerRareFloorOf(
    run,
    towerCallingBandFloorOf(
        run,
        towerDoorFloorOf(
          run,
          towerHexFloor(
            run,
            ((run.shortcut ?? false) &&
                        towerEventKindOf(run) == TowerEventKind.shortcut) ||
                    towerDoorEliteOf(run)
                ? towerShortcutFloor(floor)
                : floor,
          ),
        )),
  );
  // The calm first fight (tower_calm_first.dart): a plain fight.
  return run.calmFirst && run.floor == 1
      ? built.calmed()
      : towerEliteToldFloorOf(run, built);
}

/// [floor] of [run]'s Tower floor with its Elite settled before the fight
/// (rules 33, TowerRun.eliteTold): a lone random-draw foe with no forced
/// affix is an Elite on the same [eliteChance] the fight's opening drew,
/// now drawn from the floor's own stream (TowerStream.towerElite), so the
/// banner tells it (TowerFloor.elite) and the fight draws none
/// (TowerFloor.eliteTold). A floor already Elite (a shortcut, the Elite
/// door) stays one. [floor] as it is on a climb begun before rules 33, on a
/// descent, or on the calm first fight.
TowerFloor towerEliteToldFloorOf(TowerRun run, TowerFloor floor) {
  if (!run.eliteTold || run.isDescent || floor.calm) return floor;
  final elite = rollFightElite(
    enemies: [
      for (final id in floor.enemyIds) MapEntry(id, const <String, dynamic>{}),
    ],
    forceElite: floor.elite,
    forcedAffixes: floor.affixes.isNotEmpty,
    chance: eliteChance,
    random: towerRandom(run.seed, run.floor, TowerStream.towerElite),
  );
  // The user's (b): its coins and loot an Elite's, its XP an ordinary
  // floor's.
  return floor.withEliteTold(elite, xpUnpaid: true);
}

/// [run] after its fight of [TowerRun.floor]: lost, the run is over; won,
/// the hero levels (its new health added to what it has left,
/// [healthLeft]), the floor's spoils drop (v1.860) and its offer is dealt
/// (a boon, a clan's oath, or nothing), or, on the top floor, the run is
/// won. [potionsLeft] and [antidotesLeft] are what the fight left of what
/// it carried (the flask's potions are drunk first: what the bag held is
/// gone only past them); null, the bag as it was. [maxHealthBefore], when
/// given, is the hero's max health as the fight began (the bot has built
/// it: towerHeroOf replays the whole run). [rounds] is the rounds the fight
/// took (a rival's floor, tower_events.dart: won within towerRivalRounds,
/// the next floor is skipped); null, not counted (no skip). [recap] is
/// what the fight recorded of the blows the hero took (fight_recap.dart):
/// a fight lost leaves its killer ([TowerRun.killer], the death recap);
/// null, none is kept (as a fight left mid-way, [towerFightLost]).
///
/// A floor met again (floor events PR 1: at or below TowerRun.crest) pays
/// nothing: no level (the height counts it already), no spoils, no card,
/// no healing, and asks nothing: the climb goes on to the next floor. The last event's result is cleared (a rival's floor sets
/// its own).
TowerRun towerAfterFight(
  TowerRun run,
  TowerData data, {
  required bool won,
  required int healthLeft,
  int? potionsLeft,
  int? antidotesLeft,
  int? maxHealthBefore,
  int? rounds,
  FightRecap? recap,
  int? goblinUses,
  int? goblinParts,
  int goblinSpent = 0,
  bool? trollNight,
  int? voidkinDebt,
}) {
  if (run.status != TowerStatus.climbing) return run;
  // The goblin's hammer (rules 39): its uses carried to the next fight.
  if (goblinUses != null && goblinUses != run.goblinUses) {
    run = run.copyWith(goblinUses: goblinUses);
  }
  // The goblin's machine (rules 40): its parts carried to the next fight.
  if (goblinSpent > 0) {
    run = run.copyWith(coins: max(0, run.coins - goblinSpent));
  }
  if (goblinParts != null && goblinParts != run.goblinParts) {
    run = run.copyWith(goblinParts: goblinParts);
  }
  // The troll's sky (rules 39), carried to the next fight.
  if (trollNight != null && trollNight != run.trollNight) {
    run = run.copyWith(trollNight: trollNight);
  }
  // The voidkin's debt (rules 39), carried to the next fight.
  if (voidkinDebt != null && voidkinDebt != run.voidkinDebt) {
    run = run.copyWith(voidkinDebt: voidkinDebt);
  }
  if (!won) {
    final lost = towerFightLost(run);
    // A fight with no recap (one left mid-way reads the same) keeps none.
    return recap == null
        ? lost
        : lost.copyWith(
            killer: towerKillerOf(
              run,
              data,
              recap,
              potionsLeft: potionsLeft,
              maxHealth: maxHealthBefore,
            ),
          );
  }
  // The fight has ended: its marker goes (towerBeginFight), and its
  // restarts with it (towerResumeFight).
  if (run.fightBegun || run.fightRestarts > 0) {
    run = run.copyWith(fightBegun: false, fightRestarts: 0);
  }
  // The rival's end, read as the floor stood before this win: its own kills
  // never bring in a rival nobody announced (#1842).
  final rival = towerRivalResultOf(run, rounds);
  // Its foes slain, counted for a hunter's grudge (tower_grudges.dart).
  run = towerNoteSlain(run, towerFloorOf(run, data).enemyIds);
  // A floor skipped and fought after a fall was played: it leaves the list,
  // its win paid (#1838).
  final revisit = towerIsRevisit(run);
  if (run.skippedFloors.contains(run.floor)) {
    run =
        run.copyWith(skippedFloors: [...run.skippedFloors]..remove(run.floor));
  }
  // The store on the landing closes with the fight (floor events PR 4), a
  // stall's boon bought and not chosen given its first card.
  if (run.store != null) run = towerLeaveStore(run);
  final potions =
      potionsLeft == null ? run.potions : min(run.potions, max(0, potionsLeft));
  final antidotes = antidotesLeft == null
      ? run.antidotes
      : min(run.antidotes, max(0, antidotesLeft));
  if (run.floor >= towerTopOf(run)) {
    return run.copyWith(
      status: TowerStatus.won,
      health: max(1, healthLeft),
      potions: potions,
      antidotes: antidotes,
      clearLastEvent: true,
    );
  }
  final leveled = run.copyWith(
    status: TowerStatus.choosing,
    lastEvent: rival,
    clearLastEvent: rival == null,
  );
  if (revisit) {
    final hero = towerHeroOf(leveled, data);
    // Nothing to choose (the Player's playtest of 4 December: an empty
    // "Choose one reward" screen): the climb goes on to the next floor at
    // once, as taking nothing from the empty table did.
    return towerPick(
        leveled.copyWith(
          potions: potions,
          antidotes: antidotes,
          offer: const [],
          health: healthLeft.clamp(1, hero.maxHealth),
        ),
        data,
        null);
  }
  final before = maxHealthBefore ?? towerHeroOf(run, data).maxHealth;
  // Rules 2 (tower_levelup_loot.dart): the floor's XP, then its loot table
  // and its Level Ups, in place of the spoils chest and the boons.
  if (run.rules >= 2) {
    return towerAfterFightRules2(
      run,
      leveled,
      data,
      healthLeft: healthLeft,
      maxHealthBefore: before,
      potions: potions,
      antidotes: antidotes,
    );
  }
  // The hero with the floor's levels: built once, then given the spoils
  // (as towerHeroOf would replay them).
  final hero = towerHeroOf(leveled, data);
  final drop = towerSpoilsFor(
    seed: run.seed,
    // The floor's own spoils, a shortcut's too.
    floor: towerFloorsFor(
      run.seed,
      data.enemies,
      heat: run.heat,
    )[run.floor - 1],
    luck: hero.luck,
    ownedItemIds: hero.ownedItemIds,
    preferredScalingStat:
        (data.professions[run.professionId] as Map?)?['preferredScalingStat']
                ?.toString() ??
            '',
    items: data.items,
  );
  // The bag holds [towerBagCap] potions: what the chest gives past it is
  // drunk at once (v1.865).
  final looted =
      potions + drop.fold<int>(0, (n, id) => n + (towerSpoilsPotions[id] ?? 0));
  final drunk = max(0, looted - towerBagCapOf(run));
  // The floor's coins (brief 6): as the floor fought pays them (a
  // shortcut's Elite too).
  final coins = towerCoinsFor(towerFloorOf(run, data));
  final choosing = leveled.copyWith(
    coins: run.coins + coins,
    coinsEarned: run.coinsEarned + coins,
    spoils: {...run.spoils, run.floor: drop},
    potions: looted - drunk,
    antidotes: antidotes + drop.where((id) => id == towerSpoilsAntidote).length,
  );
  towerWearSpoils(hero, drop, data);
  final health = (healthLeft +
          hero.maxHealth -
          before +
          (hero.maxHealth * towerRecoveryShareOf(run.heat)).round() +
          (hero.maxHealth * towerSecondWindShareOf(run)).round() +
          drunk * potionHealAmount)
      .clamp(1, hero.maxHealth);
  hero.currentHealth = health;
  return choosing.copyWith(
    health: health,
    offer: towerRunOfferFor(
      choosing,
      data,
      run.floor,
      hero,
      // The first floor won always offers the clans (the user's call).
      clansDue: run.floor == 1 && run.clanIds.isEmpty,
    ),
  );
}

/// [run] with its floor's fight begun (saved at the fight's first round):
/// should the app close before the fight ends, the run loads as having lost
/// it ([towerFightLost]). [run] as it is when it is not climbing.
TowerRun towerBeginFight(TowerRun run) =>
    run.status != TowerStatus.climbing || run.fightBegun
        ? run
        : run.copyWith(fightBegun: true, fightOpen: false);

/// [run] left before its fight's first roll (the direct path's Back,
/// 2.10.522): the page closed, nothing spent, nothing begun: the run as it
/// was, its fight not open. [run] as it is once the fight has begun.
TowerRun towerLeaveFight(TowerRun run) =>
    run.fightBegun ? run : run.copyWith(fightOpen: false);

/// Whether a fight the app closed in starts again as it began (v2.10.436,
/// the user's pick on QA's #1742): on. Off, it counts as lost, as before.
const bool towerResumeFightLive = true;

/// Test hook: wins over [towerResumeFightLive].
@visibleForTesting
bool? towerResumeFightOverride;

bool get towerResumeFightOn => towerResumeFightOverride ?? towerResumeFightLive;

/// [run], loaded with its floor's fight begun and never finished (the app
/// closed mid-fight, [TowerRun.fightBegun]), back before that fight: its
/// screen to open again ([TowerRun.fightOpen]), the health, potions and
/// coins the run held as the fight began (they change only when it ends),
/// the same foes, and the same dice ([towerFightSeedOf]). [run] as it is
/// when it is not climbing or no fight was begun.
TowerRun towerResumeFight(TowerRun run) =>
    run.status != TowerStatus.climbing || !towerFightMayRestart(run)
        ? run
        : run.copyWith(
            fightBegun: false,
            fightOpen: true,
            fightRestarts: run.fightRestarts + 1);

/// The most times one fight starts again after the app closed during it
/// (the user's cap, approved with #1742): the next close counts as the
/// fight lost, as before v2.10.436.
const int towerFightRestartsMax = 2;

/// Whether [run]'s fight, begun and never finished, may start again: fewer
/// than [towerFightRestartsMax] restarts so far.
bool towerFightMayRestart(TowerRun run) =>
    run.fightBegun && run.fightRestarts < towerFightRestartsMax;

/// Whether [run], just set back by towerResumeFight, has used its last
/// restart: the next close counts as the fight lost (the warning's line).
bool towerFightLastRestart(TowerRun run) =>
    run.fightRestarts >= towerFightRestartsMax;

/// The seed of the dice the fight of [run]'s floor rolls: the same each time
/// that fight opens (a fight resumed after the app closed rolls the same
/// dice, so starting it again gains nothing).
///
/// A floor met again after a setback (at or under [TowerRun.crest]) rolls
/// afresh: the setbacks taken are in its seed, as the bot's fights draw
/// (towerBotFightDraw; #1858: the replayed floor rolled the very same dice).
int towerFightSeedOf(TowerRun run) =>
    (run.seed * 1000003 +
        run.floor * 7919 +
        (run.floor <= run.crest ? run.setbacks * 15485863 : 0) +
        104729) &
    0x7fffffff;

/// [run] having lost its floor's fight (towerAfterFight's defeat, and a
/// fight begun and never finished, [TowerRun.fightBegun]): over, dead, its
/// store closed. [run] as it is when it is not climbing.
TowerRun towerFightLost(TowerRun run) => run.status != TowerStatus.climbing
    ? run
    : run.copyWith(
        status: TowerStatus.dead,
        health: 0,
        clearStore: true,
        fightBegun: false,
      );

/// [run]'s standing with each clan of its pool (docs/simulation/
/// tower-clan-offers.md): replayed from the cards it took, floor by floor
/// (towerStandingFrom), 0 to [towerOathStep]. A run saved before the clans'
/// offers took no clan's card: 0 with every clan.
///
/// A climb dealing pouches (rules 7) gains [towerPouchOathPaceOn] of the
/// standing a Level Up card gives (Old friend's start gift in full).
///
/// [pace] and [cap] are the oath's way ([towerOathStandingOf]); the clans'
/// skills, gifts and dice read today's: 0 to [towerOathStep].
Map<String, int> towerStandingOf(TowerRun run, TowerData data,
    {double pace = 1.0, int cap = towerOathStep}) {
  final all = run.pouches
      ? towerStandingFrom(
          towerStandingCardsOf(run),
          data.clans,
          heat: run.heat,
          scale: towerPouchOathPaceOn * pace,
          fullFirst: run.friend.isNotEmpty ? 1 : 0,
          cap: cap,
        )
      : towerStandingFrom(
          towerStandingCardsOf(run),
          data.clans,
          heat: run.heat,
          scale: pace,
          cap: cap,
        );
  return {for (final c in run.clanPool) c: all[c] ?? 0};
}

/// Whether a climb begun now plays the oath at its own pace
/// ([TowerRun.clanOathPace], v2.10.447): on.
const bool towerClanOathPaceOn = true;

/// Whether a climb begun now plays the December review's rule fixes
/// ([TowerRun.decFixes]): on.
const bool towerDecFixesOn = true;

/// Whether a climb begun now ranks a ward up in block ([TowerRun.wardRanks],
/// #1842): on.
const bool towerWardRanksOn = true;

/// The oath's step on a [TowerRun.clanOathPace] climb.
const int towerOathStepFast = 4;

/// How much faster a gift counts towards the oath than towards the clans'
/// skills on a [TowerRun.clanOathPace] climb.
const double towerOathPaceFactor = 2.0;

/// The standing [run]'s oath is due at: [towerOathStepFast] on a
/// [TowerRun.clanOathPace] climb, else [towerOathStep].
int towerOathStepOf(TowerRun run) =>
    run.clanOathPace ? towerOathStepFast : towerOathStep;

/// [run]'s standing as the oath reads it (its progress towards an oath): on a
/// [TowerRun.clanOathPace] climb each gift counts [towerOathPaceFactor] times
/// ([towerStandingOf] at that pace, at most [towerOathStepFast]); else
/// [towerStandingOf].
Map<String, int> towerOathStandingOf(TowerRun run, TowerData data) =>
    run.clanOathPace
        ? towerStandingOf(run, data,
            pace: towerOathPaceFactor, cap: towerOathStepFast)
        : towerStandingOf(run, data);

/// The cards [run]'s standing is replayed from, in order: Old friend's
/// start (one gift of [TowerRun.friend], towerClanRipple), then the cards
/// taken floor by floor (a stall's boon is no clan's).
/// On rules 2 a floor's Level Up cards come after its own (an oath).
List<TowerReward> towerStandingCardsOf(TowerRun run) => [
      if (run.friend.isNotEmpty)
        TowerReward(TowerRewardKind.skill, clan: run.friend),
      for (final f in {
        ...run.taken.keys,
        ...run.levelUps.keys,
      }.toList()
        ..sort()) ...[
        if (run.taken[f] case final card?) card,
        for (final card in run.levelUps[f] ?? const <TowerReward?>[])
          if (card != null) card,
      ],
    ];

/// The clans of [run]'s pool whose oath is due: at [towerOathStep], while
/// no oath is sworn (one a run). Their oath is dealt on the next floor won
/// that is not a boon's, and on each after it until one is sworn.
List<String> towerOathDue(TowerRun run, TowerData data) {
  if (run.clanIds.isNotEmpty) return const [];
  final standing = towerOathStandingOf(run, data);
  final step = towerOathStepOf(run);
  return [
    for (final c in run.clanPool)
      if ((standing[c] ?? 0) >= step) c,
  ];
}

/// The level the hero stands at with [floorsCleared] floors won.
int towerLevelAfter(int floorsCleared) => floorsCleared <= 0
    ? 1
    : max(1, towerBudgetOf(min(floorsCleared, towerTop)).levelAfter);

/// The stat picks [run]'s hero has earned and not yet taken (v1.857, the
/// main game's level-up: [levelStatPicks] a level gained). Held by the run
/// itself: the picks earned by its level, less those it took.
int towerPendingPicks(TowerRun run) {
  // Rules 2 has no stat picks: its Level Up is a card table.
  if (run.isOver || run.rules >= 2) return 0;
  final earned = (towerLevelAfter(run.heightCleared) - 1) * levelStatPicks;
  return max(0, earned - run.statPicks.length);
}

/// The stat pick on the table for [run]: the three offers of its next
/// pending pick (the main game's draw, towerStatPickDraw), or none.
/// [hero], when given, is [run]'s hero already built (towerHeroOf).
List<StatPickOffer> towerStatPickOffer(
  TowerRun run,
  TowerData data, {
  SimCharacter? hero,
}) {
  if (towerPendingPicks(run) <= 0) return const [];
  return towerStatPickDraw(
    hero ?? towerHeroOf(run, data),
    run.seed,
    run.statPicks.length,
    data,
  );
}

/// [run] with offer [index] of its stat pick on the table taken; [run] as
/// it is when no pick waits or there is no such offer. [offer], when given,
/// is [run]'s pick on the table already drawn (towerStatPickOffer).
TowerRun towerTakeStatPick(
  TowerRun run,
  TowerData data,
  int index, {
  List<StatPickOffer>? offer,
}) {
  offer ??= towerStatPickOffer(run, data);
  if (index < 0 || index >= offer.length) return run;
  return run.copyWith(statPicks: [...run.statPicks, index]);
}

/// [run] after its cards: card [index] taken, or none (null) refused for a
/// mark (an empty offer refuses nothing: the floor gave its spoils only);
/// then on to the next floor. The floor's level-up picks come first
/// (the screen opens the Level Up before the cards); a pick still waiting
/// here is given its first offer, the calling, so the climb never stalls.
/// [hero], when given, is [run]'s hero already built (towerHeroOf); it is
/// given the card. Then the floor's event (floor events PR 1 and 2,
/// towerAfterEvent): a setback's test rolled, a rival's or a shortcut's
/// skip landed (a shortcut's landing card dealt: the run chooses again, on
/// the floor below the landing); a skip's level-up picks wait on the
/// landing. Last, a store on the landing opens (floor events PR 4,
/// towerOpenStore). With the event modal on (towerEventModalOn), a
/// setback's floor stops before its test: the run stays on the floor,
/// TowerRun.checkPending, until towerResolveCheck (or a towerPick on it). [stat] is the stat a rules-4 stat-pick card raises
/// (towerPickRules2).
TowerRun towerPick(
  TowerRun run,
  TowerData data,
  int? index, {
  SimCharacter? hero,
  String? stat,
}) {
  if (run.status != TowerStatus.choosing) return run;
  // The gear choice waits (towerEquip, towerDiscard): no other pick.
  if (run.pendingGear != null) return run;
  // The pouch step (rules 7): a pouch is opened first (towerOpenPouch).
  if (run.atPouchStep) return run;
  // The setback's check waiting (the event modal, TowerRun.checkPending):
  // no card is on the table; moving on rolls it, as towerResolveCheck.
  if (run.checkPending) return towerResolveCheck(run, data);
  // Rules 2: the loot table, then the Level Ups, then on.
  if (run.rules >= 2) {
    return towerPickRules2(run, data, index, hero: hero, stat: stat);
  }
  for (var guard = 0; towerPendingPicks(run) > 0 && guard < 64; guard++) {
    final taken = towerTakeStatPick(run, data, 0);
    if (identical(taken, run)) break;
    run = taken;
    hero = null;
  }
  if (index == null || index < 0 || index >= run.offer.length) {
    return towerOpenStore(
      run,
      towerAfterEvent(
        run,
        run.copyWith(
          status: TowerStatus.climbing,
          floor: run.floor + 1,
          refused:
              run.offer.isEmpty ? run.refused : {...run.refused, run.floor},
          coins: run.coins + towerRefusalCoinsOf(run),
          coinsEarned: run.coinsEarned + towerRefusalCoinsOf(run),
          offer: const [],
          clearShortcut: true,
          clearParley: true,
        ),
        data,
      ),
      data: data,
    );
  }
  final card = run.offer[index];
  hero ??= towerHeroOf(run, data);
  towerApplyReward(hero, card, data, bag: run.dieChoice != null);
  return towerOpenStore(
    run,
    towerAfterEvent(
      run,
      run.copyWith(
        status: TowerStatus.climbing,
        floor: run.floor + 1,
        health: hero.currentHealth.clamp(1, hero.maxHealth),
        taken: {...run.taken, run.floor: card},
        offer: const [],
        clearShortcut: true,
        clearParley: true,
      ),
      data,
    ),
    data: data,
  );
}

/// The first rule set a climb may still be played under: a climb saved
/// under rules 1 and still going is closed as it loads (towerRetireOldRules,
/// the user's answer 3a of 5 December 2026). New climbs start at
/// towerRulesLive.
const int towerRulesPlayable = 2;

/// Whether a climb begun under rules 1 is closed as it loads (the app:
/// always). The test suite keeps it off (test/flutter_test_config.dart):
/// its fixtures still start climbs on rules 1 until each owner moves them
/// (the list in PR #1419); test/tower_old_rules_test.dart turns it on.
@visibleForTesting
bool towerRetireOldRulesOn = true;

/// [run] as it loads: a climb begun under rules 1 and still going ends here,
/// as a retreat (towerAbandon: its record, marks and mastery kept); null
/// when [run] plays on as it is.
TowerRun? towerRetireOldRules(TowerRun run) =>
    !towerRetireOldRulesOn || run.isOver || run.rules >= towerRulesPlayable
        ? null
        : towerAbandon(run);

/// [run] left by the player: over, its marks earned.
/// Left at a table, the floor just won stays cleared ([TowerRun.leftAtTable],
/// #1423).
TowerRun towerAbandon(TowerRun run) => run.isOver
    ? run
    : run.copyWith(
        status: TowerStatus.abandoned,
        leftAtTable: run.status == TowerStatus.choosing ? true : null);

/// The run's leading clan (v2.6.0, the ink accent's colour, UX's): the
/// sworn clan once sworn; before, the clan with the highest run standing if
/// it is [_towerLeadingClanMinStanding] or more and strictly ahead of every
/// other; else null.
String? towerLeadingClan(TowerRun run, TowerData data) {
  if (run.mainClanId.isNotEmpty) return run.mainClanId;
  String? best;
  var top = -1;
  var tied = false;
  for (final MapEntry(:key, :value) in towerStandingOf(run, data).entries) {
    if (value > top) {
      top = value;
      best = key;
      tied = false;
    } else if (value == top) {
      tied = true;
    }
  }
  return best == null || tied || top < _towerLeadingClanMinStanding
      ? null
      : best;
}

/// The least run standing a clan needs to lead: two gifts taken.
const int _towerLeadingClanMinStanding = 4;

/// [run]'s floor is a rules-5 early floor (towerEarlyFloorOf: floors 1 to
/// [towerEarlyFloors]): its fight is the forced ambush, the foes striking
/// first. The floor screen's "Ambush: foes strike first" tag reads it.
/// Not the calm first fight's floor 1 (the floor screen's banner and tag
/// showed an ambush there; the user's hand test, v2.10.335), and none from
/// rules 22 (towerForcedAmbushOf), nor in a gated Green Descent, whose first
/// depths are quiet as those rules have them (TowerFloor.quietEarly, #1829).
bool towerAmbushFloor(TowerRun run) =>
    towerForcedAmbushOf(
        run.descentGate ? towerQuietEarlyRules : run.rules, run.floor) &&
    !(run.calmFirst && run.floor == 1);

/// The coins refusing [run]'s table pays at once: [towerCoinsPerRefusal] on
/// a climb that pays refusals in coins (TowerRun.refusalCoins) with a table
/// to refuse; none otherwise (a climb saved before earns its mark instead).
int towerRefusalCoinsOf(TowerRun run) =>
    run.refusalCoins && run.offer.isNotEmpty ? towerCoinsPerRefusal : 0;

/// Whether [run] plays the callings' cores (the Carver's Fury, the Inker's
/// Edge, the Kindler's Fire, the Tracker's Aim, the Bastion): a climb from
/// rules 22 (towerCarverRules), a Green Descent begun with its gate
/// ([TowerRun.descentGate], v2.10.452).
bool towerCoresOf(TowerRun run) =>
    run.rules >= towerCarverRules || run.descentGate;

/// Whether [run]'s hero's core sleeps (the user's option A of 24 December
/// 2026, v2.10.470): in a Green Descent begun with its gate the Inker's Edge
/// and the Tracker's Aim are off (they alone lifted the descent ten points
/// with every unlock); the Carver's Fury, the Kindler's Fire, the Drawer's
/// and the Bastion stay. False on a climb and on a descent begun before.
bool towerCoreSleepsOf(TowerRun run) =>
    run.isDescent &&
    run.descentGate &&
    (run.professionId == inkerCallingId ||
        run.professionId == trackerCallingId);

/// Whether [run]'s hero plays its calling's core: [towerCoresOf], unless it
/// sleeps ([towerCoreSleepsOf]).
bool towerCoreAwakeOf(TowerRun run) =>
    towerCoresOf(run) && !towerCoreSleepsOf(run);

/// The kind of [run]'s floor [floor] for its rewards (marks, mastery,
/// favour, the end tally, Second wind, Early word): a descent on rules 32
/// (TowerRun.descentUpdate) pays at its own guardians, the wardens of
/// depths 6 and 18 and the bosses of 12 and 24 (#1810); every other run
/// reads the Tower's floors (towerBudgetOf). A card's better rarity stays on
/// the Tower's floors: in a descent, the depth before each guardian.
TowerFloorKind towerRewardKindOf(TowerRun run, int floor) {
  if (!run.descentUpdate) return towerBudgetOf(floor).kind;
  return switch (floor) {
    6 || 18 => TowerFloorKind.warden,
    12 || 24 => TowerFloorKind.boss,
    _ => TowerFloorKind.fight,
  };
}
