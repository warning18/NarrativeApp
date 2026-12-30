// What the Tower keeps between runs (v1.845, docs/proposals/tower-mechanics.md
// §7): the marks banked, the unlocks bought, and a few counts; what a new
// run may start with.

import 'tower_clans_open.dart' show towerUnlockOffered;
import 'tower_mastery.dart'
    show towerFavourOf, towerMasteryOldWinPoints, towerMasteryPointsOf;
import 'tower_early.dart' show towerEarlyEmbersFloor;
import 'dart:math';

import 'tower_coins.dart';
import 'tower_heat_carte.dart';
import 'tower_memory.dart';
import 'tower_recap.dart';
import 'tower_run.dart';
import 'tower_seen_cards.dart';
import 'tower_rewards.dart' show TowerReward;
import 'tower_tables.dart';

/// The Tower's lasting record.
class TowerProgress {
  const TowerProgress({
    this.marks = 0,
    this.unlocked = const {},
    this.bestFloor = 0,
    this.runs = 0,
    this.wins = 0,
    this.heatWon = -1,
    int? towerHeatWon,
    this.heatWonBy = const {},
    this.mastery = const {},
    this.favour = const {},
    this.kills = const {},
    this.lastAntagonised = const {},
    this.perks = const {},
    this.worn = const [],
    this.trims = const {},
    this.trim,
    this.lastClimb,
    this.lastHint = '',
    this.carteBest = const {},
    this.carteWon = const {},
    this.embersOpen = false,
    this.clansRefunded = false,
    this.callingsRefunded = false,
    this.firstWinSettled = false,
    this.bestDepth = 0,
    this.descentRuns = 0,
    this.descentWins = 0,
    this.descentHeatWon = -1,
    this.memorySince = const {},
    this.memoryMet = const {},
    this.seenCards = const {},
  }) : towerHeatWon = towerHeatWon ?? heatWon;

  factory TowerProgress.fromJson(Map<String, dynamic> json) {
    final read = TowerProgress._withHeatWonBy(json);
    // Calling mastery (tower_mastery.dart): a save from before it gives a
    // calling that has won at the top rank 2's points (the user's
    // decision); the others start at none.
    if (json.containsKey('mastery')) return read;
    return read.copyWith(mastery: {
      for (final MapEntry(:key, :value) in read.heatWonBy.entries)
        if (value >= 0) key: towerMasteryOldWinPoints,
    });
  }

  factory TowerProgress._withHeatWonBy(Map<String, dynamic> json) {
    final read = TowerProgress._fromJson(json);
    final by = json['heatWonBy'];
    if (by is Map) {
      return read.copyWith(heatWonBy: {
        for (final e in by.entries)
          if (e.value is num)
            e.key.toString(): (e.value as num).toInt().clamp(0, towerHeatMax),
      });
    }
    // A save from before the record per calling (R6): it never kept which
    // calling won, so every calling open now takes the old heatWon.
    if (read.heatWon < 0) return read;
    return read.copyWith(
        heatWonBy: {for (final p in read.professions) p: read.heatWon});
  }

