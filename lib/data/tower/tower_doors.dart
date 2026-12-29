// The Tower's doors (rules 12, docs/proposals/tower-doors.md; the user's
// design of 1 December 2026, docs/proposals/tower-round-core.md R3): six
// forks, on the landing after floors [towerForkFloors], each three doors of
// different kinds, one always an Event (one of today's floor events chosen
// in advance: a skill test, a parley, a rival or a shortcut, named on the
// door), the two others drawn from a Market (today's merchant or bargain,
// opened on this landing), a Rest (health back) and an Elite (the next
// floor's foes as a shortcut's, for a better chest, coins and its XP).
//
// A door sits between two floors and never replaces a fight. On a door
// climb the random floor-event draw and the landing store are off on the
// fork floors and the floors after them: the only choice there is the door,
// and on the next floor what its door holds. The doors are drawn on their
// own indices of the board stream ([towerDoorDraw]), so no other draw moves.
// Behind [towerDoorsLive] (off), saved per climb (TowerRun.doorsOn): a climb
// without them plays as rules 11.
//
// UX: [towerDoorPending] says the door step is up (the run on the fork's
// landing, before the fight), [towerDoorViewOf] what to show,
// [towerTakeDoor] the choice. Maps: [towerForkFloors].

import 'tower_clan_rank.dart' show towerClanParleyEdgeOf;
import 'tower_bargains.dart' show towerDrawBargain;

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../ability_check.dart' show checkChance;
import '../sim_combat.dart' show SimCharacter;
import 'tower_descent.dart' show towerFloorEmptiedOf;
import 'tower_events.dart';
import 'tower_fresh.dart';
import 'tower_floors.dart';
import 'tower_hero.dart';
import 'tower_rare_cards.dart' show towerHexbornTiersOf;
import 'tower_rules4.dart' show towerHexedOf;
import 'tower_memory.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

// ---------------------------------------------------------------------------
// The switch and the numbers.

/// The first rules that may play the doors.
const int towerDoorRules = 12;

/// The doors in the app: on for new climbs (UX's door screen, Maps' fork
/// markers, Narrative's door names and Art's icons are in; the user's go,
/// docs/proposals/tower-doors.md).
const bool towerDoorsLive = true;

/// Tests and the simulator only: in place of [towerDoorsLive]; null, as it
/// says.
@visibleForTesting
bool? towerDoorsOverride;

/// Whether a climb beginning now on rules 12 plays the doors.
bool get towerDoorsOn => towerDoorsOverride ?? towerDoorsLive;

/// The floors after which a fork stands, on the landing above each (the
/// same every climb and at every Heat): never a warden's or a boss's
/// landing, nor those after floors 10 and 20 (their merchant), nor floor
/// 19's (rules 11's merchant before the floor-20 boss). Maps draws a marker
/// between floor N and N + 1 for each.
const List<int> towerForkFloors = [3, 7, 12, 17, 22, 27];

/// The fork whose landing is [floor] (the floor fought after the door:
/// 4, 8, 13, 18, 23, 28), as its index in [towerForkFloors]; null on
/// another floor.
int? towerForkAt(int floor) {
  final k = towerForkFloors.indexOf(floor - 1);
  return k < 0 ? null : k;
}

/// [floor] is a fork floor or the floor after one: on a door climb it
/// draws no random floor event and opens no landing store of its own.
bool towerForkQuiet(int floor) =>
    towerForkFloors.contains(floor) || towerForkFloors.contains(floor - 1);

/// Rest: the share of max health a Rest door heals, and at Ash
/// (towerHeatMax) [towerDoorRestShareAsh].
const double towerDoorRestShare = .30;
const double towerDoorRestShareAsh = .15;

/// The share a Rest door heals at [heat].
double towerDoorRestShareOf(int heat) => towerHeatHas(heat, towerHeatMax)
    ? towerDoorRestShareAsh
    : towerDoorRestShare;

/// Elite: the chest tiers its floor's loot is raised and the coins it pays
/// more (on top of the Elite's own: its XP, 3 for 2, and its band's coin).
const int towerDoorEliteTiers = 1;
const int towerDoorEliteCoins = 2;

