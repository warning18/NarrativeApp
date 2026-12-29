// The Tower's clan pouches (rules 7, docs/proposals/tower-clan-pouches.md,
// on the card-types proposal's variant B, docs/proposals/tower-card-types.md):
// a table is dealt in two steps. First its pouches are shown
// ([towerPouchesOf]: TowerRun.atPouchStep, no card on the table); the
// player opens one ([towerOpenPouch]: TowerRun.pouch saved, its cards on
// TowerRun.offer); then takes a card as before (towerPick), refuses them all
// (Not now, a mark), or rerolls the opened pouch's cards (towerReroll).
//
// - The Level Up table: one pouch a clan of the run's pool (3 at most,
//   drawn by [_towerPouchStandingWeight] + standing when the pool holds
//   more). Each deals [_towerPouchCards] cards, each a skill, a stat or gear
//   by the clan's weights ([towerClanPouchSpecs]); taking one is the clan's
//   gift (standing and ripple, at [towerPouchOathPaceOn]). No gamble and no
//   stat-pick card on it.
// - The loot table: the Gear, Supplies and Purse pouches, a Gamble pouch in
//   place of one on rules 4's share of the tables ([towerGambleLayoutOn]).
//
// All of it behind [towerPouchOn] (off: [towerPouchLive]), read once when a
// climb begins (TowerRun.pouches): a climb dealt without pouches keeps
// rules 6's tables. Pure, as the rest of lib/data/tower/.

import 'tower_pace.dart';

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/loot_box.dart';
import '../sim_combat.dart' show SimCharacter;
import '../sim_growth.dart' show simSkillScore;
import 'tower_clans.dart';
import 'tower_coins.dart';
import 'tower_floors.dart';
import 'tower_hero.dart';
import 'tower_levelup_loot.dart';
import 'tower_rare_cards.dart'
    show
        towerDealRareCards,
        towerFillerDeadBundles,
        towerFillerGearOf,
        towerIsRareCard,
        towerMergePartnersOf;
import 'tower_rewards.dart';
import 'tower_rules4.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

// ---------------------------------------------------------------------------
// The switches.

/// The first rules that may deal pouches.
const int towerPouchRules = towerKnobRules;

/// The pouches in the app: on since v2.10.82 (the user's call, after QA's
/// rules 9 sweep, docs/qa/tower-pouch-2.10.81.md: on 14.95 against off
/// 11.40, every forced pouch viable, the clans even). Read once when a
/// climb begins and saved with it (TowerRun.pouches): a climb begun before
/// keeps the tables it began with.
const bool towerPouchLive = true;

/// Tests and the simulator only: the pouches on (true) or off (false)
/// whatever [towerPouchLive] says; null, as it says.
@visibleForTesting
bool? towerPouchOverride;

/// Whether a climb beginning now on rules 7 deals pouches.
bool get towerPouchOn => towerPouchOverride ?? towerPouchLive;

/// Tests and the simulator only: the loot's pouches forced on or off in
/// place of their setting (on); null, as it says.
@visibleForTesting
bool? towerLootPouchOverride;

/// The loot's pouches (Gear, Supplies, Purse, Gamble) with the clans'
/// (on, as asked). Measured (seeds 1 to 2000, events on, every unlock, Heat
/// 0): the clans' pouches alone take the top to 10.8% (rules 7 without
/// pouches 12.7%), the loot's pouches with them to 23.4% (a Gear pouch's
/// three pieces to choose from every floor). Off, a climb with pouches
/// deals rules 6's loot table.
///
/// Whether a climb beginning now with pouches deals the loot's too. On,
/// unless [towerLootPouchOverride] says otherwise.
bool get towerLootPouchOn => towerLootPouchOverride ?? true;

/// Switch 1, the oath's pace: the share of a pouch card's standing (and
/// its ripple) the clan gains. 1.0 is the pouch as built: with every unlock
/// 79% of the climbs sworn, the oath's median floor 11 (the clans' pouches
/// alone; the proposal's 82% and 11). The user's call is slowed, back to
/// rules 6 (64% sworn, floor 15): at .5, 66.5% and floor 15 (no unlocks
/// 10.3% and 15; rules 6 12.9% and 15). With the loot's pouches too, 77% and
/// 15: more climbs live to the late oath of floor 15.
const double towerPouchOathPace = .5;

/// [towerPouchOathPace]'s value for the pouch as built (no slowing).
const double towerPouchOathPaceAsBuilt = 1.0;

/// Tests and the simulator only: the oath's pace in place of
/// [towerPouchOathPace]; null, as it says.
@visibleForTesting
double? towerPouchOathPaceOverride;

/// The oath's pace in force.
double get towerPouchOathPaceOn =>
    towerPouchOathPaceOverride ?? towerPouchOathPace;

/// How the Gamble pouch lies (switch 2, the card-types proposal's open
/// question).
enum TowerGambleLayout {
  /// One card face down among two face up (the user's call): rules 4's
  /// gamble card and its numbers.
  oneAmongTwo,

  /// Three cards face down, Perception reading each.
  threeFaceDown,
}

/// The Gamble pouch's layout (the user's call: one among two).
const TowerGambleLayout towerGambleLayout = TowerGambleLayout.oneAmongTwo;

/// Tests and the simulator only: the layout in place of
/// [towerGambleLayout]; null, as it says.
@visibleForTesting
TowerGambleLayout? towerGambleLayoutOverride;

/// The Gamble pouch's layout in force.
TowerGambleLayout get towerGambleLayoutOn =>
    towerGambleLayoutOverride ?? towerGambleLayout;

/// Switch 3, the weak gift branches' follow-up (the proposal's "best skill
/// first"): a clan pouch's first skill card is the better (simSkillScore)
/// of the clan's gift and a skill of the Tower's pool, the other its next.
/// Off (the user's call: the branches are buffed in their own PR).
const bool towerPouchBetterGiftFirst = false;

/// Tests and the simulator only: in place of [towerPouchBetterGiftFirst];
/// null, as it says.
@visibleForTesting
bool? towerPouchBetterGiftFirstOverride;

/// Whether the better gift is dealt first.
bool get towerPouchBetterGiftFirstOn =>
    towerPouchBetterGiftFirstOverride ?? towerPouchBetterGiftFirst;

// ---------------------------------------------------------------------------
// The clans' pouches.

/// What one clan's pouch deals (the proposal's table): the weights of a
/// skill, a stat and a gear card, its two stats, the gear slots it leans
/// to (empty: every slot alike) and whether its skill cards may be spells.
class TowerPouchSpec {
  const TowerPouchSpec({
    required this.skill,
    required this.stat,
    required this.gear,
    required this.stats,
    this.slots = const {},
    this.magic = false,
  });