  factory TowerProgress._fromJson(Map<String, dynamic> json) => TowerProgress(
        carteBest: {
          for (final MapEntry(:key, :value)
              in ((json['carteBest'] as Map?) ?? const {}).entries)
            if (value is num) key.toString(): value.toInt(),
        },
        mastery: _intMap(json['mastery']),
        favour: _intMap(json['favour']),
        kills: _intMap(json['kills']),
        lastAntagonised: {
          for (final k in (json['lastAntagonised'] as List?) ?? const [])
            k.toString(),
        },
        carteWon: {
          for (final k in (json['carteWon'] as List?) ?? const []) k.toString(),
        },
        // Early Embers (tower_early.dart): a save from before it opens Embers
        // when it has beaten the floor-10 boss (its best floor above it; the
        // user's decision of 4 December 2026).
        clansRefunded: json['clansRefunded'] == true,
        callingsRefunded: json['callingsRefunded'] == true,
        firstWinSettled: json['firstWinSettled'] == true,
        embersOpen: json['embersOpen'] == true ||
            ((json['bestFloor'] as num?)?.toInt() ?? 0) > towerEarlyEmbersFloor,
        marks: (json['marks'] as num?)?.toInt() ?? 0,
        unlocked: {
          for (final u in (json['unlocked'] as List?) ?? const []) u.toString(),
        },
        bestFloor: (json['bestFloor'] as num?)?.toInt() ?? 0,
        runs: (json['runs'] as num?)?.toInt() ?? 0,
        wins: (json['wins'] as num?)?.toInt() ?? 0,
        // The Green Descent (tower_descent.dart): absent, none yet.
        bestDepth: (json['bestDepth'] as num?)?.toInt() ?? 0,
        descentRuns: (json['descentRuns'] as num?)?.toInt() ?? 0,
        descentWins: (json['descentWins'] as num?)?.toInt() ?? 0,
        descentHeatWon: ((json['descentHeatWon'] as num?)?.toInt() ?? -1)
            .clamp(-1, towerHeatMax),
        // A save from before Heat (v2.9.0): its wins were all at heat 0, so
        // one with a win opens Heat 1 at once.
        heatWon: ((json['heatWon'] as num?)?.toInt() ??
                (((json['wins'] as num?)?.toInt() ?? 0) > 0 ? 0 : -1))
            .clamp(-1, towerHeatMax),
        // The Tower's own (#1801): absent in a save from before, [heatWon].
        towerHeatWon:
            (json['towerHeatWon'] as num?)?.toInt().clamp(-1, towerHeatMax),
        // The marks shop (v2.10.0): absent in a save from before, none.
        perks: {
          for (final p in (json['perks'] as List?) ?? const [])
            if (towerPerkOf(p.toString()) != null) p.toString(),
        },
        worn: towerWornPerks([
          for (final p in (json['worn'] as List?) ?? const []) p.toString(),
        ]),
        trims: {
          for (final t in (json['trims'] as List?) ?? const [])
            if (towerTrimOf(t.toString()) != null) t.toString(),
        },
        trim: json['trim']?.toString(),
        // The death recap (tower_recap.dart): absent in a save from before,
        // none; one that can't be read, none.
        lastClimb: _lastClimbOf(json['lastClimb']),
        lastHint: json['lastHint']?.toString() ?? '',
        // Rules 36's memory (tower_memory.dart): absent in a save from
        // before, none (today's draws).
        memorySince: _intMap(json['memorySince']),
        memoryMet: {
          for (final k in (json['memoryMet'] as List?) ?? const [])
            k.toString(),
        },
        // The "New" stamp's record (tower_seen_cards.dart): absent in a save
        // from before, seeded once from what it proves the player had.
        seenCards: json['seenCards'] is List
            ? {for (final k in json['seenCards'] as List) k.toString()}
            : towerSeenSeed({
                for (final u in (json['unlocked'] as List?) ?? const [])
                  u.toString(),
              }, _lastClimbOf(json['lastClimb'])),
      );

  static TowerRun? _lastClimbOf(Object? json) {
    if (json is! Map) return null;
    try {
      return TowerRun.fromJson(json.cast<String, dynamic>());
    } catch (_) {
      return null;
    }
  }

  /// Marks to spend.
  final int marks;

  /// The unlocks bought (their ids, tower_tables.dart's towerUnlocks).
  final Set<String> unlocked;

  /// The highest floor any Tower climb reached.
  final int bestFloor;

  /// Every run ended and won, in both modes (the Tower's and the Green
  /// Descent's: tower_descent.dart).
  final int runs;
  final int wins;

  /// The Green Descent's own record: the deepest depth reached, its runs
  /// and wins (counted in [runs] and [wins] too), and the highest Heat a
  /// descent won (its first-win bonus is its own: [firstWinBonusOf]). The
  /// Heat a descent wins opens the next in both modes ([heatWon]).
  final int bestDepth;
  final int descentRuns;
  final int descentWins;
  final int descentHeatWon;

  /// The highest Heat whose top was won (v2.9.0, TowerRun.heat): -1, none
  /// yet; 0, the plain climb's.
  final int heatWon;

  /// The highest Heat the Tower's own top was won at, the Green Descent's
  /// wins left out (#1801): what the Tower's first-win bonus reads
  /// ([firstWinBonusOf]). [heatWon] on a save from before it.
  final int towerHeatWon;

  /// Heat à la carte's record (tower_heat_carte.dart): the best floor
  /// reached with each set of picks (towerCarteKey), and the sets won.
  final Map<String, int> carteBest;
  final Set<String> carteWon;

  /// Embers (Heat 1) opened by a climb that beat the floor-10 boss with
  /// Early Embers on (tower_early.dart), before any win at the top.
  final bool embersOpen;

  /// The clans bought with marks were paid back, once, when the clans came
  /// from the hero for good (tower_clans_open.dart, v2.10.201: the user's
  /// "give the marks back once"). See [withClansRefunded].
  final bool clansRefunded;

