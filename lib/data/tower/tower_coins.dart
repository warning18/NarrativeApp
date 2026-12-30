// The Tower's coins and perks (v2.10.0, the rules; docs/simulation/
// tower-coins.md, brief 6 of tower-briefs-6-7-8-spec.md and Core's note
// docs/proposals/tower-coins.md, approved by the user).
//
// Two currencies, one job each. Tower coins last one climb: earned on each
// floor won (towerCoinsFor), spent on a reroll of the table, a banished
// card and the merchant's stall (tower_events.dart's towerBuy), lost when
// the climb ends. Ash Marks last between climbs: the unlock tree, then the
// perks (one worn a climb) and the banner trims (no power) of this file,
// and the first-win bonuses. Heat multiplies marks, never coins.
//
// Pure: the screens and the bot move a run through these functions.

import 'tower_discovery.dart' show towerOathsOpenIn;
import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../sim_combat.dart' show SimCharacter;
import 'tower_floors.dart';
import 'tower_hero.dart';
import 'tower_levelup_loot.dart';
import 'tower_pouch.dart' show towerRedrawPouch;
import 'tower_rare_cards.dart' show towerMergePartnersOf;
import 'tower_rewards.dart';
import 'tower_rules4.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

// ---------------------------------------------------------------------------
// Coins earned (brief 6's fixed table).

/// Coins an ordinary floor won pays, a band (floors 1-10 band 1, 11-20
/// band 2, 21-29 band 3).
const int towerCoinsPerBand = 1;

/// Coins an Elite adds (a lone foe made Elite, a shortcut's), a band.
const int towerCoinsElite = 1;

/// Coins a warden (5, 15, 25) pays, a band: 3, 6, 9.
const int towerCoinsWarden = 3;

/// Coins a boss (10, 20) pays, a band: 5, 10. The top pays none: the climb
/// ends there and its coins with it.
const int towerCoinsBoss = 5;

/// The coin band of [floor]: 1 for floors 1-10, 2 for 11-20, 3 for 21-30.
int _towerCoinBandOf(int floor) => ((floor - 1) ~/ 10 + 1).clamp(1, 3);

/// The coins [floor] pays when won for the first time (brief 6): its kind's
/// coins times its band, an Elite's bonus on top; none for the top.
/// towerAfterFight adds them; a floor met again, a parley passed and a
/// floor skipped pay none (they never reach that point).
int towerCoinsFor(TowerFloor floor) {
  if (floor.floor >= towerTop) return 0;
  final band = _towerCoinBandOf(floor.floor);
  final base = switch (floor.kind) {
    TowerFloorKind.fight => towerCoinsPerBand,
    TowerFloorKind.warden => towerCoinsWarden,
    TowerFloorKind.boss => towerCoinsBoss,
  };
  return band * (base + (floor.elite || floor.elitePack ? towerCoinsElite : 0));
}

// ---------------------------------------------------------------------------
// Coins spent: reroll, banish (the stall is tower_events.dart's towerBuy).

/// A reroll of a table: this, then [towerRerollStep] more each further
/// reroll of the same table (3, 5, 7...).
const int towerRerollPrice = 3;
const int towerRerollStep = 2;

/// A banished card's price; one a table, [towerBanishesPerRun] a run.
const int towerBanishPrice = 4;
const int towerBanishesPerRun = 5;

/// The merchant's boon (a skill, a die or a spell, choose one): its price
/// in coins, halved (rounded up) for one sworn to the merchant's clan (8).
/// The note's 15: with one perk slot (the user's decision) the top with
/// every unlock and the best perk stays inside QA's 18 to 32% band
/// (docs/simulation/tower-coins.md).
const int towerBoonPrice = 15;

/// The stall's boon in the stock's ids (TowerRun.bought): beside 'salve'
/// and 'potions' (towerStockIds), sold apart (TowerEventView.boon).
const String towerStallBoonId = 'boon';