  final int skill;
  final int stat;
  final int gear;
  final List<String> stats;
  final Set<String> slots;
  final bool magic;
}

/// The six clans' pouches (docs/proposals/tower-clan-pouches.md, "The
/// pouch weights").
const Map<String, TowerPouchSpec> towerClanPouchSpecs = {
  'dominion': TowerPouchSpec(
    skill: 50,
    stat: 20,
    gear: 30,
    stats: ['strength', 'intelligence'],
    slots: {'Weapon'},
    magic: true,
  ),
  'vigil': TowerPouchSpec(
    skill: 25,
    stat: 30,
    gear: 45,
    stats: ['constitution', 'perception'],
    slots: {'Top', 'Head', 'Bottom'},
  ),
  'compact': TowerPouchSpec(
    skill: 25,
    stat: 15,
    gear: 60,
    stats: ['strength', 'constitution'],
  ),
  'mire': TowerPouchSpec(
    skill: 40,
    stat: 25,
    gear: 35,
    stats: ['dexterity', 'wisdom'],
    slots: {'Foot'},
  ),
  'crows': TowerPouchSpec(
    skill: 45,
    stat: 15,
    gear: 40,
    stats: ['dexterity', 'luck'],
    slots: {'Weapon'},
    magic: true,
  ),
  'penitents': TowerPouchSpec(
    skill: 35,
    stat: 35,
    gear: 30,
    stats: ['wisdom', 'constitution'],
    slots: {'Top', 'Head'},
    magic: true,
  ),
};

/// A clan with no spec of its own deals by this one.
const TowerPouchSpec _towerDefaultPouchSpec = TowerPouchSpec(
  skill: 40,
  stat: 30,
  gear: 30,
  stats: [],
);

/// The cards a pouch deals (Fourth card: one more on the climb's first
/// towerFourthCardTables Level Ups, and on the loot as rules 4's).
const int _towerPouchCards = 3;

/// The clans' pouches a Level Up shows at most; a pool of more draws them,
/// each weighted [_towerPouchStandingWeight] + its standing.
const int _towerPouchesShown = 3;
const int _towerPouchStandingWeight = 2;

/// Whether a clan's pouch draws a gear card by its weight ([TowerPouchSpec]
/// .gear). Off: the gear lives on the loot's Gear pouch, and a clan's
/// pouch draws a skill or a stat card by their weights (a gear card only
/// when neither is left). As built the Level Up's gear card was dealt
/// 30,667 times over QA's sweep and taken 2.1% (QA, tower-pouch-sweep-
/// 2.10.62.md); a gear card a tier higher was taken 3.4% of the Level Ups
/// (2.8% as built; the bot takes a skill first). Cut, the clans' pouches
/// alone 9.62% top (9.78% with it; every unlock, Heat 0, seeds 1 to 4000),
/// with the bot's K6 12.35% (12.32%).
const bool towerPouchGearCard = false;

/// A gear card's weight on the clan's slots, times this.
const int _towerPouchSlotBias = 3;

/// In a magic clan's pouch, a skill card (not its gift) is a spell of the
/// hero's calling one time in this many.
const int _towerPouchSpellOdds = 3;

/// The clan's die takes a card of its pouch this share of the time, from
/// this standing, unless the hero owns it.
const double towerPouchDieChance = .25;
const int towerPouchDieStanding = 5;

/// The clans' stat cards a climb deals at most; each counts toward the
/// stat's nudge cap, never the climb's (towerNudgeOn).
const int towerStatCardCap = 4;

// ---------------------------------------------------------------------------
// The calling pass (the pouches only: a climb without them never reads it).
//
// With the pouches on (clans' and loot's), every unlock, Heat 0, seeds 1 to
// 4000 pooled, the callings' tops ran 19.3% (cleric), 17.9% (warrior),
// 12.4% (mage), 11.9% (rogue), 10.7% (ranger): 8.6 points apart (the
// clans' alone 9.5, the pouches off 2.5). Two causes:
// - the clans' stat cards: the bot takes one of its damage stat first, so
//   it opens the clans that deal it; a cleric's Intelligence (its damage stat)
//   lifted it, a ranger's Dexterity drew it from Dominion's better gifts
//   (the clans' alone, no stat card: cleric 16.7% to 13.8%, ranger 7.3% to
//   13.1%, the spread 9.5 to 2.8);
// - the Gear pouch: a warrior gains the most from gear (the clans' alone
//   13.7%, with the loot's 19.3% without stat cards), a rogue the least
//   (13.7% to 12.2%).
// With the pass, the pouches on 14.72% (off 11.95%), the callings 15.9%
// (rogue), 15.8% (cleric), 15.5% (warrior), 13.8% (mage), 12.6% (ranger):
// 3.3 points; the clans' alone 13.38% (3.8 points); Heat 3 4.72% (off
// 3.17%, as built 4.08%).

/// The callings a clan's stat card never gives their damage stat
/// (SimCharacter.preferredStat): the clan's other stat only.
const Set<String> towerStatCardOffDamageStat = {'cleric', 'mage', 'ranger'};

/// The Gear pouch's pieces [towerGearPouchFewer] takes off, by calling
/// (the others: [towerGearPouchFewer]): a rogue's and a warrior's pouch
/// shows the loot table's three pieces.
const Map<String, int> _towerGearPouchFewerByCalling = {
  'rogue': 0,
  'warrior': 0,
};

/// The chest tiers under the table's a calling's first Gear pouch piece is
/// drawn (the others: 0, at the tier): a warrior's three pieces all a step
/// down.
const Map<String, int> _towerGearPouchFirstDropByCalling = {'warrior': 1};

/// [towerStatCardOffDamageStat] on a climb at the oath's own pace
/// (TowerRun.clanOathPace, v2.10.450, the user's "clans do not propose
/// intelligence for mages"): the mage's damage stat is dealt again (only
/// the Dominion's card holds Intelligence); the cleric and the ranger keep
/// the balance choice.
const Set<String> towerStatCardOffDamageStatPace = {'cleric', 'ranger'};

/// Whether a clan's stat card may give a hero of [professionId] [stat],
/// [preferredStat] its damage stat ([towerStatCardOffDamageStat]; on a
/// [pace] climb [towerStatCardOffDamageStatPace]).
bool towerStatCardGives(
  String professionId,
  String preferredStat,
  String stat, {
  bool pace = false,
}) =>
    !((pace ? towerStatCardOffDamageStatPace : towerStatCardOffDamageStat)
            .contains(professionId) &&
        stat == preferredStat);