/// A skill test taken through a door and passed: the next floor's loot
/// this many chest tiers up.
const int towerDoorTestTiers = 1;

/// The doors' draws on the board stream: fork k's doors at this index plus
/// k, the numbers of its event and its market at this index plus
/// [_towerDoorNumbersDraw] plus k (after the floor events' 1 to 30 and the
/// peaceful draw's 3000s).
const int towerDoorDraw = 4000;
const int _towerDoorNumbersDraw = 100;

/// A door climb's foes, for a calling, on every floor (on top of rules 11's
/// towerR11ProfessionScale): the doors lifted the warrior's top and cut the
/// cleric's by about two points each (every unlock, Heat 0, the same seeds
/// 1 to 4000), the spread 2.3 to 4.8 points; with these, rules 11's scale
/// read as cleric 1.022, ranger 1.022, rogue 1.045, warrior 1.054, the
/// spread 2.7 (docs/proposals/tower-doors.md, variant S2).
const Map<String, double> towerDoorCallingScale = {
  'cleric': 1.022 / 1.035,
  'ranger': 1.022 / 1.018,
  'rogue': 1.045 / 1.042,
  'warrior': 1.054 / 1.045,
};

/// [floor] as [run] fights it: on a door climb its foes times the calling's
/// [towerDoorCallingScale] (towerFloorOf, the bot's fight).
TowerFloor towerDoorFloorOf(TowerRun run, TowerFloor floor) {
  final scale = run.doorsOn ? towerDoorCallingScale[run.professionId] : null;
  return scale == null ? floor : floor.scaledBy(scale);
}

/// Rules 12: a calling's foes by the floor's band, (the last floor of the
/// early band, its scale, the scale from the floor after), on top of the
/// rest. The ranger died before floor 10 in 14.1% of climbs (the others 7.7
/// to 9.2%), nearly all on floors 8 and 9; with these, 9.1% at Heat 0 and
/// 10.8% (16.9) at Heat 3, its top 15.85 -> 16.65 and 8.03 -> 7.25, the
/// same on the two Heats together (the user's go of 2 December 2026,
/// docs/proposals/tower-doors.md). A climb begun on rules 11 keeps its
/// numbers.
const Map<String, (int, double, double)> towerCallingBandScale = {
  'ranger': (9, .93, 1.01),
};

/// The first rules of the late walls ([towerLateWallScale]).
const int towerLateWallRules = 14;

/// Rules 14, the late walls (the user's go of 3 December 2026, option a,
/// all four; docs/proposals/core-deep-review.md): the floor that kills a
/// calling most in its late band, its wall, is eased (its foes times the
/// wall's scale) and the floors before it, from `from` to the wall's floor
/// minus one, made harder by `before`, so the climb's top stays about
/// where it was and the deaths spread out. (wall floor, wall scale, from,
/// before). A climb begun on rules 13 or before keeps its numbers.
const Map<String, (int, double, int, double)> towerLateWallScale = {
  'warrior': (30, .93, 21, 1.04),
  'mage': (30, .93, 21, 1.02),
  'rogue': (20, .93, 11, 1.04),
  'ranger': (20, .93, 11, 1.02),
};

/// The late wall's scale of [run]'s calling on the floor [run] stands on
/// ([towerLateWallScale]; 1, none).
double towerLateWallScaleOf(TowerRun run) {
  if (run.rules < towerLateWallRules) return 1.0;
  final wall = towerLateWallScale[run.professionId];
  if (wall == null) return 1.0;
  final (floor, wallScale, from, before) = wall;
  if (run.floor == floor) return wallScale;
  if (run.floor >= from && run.floor < floor) return before;
  return 1.0;
}

/// [floor] as [run] fights it: on rules 12 or more, the calling's
/// [towerCallingBandScale] for the floor [run] stands on, and on rules 14
/// its late wall's ([towerLateWallScaleOf]) (towerFloorOf, the bot's
/// fight).
TowerFloor towerCallingBandFloorOf(TowerRun run, TowerFloor floor) {
  final band = run.rules >= towerDoorRules
      ? towerCallingBandScale[run.professionId]
      : null;
  var scale = towerLateWallScaleOf(run);
  if (band != null) {
    final (last, early, late) = band;
    scale *= run.floor <= last ? early : late;
  }
  return scale == 1.0 ? floor : floor.scaledBy(scale);
}