/// The distinct reroll draws of one floor on TowerStream.reroll: each floor
/// has 16 indices, the last ([_stallDraw]) its stall's boon, so its rerolls
/// draw from 15.
///
/// Known limit, kept on purpose: from the 15th reroll of a floor
/// (n >= towerRerollDrawsPerFloor - 1) every reroll reuses the last draw,
/// so the table comes back as the 15th dealt it, less the cards it avoids.
/// The price stops a player long before (it reaches 31 coins at the 15th
/// reroll of a table) and the bot rerolls at most once a floor. Widening
/// the stream would move every floor's reroll draws and so every saved
/// climb's replay: change it only behind a new ruleset.
const int towerRerollDrawsPerFloor = 15;

/// The draw index of [floor]'s nth reroll (0 the first) on
/// TowerStream.reroll (see [towerRerollDrawsPerFloor] for its limit).
@visibleForTesting
int towerRerollDrawOf(int floor, int n) =>
    floor * 16 + min(n, towerRerollDrawsPerFloor - 1);
int _stallDraw(int floor) => floor * 16 + 15;

/// Whether [run]'s table can be rerolled: [run] is choosing and its table
/// holds a card that is not an oath (an oath is never redrawn nor removed:
/// a reroll redraws the gifts or the boon beside it).
bool towerCanReroll(TowerRun run) =>
    run.status == TowerStatus.choosing &&
    run.pendingGear == null &&
    run.offer.any((c) => c.kind != TowerRewardKind.clanOath);

/// What the next reroll of [run]'s table costs: free for the climb's first
/// with Free hand worn (on rules 4, the first of each table on floors 1 to
/// towerFreeHandFloors too), else [towerRerollPrice] and [towerRerollStep]
/// more for each reroll already bought on this table.
///
/// On rules 7 ([towerKnobRules]) the rerolls are counted by table
/// ([towerTableRerollsOf]), not by floor.
int towerRerollPriceOf(TowerRun run) {
  final done = run.rules >= towerKnobRules
      ? towerTableRerollsOf(run)
      : run.rerolls[run.floor] ?? 0;
  final any = run.rerolls.values.fold<int>(0, (n, r) => n + r);
  if (run.wears(towerPerkFreeHand) && any == 0) return 0;
  if (towerFreeHandTableOf(run)) return 0;
  return towerRerollPrice + towerRerollStep * done;
}

/// [run] with its table rerolled, when [towerCanReroll] and its coins pay
/// [towerRerollPriceOf]; [run] as it is otherwise. The table is drawn again
/// on TowerStream.reroll (no draw of the climb moves): a boon floor's
/// boon, a clans' table's gifts (the oaths due stay, first), the cards just
/// shown kept off it while others are left; the cards taken and banished
/// never come back. [hero], when given, is [run]'s hero already built. A
/// rules-4 table's gamble and stat-pick cards are the first deal's only:
/// the redrawn cards are all face up.
TowerRun towerReroll(TowerRun run, TowerData data, {SimCharacter? hero}) {
  if (!towerCanReroll(run)) return run;
  final price = towerRerollPriceOf(run);
  if (price > run.coins) return run;
  final done = run.rerolls[run.floor] ?? 0;
  // Rules 7: the table's own count (towerTableRerollsOf); the draw stays
  // the floor's, so no two rerolls of a floor draw alike.
  if (run.rules >= towerKnobRules) {
    run = run.copyWith(
        tableKey: _towerTableKeyOf(run),
        tableRerolls: towerTableRerollsOf(run) + 1,
        tableBanished: _towerTableBanishedOf(run));
  }
  // Rules 7's pouches (tower_pouch.dart): the opened pouch's cards drawn
  // again, a Gamble pouch's face-down cards with fresh outcomes.
  if (run.pouches && run.pouch != null) {
    final redrawn = towerRedrawPouch(
        run,
        data,
        hero ?? towerHeroOf(run, data),
        towerRandom(
            run.seed, towerRerollDrawOf(run.floor, done), TowerStream.reroll));
    return run.copyWith(
      coins: run.coins - price,
      rerolls: {...run.rerolls, run.floor: done + 1},
      offer: redrawn.offer,
      gambleOutcome: redrawn.outcome,
      clearGamble: redrawn.outcome == null,
      gambleOutcomes: redrawn.outcomes,
    );
  }
  // Rules 2: the loot table or the Level Up table drawn again
  // (tower_levelup_loot.dart), the oaths in front kept.
  if (run.rules >= 2) {
    final redrawn = towerRedrawTable(
        run,
        data,
        hero ?? towerHeroOf(run, data),
        towerRandom(
            run.seed, towerRerollDrawOf(run.floor, done), TowerStream.reroll));
    return run.copyWith(
      coins: run.coins - price,
      rerolls: {...run.rerolls, run.floor: done + 1},
      offer: [
        for (final c in run.offer)
          if (c.kind == TowerRewardKind.clanOath) c,
        for (final c in redrawn)
          if (c.kind != TowerRewardKind.clanOath) c,
        // Rules 10's rare and fuse cards stay, last (tower_rare_cards.dart).
        for (final c in run.offer)
          if (c.kind == TowerRewardKind.rare || c.kind == TowerRewardKind.fuse)
            c,
      ],
      clearGamble: true,
    );
  }
  final drawn = towerRunOfferFor(
      run, data, run.floor, hero ?? towerHeroOf(run, data),
      clansDue: run.offer.any((c) => c.clan.isNotEmpty),
      random: towerRandom(
          run.seed, towerRerollDrawOf(run.floor, done), TowerStream.reroll),
      avoid: {for (final c in run.offer) c.id});
  // The oaths on the table stay, first, as they were.
  return run.copyWith(
    coins: run.coins - price,
    rerolls: {...run.rerolls, run.floor: done + 1},
    offer: [
      for (final c in run.offer)
        if (c.kind == TowerRewardKind.clanOath) c,
      for (final c in drawn)
        if (c.kind != TowerRewardKind.clanOath) c,
    ],
  );
}