/// The stats a clan's stat [card] lets a hero of [professionId] choose
/// between: on a [pace] climb (v2.10.450) every stat of the card's clan the
/// calling may take ([towerStatCardGives]), the chosen one honoured
/// (towerPickRules2); before, the card's own stat alone.
List<String> towerClanStatChoices(
  String clanId,
  String cardStat,
  String professionId,
  String preferredStat, {
  bool pace = false,
}) {
  if (!pace) return [cardStat];
  final choices = [
    for (final s in towerClanPouchSpecs[clanId]?.stats ?? const <String>[])
      if (towerStatCardGives(professionId, preferredStat, s, pace: true)) s,
  ];
  return choices.isEmpty ? [cardStat] : choices;
}

/// The pieces taken off a climb of [professionId]'s Gear pouch.
int towerGearPouchFewerOf(String professionId) =>
    _towerGearPouchFewerByCalling[professionId] ?? towerGearPouchFewer;

/// The chest tiers under the table's a climb of [professionId]'s first
/// Gear pouch piece is drawn.
int towerGearPouchFirstDropOf(String professionId) =>
    _towerGearPouchFirstDropByCalling[professionId] ?? 0;

// ---------------------------------------------------------------------------
// The loot's pouches.

/// The Gear pouch on the loot table (with [towerLootPouchOn]). Off, the
/// loot table shows Supplies and Purse (a Gamble in one's place as ever):
/// the climb then finds almost no gear (every unlock, Heat 0, seeds 1 to
/// 4000: the top 0.4%).
const bool towerGearPouchLive = true;

/// Tests and the simulator only (QA's ablation): in place of
/// [towerGearPouchLive]; null, as it says.
@visibleForTesting
bool? towerGearPouchOverride;

/// Whether the loot table shows its Gear pouch.
bool get towerGearPouchOn => towerGearPouchOverride ?? towerGearPouchLive;

/// The Gear pouch's pieces: the loot table's cards (towerLootCardsOf: 3, 4
/// with Fourth card) less this many. As built it showed three pieces at
/// the table's tier every floor, the whole of the pouches' gain: with every
/// unlock, Heat 0, seeds 1 to 4000 pooled, the bot's top 22.43% (pouches
/// off 11.95%, the clans' alone 9.78%). Measured with the clans' changes
/// below ([towerPouchGearCard] off, the bot's K6), the pouches on 25.95%:
/// - two pieces at the table's tier: 19.05%;
/// - three, one at the tier and two a tier lower: 16.35%;
/// - two, one at the tier and one a tier lower (this): 14.32%;
/// - three, all a tier lower: 11.97%;
/// - three, the third a tier lower, and no Gear pouch the floor after a
///   piece of gear was taken: 15.62% (one at the tier: 12.30%).
/// The user's call: the pouches about 3 points over off. With this, on
/// rules 8: the pouches on 14.32% (seeds 1 to 2000 15.00%, 2001 to 4000
/// 13.65%), the clans' alone 12.35%, off 11.95%; Heat 3 4.45% (off 3.42%);
/// no unlocks 0.57%; Dominion opened 27% of the clan pouches (18% dealt),
/// the Penitents 11% (15%); the Gear pouch 37% of the loot pouches opened.
const int towerGearPouchFewer = 1;

/// The Gear pouch's pieces after the first are drawn this many chest tiers
/// under the table's (wooden stays wooden): one piece at the tier the
/// table shows, the others a step down.
const int towerGearPouchTierDrop = 1;

// Gear in every loot pouch (the Manager's brief after QA's re-sweep,
// docs/qa/tower-pouch-2.10.72.md: the pouch step had one right answer, the
// Gear pouch, as a climb finds almost no gear elsewhere). Every unlock,
// Heat 0, seeds 1 to 4000, the calling pass on, the bot's top and forced
// to one loot pouch whenever it is dealt (playTowerRun's pouchChoice):
// - as built: the bot 14.72%, always Gear 11.00%, always Supplies 0.70%,
//   always Purse 0.07% (off 11.95%);
// - a piece a tier under in the Supplies and the Purse: 15.15 / 10.97 /
//   7.50 / 3.00%;
// - a piece at the tier in each: 14.62 / 11.05 / 10.88 / 5.35% (twice the
//   coins in the Purse: 5.70%; coins are not what it lacks);
// - this, a piece at the tier in the Supplies, two a tier under in the
//   Purse: 15.10 / 11.07 / 10.90 / 7.67% (two at the tier in the Purse
//   too: 15.10 / 11.07 / 10.93 / 10.78%, but the Purse then holds the
//   Gear pouch's pieces and a purse besides).
// Each pouch keeps its trade: the Gear pouch the table's best piece and a
// choice of slot, the Supplies potions and one piece, the Purse coins and
// two lesser pieces.

/// The Supplies pouch: its last bundle is a piece of gear at the table's
/// tier (a warrior's a tier under, [towerGearPouchFirstDropOf]).
const bool towerSuppliesGear = true;

/// The Supplies pouch's bundle ids at [tier] for [run]: _towerPouchSupplies.
/// With the filler cut (rules 10, the user's cut B: refilled), a dead
/// bundle (towerFillerDeadBundles) is left out and the bundles after it
/// move up: the tier's third bundle (the one that leans to antidotes) takes
/// its place, and the gear piece ([towerSuppliesGear]) is added after it in
/// place of replacing it, so the pouch keeps its three cards.
List<String> towerSuppliesOf(TowerRun run, ChestTier tier) {
  final ids = [
    for (final (p, a) in _towerPouchSupplies[tier.index]) towerBundleId(p, a),
  ];
  return [
    for (final id in ids)
      if (!run.fillerCut || !towerFillerDeadBundles.contains(id)) id,
  ];
}

/// The Purse pouch: its small and middle purses are this many pieces of
/// gear, [towerPurseGearDrop] chest tiers under the table's; the large
/// purse and its catch stay.
const int towerPursePieces = 2;
const int towerPurseGearDrop = 1;

/// The Supplies pouch's bundles by chest tier (wooden to void): the loot
/// table's two (towerLootBundles) and one that leans to antidotes.
const List<List<(int, int)>> _towerPouchSupplies = [
  [(1, 0), (0, 1), (0, 2)],
  [(1, 1), (2, 0), (0, 2)],
  [(3, 0), (2, 1), (1, 2)],
  [(4, 0), (3, 1), (2, 2)],
  [(4, 1), (5, 0), (3, 2)],
];