  /// The marks the clans bought with marks are worth: the refund
  /// [withClansRefunded] pays, 0 once paid or with none bought.
  int get clansRefund => clansRefunded
      ? 0
      : towerUnlocks
          .where(
              (u) => u.kind == TowerUnlockKind.clan && unlocked.contains(u.id))
          .fold<int>(0, (n, u) => n + u.cost);

  /// This record with the clans' marks given back once ([clansRefund]):
  /// the clans stay owned (they no longer gate anything), the flag set.
  TowerProgress withClansRefunded() => clansRefunded
      ? this
      : copyWith(marks: marks + clansRefund, clansRefunded: true);

  /// The callings bought with marks were paid back, once, when every
  /// calling opened for good (tower_clans_open.dart, v2.10.236: the user's
  /// "refund the marks players paid for those unlocks"). See
  /// [withCallingsRefunded].
  final bool callingsRefunded;

  /// The marks the callings bought with marks are worth (the cleric's 15,
  /// the ranger's 25): the refund [withCallingsRefunded] pays, 0 once paid
  /// or with none bought.
  int get callingsRefund => callingsRefunded
      ? 0
      : towerUnlocks
          .where((u) =>
              u.kind == TowerUnlockKind.profession && unlocked.contains(u.id))
          .fold<int>(0, (n, u) => n + u.cost);

  /// This record with the callings' marks given back once
  /// ([callingsRefund]): the callings stay owned (every calling is open
  /// anyway), the flag set.
  TowerProgress withCallingsRefunded() => callingsRefunded
      ? this
      : copyWith(marks: marks + callingsRefund, callingsRefunded: true);

  /// Whether the first win's marks are settled: the ones owed credited
  /// ([withFirstWinCredited]), or a run banked since the rule that pays them
  /// at whatever Heat (towerFirstWinBonusOf, #1842).
  final bool firstWinSettled;

  /// Rules 36's encounter memory (tower_memory.dart): for each element, by
  /// mode ('tower.' or 'descent.' and its id), the games since a run of
  /// rules 36 last met it, counted only in runs that reached a place where
  /// it could appear ([memorySince]); and the elements the last such run
  /// met ([memoryMet]). Empty in a save from before: no memory.
  final Map<String, int> memorySince;
  final Set<String> memoryMet;

  /// The loot cards the player was ever shown, by key ("kind:id",
  /// tower_seen_cards.dart): the "New" stamp's record, display only.
  final Set<String> seenCards;

  /// The record with [keys] shown; this one when none is new.
  TowerProgress withCardsSeen(Iterable<String> keys) {
    final added = keys.where((k) => !seenCards.contains(k)).toSet();
    if (added.isEmpty) return this;
    return copyWith(seenCards: {...seenCards, ...added});
  }

  /// Whether [card] wears the "New" stamp: one that can (dice, skills,
  /// spells, gear, rare and fuse cards) and that the player was never shown.
  bool cardIsNew(TowerReward card) {
    final key = towerCardKey(card);
    return key != null && !seenCards.contains(key);
  }

  /// The weights a run of [descent] (or a Tower climb) begun now draws
  /// with (TowerRun.memory): each element's, only those not 1.
  Map<String, double> memoryWeightsFor({required bool descent}) {
    final mode = descent ? 'descent.' : 'tower.';
    final weights = <String, double>{
      for (final id in descent ? towerMemoryDescentIds : towerMemoryTowerIds)
        id: towerMemoryWeight(memorySince['$mode$id'] ?? 0,
            justMet: memoryMet.contains('$mode$id')),
    };
    return {
      for (final MapEntry(:key, :value) in weights.entries)
        if (value != 1) key: value,
    };
  }

  /// The memory after [run] ended (rules 36): each of its mode's elements
  /// it could have met ([towerMemoryFirstFloorOf] reached) set back to 0
  /// and marked met when it showed it (TowerRun.seen), else one game more.
  ({Map<String, int> since, Set<String> met}) _memoryAfter(TowerRun run) {
    final mode = run.isDescent ? 'descent.' : 'tower.';
    final since = {...memorySince};
    final met = {...memoryMet};
    for (final id
        in run.isDescent ? towerMemoryDescentIds : towerMemoryTowerIds) {
      if (run.floorReached < towerMemoryFirstFloorOf(id)) continue;
      final key = '$mode$id';
      if (run.seen.contains(id)) {
        since[key] = 0;
        met.add(key);
      } else {
        since[key] = (since[key] ?? 0) + 1;
        met.remove(key);
      }
    }
    return (since: since, met: met);
  }