/// Whether card [index] of [run]'s table can be banished: a skill, a die or
/// a spell (not an oath, not a rank-up), none banished on this table yet,
/// fewer than [towerBanishesPerRun] this run, [towerBanishPrice] in hand.
bool towerCanBanish(TowerRun run, int index) =>
    run.status == TowerStatus.choosing &&
    run.pendingGear == null &&
    index >= 0 &&
    index < run.offer.length &&
    const {
      TowerRewardKind.skill,
      TowerRewardKind.die,
      TowerRewardKind.spell,
    }.contains(run.offer[index].kind) &&
    (run.rules >= towerKnobRules
        ? !_towerTableBanishedOf(run)
        : !run.banished.containsKey(run.floor)) &&
    run.banished.length < towerBanishesPerRun &&
    run.coins >= towerBanishPrice;

/// [run] with card [index] of its table banished ([towerCanBanish]): off
/// the table (not refilled: a reroll does that), never offered again this
/// run (TowerHeroView.takenIds), its price paid. [run] as it is otherwise.
///
/// On rules 7 one a table ([_towerTableBanishedOf]): a floor's second is
/// kept under the floor plus [_towerBanishFloorStep] (and so on), so
/// TowerRun.banished still holds every id.
TowerRun towerBanish(TowerRun run, int index) {
  if (!towerCanBanish(run, index)) return run;
  if (run.rules >= towerKnobRules) {
    var key = run.floor;
    while (run.banished.containsKey(key)) {
      key += _towerBanishFloorStep;
    }
    return run.copyWith(
      coins: run.coins - towerBanishPrice,
      banished: {...run.banished, key: run.offer[index].id},
      offer: [...run.offer]..removeAt(index),
      tableKey: _towerTableKeyOf(run),
      tableRerolls: towerTableRerollsOf(run),
      tableBanished: true,
    );
  }
  return run.copyWith(
    coins: run.coins - towerBanishPrice,
    banished: {...run.banished, run.floor: run.offer[index].id},
    offer: [...run.offer]..removeAt(index),
  );
}

/// Rules 7: the key of the table on [run] (its floor, its kind, the Level
/// Ups dealt so far): a new table, a new key.
String _towerTableKeyOf(TowerRun run) => '${run.floor}:'
    '${run.table?.name ?? '-'}:${towerLevelUpsTaken(run)}';