// ---------------------------------------------------------------------------
// The doors.

/// What a door is.
enum TowerDoorKind {
  /// One of today's floor events, chosen in advance (its id names it).
  event,

  /// Today's landing store, opened on this landing (merchant or bargain).
  market,

  /// Health back: [towerDoorRestShareOf] of the max health.
  rest,

  /// The next floor fought as a shortcut's (towerShortcutFloor), for
  /// [towerDoorEliteTiers] chest tier and [towerDoorEliteCoins] coins more.
  elite,

  /// Fresher doors (tower_fresh.dart): [towerShrineHealShare] of the max
  /// health back, and a Hex on the floor fought next lifted.
  shrine,

  /// Fresher doors: [towerCacheCoins] coins.
  cache,
}

/// The door ids (TowerRun.doors, doorOffer), with their kind: an Event's
/// id names its event, a Market's its store.
const Map<String, TowerDoorKind> towerDoorIds = {
  'test': TowerDoorKind.event,
  'parley': TowerDoorKind.event,
  'rival': TowerDoorKind.event,
  'shortcut': TowerDoorKind.event,
  'merchant': TowerDoorKind.market,
  'bargain': TowerDoorKind.market,
  'rest': TowerDoorKind.rest,
  'elite': TowerDoorKind.elite,
  'shrine': TowerDoorKind.shrine,
  'cache': TowerDoorKind.cache,
};

/// What TowerRun.doors holds for a fork the climb went past without
/// standing on its landing (a skip landing above it).
const String towerDoorSkipped = 'skipped';

/// The kind of door [id]: an id this version does not know reads as a rest
/// (whose heal was given when it was taken).
TowerDoorKind towerDoorKindOf(String id) =>
    towerDoorIds[id] ?? TowerDoorKind.rest;

/// The event behind an Event door [id] (null for another door).
TowerEventKind? towerDoorEventOf(String id) => switch (id) {
      'test' => TowerEventKind.test,
      'parley' => TowerEventKind.parley,
      'rival' => TowerEventKind.rival,
      'shortcut' => TowerEventKind.shortcut,
      _ => null,
    };

/// The store behind a Market door [id] (null for another door).
TowerEventKind? towerDoorStoreOf(String id) => switch (id) {
      'merchant' => TowerEventKind.merchant,
      'bargain' => TowerEventKind.bargain,
      _ => null,
    };

/// A rival or a shortcut fits on a fork's landing [floor]: the floor it
/// skips is ordinary (it lands at most on the next gate, never past it).
/// Not on floor 4 (the warden of 5 above it).
bool _skipFits(int floor) =>
    floor + 1 < towerTop &&
    towerBudgetOf(floor + 1).kind == TowerFloorKind.fight;

/// The first fork that may deal the Elite door: the Stairs' forks (after
/// floors 3 and 7) deal Market and Rest. An Elite door after floor 7 made
/// floor 8 a wall (its deaths 3.2% -> 7.5% of climbs at Heat 0, QA's #1317);
/// without it 3.8%, the Stairs' deaths 10.4% (12.0 live), the mean floor
/// 21.2 (20.9). The user's choice of 2 December 2026, option A.
const int towerDoorFirstEliteFork = 2;