  /// The first-win marks this record proves were never paid: the first win
  /// of a mode was taken at Embers or above, which paid its Heat's alone.
  /// Proven when that mode has a single win, at Heat 1 or more, or when no
  /// win was taken in the other mode and there are just as many as Heats
  /// won, one each from Heat 1 (a Heat opens with a win at the one below).
  /// Any other record may have been paid: nothing.
  int get firstWinOwed {
    if (firstWinSettled) return 0;
    bool unpaid(int won, int heat, int elsewhere) =>
        heat >= 1 && (won == 1 || (elsewhere == 0 && won == heat));
    final towerWins = wins - descentWins;
    // A save from before the Tower's own record (#1801) reads [heatWon] for
    // it, which may be a Descent's.
    final towerHeatKnown = descentWins == 0 ||
        towerHeatWon < heatWon ||
        (descentHeatWon >= 0 && towerHeatWon > descentHeatWon);
    return [
          if (towerHeatKnown) unpaid(towerWins, towerHeatWon, descentWins),
          unpaid(descentWins, descentHeatWon, towerWins),
        ].where((owed) => owed).length *
        towerFirstWinMarks;
  }

  /// This record with [firstWinOwed] credited, once.
  TowerProgress withFirstWinCredited() => firstWinOwed == 0
      ? this
      : copyWith(marks: marks + firstWinOwed, firstWinSettled: true);

  /// The highest Heat won with each calling (R6): calling (profession) id
  /// to Heat. A calling with no win is absent. [heatWon] stays the record
  /// that opens the Heats and the Ash trim; this one is shown per calling.
  final Map<String, int> heatWonBy;

  /// Calling mastery (tower_mastery.dart): each calling's points, earned at
  /// the end of every climb with it (counted whether the trial is on or
  /// not). A calling with none is absent.
  final Map<String, int> mastery;

  /// The mastery points of calling [callingId].
  int masteryOf(String callingId) => mastery[callingId] ?? 0;

  /// The clans' favour (tower_mastery.dart's towerFavourOf), earned at the
  /// end of every climb; counted only, read by the clan ranks to come. A
  /// clan with none is absent.
  final Map<String, int> favour;

  /// The foes slain in every climb, by enemy id (TowerRun.slain added at its
  /// end), and the clans the last climb ended antagonised with
  /// (TowerRun.antagonised): a rival's reasons (tower_grudges.dart).
  final Map<String, int> kills;
  final Set<String> lastAntagonised;

  /// The highest Heat won with calling [callingId], -1 when none.
  int heatWonByCalling(String callingId) => heatWonBy[callingId] ?? -1;

  /// The perks bought (v2.10.0, tower_coins.dart's towerPerks).
  final Set<String> perks;

  /// The perks chosen at the door for the next climbs (owned, at most
  /// towerPerkSlots): what a new run wears ([wornPerks]).
  final List<String> worn;

  /// The banner trims bought (towerTrims; no power). The Ash trim is
  /// earned, not bought: [trimsOwned].
  final Set<String> trims;

  /// The trim shown on the banner, or null (the plain one).
  final String? trim;

  /// The most recent climb that ended lost or won (the death recap,
  /// tower_recap.dart): the whole run as it ended, from which its build
  /// can be replayed (towerHeroOf), and on a climb lost in a fight its
  /// killer (TowerRun.killer); its coins, which end with it, read 0. Null
  /// before the first such climb; an
  /// abandoned one leaves it as it was.
  final TowerRun? lastClimb;

  /// The advice the last climb lost to a foe was given (towerRecapHintOf's
  /// id): the next one is given another when another fits. '' before any.
  final String lastHint;

  /// The advice for [run], a climb lost to a foe: the one recorded as it was
  /// banked, else (a run this record does not hold) the first that fits.
  String recapHintOf(TowerRun run) {
    final killer = run.killer!;
    final held = lastClimb;
    return held != null &&
            held.seed == run.seed &&
            held.floor == run.floor &&
            towerRecapHintsFor(killer, run).contains(lastHint)
        ? lastHint
        : towerRecapHintOf(killer, run);
  }