/// Rules 7: the rerolls bought on the table on [run] (0 on a new table).
int towerTableRerollsOf(TowerRun run) =>
    run.tableKey == _towerTableKeyOf(run) ? run.tableRerolls : 0;

/// Rules 7: whether a card of the table on [run] was banished.
bool _towerTableBanishedOf(TowerRun run) =>
    run.tableKey == _towerTableKeyOf(run) && run.tableBanished;

/// Rules 7: a floor's second banish is kept under its floor plus this.
const int _towerBanishFloorStep = 1000;

/// The stall's boon for [run] at the merchant of [storeFloor]: three cards
/// (a skill, a die and a spell, as a boon floor's), drawn on
/// TowerStream.reroll. On rules 2, a Level Up table bought: no clan's card
/// (a stall's boon is no clan's), so its first place is a second skill
/// (rules 6: its third a spell, as the Level Up table's).
List<TowerReward> towerStallBoonFor(
        TowerRun run, TowerData data, int storeFloor, SimCharacter hero) =>
    towerRunOfferFor(run, data, storeFloor, hero,
        boon: true,
        levelUp: run.rules >= 2,
        random:
            towerRandom(run.seed, _stallDraw(storeFloor), TowerStream.reroll));

/// The cards dealt on [floor] of [run] (towerOfferFor with the run's state
/// and its perks): [hero] is the hero as it stands. Fourth card's extra
/// skill on the first [towerFourthCardTables] boon floors, Keen eye's step
/// on the first, Early word's sooner oath. [clansDue], [random], [avoid]
/// and [boon] as towerOfferFor's.
List<TowerReward> towerRunOfferFor(
  TowerRun run,
  TowerData data,
  int floor,
  SimCharacter hero, {
  bool clansDue = false,
  Random? random,
  Set<String> avoid = const {},
  bool boon = false,
  bool levelUp = false,
  bool levelUpOaths = true,
}) {
  // Rules 2's Level Up table (tower_levelup_loot.dart): Fourth card on the
  // climb's first [towerFourthCardTables] Level Ups, Keen eye on its first
  // (a stall's boon is neither).
  if (levelUp) {
    final rank = boon ? -1 : towerLevelUpsTaken(run);
    return towerOfferFor(
      seed: run.seed,
      floor: floor,
      hero: towerHeroView(run, hero),
      clanPool: boon ? const [] : run.clanPool,
      oathPool: boon ? const [] : run.oathPool,
      standing: towerStandingOf(run, data),
      halves: towerMergePartnersOf(data, merge: run.mergeRules),
      oathStanding: towerOathStandingOf(run, data),
      oathStep: towerOathStepOf(run),
      oathOpen: run.clanIds.isEmpty && towerOathsOpenIn(run),
      heat: run.heat,
      clans: data.clans,
      items: data.items,
      dice: data.dice,
      skills: data.skills,
      spells: data.spells,
      random: random ??
          towerRandom(run.seed, towerLevelUpDraw(run), TowerStream.boon),
      avoid: avoid,
      levelUp: true,
      levelUpOaths: levelUpOaths && !boon,
      rules: run.rules,
      extraSkills: run.wears(towerPerkFourthCard) &&
              rank >= 0 &&
              rank < towerFourthCardTables
          ? towerFourthCardExtra
          : 0,
      rarityBonus:
          towerKeenEyeRaisesRarity(run) && rank == 0 ? towerKeenEyeSteps : 0,
      oathSooner: run.wears(towerPerkEarlyWord) ? towerEarlyWordFloors : 0,
    );
  }
  final boons = towerBoonFloorsOf(run.heat).toList()..sort();
  final rank = boon ? -1 : boons.indexOf(floor);
  return towerOfferFor(
    seed: run.seed,
    floor: floor,
    hero: towerHeroView(run, hero),
    clanPool: run.clanPool,
    oathPool: run.oathPool,
    standing: towerStandingOf(run, data),
    halves: towerMergePartnersOf(data, merge: run.mergeRules),
    oathStanding: towerOathStandingOf(run, data),
    oathStep: towerOathStepOf(run),
    oathOpen: run.clanIds.isEmpty && towerOathsOpenIn(run),
    clansDue: clansDue,
    heat: run.heat,
    clans: data.clans,
    items: data.items,
    dice: data.dice,
    skills: data.skills,
    spells: data.spells,
    random: random,
    avoid: avoid,
    boon: boon,
    extraSkills: run.wears(towerPerkFourthCard) &&
            rank >= 0 &&
            rank < towerFourthCardTables
        ? towerFourthCardExtra
        : 0,
    rarityBonus:
        towerKeenEyeRaisesRarity(run) && rank == 0 ? towerKeenEyeSteps : 0,
    oathSooner: run.wears(towerPerkEarlyWord) ? towerEarlyWordFloors : 0,
  );
}