/// The Purse pouch: a small purse (the loot's, towerPurseCoinsOf), a
/// middle one ([_towerPurseMiddleExtra] more) and a large one (twice the
/// small and [_towerPurseLargeExtra] more) with a catch: [towerPurseCatchShare]
/// of max health lost when taken.
const int _towerPurseMiddleExtra = 1;
const int _towerPurseLargeExtra = 2;
const double towerPurseCatchShare = .10;

/// The large purse's id (TowerReward.id of its purse card).
const String towerPurseCatchId = 'catch';

/// What a pouch holds.
enum TowerPouchKind { clan, gear, supplies, purse, gamble }

/// One pouch of a table ([towerPouchesOf]): what the pouch screen shows
/// before it is opened.
class TowerPouch {
  const TowerPouch({
    required this.kind,
    required this.id,
    this.standing = 0,
    this.spec,
    this.hasGift = false,
    this.die = false,
    this.tier = 0,
  });

  final TowerPouchKind kind;

  /// The clan's id, or the loot pouch's kind's name ('gear', 'supplies',
  /// 'purse', 'gamble'): what TowerRun.pouch saves once it is opened.
  final String id;

  /// A clan's: its standing with the run now (0 to towerOathStep).
  final int standing;

  /// A clan's: its weights, stats, slots and spells (the hint).
  final TowerPouchSpec? spec;

  /// A clan's: it has a gift for the hero (a skill card is sure).
  final bool hasGift;

  /// A clan's: its die may be in it (standing [towerPouchDieStanding] or
  /// more, the hero not owning it).
  final bool die;

  /// A loot pouch's chest tier (ChestTier's index), its cards' tier.
  final int tier;

  /// The clan whose pouch it is, '' for a loot pouch.
  String get clan => kind == TowerPouchKind.clan ? id : '';

  bool get isGamble => kind == TowerPouchKind.gamble;

  @override
  bool operator ==(Object other) =>
      other is TowerPouch &&
      other.kind == kind &&
      other.id == id &&
      other.standing == standing &&
      other.hasGift == hasGift &&
      other.die == die &&
      other.tier == tier;

  @override
  int get hashCode => Object.hash(kind, id, standing, hasGift, die, tier);

  @override
  String toString() => 'TowerPouch(${kind.name} $id)';
}

/// The chest tier (ChestTier's index) [pouch] of [run]'s table really
/// deals its cards at, for its look before it is opened (UX's "better
/// pouch"; the seal promises the pouch's best piece, the Manager's call of
/// 28 December 2026: a Gear pouch's later pieces are a tier under it by
/// design, [towerGearPouchTierDrop]): the Gear pouch's first piece (the table's tier, a warrior's a
/// tier under: [towerGearPouchFirstDropOf]), the Supplies' piece (the
/// table's tier, a warrior's a tier under: its bundles are at the table's,
/// the seal true for the whole pouch, QA's finding of 2.10.543), the Purse's
/// pieces ([towerPurseGearDrop] under, or the
/// calling's drop when larger). Null for a Gamble or a clan's pouch, which
/// deal at no tier. Read-only, as towerDealPouch deals it. A deep Treasure
/// of the Descent (rules 35, descentTreasureCards) may still swap one card
/// of the Gear pouch for its step up, a piece, not a tier.
int? towerPouchDealtTierOf(TowerRun run, TowerPouch pouch) {
  final tier = pouch.tier.clamp(0, ChestTier.values.length - 1);
  int under(int drop) => (tier - drop).clamp(0, tier);
  return switch (pouch.kind) {
    TowerPouchKind.gear => under(towerGearPouchFirstDropOf(run.professionId)),
    TowerPouchKind.supplies => under(
        towerGearPouchFirstDropOf(run.professionId),
      ),
    TowerPouchKind.purse => under(
        max(towerPurseGearDrop, towerGearPouchFirstDropOf(run.professionId)),
      ),
    TowerPouchKind.gamble || TowerPouchKind.clan => null,
  };
}

/// The pouches of [run]'s table (TowerRun.table, a climb dealing pouches):
/// on the loot table Gear, Supplies and Purse, a Gamble pouch in place of
/// one on towerGambleLootChance of the tables (its place drawn); on a Level
/// Up table the clans' (all of a pool of [_towerPouchesShown] or fewer, in
/// the pool's order; else that many drawn by [_towerPouchStandingWeight] +
/// standing). The same on a reload. Empty for a climb without pouches or
/// off those tables.
List<TowerPouch> towerPouchesOf(
  TowerRun run,
  TowerData data, {
  SimCharacter? hero,
}) {
  if (!run.pouches || run.status != TowerStatus.choosing) return const [];
  if (run.table == TowerTableKind.loot && !run.lootPouches) return const [];
  switch (run.table) {
    case TowerTableKind.loot:
      final built = hero ?? towerHeroOf(run, data);
      final tier = _lootTierOf(run, data, built);
      final pouches = [
        for (final kind in [
          if (towerGearPouchOn) TowerPouchKind.gear,
          TowerPouchKind.supplies,
          TowerPouchKind.purse,
        ])
          TowerPouch(kind: kind, id: kind.name, tier: tier.index),
      ];
      final random = towerRandom(run.seed, run.floor * 8, TowerStream.gamble);
      final roll = random.nextDouble();
      final at = random.nextInt(pouches.length);
      if (roll < towerGambleLootChance) {
        pouches[at] = TowerPouch(
          kind: TowerPouchKind.gamble,
          id: TowerPouchKind.gamble.name,
          tier: tier.index,
        );
      }
      return pouches;
    case TowerTableKind.levelUp:
      if (run.clanPool.isEmpty) return const [];
      final standing = towerStandingOf(run, data);
      final built = hero ?? towerHeroOf(run, data);
      final view = towerHeroView(run, built);
      List<String> clans;
      if (run.clanPool.length <= _towerPouchesShown) {
        clans = run.clanPool;
      } else {
        final random = towerRandom(
          run.seed,
          3000 + towerLevelUpDraw(run),
          TowerStream.boon,
        );
        final left = [...run.clanPool];
        clans = [];
        while (clans.length < _towerPouchesShown && left.isNotEmpty) {
          final total = left.fold<int>(
            0,
            (n, c) => n + _towerPouchStandingWeight + (standing[c] ?? 0),
          );
          var r = random.nextInt(total);
          var i = 0;
          for (; i < left.length - 1; i++) {
            r -= _towerPouchStandingWeight + (standing[left[i]] ?? 0);
            if (r < 0) break;
          }
          clans.add(left.removeAt(i));
        }
        clans = [
          for (final c in run.clanPool)
            if (clans.contains(c)) c,
        ];
      }
      return [
        for (final clan in clans)
          TowerPouch(
            kind: TowerPouchKind.clan,
            id: clan,
            standing: standing[clan] ?? 0,
            spec: towerClanPouchSpecs[clan] ?? _towerDefaultPouchSpec,
            hasGift: _giftsOf(run, data, view, clan, standing).isNotEmpty,
            die: _dieOf(run, clan, data, built, standing[clan] ?? 0) != null,
          ),
      ];
    default:
      return const [];
  }
}