  /// Every unlock the shop sells is bought: the perks and the trims are for
  /// sale ([canBuyPerk], [canBuyTrim]). Since the clans and the callings
  /// opened to everyone (tower_clans_open.dart) the shop no longer sells
  /// them, so they are not asked for (v2.10.433, QA's #1740: a new save could
  /// never open the Perks). A save that bought them before is full as it was.
  bool get treeFull => towerUnlocks
      .every((u) => unlocked.contains(u.id) || !towerUnlockOffered(u));

  /// The perks a new run wears: those of [worn] still owned.
  List<String> get wornPerks => towerWornPerks([
        for (final p in worn)
          if (perks.contains(p)) p
      ]);

  /// The trims owned: those bought, and Ash's after a win at Heat 5.
  Set<String> get trimsOwned => {
        ...trims,
        if (heatWon >= towerHeatMax) towerAshTrim.id,
      };

  /// Whether perk [id] can be bought now: the tree full, not owned, its
  /// marks in hand.
  bool canBuyPerk(String id) {
    final perk = towerPerkOf(id);
    return perk != null &&
        treeFull &&
        !perks.contains(id) &&
        marks >= perk.cost;
  }

  /// This record with perk [id] bought ([canBuyPerk]), worn at once when a
  /// slot is free; as it is otherwise.
  TowerProgress buyPerk(String id) => canBuyPerk(id)
      ? copyWith(
          marks: marks - towerPerkOf(id)!.cost,
          perks: {...perks, id},
          worn: worn.length < towerPerkSlots ? [...worn, id] : worn,
        )
      : this;

  /// This record wearing [ids] on the next climbs: the owned ones, at most
  /// towerPerkSlots, in order.
  TowerProgress wear(Iterable<String> ids) => copyWith(
          worn: towerWornPerks([
        for (final p in ids)
          if (perks.contains(p)) p
      ]));

  /// This record with perk [id] put on (a free slot, else in place of the
  /// first worn: with one slot, the one worn) or, when worn, taken off. As it is when [id] is not owned.
  TowerProgress toggleWorn(String id) {
    if (!perks.contains(id)) return this;
    if (worn.contains(id)) return wear([...worn]..remove(id));
    final kept = worn.length >= towerPerkSlots ? worn.sublist(1) : worn;
    return wear([...kept, id]);
  }

  /// Whether trim [id] can be bought now: a sold one, the tree full, not
  /// owned, its marks in hand.
  bool canBuyTrim(String id) {
    final trim = towerTrimOf(id);
    return trim != null &&
        trim.cost > 0 &&
        treeFull &&
        !trims.contains(id) &&
        marks >= trim.cost;
  }

  /// This record with trim [id] bought ([canBuyTrim]) and shown; as it is
  /// otherwise.
  TowerProgress buyTrim(String id) => canBuyTrim(id)
      ? copyWith(
          marks: marks - towerTrimOf(id)!.cost,
          trims: {...trims, id},
          trim: id,
        )
      : this;

  /// This record showing trim [id] (one owned, [trimsOwned]), or the plain
  /// banner (null).
  TowerProgress showTrim(String? id) => id == null
      ? copyWith(clearTrim: true)
      : trimsOwned.contains(id)
          ? copyWith(trim: id)
          : this;

  /// The marks still to spend before everything is bought: the tree's
  /// unlocks, the perks and the trims not owned (the pace's "to go").
  int get marksToBuyAll =>
      [
        for (final u in towerUnlocks)
          if (!unlocked.contains(u.id)) u.cost,
        for (final p in towerPerks)
          if (!perks.contains(p.id)) p.cost,
        for (final t in towerTrims)
          if (!trims.contains(t.id)) t.cost,
      ].fold<int>(0, (n, c) => n + c) -
      _firstUnlockDiscount;

  /// What the first unlock saves ([towerFirstUnlockCost]) while nothing is
  /// unlocked: the cheapest unlock's cost down to it.
  int get _firstUnlockDiscount => unlocked.isEmpty
      ? max(
          0, towerUnlocks.map((u) => u.cost).reduce(min) - towerFirstUnlockCost)
      : 0;

  /// The cheapest perk not owned (the end tally's "next perk: n more"), or
  /// null when all are.
  TowerPerk? get nextPerk {
    for (final p in towerPerks) {
      if (!perks.contains(p.id)) return p;
    }
    return null;
  }

  /// The highest Heat a new run may take: one above [heatWon] (Heat n + 1
  /// opens with a win at Heat n), at most towerHeatMax; 0 until the top is
  /// won once (or 1 once [embersOpen]: Early Embers, tower_early.dart). The
  /// picker's default.
  int get heatOpen => max(min(towerHeatMax, heatWon + 1), embersOpen ? 1 : 0);