/// The three doors of fork [k] in the climb of [seed], in the order shown,
/// as the seed draws them: two of Market, Rest and Elite (the one left out
/// drawn; the Elite before [towerDoorFirstEliteFork]), the Event's event (a skill test while [testOpen], a parley, and
/// a rival or a shortcut where a skip fits: _skipFits), the Market's store
/// (merchant or bargain in today's landing shares, towerMerchantShare to
/// towerBargainShare), and the Event's place among the three. Rules 36
/// (tower_memory.dart): with the run's [memory] weighing them, the door left
/// out is drawn by its weight on a stream of its own (the seed's draws still
/// taken, so the event, the slot and the fresher doors stay) and the
/// Market's store by the merchant's and the bargain's weights; today's
/// draws when it weighs none of them. The Event's event is the floor
/// events', left as it is.
List<String> towerDoorDrawOf(
  int seed,
  int k, {
  bool testOpen = true,
  bool fresh = false,
  bool fullHealth = false,
  Map<String, double> memory = const {},
}) {
  final random = towerRandom(seed, towerDoorDraw + k, TowerStream.board);
  final weighed = Random(seed * 92821 + k * 68917 + 36);
  var drawn = random.nextInt(3);
  const doorIds = ['door:market', 'door:rest', 'door:elite'];
  if (towerMemoryMoves(memory, doorIds)) {
    // The door met least stays in: each left out by its weight's inverse.
    final inverse = [
      for (final id in doorIds) 1 / towerMemoryWeightOf(memory, id),
    ];
    var u = weighed.nextDouble() * inverse.fold<double>(0, (a, b) => a + b);
    drawn = 2;
    for (var i = 0; i < 3; i++) {
      u -= inverse[i];
      if (u < 0) {
        drawn = i;
        break;
      }
    }
  }
  final left = k < towerDoorFirstEliteFork ? 2 : drawn;
  final events = [
    if (testOpen) 'test',
    'parley',
    if (_skipFits(towerForkFloors[k] + 1)) ...['rival', 'shortcut'],
  ];
  final event = events[random.nextInt(events.length)];
  var merchantShare = towerMerchantShare;
  var bargainShare = towerBargainShare;
  if (towerMemoryMoves(memory, const ['trader', 'stranger', 'bargain'])) {
    (merchantShare, bargainShare) = towerMemoryStoreShares(
      memory,
      towerMerchantShare,
      towerBargainShare,
    );
  }
  final store =
      random.nextDouble() < merchantShare / (merchantShare + bargainShare)
          ? 'merchant'
          : 'bargain';
  final slot = random.nextInt(3);
  var others = [
    for (final (i, id) in [store, 'rest', 'elite'].indexed)
      if (i != left) id,
  ];
  // Fresher doors (tower_fresh.dart), drawn after the above so the event,
  // the store and the slot stay the same: the early forks from every kind
  // but the Elite (the store kept, as the sweep showed an early fork without
  // it costs lives; the Rest half the time for a hurt hero, else the Shrine
  // or the Cache), and no Rest at full health.
  if (fresh) {
    if (k < towerDoorFirstEliteFork) {
      final roll = random.nextInt(4);
      others = [
        store,
        !fullHealth && roll < 2 ? 'rest' : (roll.isEven ? 'shrine' : 'cache'),
      ];
    } else if (fullHealth && others.contains('rest')) {
      final swap = random.nextBool() ? 'shrine' : 'cache';
      others = [for (final id in others) id == 'rest' ? swap : id];
    }
  }
  return [...others]..insert(slot, event);
}

/// The numbers of fork [k]'s event and market in the climb of [seed]: a
/// skill test's fall and a shortcut's skip (1 to towerSetbackMaxFall), the
/// d20 of a test or a parley, the parley's guardian's clan and the
/// merchant's clan.
({int fall, int roll, String clanId, String merchantClan}) towerDoorNumbersOf(
  int seed,
  int k,
) {
  final random = towerRandom(
    seed,
    towerDoorDraw + _towerDoorNumbersDraw + k,
    TowerStream.board,
  );
  final fall = 1 + random.nextInt(towerSetbackMaxFall);
  final roll = random.nextInt(20) + 1;
  final clanId = towerClans[random.nextInt(towerClans.length)];
  final merchantClan = towerClans[random.nextInt(towerClans.length)];
  return (fall: fall, roll: roll, clanId: clanId, merchantClan: merchantClan);
}

/// The fork whose door step [run] stands at: a door climb (TowerRun.doorsOn)
/// climbing on a fork's landing it reaches for the first time (above
/// TowerRun.crest), its fight not begun, that fork's door not taken yet.
/// Null otherwise.
int? towerDoorPendingFork(TowerRun run) {
  if (!run.doorsOn ||
      run.status != TowerStatus.climbing ||
      run.fightBegun ||
      run.floor <= run.crest) {
    return null;
  }
  final k = towerForkAt(run.floor);
  if (k == null || run.doors.length > k) return null;
  return k;
}

/// The door step is up on [run] (towerDoorPendingFork): the screen shows
/// the doors (towerDoorViewOf) before the floor's fight and anything else.
bool towerDoorPending(TowerRun run) => towerDoorPendingFork(run) != null;