/// [run] with pouch [index] of its table opened ([TowerRun.atPouchStep]):
/// its cards dealt to TowerRun.offer (the gamble's outcomes saved apart),
/// TowerRun.pouch saved. [run] as it is off the pouch step or for an index
/// with no pouch. [hero], when given, is [run]'s hero already built.
TowerRun towerOpenPouch(
  TowerRun run,
  TowerData data,
  int index, {
  SimCharacter? hero,
}) {
  if (!run.atPouchStep) return run;
  final built = hero ?? towerHeroOf(run, data);
  final pouches = towerPouchesOf(run, data, hero: built);
  if (index < 0 || index >= pouches.length) return run;
  final pouch = pouches[index];
  final dealt = towerDealPouch(
    run,
    data,
    built,
    pouch,
    random: towerRandom(run.seed, _pouchDraw(run), TowerStream.boon),
  );
  // Rules 10 (the user's option A): a Level Up's rare or fuse card comes
  // last in whichever clan pouch is opened. Its roll is the table's
  // (towerDealRareCards: the floor and the Level Up's number on
  // TowerStream.rare, not the pouch), so every pouch of the table holds the
  // same one, and a reload deals it again.
  final offer = run.table == TowerTableKind.levelUp
      ? towerDealRareCards(run, dealt.offer, built, data)
      : dealt.offer;
  return run.copyWith(
    pouch: pouch.id,
    offer: offer,
    gambleOutcome: dealt.outcome,
    clearGamble: dealt.outcome == null,
    gambleOutcomes: dealt.outcomes,
  );
}

/// The draw of [run]'s pouch opened now (TowerStream.boon, apart from the
/// rules 2 Level Up table's): its floor and its table, so a reload deals
/// the same.
int _pouchDraw(TowerRun run) =>
    5000 +
    run.floor * 64 +
    (run.table == TowerTableKind.levelUp ? 1 + towerLevelUpsTaken(run) : 0);

/// The cards of [run]'s opened pouch drawn again with [random] (towerReroll
/// on a pouch): the cards shown kept off while others are left.
({
  List<TowerReward> offer,
  TowerGambleOutcome? outcome,
  List<TowerGambleOutcome> outcomes,
}) towerRedrawPouch(
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  Random random,
) {
  final id = run.pouch;
  final pouch = id == null
      ? null
      : TowerPouch(
          kind: run.table == TowerTableKind.levelUp
              ? TowerPouchKind.clan
              // A name this version doesn't know (a save from a later
              // one): the supplies' pouch.
              : towerEnumOr(TowerPouchKind.values, id, TowerPouchKind.supplies),
          id: id,
          tier: _lootTierOf(run, data, hero).index,
        );
  if (pouch == null) return (offer: run.offer, outcome: null, outcomes: []);
  final dealt = towerDealPouch(
    run,
    data,
    hero,
    pouch,
    random: random,
    avoid: {for (final c in run.offer) c.id},
  );
  // Rules 10's rare and fuse cards stay, last, as on a plain table.
  final kept = [
    for (final c in run.offer)
      if (towerIsRareCard(c)) c,
  ];
  if (kept.isEmpty) return dealt;
  return (
    offer: [...dealt.offer, ...kept],
    outcome: dealt.outcome,
    outcomes: dealt.outcomes,
  );
}

/// The cards [pouch] of [run]'s table deals [hero], drawn with [random];
/// [avoid] (a reroll's last cards) kept off while others are left. A Gamble
/// pouch's face-down outcomes: [outcome] for one card among two
/// (TowerRun.gambleOutcome), [outcomes] for three (TowerRun.gambleOutcomes).
({
  List<TowerReward> offer,
  TowerGambleOutcome? outcome,
  List<TowerGambleOutcome> outcomes,
}) towerDealPouch(
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  TowerPouch pouch, {
  required Random random,
  Set<String> avoid = const {},
}) {
  final tier = ChestTier.values[pouch.tier.clamp(0, ChestTier.values.length)];
  switch (pouch.kind) {
    case TowerPouchKind.clan:
      return (
        offer: _clanCards(run, data, hero, pouch.id, random, avoid),
        outcome: null,
        outcomes: const <TowerGambleOutcome>[],
      );
    case TowerPouchKind.gear:
      return (
        // Rules 35: a deep Treasure's step up (descentTreasureCards).
        offer: descentTreasureCards(
          run,
          data,
          hero,
          _gearCards(
            run,
            data,
            hero,
            tier,
            random,
            avoid,
            count:
                towerLootCardsOf(run) - towerGearPouchFewerOf(run.professionId),
            firstDrop: towerGearPouchFirstDropOf(run.professionId),
          ),
        ),
        outcome: null,
        outcomes: const <TowerGambleOutcome>[],
      );
    case TowerPouchKind.supplies:
      TowerReward bundle(String id) =>
          TowerReward(TowerRewardKind.bundle, id: id, amount: tier.index);
      final full = _towerPouchSupplies[tier.index].length;
      var bundles = [for (final id in towerSuppliesOf(run, tier)) bundle(id)];
      final piece = towerSuppliesGear
          ? _gearCards(
              run,
              data,
              hero,
              tier,
              random,
              avoid,
              count: 1,
              firstDrop: towerGearPouchFirstDropOf(run.professionId),
            )
          : const <TowerReward>[];
      if (piece.isNotEmpty) {
        // A dead bundle left out (the filler cut): the piece fills its
        // place; else it takes the last bundle's.
        if (bundles.length < full) {
          bundles.add(piece.first);
        } else {
          bundles[bundles.length - 1] = piece.first;
        }
      }
      // No piece to fill a dead bundle's place: the tier's bundles as they
      // stand, the dead one too (three cards as ever).
      if (bundles.length < full) {
        bundles = [
          for (final (p, a) in _towerPouchSupplies[tier.index])
            bundle(towerBundleId(p, a)),
        ];
      }
      return (
        offer: bundles,
        outcome: null,
        outcomes: const <TowerGambleOutcome>[],
      );
    case TowerPouchKind.purse:
      final small = towerPurseCoinsOf(tier, run.floor);
      final purses = [
        TowerReward(TowerRewardKind.purse, amount: small),
        TowerReward(
          TowerRewardKind.purse,
          amount: small + _towerPurseMiddleExtra,
        ),
        TowerReward(
          TowerRewardKind.purse,
          id: towerPurseCatchId,
          amount: 2 * small + _towerPurseLargeExtra,
        ),
      ];
      if (towerPursePieces > 0) {
        final pieces = _gearCards(
          run,
          data,
          hero,
          tier,
          random,
          avoid,
          count: min(towerPursePieces, purses.length - 1),
          firstDrop: max(
            towerPurseGearDrop,
            towerGearPouchFirstDropOf(run.professionId),
          ),
        );
        // The middle purse first, then the small one.
        for (var i = 0; i < pieces.length; i++) {
          purses[i == 0 ? 1 : 0] = pieces[i];
        }
      }
      return (
        offer: purses,
        outcome: null,
        outcomes: const <TowerGambleOutcome>[],
      );
    case TowerPouchKind.gamble:
      if (towerGambleLayoutOn == TowerGambleLayout.threeFaceDown) {
        return (
          offer: List.filled(
            _towerPouchCards,
            const TowerReward(TowerRewardKind.gamble),
          ),
          outcome: null,
          outcomes: [
            for (var i = 0; i < _towerPouchCards; i++)
              towerDrawGambleOutcome(
                towerGambleLootWeightsOf(run),
                random.nextInt(1 << 30),
              ),
          ],
        );
      }
      final faceUp = towerRunLootFor(
        run,
        data,
        hero,
        random: random,
        avoid: avoid,
      ).take(_towerPouchCards - 1).toList();
      final at = random.nextInt(faceUp.length + 1);
      final outcome = towerDrawGambleOutcome(
        towerGambleLootWeightsOf(run),
        random.nextInt(1 << 30),
      );
      return (
        offer: [...faceUp]
          ..insert(at, const TowerReward(TowerRewardKind.gamble)),
        outcome: outcome,
        outcomes: const <TowerGambleOutcome>[],
      );
  }
}