  /// The Heats a new run may take: 0 to [heatOpen].
  List<int> get heatsOpen => [for (var h = 0; h <= heatOpen; h++) h];

  /// Whether a new run may take Heat [heat]: a ladder level up to
  /// [heatOpen], or valid picks à la carte once open (towerCarteOpen).
  bool isHeatOpen(int heat) => towerIsCarte(heat)
      ? towerHeatValid(heat) && towerCarteOpen(this)
      : heat >= 0 && heat <= heatOpen;

  /// What [unlock] costs now: [towerFirstUnlockCost] while nothing is
  /// unlocked (the first unlock, whichever it is, comes after one climb),
  /// its own cost after.
  int unlockCost(TowerUnlock unlock) =>
      unlocked.isEmpty ? min(unlock.cost, towerFirstUnlockCost) : unlock.cost;

  /// Whether [unlock] is offered under its own cost now: the first unlock's
  /// price, which the next ones do not have.
  bool firstUnlockPriceOn(TowerUnlock unlock) =>
      unlockCost(unlock) < unlock.cost;

  /// Whether [id] can be bought now: not owned, its need bought, its cost
  /// ([unlockCost]) in hand.
  bool canBuy(String id) {
    final unlock = towerUnlockOf(id);
    if (unlock == null || unlocked.contains(id)) return false;
    if (unlock.needs != null && !unlocked.contains(unlock.needs)) return false;
    return marks >= unlockCost(unlock);
  }

  /// This record with [id] bought, or as it is when it can't be.
  TowerProgress buy(String id) => canBuy(id)
      ? copyWith(
          marks: marks - unlockCost(towerUnlockOf(id)!),
          unlocked: {...unlocked, id},
        )
      : this;

  /// The first-win bonus ended [run] would add to this record
  /// (towerFirstWinBonusOf: +30 the first win, +20 the first at each Heat).
  int firstWinBonusOf(TowerRun run) => run.isOver
      ? towerFirstWinBonusOf(run, run.isDescent ? descentHeatWon : towerHeatWon)
      : 0;

  /// This record with ended [run]'s marks banked and counted, with its
  /// first-win bonus ([firstWinBonusOf]). Its coins are not: they end
  /// with it.
  TowerProgress afterRun(TowerRun run) => !run.isOver
      ? this
      // Its cards taken and the table it ended on: shown ("New" stamp).
      : _withMemoryAfter(run).withCardsSeen(towerRunCardKeys(run)).copyWith(
            marks: marks + run.marks + firstWinBonusOf(run),
            firstWinSettled: true,
            bestFloor: !run.isDescent && run.floorReached > bestFloor
                ? run.floorReached
                : bestFloor,
            runs: runs + 1,
            bestDepth: run.isDescent && run.floorReached > bestDepth
                ? run.floorReached
                : bestDepth,
            descentRuns: descentRuns + (run.isDescent ? 1 : 0),
            descentWins: descentWins +
                (run.isDescent && run.status == TowerStatus.won ? 1 : 0),
            descentHeatWon: run.isDescent &&
                    !run.carte &&
                    run.status == TowerStatus.won &&
                    run.heat > descentHeatWon
                ? run.heat
                : descentHeatWon,
            // Early Embers: the floor-10 boss beaten opens Heat 1.
            embersOpen: embersOpen ||
                (run.earlyEmbers &&
                    !run.isDescent &&
                    !run.carte &&
                    // Left at its table too: the boss is beaten (#1842).
                    run.heightCleared >= towerEarlyEmbersFloor),
            carteBest: run.carte &&
                    !run.isDescent &&
                    run.floorReached > (carteBest[towerCarteKey(run.heat)] ?? 0)
                ? {...carteBest, towerCarteKey(run.heat): run.floorReached}
                : carteBest,
            carteWon:
                run.carte && !run.isDescent && run.status == TowerStatus.won
                    ? {...carteWon, towerCarteKey(run.heat)}
                    : carteWon,
            wins: wins + (run.status == TowerStatus.won ? 1 : 0),
            // À la carte opens no ladder level; its own record is kept.
            heatWon: !run.carte &&
                    run.status == TowerStatus.won &&
                    run.heat > heatWon
                ? run.heat
                : heatWon,
            towerHeatWon: !run.isDescent &&
                    !run.carte &&
                    run.status == TowerStatus.won &&
                    run.heat > towerHeatWon
                ? run.heat
                : towerHeatWon,
            mastery: _added(mastery, {
              if (towerMasteryPointsOf(run) case final n when n > 0)
                run.professionId: n,
            }),
            favour: _added(favour, towerFavourOf(run)),
            kills: _added(kills, run.slain),
            lastAntagonised: run.antagonised,
            heatWonBy: !run.carte &&
                    run.status == TowerStatus.won &&
                    run.heat > heatWonByCalling(run.professionId)
                ? {...heatWonBy, run.professionId: run.heat}
                : heatWonBy,
            // An unreadable save's stand-in (no race) is not a climb to show;
            // its coins end with it, and are not kept.
            lastClimb: (run.status == TowerStatus.won ||
                        run.status == TowerStatus.dead) &&
                    run.raceId.isNotEmpty
                ? run.copyWith(coins: 0, coinsEarned: 0)
                : lastClimb,
            lastHint: run.status == TowerStatus.dead && run.killer != null
                ? towerRecapHintOf(run.killer!, run, last: lastHint)
                : lastHint,
          );