// ---------------------------------------------------------------------------
// Perks (marks, bought once after the tree, one worn a climb).

/// One perk of the marks shop (Narrative's names: `tower_perk_<id>` and
/// `tower_perk_<id>_line`).
class TowerPerk {
  const TowerPerk(this.id, this.cost);

  final String id;

  /// Its price in marks.
  final int cost;

  String get nameKey => 'tower_perk_$id';
  String get lineKey => 'tower_perk_${id}_line';

  /// Its line for a climb on [rules] (towerPerkLineKey).
  String lineKeyFor(int rules) => towerPerkLineKey(id, rules: rules);
}

/// The string key of perk [perkId]'s line on [rules]: rules 4 redesigned
/// the perks (tower_rules4.dart), so its line is `tower_perk_<id>_line_r4`;
/// rules 1 to 3 keep `tower_perk_<id>_line`.
String towerPerkLineKey(String perkId, {required int rules}) =>
    towerRoundTwoOf(rules)
        ? 'tower_perk_${perkId}_line_r4'
        : 'tower_perk_${perkId}_line';

const String towerPerkPurse = 'purse';
const String towerPerkDeepPockets = 'deep_pockets';
const String towerPerkEarlyWord = 'early_word';
const String towerPerkOldFriend = 'old_friend';
const String towerPerkSecondWind = 'second_wind';
const String towerPerkKeenEye = 'keen_eye';

/// Whether [run]'s Keen eye raises the first boon's rarity: rules 1 to 3
/// only. From rules 4 the perk was a better chest on the lower floors, and
/// from v2.10.433 it reads what every gamble card holds
/// (towerGambleHintOf), nothing else (Core's mechanics report: the chest
/// and the rarity cost a climb 2.3 points; the read +0.4).
bool towerKeenEyeRaisesRarity(TowerRun run) =>
    run.wears(towerPerkKeenEye) && !towerRoundTwoOf(run.rules);
const String towerPerkFreeHand = 'free_hand';
const String towerPerkFourthCard = 'fourth_card';

/// The eight perks, cheapest first (the note's prices +10 each, the user's
/// decision: 405 marks in all).
const List<TowerPerk> towerPerks = [
  TowerPerk(towerPerkPurse, 40),
  TowerPerk(towerPerkDeepPockets, 40),
  TowerPerk(towerPerkEarlyWord, 45),
  TowerPerk(towerPerkOldFriend, 50),
  TowerPerk(towerPerkSecondWind, 50),
  TowerPerk(towerPerkKeenEye, 55),
  TowerPerk(towerPerkFreeHand, 55),
  TowerPerk(towerPerkFourthCard, 70),
];

/// The perk of [id], or null.
TowerPerk? towerPerkOf(String id) {
  for (final p in towerPerks) {
    if (p.id == id) return p;
  }
  return null;
}

/// The perks worn on a climb, whatever is owned: one (the user's decision;
/// the Heat targets are read without perks).
const int towerPerkSlots = 1;

/// [ids] as a climb wears them: known perks, no repeat, the first
/// [towerPerkSlots] (a save or a list with more keeps the first).
List<String> towerWornPerks(Iterable<String> ids) {
  final out = <String>[];
  for (final id in ids) {
    if (out.length >= towerPerkSlots) break;
    if (towerPerkOf(id) != null && !out.contains(id)) out.add(id);
  }
  return out;
}