/// What the back of face-down card [index] of [run]'s table tells [hero]
/// (towerGambleHintOf for one card; a Gamble pouch of three reads each).
TowerGambleHint towerGambleHintAt(TowerRun run, SimCharacter hero, int index) {
  if (run.gambleOutcomes.length != run.offer.length) {
    return towerGambleHintOf(run, hero);
  }
  if (index < 0 ||
      index >= run.offer.length ||
      run.offer[index].kind != TowerRewardKind.gamble) {
    return TowerGambleHint.none;
  }
  final outcome = run.gambleOutcomes[index];
  if (hero.perception >= towerGambleHintKind) return TowerGambleHint.kind;
  if (hero.perception >= towerGambleHintGood) {
    return towerGambleIsGood(outcome)
        ? TowerGambleHint.good
        : TowerGambleHint.bad;
  }
  return TowerGambleHint.none;
}

/// The clan stat cards [run] has taken (at most [towerStatCardCap]).
int towerStatCardsTaken(TowerRun run) => [
      for (final cards in run.levelUps.values)
        for (final c in cards)
          if (c != null &&
              c.kind == TowerRewardKind.statPick &&
              c.clan.isNotEmpty)
            c,
    ].length;

// ---------------------------------------------------------------------------
// The deals.

ChestTier _lootTierOf(TowerRun run, TowerData data, SimCharacter hero) {
  final context = towerLootContextOf(
    towerFloorOf(run, data),
    luck: hero.luck,
    ownedItemIds: hero.ownedItemIds,
    preferredScalingStat: _scalingStatOf(run, data),
    tierBonus: towerLootTierBonusOf(run),
  );
  return towerLootTierFor(
    context,
    towerRandom(run.seed, run.floor, TowerStream.spoils),
  );
}

String _scalingStatOf(TowerRun run, TowerData data) =>
    (data.professions[run.professionId] as Map?)?['preferredScalingStat']
        ?.toString() ??
    '';

/// Where a gear pouch's piece is drawn when its own tier holds none.
enum TowerGearFallback {
  /// Nowhere: the pouch comes short (as before; tests and the study only).
  none,

  /// The table's tier, then the tiers above it, then those below.
  up,

  /// The tiers below the piece's own first, then the table's tier, then
  /// those above it: never a better piece than the table's unless nothing
  /// else is left.
  down,
}

/// Tests and the simulator only: the gear pouch's fallback.
@visibleForTesting
TowerGearFallback towerGearPouchFallback = TowerGearFallback.up;

/// Tests and the study only: how often a pouch piece came from another tier
/// than its own ('up', 'down'), a Rare or Relic from over its table
/// ('rareOver'), one under the tier the pouch is told at ('underTold').
@visibleForTesting
final Map<String, int> debugGearFallback = {};

/// Tests only: the tier (ChestTier's index) each piece of the last pouch
/// dealt came from, in its order.
@visibleForTesting
final List<int> debugGearTiersDealt = [];