/// The three doors on [run]'s landing (TowerRun.doorOffer once dealt, else
/// drawn now: towerDoorDrawOf, the skill test only while a setback is
/// left); none when no door step is up.
List<String> towerDoorOfferOf(TowerRun run, {bool fullHealth = false}) {
  final k = towerDoorPendingFork(run);
  if (k == null) return const [];
  return run.doorOffer ??
      towerDoorDrawOf(
        run.seed,
        k,
        memory: run.memory,
        testOpen: run.setbacks < towerSetbacksPerRun,
        fresh: run.freshDoors,
        fullHealth: fullHealth,
      );
}

/// [run] with its door step's three doors dealt (TowerRun.doorOffer, saved
/// while the player chooses); [run] as it is when no door step is up or
/// they are dealt already. Every move that lands a run on a floor ends here
/// (towerOpenStore, a parley passed).
TowerRun towerDealDoors(TowerRun run, {TowerData? data}) {
  if (run.doorOffer != null || !towerDoorPending(run)) return run;
  // Fresher doors: no Rest for a hero at full health (read when [data] is
  // given: every move of the app and the bot gives it).
  final full = run.freshDoors &&
      data != null &&
      run.health >= towerHeroOf(run, data).maxHealth;
  return run.copyWith(doorOffer: towerDoorOfferOf(run, fullHealth: full));
}

/// [run] through door [index] of its door step: the door saved
/// (TowerRun.doors, the forks it went past as towerDoorSkipped), the offer
/// cleared. A Market opens its store on this landing (TowerRun.store, the
/// fork's floor); a Rest heals [towerDoorRestShareOf] of the max health; an
/// Event's event and an Elite play on this floor's fight. [run] as it is
/// when no door step is up or there is no such door. [hero], when given, is
/// [run]'s hero already built (towerHeroOf).
TowerRun towerTakeDoor(
  TowerRun run,
  TowerData data,
  int index, {
  SimCharacter? hero,
}) {
  final k = towerDoorPendingFork(run);
  if (k == null) return run;
  final offer = towerDoorOfferOf(run);
  if (index < 0 || index >= offer.length) return run;
  final id = offer[index];
  // Rules 36: the doors shown, noted as seen (TowerRun.seen).
  final seen = run.memoryRule
      ? {
          ...run.seen,
          for (final d in offer)
            if (_memoryDoorIdOf(d) case final m?) m,
        }
      : run.seen;
  final taken = run.copyWith(
    seen: seen,
    doors: [
      ...run.doors,
      for (var i = run.doors.length; i < k; i++) towerDoorSkipped,
      id,
    ],
    clearDoorOffer: true,
  );
  switch (towerDoorKindOf(id)) {
    case TowerDoorKind.market:
      final opened = towerNoteStoreSeen(
        taken.copyWith(store: towerForkFloors[k]),
      );
      // Fresher Bargains: the character drawn as the store opens, never the
      // Ember Sister beside a Shrine (Narrative's guard).
      return id == 'bargain'
          ? towerDrawBargain(
              opened,
              data,
              towerForkFloors[k],
              shrineOnFork: offer.contains('shrine'),
            )
          : opened;
    case TowerDoorKind.rest:
      final built = hero ?? towerHeroOf(run, data);
      return taken.copyWith(
        health: min(
          built.maxHealth,
          run.health + towerDoorRestHealOf(built, run.heat),
        ),
      );
    case TowerDoorKind.event:
    case TowerDoorKind.elite:
      return taken;
    // Fresher doors (tower_fresh.dart): the Shrine heals (its Hex lift is
    // read by towerHexedOf, the door taken), the Cache pays.
    case TowerDoorKind.shrine:
      final built = hero ?? towerHeroOf(run, data);
      return taken.copyWith(
        health: min(built.maxHealth, run.health + towerShrineHealOf(built)),
      );
    case TowerDoorKind.cache:
      final coins = towerCacheCoinsOf(towerForkFloors[k]);
      return taken.copyWith(
        coins: run.coins + coins,
        coinsEarned: run.coinsEarned + coins,
      );
  }
}