  /// This record with [run]'s memory counted (rules 36): once, as it is
  /// banked here ([afterRun]); a run without the memory changes nothing.
  TowerProgress _withMemoryAfter(TowerRun run) {
    if (!run.memoryRule) return this;
    final after = _memoryAfter(run);
    return copyWith(memorySince: after.since, memoryMet: after.met);
  }

  /// The professions a new run may take.
  Set<String> get professions => {
        ...towerStartProfessions,
        for (final u in towerUnlocks)
          if (u.kind == TowerUnlockKind.profession && unlocked.contains(u.id))
            u.value,
      };

  /// The clans a new run may be sworn to.
  Set<String> get clans => {
        ...towerStartClans,
        for (final u in towerUnlocks)
          if (u.kind == TowerUnlockKind.clan && unlocked.contains(u.id))
            u.value,
      };

  /// How many unlocks a new run takes the power of (towerHealthPerUnlock,
  /// towerUnlocksPerPotion).
  int get unlocksOwned => unlocked.length;

  /// The start dice and items a new run begins with.
  List<String> get startUnlocks => [
        for (final u in towerUnlocks)
          if ((u.kind == TowerUnlockKind.startDie ||
                  u.kind == TowerUnlockKind.startItem) &&
              unlocked.contains(u.id))
            u.id,
      ];

  TowerProgress copyWith({
    int? marks,
    Set<String>? unlocked,
    int? bestFloor,
    int? runs,
    int? wins,
    int? heatWon,
    int? towerHeatWon,
    Map<String, int>? heatWonBy,
    Map<String, int>? mastery,
    Map<String, int>? favour,
    Map<String, int>? kills,
    Set<String>? lastAntagonised,
    Set<String>? perks,
    List<String>? worn,
    Set<String>? trims,
    String? trim,
    bool clearTrim = false,
    TowerRun? lastClimb,
    String? lastHint,
    Map<String, int>? carteBest,
    Set<String>? carteWon,
    bool? embersOpen,
    bool? clansRefunded,
    bool? callingsRefunded,
    bool? firstWinSettled,
    int? bestDepth,
    int? descentRuns,
    int? descentWins,
    int? descentHeatWon,
    Map<String, int>? memorySince,
    Set<String>? memoryMet,
    Set<String>? seenCards,
  }) =>
      TowerProgress(
        seenCards: seenCards ?? this.seenCards,
        memorySince: memorySince ?? this.memorySince,
        memoryMet: memoryMet ?? this.memoryMet,
        carteBest: carteBest ?? this.carteBest,
        carteWon: carteWon ?? this.carteWon,
        embersOpen: embersOpen ?? this.embersOpen,
        clansRefunded: clansRefunded ?? this.clansRefunded,
        callingsRefunded: callingsRefunded ?? this.callingsRefunded,
        firstWinSettled: firstWinSettled ?? this.firstWinSettled,
        bestDepth: bestDepth ?? this.bestDepth,
        descentRuns: descentRuns ?? this.descentRuns,
        descentWins: descentWins ?? this.descentWins,
        descentHeatWon: descentHeatWon ?? this.descentHeatWon,
        marks: marks ?? this.marks,
        unlocked: unlocked ?? this.unlocked,
        bestFloor: bestFloor ?? this.bestFloor,
        runs: runs ?? this.runs,
        wins: wins ?? this.wins,
        heatWon: heatWon ?? this.heatWon,
        towerHeatWon: towerHeatWon ?? this.towerHeatWon,
        heatWonBy: heatWonBy ?? this.heatWonBy,
        mastery: mastery ?? this.mastery,
        favour: favour ?? this.favour,
        kills: kills ?? this.kills,
        lastAntagonised: lastAntagonised ?? this.lastAntagonised,
        perks: perks ?? this.perks,
        worn: worn ?? this.worn,
        trims: trims ?? this.trims,
        trim: clearTrim ? null : trim ?? this.trim,
        lastClimb: lastClimb ?? this.lastClimb,
        lastHint: lastHint ?? this.lastHint,
      );