/// [count] pieces of gear for [run] (the Gear pouch's: towerLootCardsOf
/// less [towerGearPouchFewerOf]), the first [firstDrop] chest tiers under
/// [tier], the others [towerGearPouchTierDrop] under it, each
/// of a slot not on the pouch yet while one is left, none owned, none twice.
/// A piece whose tier holds none falls back ([towerGearPouchFallback]).
List<TowerReward> _gearCards(
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  ChestTier tier,
  Random random,
  Set<String> avoid, {
  required int count,
  required int firstDrop,
}) {
  final context = towerLootContextOf(
    towerFloorOf(run, data),
    luck: hero.luck,
    ownedItemIds: hero.ownedItemIds,
    preferredScalingStat: _scalingStatOf(run, data),
    tierBonus: towerLootTierBonusOf(run),
  );
  // The tiers a card is drawn from, the one it is dealt at first: when no
  // piece is left there (the hero owns them all, the lower rarities aged
  // out late in a climb), the table's own tier, then the tiers above it,
  // then those below, so the pouch keeps its count (QA's issue: floor 28's
  // Carver gear pouch opened empty, the Descent's held fewer from depth 13).
  final byTier = <int, Map<String, double>>{};
  Map<String, double> weightsAt(int index) => byTier.putIfAbsent(
        index,
        () => gearWeightsFor(context, data.items, ChestTier.values[index]),
      );
  List<int> tiersFrom(int first) => switch (towerGearPouchFallback) {
        TowerGearFallback.none => [first],
        TowerGearFallback.up => [
            first,
            for (var i = tier.index; i < ChestTier.values.length; i++)
              if (i != first) i,
            for (var i = tier.index - 1; i >= 0; i--)
              if (i != first) i,
          ],
        TowerGearFallback.down => [
            first,
            for (var i = first - 1; i >= 0; i--) i,
            for (var i = first + 1; i < ChestTier.values.length; i++) i,
          ],
      };
  final firstTiers = tiersFrom((tier.index - firstDrop).clamp(0, tier.index));
  final laterTiers = tiersFrom(
    (tier.index - towerGearPouchTierDrop).clamp(0, tier.index),
  );
  final cards = <TowerReward>[];
  final slots = <String>{};
  debugGearTiersDealt.clear();
  while (cards.length < count) {
    bool dealt(String id) => cards.any((c) => c.id == id);
    var weights = const <String, double>{};
    final wanted = cards.isEmpty ? firstTiers : laterTiers;
    var used = wanted.first;
    for (final t in wanted) {
      weights = weightsAt(t);
      used = t;
      if (weights.keys.any((id) => !dealt(id))) break;
    }
    final kept = [
      for (final id in weights.keys)
        if (!avoid.contains(id) && !dealt(id)) id,
    ];
    final pool = kept.isEmpty
        ? [
            for (final id in weights.keys)
              if (!dealt(id)) id,
          ]
        : kept;
    // The filler cut (rules 10, refilled): its filler gear drawn only when
    // nothing else is left, so the pouch keeps its count.
    final live = [
      for (final id in pool)
        if (!towerFillerGearOf(run, id)) id,
    ];
    final left = (live.isEmpty ? pool : live)..sort();
    if (left.isEmpty) break;
    final fresh = [
      for (final id in left)
        if (!slots.contains(_slotOf(id, data))) id,
    ];
    final id = _pickWeighted(fresh.isEmpty ? left : fresh, weights, random);
    slots.add(_slotOf(id, data));
    cards.add(TowerReward(TowerRewardKind.gear, id: id));
    debugGearFallback.update('pieces', (n) => n + 1, ifAbsent: () => 1);
    debugGearTiersDealt.add(used);
    if (used != wanted.first) {
      void count(String k) =>
          debugGearFallback.update(k, (n) => n + 1, ifAbsent: () => 1);
      count(used > wanted.first ? 'up' : 'down');
      final rarity = (data.items[id] as Map?)?['rarity']?.toString() ?? '';
      if (used > tier.index && (rarity == 'Rare' || rarity == 'Relic')) {
        count('rareOver');
      }
      if (used < firstTiers.first) count('underTold');
    }
  }
  return cards;
}

String _slotOf(String itemId, TowerData data) =>
    (data.items[itemId] as Map?)?['equipSlot']?.toString() ?? '';

String _pickWeighted(
  List<String> ids,
  Map<String, double> weights,
  Random random,
) {
  final total = ids.fold<double>(0, (n, id) => n + (weights[id] ?? 0));
  if (total <= 0) return ids[random.nextInt(ids.length)];
  var r = random.nextDouble() * total;
  for (final id in ids) {
    r -= weights[id] ?? 0;
    if (r <= 0) return id;
  }
  return ids.last;
}

/// The gifts [clan] has for the hero now (towerClanSkillsFor), none taken.
List<String> _giftsOf(
  TowerRun run,
  TowerData data,
  TowerHeroView view,
  String clan,
  Map<String, int> standing,
) =>
    [
      for (final id in towerClanSkillsFor(
        clan,
        raceId: view.raceId,
        professionId: view.professionId,
        standing: standing[clan] ?? 0,
        unlocked: view.unlockedSkillIds,
        skills: data.skills,
        tables: data.clans,
      ))
        if (!view.takenIds.contains(id)) id,
    ];

/// [clan]'s die when it may be in its pouch: standing
/// [towerPouchDieStanding] or more, the hero not owning it nor having
/// banished it (#1835).
String? _dieOf(
  TowerRun run,
  String clan,
  TowerData data,
  SimCharacter hero,
  int standing,
) {
  if (standing < towerPouchDieStanding) return null;
  final die = towerClanDieOf(clan, data.dice);
  return die == null ||
          hero.ownedDice.containsKey(die) ||
          run.banishedIds.contains(die)
      ? null
      : die;
}

enum _CardKind { skill, stat, gear }