/// The health a Shrine door heals [hero] (fresher doors).
int towerShrineHealOf(SimCharacter hero) =>
    (hero.maxHealth * towerShrineHealShare).round();

/// The coins a Cache door pays on the fork of [floor] (fresher doors).
int towerCacheCoinsOf(int floor) => towerCacheCoins[towerBandOf(floor)];

/// The health a Rest door heals [hero] at [heat].
int towerDoorRestHealOf(SimCharacter hero, int heat) =>
    (hero.maxHealth * towerDoorRestShareOf(heat)).round();

/// The door [run] took at the fork whose landing is [floor]; null when the
/// climb plays no doors, [floor] is no fork's landing or its door is not
/// taken.
String? towerDoorTakenAt(TowerRun run, int floor) {
  if (!run.doorsOn) return null;
  final k = towerForkAt(floor);
  if (k == null || k >= run.doors.length) return null;
  return run.doors[k];
}

/// The event an Event door set on [run]'s floor (its fork's landing, met for
/// the first time); null otherwise. tower_events.dart plays it as that
/// floor's event.
TowerEventKind? towerDoorEventOn(TowerRun run) {
  if (run.floor <= run.crest) return null;
  final id = towerDoorTakenAt(run, run.floor);
  return id == null ? null : towerDoorEventOf(id);
}

/// Whether the event or the store [kind] on [run]'s landing is the door the
/// player has just chosen there: no surprise to announce.
bool towerDoorChose(TowerRun run, TowerEventKind kind) =>
    run.floor > run.crest && towerDoorTakenAt(run, run.floor) == kind.name;

/// [run]'s floor is fought behind an Elite door: its fork's landing, met
/// for the first time, its door the Elite (towerFloorOf: the foes as a
/// shortcut's).
bool towerDoorEliteOf(TowerRun run) =>
    run.floor > run.crest &&
    towerDoorTakenAt(run, run.floor) == 'elite' &&
    !run.isOver;

/// The chest tiers [run]'s loot table is raised by its doors: those its own
/// floor earns ([towerDoorTiersEarnedOf]) and those earned on the floors won
/// since the previous loot floor (TowerRun.doorTiers, the December review:
/// an Elite floor or a passed test with no loot table of its own paid
/// nothing).
int towerDoorTiersOf(TowerRun run) {
  var tiers = towerDoorTiersEarnedOf(run);
  for (final MapEntry(key: floor, value: t) in run.doorTiers.entries) {
    if (floor >= run.floor) continue;
    var since = true;
    for (var f = floor; f < run.floor; f++) {
      if (_dealsLoot(run, f)) {
        since = false;
        break;
      }
    }
    if (since) tiers += t;
  }
  return tiers;
}

/// Whether [floor] of [run] deals its loot table: not one a high Heat empties
/// (towerHeatEmptyFloorsOf), nor one jumped over.
bool _dealsLoot(TowerRun run, int floor) =>
    towerLootFloorOf(run.rules, floor) &&
    !towerFloorEmptiedOf(run, floor) &&
    !run.skippedFloors.contains(floor);

/// [run] with the door tiers its floor earns kept for the next loot table
/// (TowerRun.doorTiers), a hexed floor's too with Hexborn (#1802), when its
/// floor deals none; [run] as it is
/// otherwise.
TowerRun towerKeepDoorTiers(TowerRun run) {
  final t = towerDoorTiersEarnedOf(run) + towerHexbornTiersOf(run);
  if (t <= 0 || _dealsLoot(run, run.floor)) return run;
  return run.copyWith(doorTiers: {...run.doorTiers, run.floor: t});
}

/// The chest tiers the doors raise [run]'s floor won by:
/// the Elite door's floor [towerDoorEliteTiers]; the floor after a skill
/// test taken through a door and passed [towerDoorTestTiers] (passed: the
/// climb went on from the test's floor, so it never stood above it).
int towerDoorTiersEarnedOf(TowerRun run) {
  if (!run.doorsOn) return 0;
  if (towerDoorEliteOf(run)) return towerDoorEliteTiers;
  if (run.floor - 1 > run.crest &&
      towerDoorTakenAt(run, run.floor - 1) == 'test') {
    return towerDoorTestTiers;
  }
  return 0;
}