/// Purse: the coins in hand at the start.
const int towerPurseCoins = 5;

/// Deep pockets: potions more in the bag (towerBagCap 5 to 6).
const int _towerDeepPocketsPotions = 1;

/// Early word: the late oath this many floors sooner (15 to 12; 18 to 15
/// at Pyre).
const int towerEarlyWordFloors = 3;

/// Second wind: this share of max health back after a warden or a boss
/// won, on top of the floor's recovery.
const double towerSecondWindShare = .15;

/// Keen eye: the first boon table's skill this many rarity steps up (rules
/// 2: the first Level Up table's skill card).
const int towerKeenEyeSteps = 1;

/// Fourth card: the first this many boon tables show [towerFourthCardExtra]
/// card more (a skill); rules 2, the first Level Up tables.
const int towerFourthCardTables = 2;
const int towerFourthCardExtra = 1;

/// The most potions [run]'s bag holds: [towerBagCap], one more with Deep
/// pockets.
int towerBagCapOf(TowerRun run) =>
    towerBagCap +
    (run.wears(towerPerkDeepPockets) ? _towerDeepPocketsPotions : 0);

/// Second wind's share back after [run]'s floor (a warden or a boss; on
/// rules 4 every other floor too, towerSecondWindFloorShare), else 0.
double towerSecondWindShareOf(TowerRun run) => !run.wears(towerPerkSecondWind)
    ? 0
    : towerRewardKindOf(run, run.floor) != TowerFloorKind.fight
        ? towerSecondWindShare
        : towerRoundTwoOf(run.rules)
            ? towerSecondWindFloorShare
            : 0;

// ---------------------------------------------------------------------------
// Looks and bonuses.

/// One banner trim (no power): `tower_trim_<id>`.
class TowerTrim {
  const TowerTrim(this.id, this.cost);

  final String id;

  /// Its price in marks; 0, never sold ([towerAshTrim]).
  final int cost;

  String get nameKey => 'tower_trim_$id';
}

/// The five trims sold (10 marks each).
const List<TowerTrim> towerTrims = [
  TowerTrim('moth', 10),
  TowerTrim('stitch', 10),
  TowerTrim('brass', 10),
  TowerTrim('bone', 10),
  TowerTrim('lamp', 10),
];

/// The Ash trim: earned with a win at Ash (Heat 5), never sold.
const TowerTrim towerAshTrim = TowerTrim('ash', 0);

/// The trim of [id] (sold or Ash's), or null.
TowerTrim? towerTrimOf(String id) {
  if (id == towerAshTrim.id) return towerAshTrim;
  for (final t in towerTrims) {
    if (t.id == id) return t;
  }
  return null;
}

/// Marks for the first win of the top (the plain climb's), once.
const int towerFirstWinMarks = 30;

/// Marks for the first win at each Heat from 1, once each.
const int towerFirstHeatWinMarks = 20;

/// The bonus marks ended [run] adds to a record whose highest Heat won is
/// [heatWon] (TowerProgress.heatWon, read before the run): a win above it
/// is that Heat's first, paid [towerFirstHeatWinMarks] from Heat 1. The
/// first win of all is paid [towerFirstWinMarks], at whatever Heat it is
/// taken (Embers opens before any win), its Heat's own on top (#1842). Not
/// raised by Heat. 0 otherwise, and à la carte (towerIsCarte).
int towerFirstWinBonusOf(TowerRun run, int heatWon) =>
    run.status != TowerStatus.won ||
            towerIsCarte(run.heat) ||
            run.heat <= heatWon
        ? 0
        : (heatWon < 0 ? towerFirstWinMarks : 0) +
            (run.heat > 0 ? towerFirstHeatWinMarks : 0);

/// Everything the marks shop sells after the tree: the perks and the trims
/// (marks).
int get towerShopMarksTotal =>
    towerPerks.fold<int>(0, (n, p) => n + p.cost) +
    towerTrims.fold<int>(0, (n, t) => n + t.cost);