/// The cards of [clan]'s pouch on [run]'s Level Up (docs/proposals/
/// tower-clan-pouches.md, "The other rules").
List<TowerReward> _clanCards(
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  String clan,
  Random random,
  Set<String> avoid,
) {
  final spec = towerClanPouchSpecs[clan] ?? _towerDefaultPouchSpec;
  final view = towerHeroView(run, hero);
  final standings = towerStandingOf(run, data);
  final standing = standings[clan] ?? 0;
  final rank = towerLevelUpsTaken(run);
  final count = _towerPouchCards +
      (run.wears(towerPerkFourthCard) && rank < towerFourthCardTables
          ? towerFourthCardExtra
          : 0);
  final rarityBonus =
      towerKeenEyeRaisesRarity(run) && rank == 0 ? towerKeenEyeSteps : 0;
  final given = <String>{};
  final cards = <TowerReward>[];

  // [ids] not given, not taken; those of [avoid] only when none else.
  String? pick(Iterable<String> ids) {
    final fresh = [
      for (final id in ids)
        if (!given.contains(id) && !view.takenIds.contains(id)) id,
    ]..sort();
    final kept = [
      for (final id in fresh)
        if (!avoid.contains(id)) id,
    ];
    final from = kept.isEmpty ? fresh : kept;
    return from.isEmpty ? null : from[random.nextInt(from.length)];
  }

  // A skill of the Tower's pool at the floor's rarity or below.
  String? poolSkill() {
    for (var step = min(
      towerRarityStep(run.floor, random) + rarityBonus,
      maxRarityStep,
    );
        step >= 0;
        step--) {
      final stepPool = [
        for (final MapEntry(:key, :value) in data.skills.entries)
          if (towerSkillInPool(view, key, value, step)) key,
      ];
      // The merges' rules (v2.10.449): a second half on a quarter of the
      // draws.
      final half = towerSecondHalfPick(
        stepPool,
        view,
        random,
        towerMergePartnersOf(data, merge: run.mergeRules),
      );
      if (half != null && !given.contains(half) && !avoid.contains(half)) {
        return half;
      }
      final id = pick(stepPool);
      if (id != null) return id;
    }
    return null;
  }

  // A spell of the hero's calling it does not know.
  String? spell() => !view.castsSpells
      ? null
      : pick([
          for (final MapEntry(:key, :value) in data.spells.entries)
            if (value is Map &&
                value['professionID']?.toString() == view.professionId &&
                !view.knownSpellIds.contains(key))
              key,
        ]);

  // The card skill [id] makes (a rank-up with no face for it), none twice.
  TowerReward? cardOf(String id) =>
      towerCardOf(view, data.skills, id, cards, clan: clan);

  final gifts = _giftsOf(run, data, view, clan, standings);
  var skillCards = 0;
  String? second;
  TowerReward? skillCard() {
    for (var t = 0; t < towerCardTries; t++) {
      String? id;
      var isSpell = false;
      if (skillCards == 0 && gifts.isNotEmpty) {
        id = pick(gifts);
        if (id != null && towerPouchBetterGiftFirstOn) {
          final other = poolSkill();
          if (other != null &&
              simSkillScore(data.skills[other] as Map<String, dynamic>?) >
                  simSkillScore(data.skills[id] as Map<String, dynamic>?)) {
            (id, second) = (other, id);
          } else {
            second = other;
          }
        }
      } else if (second != null && !given.contains(second)) {
        id = second;
        second = null;
      } else if (spec.magic && random.nextInt(_towerPouchSpellOdds) == 0) {
        id = spell();
        isSpell = id != null;
        id ??= poolSkill();
      } else {
        id = poolSkill();
      }
      if (id == null) return null;
      given.add(id);
      final card = isSpell
          ? TowerReward(TowerRewardKind.spell, id: id, clan: clan)
          : cardOf(id);
      if (card != null) {
        skillCards++;
        return card;
      }
    }
    return null;
  }

  final statCards = towerStatCardsTaken(run);
  TowerReward? statCard() {
    if (statCards + cards.where(_isStatCard).length >= towerStatCardCap) {
      return null;
    }
    // One stat card a hand (tower_pace.dart).
    if (run.oneStatCard &&
        cards.where(_isStatCard).length >= towerHandStatCardsMax) {
      return null;
    }
    final open = [
      for (final stat in spec.stats)
        if (towerStatCardGives(
              run.professionId,
              hero.preferredStat,
              stat,
              pace: run.clanOathPace,
            ) &&
            (hero.pickedPoints[stat] ?? 0) + towerStatCardPointsOf(hero, stat) <
                towerNudgeStatCapOf(run.rules) &&
            !cards.any((c) => _isStatCard(c) && c.id == stat))
          stat,
    ];
    if (open.isEmpty) return null;
    return TowerReward(
      TowerRewardKind.statPick,
      id: open[random.nextInt(open.length)],
      clan: clan,
    );
  }

  Map<String, double>? gearWeights;
  TowerReward? gearCard() {
    if (gearWeights == null) {
      final context = towerLootContextOf(
        towerFloorOf(run, data),
        luck: hero.luck,
        ownedItemIds: hero.ownedItemIds,
        preferredScalingStat: _scalingStatOf(run, data),
      );
      final tier = towerLootTierFor(context, random);
      gearWeights = {
        for (final MapEntry(:key, :value) in gearWeightsFor(
          context,
          data.items,
          tier,
        ).entries)
          key: spec.slots.contains(_slotOf(key, data))
              ? value * _towerPouchSlotBias
              : value,
      };
    }
    final weights = gearWeights!;
    final fresh = [
      for (final id in weights.keys)
        if (!given.contains(id) && !view.takenIds.contains(id)) id,
    ]..sort();
    final kept = [
      for (final id in fresh)
        if (!avoid.contains(id)) id,
    ];
    final from = kept.isEmpty ? fresh : kept;
    if (from.isEmpty) return null;
    final id = _pickWeighted(from, weights, random);
    given.add(id);
    return TowerReward(TowerRewardKind.gear, id: id, clan: clan);
  }

  _CardKind drawKind() {
    final gear = towerPouchGearCard ? spec.gear : 0;
    var r = random.nextInt(spec.skill + spec.stat + gear);
    if (r < spec.skill) return _CardKind.skill;
    r -= spec.skill;
    return r < spec.stat ? _CardKind.stat : _CardKind.gear;
  }

  final kinds = [for (var i = 0; i < count; i++) drawKind()];
  // At least one skill card while the clan has a gift for the hero.
  if (gifts.isNotEmpty && !kinds.contains(_CardKind.skill)) {
    kinds[0] = _CardKind.skill;
  }
  // A skill card first, so the gift leads its pouch.
  kinds.sort((a, b) => a.index.compareTo(b.index));
  for (final kind in kinds) {
    // A card with none to give is dealt as another kind, by its weight.
    final order = switch (kind) {
      _CardKind.skill => [_CardKind.skill, _CardKind.gear, _CardKind.stat],
      _CardKind.stat => spec.skill >= spec.gear
          ? [_CardKind.stat, _CardKind.skill, _CardKind.gear]
          : [_CardKind.stat, _CardKind.gear, _CardKind.skill],
      _CardKind.gear => [_CardKind.gear, _CardKind.skill, _CardKind.stat],
    };
    for (final k in order) {
      final card = switch (k) {
        _CardKind.skill => skillCard(),
        _CardKind.stat => statCard(),
        _CardKind.gear => gearCard(),
      };
      if (card != null) {
        cards.add(card);
        break;
      }
    }
  }
  // The clan's die, now and then, in a card's place (the last one).
  final die = _dieOf(run, clan, data, hero, standing);
  if (die != null && random.nextDouble() < towerPouchDieChance) {
    final card = TowerReward(TowerRewardKind.die, id: die, clan: clan);
    if (cards.isEmpty) {
      cards.add(card);
    } else {
      cards[cards.length - 1] = card;
    }
  }
  // A second die earlier (tower_pace.dart): a die in a card's place (the
  // last one) on the early floors, while the hero owns only its first.
  if (run.earlyDie &&
      towerEarlyDieFloors.contains(run.floor) &&
      hero.ownedDice.length <= towerEarlyDieOwnedMax &&
      !cards.any((c) => c.kind == TowerRewardKind.die)) {
    final boon = towerRunOfferFor(
      run,
      data,
      run.floor,
      hero,
      boon: true,
      random: random,
      avoid: avoid,
    );
    for (final card in boon) {
      if (card.kind != TowerRewardKind.die) continue;
      if (cards.isEmpty) {
        cards.add(card);
      } else {
        cards[cards.length - 1] = card;
      }
      break;
    }
  }
  return cards;
}

bool _isStatCard(TowerReward c) =>
    c.kind == TowerRewardKind.statPick && c.clan.isNotEmpty;