/// The coins the doors add to [run]'s floor won: [towerDoorEliteCoins]
/// behind an Elite door.
int towerDoorCoinsOf(TowerRun run) =>
    towerDoorEliteOf(run) ? towerDoorEliteCoins : 0;

// ---------------------------------------------------------------------------
// What the door screen shows.

/// One door of a fork (TowerDoorView.doors).
class TowerDoorOption {
  const TowerDoorOption({
    required this.id,
    required this.kind,
    this.event,
    this.store,
    this.heal,
    this.liftsHex = false,
    this.foeIds,
    this.elite,
    this.elitePack,
    this.tiers,
    this.coins,
    this.ability,
    this.dc,
    this.chance,
    this.clanId,
    this.landsOn,
    this.skip,
    this.fallTo,
    this.setbacksLeft,
  });

  /// The door's id (towerDoorIds: the event's or the store's name for an
  /// Event or a Market; 'rest'; 'elite') and its kind.
  final String id;
  final TowerDoorKind kind;

  /// An Event: the event it holds; a Market: its store (merchant or
  /// bargain).
  final TowerEventKind? event;
  final TowerEventKind? store;

  /// A Rest or a Shrine: the health it heals as the hero stands now (up to
  /// the max: 0 at full health).
  final int? heal;

  /// A Shrine: whether a Hex waits on the next fight for it to lift (#1946).
  final bool liftsHex;

  /// An Elite, and a shortcut behind an Event: the foes fought
  /// (towerShortcutFloor), a lone Elite ([elite]) or an Elite pack
  /// ([elitePack]). An Elite: the chest tiers its loot is raised and the
  /// coins it pays more ([tiers], [coins]); a skill test: the tiers its pass
  /// raises the next floor's loot.
  final List<String>? foeIds;
  final bool? elite;
  final bool? elitePack;
  final int? tiers;
  final int? coins;

  /// A skill test or a parley: the ability checked, its DC and the odds as
  /// the hero stands now (towerEventOf's numbers, shown once on the floor).
  final String? ability;
  final int? dc;
  final double? chance;

  /// A parley: the guardian's clan. A Market's merchant: its clan.
  final String? clanId;

  /// A rival or a shortcut: the floor a win lands on, and the floors
  /// skipped.
  final int? landsOn;
  final int? skip;

  /// A skill test: the floor a failure falls to (never below the floor after
  /// the last gate) and the setbacks the run may still take, counting this
  /// one (v2.10.144, so the door can say what a fail costs).
  final int? fallTo;
  final int? setbacksLeft;
}

/// What the door screen shows of [run]'s door step (towerDoorPending):
/// the fork, the landing, the three doors in order.
class TowerDoorView {
  const TowerDoorView({
    required this.fork,
    required this.floor,
    required this.doors,
    this.landingElite = false,
    this.landingElitePack = false,
  });

  /// The fork's index (0 to 5, towerForkFloors) and its landing (the floor
  /// fought after the door).
  final int fork;
  final int floor;
  final List<TowerDoorOption> doors;

  /// The landing's own fight holds an Elite (a lone one, or an Elite pack):
  /// the fight after every door but the Elite door and a shortcut, which
  /// say their own (the Player's playtest of 4 December: a Cache before an
  /// Elite should say so).
  final bool landingElite;
  final bool landingElitePack;
}