  Map<String, dynamic> toJson() => {
        'marks': marks,
        if (unlocked.isNotEmpty) 'unlocked': (unlocked.toList()..sort()),
        'bestFloor': bestFloor,
        'runs': runs,
        'wins': wins,
        if (bestDepth != 0) 'bestDepth': bestDepth,
        if (descentRuns != 0) 'descentRuns': descentRuns,
        if (descentWins != 0) 'descentWins': descentWins,
        if (descentHeatWon >= 0) 'descentHeatWon': descentHeatWon,
        if (heatWon >= 0) 'heatWon': heatWon,
        // Only when a Descent's win set them apart.
        if (towerHeatWon != heatWon) 'towerHeatWon': towerHeatWon,
        // Written whenever a Heat was won, even empty, so that loading never
        // takes it for a save from before the record per calling.
        if (heatWon >= 0 || heatWonBy.isNotEmpty)
          'heatWonBy': {
            for (final k in heatWonBy.keys.toList()..sort()) k: heatWonBy[k],
          },
        if (perks.isNotEmpty) 'perks': (perks.toList()..sort()),
        if (worn.isNotEmpty) 'worn': worn,
        if (trims.isNotEmpty) 'trims': (trims.toList()..sort()),
        if (trim != null) 'trim': trim,
        if (lastClimb != null) 'lastClimb': lastClimb!.toJson(),
        if (lastHint.isNotEmpty) 'lastHint': lastHint,
        // Written even empty once read, so a save from before is seeded once
        // ([TowerProgress.fromJson]).
        'mastery': {
          for (final k in mastery.keys.toList()..sort()) k: mastery[k],
        },
        if (favour.isNotEmpty)
          'favour': {
            for (final k in favour.keys.toList()..sort()) k: favour[k],
          },
        if (kills.isNotEmpty)
          'kills': {
            for (final k in kills.keys.toList()..sort()) k: kills[k],
          },
        if (lastAntagonised.isNotEmpty)
          'lastAntagonised': (lastAntagonised.toList()..sort()),
        if (carteBest.isNotEmpty)
          'carteBest': {
            for (final k in carteBest.keys.toList()..sort()) k: carteBest[k],
          },
        if (carteWon.isNotEmpty) 'carteWon': (carteWon.toList()..sort()),
        if (embersOpen) 'embersOpen': true,
        if (clansRefunded) 'clansRefunded': true,
        if (callingsRefunded) 'callingsRefunded': true,
        if (firstWinSettled) 'firstWinSettled': true,
        if (memorySince.isNotEmpty)
          'memorySince': {
            for (final k in memorySince.keys.toList()..sort())
              k: memorySince[k],
          },
        if (memoryMet.isNotEmpty) 'memoryMet': (memoryMet.toList()..sort()),
        // Written even empty once read, so a save from before is seeded once.
        'seenCards': (seenCards.toList()..sort()),
      };
}

/// Every unlock bought (the balance batch's "all unlocks" case).
TowerProgress get towerAllUnlocked => TowerProgress(
    unlocked: {for (final u in towerUnlocks) u.id},
    // A player who bought every unlock has climbed past floor 10 (v2.10.426:
    // the first Legate, tower_first_legate.dart, is a new player's).
    bestFloor: towerAllUnlockedBestFloor);

/// The best floor [towerAllUnlocked]'s player has reached.
const int towerAllUnlockedBestFloor = 20;

/// A saved map of ints ([TowerProgress.mastery], favour): its int values.
Map<String, int> _intMap(Object? raw) => {
      if (raw is Map)
        for (final MapEntry(:key, :value) in raw.entries)
          if (value is num) key.toString(): value.toInt(),
    };

/// [a] with [b]'s values added.
Map<String, int> _added(Map<String, int> a, Map<String, int> b) => b.isEmpty
    ? a
    : {
        ...a,
        for (final MapEntry(:key, :value) in b.entries)
          key: (a[key] ?? 0) + value,
      };