/// The door step of [run] (towerDoorPending), or null when none is up.
/// [hero], when given, is [run]'s hero already built (towerHeroOf).
TowerDoorView? towerDoorViewOf(
  TowerRun run,
  TowerData data, {
  SimCharacter? hero,
}) {
  final k = towerDoorPendingFork(run);
  if (k == null) return null;
  final built = hero ?? towerHeroOf(run, data);
  final numbers = towerDoorNumbersOf(run.seed, k);
  final floor = run.floor;
  TowerFloor tough() => towerShortcutFloor(
        towerFloorsFor(
          run.seed,
          data.enemies,
          events: run.events,
          heat: run.heat,
          rules: run.rules,
          armour: run.armourMeter,
        )[floor - 1],
      );
  TowerDoorOption option(String id) {
    final kind = towerDoorKindOf(id);
    switch (id) {
      case 'rest':
        return TowerDoorOption(
          id: id,
          kind: kind,
          heal: min(
            built.maxHealth - run.health,
            towerDoorRestHealOf(built, run.heat),
          ),
        );
      case 'elite':
        final foes = tough();
        return TowerDoorOption(
          id: id,
          kind: kind,
          foeIds: foes.enemyIds,
          elite: foes.elite,
          elitePack: foes.elitePack,
          tiers: towerDoorEliteTiers,
          coins: towerDoorEliteCoins,
        );
      case 'merchant':
      case 'bargain':
        return TowerDoorOption(
          id: id,
          kind: kind,
          store: towerDoorStoreOf(id),
          clanId: id == 'merchant' ? numbers.merchantClan : null,
        );
      case 'test':
        final ability = towerSetbackAbilityOf(floor);
        final dc = towerSetbackDcOf(floor);
        return TowerDoorOption(
          id: id,
          kind: kind,
          event: TowerEventKind.test,
          ability: ability,
          dc: dc,
          chance: checkChance(
            modifier: towerCheckModifierOf(built, ability),
            dc: dc,
          ),
          tiers: towerDoorTestTiers,
          fallTo: max(
            towerFloorAfterGate(floor),
            floor - towerSetbackFallOf(run, numbers.fall) + 1,
          ),
          setbacksLeft: max(0, towerSetbacksPerRun - run.setbacks),
        );
      case 'parley':
        final ability = towerParleyAbilityOf(floor);
        final dc = towerSetbackDcOf(floor);
        return TowerDoorOption(
          id: id,
          kind: kind,
          event: TowerEventKind.parley,
          ability: ability,
          dc: dc,
          chance: run.clanIds.contains(numbers.clanId)
              ? 1.0
              : checkChance(
                  modifier: towerCheckModifierOf(built, ability) +
                      towerClanParleyEdgeOf(run, numbers.clanId),
                  dc: dc,
                ),
          clanId: numbers.clanId,
          landsOn: floor + 1,
        );
      case 'rival':
        return TowerDoorOption(
          id: id,
          kind: kind,
          event: TowerEventKind.rival,
          landsOn: floor + 2,
          skip: 1,
        );
      case 'shortcut':
        final foes = tough();
        final landsOn = towerDoorShortcutLandsOn(floor, numbers.fall);
        return TowerDoorOption(
          id: id,
          kind: kind,
          event: TowerEventKind.shortcut,
          foeIds: foes.enemyIds,
          elite: foes.elite,
          elitePack: foes.elitePack,
          landsOn: landsOn,
          skip: landsOn - floor - 1,
        );
      // Fresher doors (tower_fresh.dart).
      case 'shrine':
        return TowerDoorOption(
          id: id,
          kind: kind,
          heal: min(built.maxHealth - run.health, towerShrineHealOf(built)),
          liftsHex: towerHexedOf(run),
        );
      case 'cache':
        return TowerDoorOption(
          id: id,
          kind: kind,
          coins: towerCacheCoinsOf(floor),
        );
      default:
        return TowerDoorOption(id: id, kind: kind);
    }
  }

  final landing = towerFloorOf(run, data);
  return TowerDoorView(
    fork: k,
    floor: floor,
    landingElite: landing.elite,
    landingElitePack: landing.elitePack,
    doors: [for (final id in towerDoorOfferOf(run)) option(id)],
  );
}

/// Where a shortcut taken through a door on [floor] lands: [fall] floors
/// past the next one, at most on the next gate (a fork's landing stands a
/// floor or two below one, where today's shortcut could skip nothing).
int towerDoorShortcutLandsOn(int floor, int fall) {
  var gate = floor + 1;
  while (gate < towerTop && towerBudgetOf(gate).kind == TowerFloorKind.fight) {
    gate++;
  }
  return min(floor + 1 + fall, gate);
}

/// The memory id of door [id] (rules 36, tower_memory.dart): the Market's
/// (a merchant or a bargain), the Rest's and the Elite's; null for the
/// others (the Event's event, the Shrine and the Cache are not weighed).
String? _memoryDoorIdOf(String id) => switch (id) {
      'merchant' || 'bargain' => 'door:market',
      'rest' => 'door:rest',
      'elite' => 'door:elite',
      _ => null,
    };
