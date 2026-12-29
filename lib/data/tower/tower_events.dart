// The Tower's floor events (floor events PR 1 and 2,
// docs/proposals/tower-snakes-and-ladders.md): some ordinary floors hold a
// setback (the story's d20 check after the win: fail, and the climb goes
// down a few floors), a rival (win within a few rounds and skip the next
// floor) or a shortcut (fight an Elite instead and skip a few floors; lose
// and the run ends). Drawn per floor from their own stream (TowerStream.board), so no
// other draw moves; a run whose TowerRun.events is 0 meets none and plays
// as before. Floor events PR 3 (docs/proposals/tower-peaceful-floors-and-stores.md)
// adds the parley, on its own draw of that stream: talk past a floor's
// guardian (a check, or no roll when sworn to its clan) or fight it. Floor
// events PR 4 adds the stores on the same draw, on the landing after a won
// floor: the merchant (a salve, a potion bundle and, from v2.10.0, a boon,
// for the run's Tower coins, tower_coins.dart; one
// always after the bosses of towerShopFloors) and the bargain (max health
// for a stat point). The parley and the stores play only from events
// version towerPeacefulEvents. Pure: towerAfterFight and towerPick resolve
// them, the screen reads towerEventOf.

import 'tower_calm_first.dart' show towerCalmFloor, towerStraightAmbush;
import 'tower_clan_rank.dart'
    show towerClanBargainCostOf, towerClanParleyEdgeOf;
import 'tower_fresh.dart';
import 'tower_bargains.dart';
import 'tower_early.dart' show towerCheapMerchantFloorMax;

import 'dart:math';

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../../combat/fight_numbers.dart' show eliteStatMultiplier;
import '../../combat/stat_rules.dart' show levelStatPicks;
import '../ability_check.dart' show checkBonusFor, checkChance, checkPasses;
import '../sim_combat.dart' show SimCharacter;
import 'descent_stops.dart' show descentStoreAt;
import 'tower_coin_sink.dart';
import 'tower_coins.dart';
import 'tower_doors.dart';
import 'tower_floors.dart';
import 'tower_grudges.dart' show towerNoteAntagonised, towerRivalHolds;
import 'tower_hero.dart';
import 'tower_levelup_loot.dart';
import 'tower_rewards.dart' show TowerReward;
import 'tower_run.dart';
import 'tower_skill_face.dart' show towerDieAssignmentsOf;
import 'tower_rare_cards.dart' show towerOverflowCoinsOf, towerOverflowHealOf;
import 'tower_memory.dart';
import 'tower_rare_merchants.dart';
import 'tower_stranger.dart';
import 'tower_tables.dart';

/// What a floor's event is. (A kind added later goes last.)
enum TowerEventKind {
  /// The setback: the d20 check after the win and the card.
  test,

  /// The rival: the floor's fight won within [towerRivalRounds] rounds
  /// skips the next floor.
  rival,

  /// The shortcut (floor events PR 2), offered before the fight: the
  /// floor's foe made tougher (towerShortcutFloor); won, the floor's own
  /// spoils and card, then k floors skipped and a card on landing; lost,
  /// the run ends.
  shortcut,

  /// The parley (floor events PR 3), offered before the fight: talk (the
  /// setback's d20 check, towerParleyAbilities by floor; no roll when sworn
  /// to the guardian's clan) or fight. Passed, the run goes on to the next
  /// floor, the floor's level and marks given, its spoils, card and
  /// recovery given up; failed, or the fight chosen, the floor's fight.
  parley,

  /// The merchant (floor events PR 4), a store on the landing after the
  /// floor's win and card: its stock (_towerStockIds, and the boon) for the
  /// run's coins (v2.10.0; its marks before),
  /// half price when sworn to its clan (towerBuy), until the player leaves
  /// (towerLeaveStore) or fights.
  merchant,

  /// The bargain (floor events PR 4), a store on the landing after the
  /// floor's win and card: [towerBargainHealthShare] of the max health for
  /// the rest of the run, for [towerBargainPoints] to the calling's damage
  /// stat; taken or refused once (towerChooseBargain).
  bargain,
}

/// The event modal (UX's floor-event modal): a setback's floor stops after
/// its fight, picks and cards with its check waiting for the player
/// (TowerRun.checkPending), rolled when the player commits
/// (towerResolveCheck), instead of rolled as the run moves on. Off until
/// UX's screen is ready (v2.10.45 flips it); the rule and the roll are the
/// same either way, only when the roll is applied moves.
const bool towerEventModalLive = true;

/// The tests' override of [towerEventModalLive] (null: the live switch).
@visibleForTesting
bool? towerEventModalOverride;

/// The event modal is on ([towerEventModalOverride], else
/// [towerEventModalLive]).
bool get towerEventModalOn => towerEventModalOverride ?? towerEventModalLive;

/// A button of an event's modal (TowerEventView.options), each paired with
/// the lines of towerChoiceOutcomesOf it leads to (towerOptionOutcomesOf,
/// tower_event_outcomes.dart).
enum TowerEventOption {
  /// A setback: roll the check (towerResolveCheck). Its lines:
  /// 'tower_event_pass' and 'tower_event_fail'.
  check,

  /// A rival: the floor's fight ('tower_event_rival_win',
  /// 'tower_event_rival_slow'); a parley: the fight chosen
  /// (towerChooseParley false: 'tower_parley_fight').
  fight,

  /// A shortcut taken (towerChooseShortcut true:
  /// 'tower_event_shortcut_win', 'tower_event_shortcut_lose').
  takeShortcut,

  /// A shortcut declined, the standard climb (towerChooseShortcut false:
  /// 'tower_shortcut_decline').
  standardClimb,

  /// A parley: talk (towerChooseParley true: 'tower_parley_pass', then
  /// 'tower_parley_fail' unless the oath passes it).
  talk,

  /// A bargain taken (towerChooseBargain true: 'tower_bargain_accept').
  accept,

  /// A bargain refused (towerChooseBargain false: 'tower_bargain_refuse').
  refuse,

  /// A merchant: its stall opened (towerBuy per line: every
  /// `tower_stall_buy_<id>`).
  shop,

  /// A merchant left (towerLeaveStore): no line.
  leave,
}

/// The modal's buttons for [kind], in order (TowerEventView.options): a
/// setback [check]; a rival [fight]; a shortcut [takeShortcut],
/// [standardClimb]; a parley [talk], [fight]; a bargain [accept],
/// [refuse]; a merchant [shop], [leave]. None with no event.
List<TowerEventOption> towerEventOptionsOf(TowerEventKind? kind) =>
    switch (kind) {
      null => const [],
      TowerEventKind.test => const [TowerEventOption.check],
      TowerEventKind.rival => const [TowerEventOption.fight],
      TowerEventKind.shortcut => const [
          TowerEventOption.takeShortcut,
          TowerEventOption.standardClimb,
        ],
      TowerEventKind.parley => const [
          TowerEventOption.talk,
          TowerEventOption.fight,
        ],
      TowerEventKind.bargain => const [
          TowerEventOption.accept,
          TowerEventOption.refuse,
        ],
      TowerEventKind.merchant => const [
          TowerEventOption.shop,
          TowerEventOption.leave,
        ],
    };

/// [kind]'s event is forced (TowerEventView.forced): a setback or a rival
/// has one button and no way around it; a shortcut, a parley, a bargain
/// and a merchant are a choice.
bool towerEventForcedOf(TowerEventKind? kind) =>
    kind == TowerEventKind.test || kind == TowerEventKind.rival;

/// The background picture of each kind's card (UX-2's, drawn by Art): a
/// plain key per kind.
String _towerEventBackgroundOf(TowerEventKind kind) => switch (kind) {
      TowerEventKind.test => 'setback',
      TowerEventKind.rival => 'rival',
      TowerEventKind.shortcut => 'shortcut',
      TowerEventKind.parley => 'parley',
      TowerEventKind.merchant => 'merchant',
      TowerEventKind.bargain => 'bargain',
    };

/// What a parley's pass gives up (TowerEventView.forgoes): the floor's
/// spoils chest, its card (and the oath it might offer), the health a win
/// gives back (towerRecoveryShare).
const List<String> towerParleyForgoes = ['spoils', 'card', 'heal'];

/// How an event ended (saved, TowerRun.lastEvent): shown until the next
/// fight ends, or replaced by the next event's.
class TowerEventResult {
  const TowerEventResult({
    required this.kind,
    this.roll,
    this.total,
    this.ability,
    this.modifier,
    this.dc,
    required this.passed,
    required this.from,
    required this.to,
    this.bought = const [],
    this.paid = 0,
    this.healed = 0,
  });

  factory TowerEventResult.fromJson(Map<String, dynamic> json) =>
      tryFromJson(json) ??
      (throw FormatException('Unreadable Tower event result', json['kind']));

  /// A saved result, or null when [json] is not one: not a map, a kind this
  /// version doesn't know, or no [from] and [to]. A save reads it as no
  /// result rather than losing the climb.
  static TowerEventResult? tryFromJson(Object? json) {
    if (json is! Map) return null;
    final kind = towerEnumOrNull(TowerEventKind.values, json['kind']);
    final from = (json['from'] as num?)?.toInt();
    final to = (json['to'] as num?)?.toInt();
    if (kind == null || from == null || to == null) return null;
    return TowerEventResult(
      kind: kind,
      roll: (json['roll'] as num?)?.toInt(),
      total: (json['total'] as num?)?.toInt(),
      ability: json['ability'] as String?,
      modifier: (json['mod'] as num?)?.toInt(),
      dc: (json['dc'] as num?)?.toInt(),
      passed: json['passed'] == true,
      from: from,
      to: to,
      bought: [
        for (final id in (json['bought'] as List?) ?? const []) id.toString(),
      ],
      paid: (json['paid'] as num?)?.toInt() ?? 0,
      healed: (json['healed'] as num?)?.toInt() ?? 0,
    );
  }

  final TowerEventKind kind;

  /// The test's or the parley's d20 and its total with the modifier; null
  /// for a rival, a shortcut, a parley passed on the oath.
  final int? roll;
  final int? total;

  /// The check's ability, the modifier the roll was given and its DC, as
  /// the rule used them (JSON 'ability', 'mod', 'dc'; the check plumbing,
  /// docs/simulation/tower-check-plumbing.md). Null with no roll, and on a result saved before: towerCheckResultOf then
  /// rebuilds them (the floor's ability and DC, the modifier
  /// [total] - [roll]).
  final String? ability;
  final int? modifier;
  final int? dc;

  /// The test passed, the rival beaten in time, the parley talked past.
  final bool passed;

  /// The floor the event was on, and the floor it sent the run to (the
  /// next one, a fall's, a skip's landing; a parley's next floor when
  /// passed, its own floor when failed, the fight there).
  final int from;
  final int to;

  /// A merchant (floor events PR 4): what its store sold so far (stock
  /// ids, in the order bought), the marks paid for it, the health its salve
  /// gave back. A merchant's result is [passed] and runs [from] the floor
  /// whose store it is [to] the landing. A bargain's [passed] is taken.
  final List<String> bought;
  final int paid;
  final int healed;

  Map<String, dynamic> toJson() => {
        'kind': kind.name,
        if (roll != null) 'roll': roll,
        if (total != null) 'total': total,
        if (ability != null) 'ability': ability,
        if (modifier != null) 'mod': modifier,
        if (dc != null) 'dc': dc,
        'passed': passed,
        'from': from,
        'to': to,
        if (bought.isNotEmpty) 'bought': bought,
        if (paid != 0) 'paid': paid,
        if (healed != 0) 'healed': healed,
      };

  @override
  bool operator ==(Object other) =>
      other is TowerEventResult &&
      other.kind == kind &&
      other.roll == roll &&
      other.total == total &&
      other.ability == ability &&
      other.modifier == modifier &&
      other.dc == dc &&
      other.passed == passed &&
      other.from == from &&
      other.to == to &&
      other.bought.join(',') == bought.join(',') &&
      other.paid == paid &&
      other.healed == healed;

  @override
  int get hashCode => Object.hash(
        kind,
        roll,
        total,
        ability,
        modifier,
        dc,
        passed,
        from,
        to,
        bought.join(','),
        paid,
        healed,
      );
}

/// What a merchant sells (TowerStockView.kind).
enum TowerStockKind {
  /// Heals [towerSalveShare] of the max health.
  salve,

  /// Puts [towerBundlePotions] potions in the bag (up to towerBagCapOf).
  potions,

  /// A boon (v2.10.0): a skill, a die and a spell to choose one from
  /// (towerTakeStallBoon). Sold apart from [_towerStockIds]
  /// (TowerEventView.boon, the id towerStallBoonId).
  boon,

  /// The Hooded Stranger's wares (rules 19, tower_stranger.dart): a rare
  /// rule card shown face up (TowerStockView.cardId).
  rareCard,

  /// A gear piece a chest tier above the floor's, unseen.
  sealedGear,

  /// The next [towerCharmFloors] floors clear (TowerRun.skyClearUntil).
  weatherCharm,

  /// The next [towerMapFloors] floors shown (towerMapScrapOf).
  mapScrap,

  /// A die face honed, paid in max health (towerBloodHone).
  bloodPrice,

  /// The rare merchants' wares (rules 23, tower_rare_merchants.dart). The
  /// skill seller's: a fuse of two held skills, a rank-up chosen, three
  /// fresh skill cards a rarity step up (each a choice of cards,
  /// TowerRun.stallOffer).
  fuseSkills,
  chosenRank,
  freshSkills,

  /// The dice seller's: the calling's mastery die before it is earned, a
  /// clan's die (a choice of cards), two hones on one face (towerTrueCut).
  masteryDie,
  clanDie,
  trueCut,

  /// The relic seller's: a Relic shown face up (TowerStockView.cardId, its
  /// item), the Phoenix Sigil, worn at once; the health back to full.
  relic,
  phoenixSigil,
  lastLight,
}

/// The merchant's stock, by id (TowerRun.bought), in the order shown.
const Map<String, TowerStockKind> _towerStockIds = {
  'salve': TowerStockKind.salve,
  'potions': TowerStockKind.potions,
};

/// One line of a merchant's stock (TowerEventView.stock).
class TowerStockView {
  const TowerStockView({
    required this.id,
    required this.kind,
    required this.price,
    required this.amount,
    required this.bought,
    required this.affordable,
    this.cardId,
    this.healthCost = 0,
  });

  /// The stock's id (_towerStockIds) and what it is.
  final String id;
  final TowerStockKind kind;

  /// Its price in coins (v2.10.0; marks before), the sworn discount applied
  /// (towerStockPriceOf).
  final int price;

  /// What it gives: the health a salve heals (as the hero stands now), the
  /// potions a bundle puts in the bag, the cards a boon shows (3).
  final int amount;

  /// Bought already at this store (one of each a store).
  final bool bought;

  /// Not bought yet, within the wallet (TowerEventView.wallet), and of use
  /// (a bundle needs room in the bag, a salve a wound): towerBuy takes it.
  final bool affordable;

  /// The Stranger's rare rule card: the card it is (tower_rare_cards.dart's
  /// ids); null for any other line.
  final String? cardId;

  /// The Stranger's blood price: the max health it costs as the hero stands
  /// now; 0 for any other line.
  final int healthCost;
}

/// What the floor screen shows of [TowerRun.floor]'s event (towerEventOf).
class TowerEventView {
  const TowerEventView({
    required this.kind,
    required this.floor,
    required this.revisit,
    required this.setbacksLeft,
    this.ability,
    this.dc,
    this.modifier,
    this.picksBeforeCheck,
    this.chance,
    this.fallTo,
    this.gain,
    this.rounds,
    this.landsOn,
    this.foeIds,
    this.elite,
    this.elitePack,
    this.skip,
    this.lossEndsRun,
    this.accepted,
    this.clanId,
    this.oathPass,
    this.forgoes,
    this.discount,
    this.wallet,
    this.stock,
    this.boon,
    this.maxHealthCost,
    this.deal,
    this.dealCost,
    this.dealGain,
    this.healthFull = false,
    this.stat,
    this.points,
    this.storeOpen = false,
    this.stranger = false,
    this.rareKeeper,
    this.keeper,
    this.background = '',
    this.result,
  });

  /// The floor's event; null when it has none (a floor met again, or one
  /// shown only for [result]).
  final TowerEventKind? kind;

  /// The floor it is on (the run's floor).
  final int floor;

  /// The floor is met again (at or below TowerRun.crest): it pays nothing,
  /// no spoils, no card, no healing, no event (the "no reward" line).
  final bool revisit;

  /// The setbacks the run may still take ([towerSetbacksPerRun] less those
  /// taken).
  final int setbacksLeft;

  /// A test: the ability checked (strength, dexterity or wisdom), its DC,
  /// the hero's modifier as it stands now (checkBonusFor), the chance to
  /// pass (checkChance, 0.05 to 0.95), the floor a fail lands on, and the
  /// potions a pass gives.
  final String? ability;
  final int? dc;
  final int? modifier;

  /// A test or a parley: the stat picks still to be taken before the check
  /// is rolled (towerPicksBeforeSetback). [modifier] is read from the hero
  /// as it stands now with towerCheckModifierOf, the very read the roll
  /// makes; it is the roll's modifier exactly when this is 0. A setback is
  /// rolled after the floor's win, its Level Up picks and its card
  /// (towerAfterEvent): a card never moves an ability (towerApplyReward),
  /// but a pick of that Level Up that raises the checked ability raises the
  /// modifier between a preview shown before the fight and the roll. Once
  /// the picks are taken (the Level Up opens before the cards), it is 0. A
  /// parley is rolled at the talk, on the hero as it stands: always 0.
  final int? picksBeforeCheck;
  final double? chance;
  final int? fallTo;
  final int? gain;

  /// A rival: the rounds to win within. A rival or a shortcut: the floor
  /// a win lands on.
  final int? rounds;
  final int? landsOn;

  /// A shortcut: the foes fought if it is taken (towerShortcutFloor), a
  /// lone foe an Elite ([elite]), a pack an Elite pack ([elitePack]), the
  /// floors skipped ([skip], landing on [landsOn]), a loss ending the run
  /// ([lossEndsRun], true), and the player's choice ([accepted]: null
  /// until chosen, TowerRun.shortcut).
  final List<String>? foeIds;
  final bool? elite;
  final bool? elitePack;
  final int? skip;
  final bool? lossEndsRun;
  final bool? accepted;

  /// A parley: the ability its talk checks ([ability]: charisma, wisdom or
  /// dexterity), the setback's [dc], [modifier] and [chance] (the check's
  /// odds, as they stand without the oath), the guardian's clan
  /// ([clanId]), sworn to it ([oathPass]: the talk passes with no roll),
  /// the floor a pass lands on ([landsOn], the next), what a pass gives up
  /// ([forgoes], towerParleyForgoes) and the choice ([accepted]: null until
  /// chosen, true talked, false the fight chosen; TowerRun.parley).
  final String? clanId;
  final bool? oathPass;
  final List<String>? forgoes;

  /// A merchant (floor events PR 4): its clan ([clanId]), sworn to it
  /// ([discount]: half price, rounded up), the coins in hand ([wallet]:
  /// TowerRun.coins, v2.10.0; the run's marks before) and its [stock]
  /// (_towerStockIds' order). The [boon] (v2.10.0) is its own line, apart
  /// from [stock] until the stall's screen shows it.
  final bool? discount;
  final int? wallet;
  final List<TowerStockView>? stock;
  final TowerStockView? boon;

  /// The merchant is the Hooded Stranger (rules 19, tower_stranger.dart):
  /// no clan's half price, no [boon], his three wares as [stock].
  final bool stranger;

  /// The merchant is a rare merchant (rules 23, tower_rare_merchants.dart):
  /// no clan's half price, no [boon], his three wares as [stock]; null for
  /// any other.
  final TowerRareKeeper? rareKeeper;

  /// Who keeps the merchant's stall (towerKeeperOf: the Stair-Chandler, the
  /// Hooded Stranger or a rare merchant), the one value the card and the
  /// stage pick the figure from; null for any other event.
  final TowerKeeper? keeper;

  /// A bargain (floor events PR 4): the max health it costs as the hero
  /// stands now ([maxHealthCost]), the stat it raises ([stat]: the
  /// calling's damage stat) and by how much ([points]), and the choice
  /// ([accepted]: null until chosen, TowerRun.bargains).
  final int? maxHealthCost;
  final String? stat;
  final int? points;

  /// Fresher Bargains (tower_bargains.dart): the Bargain's character (its
  /// texts' keys: `tower_bargain_<name>_*`, the Tally-Clerk's own
  /// tower_bargain_*) and the figures of its cost and gain texts' {n}.
  final TowerBargainDeal? deal;
  final int? dealCost;
  final int? dealGain;

  /// A Bargain: the hero's health is full, so one that heals gives nothing
  /// (#1946).
  final bool healthFull;

  /// A store is open on this landing (floor events PR 4: [kind] merchant
  /// or bargain, TowerRun.store): the screen shows its panel before the
  /// next fight. [floor] is the landing; the store's floor is the one
  /// below. Left (towerLeaveStore), the view is the landing's own event.
  final bool storeOpen;

  /// The key of the card's background picture (_towerEventBackgroundOf:
  /// 'setback', 'rival', 'shortcut', 'parley', 'merchant', 'bargain'); ''
  /// when the floor holds no event.
  final String background;

  /// The last event's end (TowerRun.lastEvent), until the next fight ends.
  final TowerEventResult? result;

  /// The event's modal has a single button and no way around it (a setback,
  /// a rival: towerEventForcedOf); false for a choice and for no event.
  bool get forced => towerEventForcedOf(kind);

  /// The modal's buttons in order (towerEventOptionsOf); each one's lines
  /// are towerOptionOutcomesOf(this, option).
  List<TowerEventOption> get options => towerEventOptionsOf(kind);
}

/// A floor's event as the seed draws it, before the run's state is read.
class _Drawn {
  const _Drawn(this.kind, this.fall, this.roll, {this.clanId = ''});
  final TowerEventKind kind;
  final int fall;
  final int roll;

  /// A parley's guardian's clan.
  final String clanId;
}

bool _isGate(int floor) => towerBudgetOf(floor).kind != TowerFloorKind.fight;

/// The event the run of [seed] holds on [floor], drawn from its own stream
/// (TowerStream.board): a draw, the fall (1 to [towerSetbackMaxFall]) and
/// the d20, in that order, on every ordinary floor. The draw's ranges, so
/// one event sits on a floor at most: a rival under [towerRivalShare]
/// (0 to .10) where a skip fits, a setback in the next [towerSetbackShare]
/// (.10 to .30), a shortcut in the next [towerShortcutShare] (.30 to .45)
/// where a skip fits; nothing above. (The shortcut's range comes after
/// PR 1's, so their floors did not move.)
_Drawn? _drawn(int seed, int floor) {
  if (floor < 1 || floor >= towerTop || _isGate(floor)) return null;
  final random = towerRandom(seed, floor, TowerStream.board);
  final u = random.nextDouble();
  final fall = 1 + random.nextInt(towerSetbackMaxFall);
  final roll = random.nextInt(20) + 1;
  // A skip fits: the floor skipped and the floor landed on both ordinary
  // (a skip stops on the floor before the next gate).
  final fits =
      floor + 2 < towerTop && !_isGate(floor + 1) && !_isGate(floor + 2);
  if (u < towerRivalShare) {
    return fits ? _Drawn(TowerEventKind.rival, fall, roll) : null;
  }
  if (u < towerRivalShare + towerSetbackShare) {
    return _Drawn(TowerEventKind.test, fall, roll);
  }
  if (u < towerRivalShare + towerSetbackShare + towerShortcutShare) {
    return fits ? _Drawn(TowerEventKind.shortcut, fall, roll) : null;
  }
  return null;
}

/// The parley (floor events PR 3) the run of [seed] holds on [floor], drawn
/// on its own index of the board stream ([towerPeacefulDraw] + floor): a
/// draw, the guardian's clan and the d20, in that order, on every ordinary
/// floor from [towerPeacefulFirstFloor] below the top that holds no floor
/// event (_drawn). A parley under [towerParleyShare]; the ranges above are
/// PR 4's stores'.
_Drawn? _peacefulDrawn(
  int seed,
  int floor,
  int rules, {
  Map<String, double> memory = const {},
}) {
  if (floor < towerPeacefulFirstFloor || floor >= towerTop || _isGate(floor)) {
    return null;
  }
  if (_drawn(seed, floor) != null) return null;
  final random = towerRandom(
    seed,
    towerPeacefulDraw + floor,
    TowerStream.board,
  );
  final u = random.nextDouble();
  final clanId = towerClans[random.nextInt(towerClans.length)];
  final roll = random.nextInt(20) + 1;
  if (u < towerParleyShare) {
    return _Drawn(TowerEventKind.parley, 0, roll, clanId: clanId);
  }
  // Rules 36 (tower_memory.dart): the merchant and the bargain share
  // their two shares by their weights; the parley keeps his.
  var merchant = towerMerchantShareOf(rules);
  var bargain = towerBargainShare;
  if (towerMemoryMoves(memory, const ['trader', 'stranger', 'bargain'])) {
    (merchant, bargain) = towerMemoryStoreShares(
      memory,
      merchant,
      towerBargainShare,
    );
  }
  if (u < towerParleyShare + merchant) {
    return _Drawn(TowerEventKind.merchant, 0, roll, clanId: clanId);
  }
  if (u < towerParleyShare + merchant + bargain) {
    return _Drawn(TowerEventKind.bargain, 0, roll, clanId: clanId);
  }
  return null;
}

bool _isStore(TowerEventKind kind) =>
    kind == TowerEventKind.merchant || kind == TowerEventKind.bargain;

/// The store (floor events PR 4) on the landing after the run of [seed]
/// wins [floor]: a merchant or a bargain of the peaceful draw
/// (_peacefulDrawn), or a merchant after each boss of [towerShopFloors]
/// (rules 11, towerShopFloorsOf: and before the floor-20 boss; with
/// [floor9], before the floor-10 one too),
/// its clan drawn on that floor's own index of the draw (after its first
/// draw, as _peacefulDrawn reads them).
_Drawn? _storeDrawn(
  int seed,
  int floor,
  int rules, {
  bool floor9 = false,
  Map<String, double> memory = const {},
}) {
  if (towerShopFloorsOf(rules, floor9: floor9).contains(floor)) {
    final random = towerRandom(
      seed,
      towerPeacefulDraw + floor,
      TowerStream.board,
    )..nextDouble();
    return _Drawn(
      TowerEventKind.merchant,
      0,
      0,
      clanId: towerClans[random.nextInt(towerClans.length)],
    );
  }
  final drawn = _peacefulDrawn(seed, floor, rules, memory: memory);
  return drawn != null && _isStore(drawn.kind) ? drawn : null;
}

/// The store on the landing after [run] wins [floor] (_storeDrawn). On a
/// door climb (rules 12, tower_doors.dart) a fork's floor and the floor
/// after it open none of their own: a fork's landing holds the store of the
/// Market door taken there, its merchant's clan drawn with the fork's
/// numbers (towerDoorNumbersOf).
_Drawn? _storeOf(TowerRun run, int floor) {
  // A Green Descent's store (descent_stops.dart): its shop node, the
  // hunters' camp traded with, the pool spoken to.
  if (run.isDescent) {
    final drawn = descentStoreAt(run, floor);
    if (drawn == null) return null;
    return _Drawn(
      drawn.bargain ? TowerEventKind.bargain : TowerEventKind.merchant,
      0,
      0,
      clanId: drawn.clanId,
    );
  }
  if (!run.doorsOn || !towerForkQuiet(floor)) {
    return _storeDrawn(
      run.seed,
      floor,
      run.rules,
      floor9: run.floor9Stall,
      memory: run.memory,
    );
  }
  final id = towerDoorTakenAt(run, floor + 1);
  final store = id == null ? null : towerDoorStoreOf(id);
  if (store == null) return null;
  return _Drawn(
    store,
    0,
    0,
    clanId: towerDoorNumbersOf(run.seed, towerForkAt(floor + 1)!).merchantClan,
  );
}

/// [next] (the run moved on from [chose], its floor's card picked or
/// refused, towerPick) with the store of [chose]'s floor open (floor
/// events PR 4, TowerRun.store): only on a run playing
/// [towerPeacefulEvents] or more, after a floor won for the first time (not
/// met again, not a shortcut's landing card), when [next] climbs on the
/// very next floor (a fall or a skip passes the store by, like the
/// spoils). [next] as it is otherwise. Then, on a door climb (rules 12),
/// the doors of a fork's landing dealt (towerDealDoors).
TowerRun towerOpenStore(TowerRun chose, TowerRun next, {TowerData? data}) {
  final opened = towerDealDoors(
    _withStore(chose, next, data: data),
    data: data,
  );
  // A card taken: the clans it antagonised brought up to date (a rival's
  // clan grudge, tower_grudges.dart).
  return data == null ? opened : towerNoteAntagonised(opened, data.clans);
}

/// Whether the fixed shop after [floor] (towerShopFloorsOf) is still to open
/// for [run] (#1808): floor 19's setback failed, the climb fell before the
/// landing; the floor won again, the shop is there. (No fall comes back
/// below it once the landing is reached: floor 20 is a gate.)
bool _fixedShopUnseen(TowerRun run, int floor) =>
    !run.isDescent &&
    towerShopFloorsOf(run.rules, floor9: run.floor9Stall).contains(floor) &&
    !run.bought.containsKey(floor);

TowerRun _withStore(TowerRun chose, TowerRun next, {TowerData? data}) {
  if ((!chose.isDescent && chose.events < towerPeacefulEvents) ||
      chose.status != TowerStatus.choosing ||
      (towerIsRevisit(chose) && !_fixedShopUnseen(chose, chose.floor)) ||
      towerIsShortcutLanding(chose) ||
      next.status != TowerStatus.climbing ||
      next.floor != chose.floor + 1 ||
      _storeOf(chose, chose.floor) == null) {
    return next;
  }
  final opened = towerNoteStoreSeen(next.copyWith(store: chose.floor));
  // Fresher Bargains (tower_bargains.dart): its character drawn as it opens.
  return data != null &&
          _storeOf(chose, chose.floor)!.kind == TowerEventKind.bargain
      ? towerDrawBargain(opened, data, chose.floor)
      : opened;
}

/// [run] with the store it has just opened (TowerRun.store) noted as seen
/// (rules 36, TowerRun.seen): the bargain, or who keeps the merchant's
/// stall (a rare merchant, the Hooded Stranger, else the trader). [run] as
/// it is on a run without the memory.
TowerRun towerNoteStoreSeen(TowerRun run) {
  final floor = run.store;
  if (!run.memoryRule || floor == null) return run;
  final store = _storeOf(run, floor);
  if (store == null) return run;
  final id = store.kind == TowerEventKind.bargain
      ? 'bargain'
      : switch (towerRareKeeperAt(run, floor)) {
          final keeper? => towerMemoryRareId(keeper),
          null => towerStrangerAt(run, floor) ? 'stranger' : 'trader',
        };
  return run.seen.contains(id) ? run : run.copyWith(seen: {...run.seen, id});
}

/// The store open on [run]'s landing (TowerRun.store, floor events PR 4):
/// the floor's drawn store, while the run climbs on the floor above it.
_Drawn? _openStore(TowerRun run) {
  final floor = run.store;
  if (floor == null ||
      (!run.isDescent && run.events < towerPeacefulEvents) ||
      run.status != TowerStatus.climbing ||
      run.floor != floor + 1) {
    return null;
  }
  return _storeOf(run, floor);
}

/// The kind of store open on [run]'s landing (merchant or bargain), or
/// none.
TowerEventKind? towerStoreKindOf(TowerRun run) => _openStore(run)?.kind;

// ---------------------------------------------------------------------------
// The coin sink (tower_coin_sink.dart): a stall's 2nd and 3rd boon, and Smith
// a face at the late stores.

/// What the stall open on [run]'s landing asks for its next extra boon
/// (towerExtraBoonPriceOf), or null when it sells none now (no coin sink, a
/// bargain, the first boon not bought, sold out, or a boon still to choose).
int? towerExtraBoonPrice(TowerRun run) {
  final store = _openStore(run);
  if (store == null ||
      store.kind != TowerEventKind.merchant ||
      run.stallOffer.isNotEmpty ||
      // The Stranger sells no boon, nor a rare merchant.
      towerOwnWaresAt(run, run.store!) ||
      // Rules 20: nor a Market the trader does not keep.
      !towerMarketKeepersAt(run, run.store!).trader) {
    return null;
  }
  return towerExtraBoonPriceOf(
    run,
    run.store!,
    sworn: run.clanIds.contains(store.clanId),
  );
}

/// [run] buying the stall's next extra boon ([towerExtraBoonPrice]): its
/// three cards dealt (TowerRun.stallOffer, on TowerStream.stallBoon, one
/// taken with towerTakeStallBoon), the price off the coins, 'boon2' or
/// 'boon3' in TowerRun.bought. [run] as it is when none is for sale or the
/// coins don't pay it. [hero], when given, is [run]'s hero already built.
TowerRun towerBuyExtraBoon(TowerRun run, TowerData data, {SimCharacter? hero}) {
  final price = towerExtraBoonPrice(run);
  if (price == null || price > run.coins) return run;
  final floor = run.store!;
  final n = towerBoonsBoughtAt(run, floor);
  final cards = towerRunOfferFor(
    run,
    data,
    floor,
    hero ?? towerHeroOf(run, data),
    boon: true,
    levelUp: run.rules >= 2,
    random: towerRandom(run.seed, floor * 4 + n, TowerStream.stallBoon),
  );
  if (cards.isEmpty) return run;
  final sold = run.bought[floor] ?? const [];
  final id = '$towerStallBoonId${n + 1}';
  final last = run.lastEvent;
  final before =
      last != null && last.kind == TowerEventKind.merchant && last.from == floor
          ? last
          : null;
  return run.copyWith(
    coins: run.coins - price,
    stallOffer: cards,
    bought: {
      ...run.bought,
      floor: [...sold, id],
    },
    lastEvent: TowerEventResult(
      kind: TowerEventKind.merchant,
      passed: true,
      from: floor,
      to: floor + 1,
      bought: [...sold, id],
      paid: (before?.paid ?? 0) + price,
      healed: before?.healed ?? 0,
    ),
  );
}

/// Whether the store open on [run]'s landing offers Smith a face: a coin
/// sink climb, a merchant, from floor towerSmithFirstFloor.
bool towerSmithOffered(TowerRun run) {
  final store = _openStore(run);
  return run.coinSink &&
      store != null &&
      store.kind == TowerEventKind.merchant &&
      run.floor >= towerSmithFirstFloor &&
      // The Stranger hones for blood only (towerBloodHone); a rare
      // merchant has no smith.
      !towerOwnWaresAt(run, run.store!) &&
      // Rules 20: the smith keeps a stall only where the Market has him.
      towerMarketKeepersAt(run, run.store!).smith;
}

/// Whether this store's hone is bought already (one a stall: UX's "sold
/// out for this stall").
bool towerSmithUsedHere(TowerRun run) =>
    run.store != null && run.smithAt.contains(run.store);

/// The faces of the hero's die [dieIndex] (towerSmithDiceOf's order) as
/// the smith sees them (towerSmithFacesOf). [hero], when given, is [run]'s
/// hero already built.
List<TowerSmithFace> towerSmithableFaces(
  TowerRun run,
  TowerData data,
  int dieIndex, {
  SimCharacter? hero,
}) =>
    towerSmithFacesOf(run, hero ?? towerHeroOf(run, data), dieIndex, data);

/// The skills on the faces of the hero's die [dieIndex] (towerSmithDiceOf's
/// order), by face index: the smith's lists name them, so a hone is never
/// paid for an "Attack 1" the die does not play (#1842).
Map<String, String> towerSmithSkillsOf(
  TowerRun run,
  TowerData data,
  int dieIndex, {
  SimCharacter? hero,
}) {
  final dice = towerSmithDiceOf(hero ?? towerHeroOf(run, data));
  if (dieIndex < 0 || dieIndex >= dice.length) return const {};
  return towerDieAssignmentsOf(run, data, dice[dieIndex]);
}

/// [run] with face [face] of the hero's die [dieIndex] honed +1 at the
/// store on its landing: offered ([towerSmithOffered]), not used here yet,
/// the face able to take it, the coins paying [towerSmithPriceOf]. [run]
/// as it is otherwise. [hero], when given, is [run]'s hero already built.
TowerRun towerSmith(
  TowerRun run,
  TowerData data,
  int dieIndex,
  int face, {
  SimCharacter? hero,
}) {
  if (!towerSmithOffered(run) || towerSmithUsedHere(run)) return run;
  final price = towerSmithPriceOf(run);
  if (price > run.coins) return run;
  final built = hero ?? towerHeroOf(run, data);
  final faces = towerSmithFacesOf(run, built, dieIndex, data);
  if (face < 0 || face >= faces.length || faces[face].honesLeft <= 0) {
    return run;
  }
  final key = towerSmithKey(towerSmithDiceOf(built)[dieIndex], face);
  return run.copyWith(
    coins: run.coins - price,
    smithed: {...run.smithed, key: (run.smithed[key] ?? 0) + 1},
    smithAt: {...run.smithAt, run.store!},
  );
}

/// The merchant's clan of the store open on [run]'s landing; null when no
/// merchant is open.
@visibleForTesting
String? towerStoreClanOf(TowerRun run) {
  final store = _openStore(run);
  return store?.kind == TowerEventKind.merchant ? store!.clanId : null;
}

/// The price of [kind] at a merchant of [clanId] for [run]: its price
/// ([towerSalvePrice], [towerBundlePrice]), half (rounded up) when [run]
/// is sworn to that clan.
int towerStockPriceOf(TowerRun run, TowerStockKind kind, String clanId) {
  final price = switch (kind) {
    TowerStockKind.salve => towerSalvePrice,
    TowerStockKind.potions => towerBundlePrice,
    TowerStockKind.boon => towerBoonPrice,
    // The Stranger's and the rare merchants': no clan's, no half price.
    _ when towerRareWareIds.containsValue(kind) => towerRarePriceOf(kind),
    _ => towerStrangerPriceOf(kind),
  };
  if (towerStrangerWareIds.containsValue(kind) ||
      towerRareWareIds.containsValue(kind)) {
    return price;
  }
  // Half price when sworn to the clan, or (Cheap merchants, tower_early.dart)
  // a salve or potions on floors 1 to 10: one half, never both.
  final early = run.cheapMerchant &&
      kind != TowerStockKind.boon &&
      (run.store ?? run.floor) <= towerCheapMerchantFloorMax;
  return run.clanIds.contains(clanId) || early ? (price + 1) ~/ 2 : price;
}

/// [run] can take [kind]: a bundle needs room in the bag, a salve a wound
/// to close on [hero], as it stands (#1805).
bool _canTake(TowerRun run, TowerStockKind kind, SimCharacter hero) =>
    switch (kind) {
      TowerStockKind.potions => run.potions < towerBagCapOf(run),
      TowerStockKind.salve => run.health < hero.maxHealth,
      _ => true,
    };

/// The health a salve heals [hero]: [towerSalveShare] of its max health.
int _towerSalveHealOf(SimCharacter hero) =>
    (hero.maxHealth * towerSalveShare).round();

/// The max health a bargain costs [hero] now: [towerBargainHealthShare] of
/// it, at least 1.
int towerBargainCostOf(SimCharacter hero) =>
    max(1, (hero.maxHealth * towerBargainHealthShare).round());

/// [run] buying [stockId] (_towerStockIds, or towerStallBoonId) at the
/// merchant open on its landing (floor events PR 4): only once a store, only
/// within its coins (v2.10.0, TowerRun.coins; brief 6's option A: the stall
/// takes coins, marks buy the lasting shop only), a bundle only with room in
/// the bag; [run] as it is otherwise. The salve heals ([_towerSalveHealOf],
/// up to the max health), the bundle fills the bag (up to towerBagCapOf),
/// the boon deals its three cards (TowerRun.stallOffer, towerStallBoonFor:
/// one is taken with [towerTakeStallBoon]). The price comes off the coins,
/// the id goes to TowerRun.bought, and the store's sales so far to
/// TowerRun.lastEvent (its paid in coins). [hero], when given, is [run]'s
/// hero already built (towerHeroOf).
TowerRun towerBuy(
  TowerRun run,
  TowerData data,
  String stockId, {
  SimCharacter? hero,
}) {
  final store = _openStore(run);
  if (store != null &&
      store.kind == TowerEventKind.merchant &&
      towerStrangerAt(run, run.store!)) {
    return _strangerBuy(run, data, stockId, hero: hero);
  }
  if (store != null &&
      store.kind == TowerEventKind.merchant &&
      towerRareKeeperAt(run, run.store!) != null) {
    return _rareBuy(run, data, stockId, hero: hero);
  }
  final kind = stockId == towerStallBoonId
      ? TowerStockKind.boon
      : _towerStockIds[stockId];
  if (store == null || store.kind != TowerEventKind.merchant || kind == null) {
    return run;
  }
  // Rules 20: the trader's goods only where the Market has him.
  if (!towerMarketKeepersAt(run, run.store!).trader) return run;
  final floor = run.store!;
  final sold = run.bought[floor] ?? const [];
  if (sold.contains(stockId)) return run;
  final price = towerStockPriceOf(run, kind, store.clanId);
  if (price > run.coins) return run;
  final built = hero ?? towerHeroOf(run, data);
  if (!_canTake(run, kind, built)) return run;
  var paid = 0;
  var health = run.health;
  var potions = run.potions;
  var stallOffer = run.stallOffer;
  switch (kind) {
    case TowerStockKind.salve:
      health = min(built.maxHealth, run.health + _towerSalveHealOf(built));
    case TowerStockKind.potions:
      // What the bag has no room for is drunk, as the loot's (#1805).
      potions = min(towerBagCapOf(run), run.potions + towerBundlePotions);
      final drunk = run.potions + towerBundlePotions - potions;
      health = min(
        built.maxHealth,
        run.health + towerOverflowHealOf(run, drunk),
      );
      paid = towerOverflowCoinsOf(run, drunk);
    case TowerStockKind.boon:
      stallOffer = towerStallBoonFor(run, data, floor, built);
      if (stallOffer.isEmpty) return run;
    // The Stranger's wares are _strangerBuy's.
    default:
      return run;
  }
  final last = run.lastEvent;
  final before =
      last != null && last.kind == TowerEventKind.merchant && last.from == floor
          ? last
          : null;
  return run.copyWith(
    health: health,
    potions: potions,
    coins: run.coins - price + paid,
    coinsEarned: run.coinsEarned + paid,
    stallOffer: stallOffer,
    bought: {
      ...run.bought,
      floor: [...sold, stockId],
    },
    lastEvent: TowerEventResult(
      kind: TowerEventKind.merchant,
      passed: true,
      from: floor,
      to: floor + 1,
      bought: [...sold, stockId],
      paid: (before?.paid ?? 0) + price,
      healed: (before?.healed ?? 0) + health - run.health,
    ),
  );
}

// ---------------------------------------------------------------------------
// The Hooded Stranger (rules 19, tower_stranger.dart).

/// Whether the merchant after [floor] of [run] is the Hooded Stranger:
/// rules 19 or more, a merchant met by chance (a landing's, a Market
/// door's; never a fixed shop's, towerShopFloorsOf), the seed's draw
/// (towerStrangerRoll). Never on a Green Descent.
bool towerStrangerAt(TowerRun run, int floor) {
  if (run.isDescent ||
      !towerStrangerFloorFits(floor, run.rules, floor9: run.floor9Stall) ||
      // The user's call of 9 December 2026 (v2.10.275): he sits by the
      // bonfire only, never behind a Market door (the Market is its own
      // screen, towerMarketOf).
      towerIsMarketAt(run, floor)) {
    return false;
  }
  final store = _storeOf(run, floor);
  return store != null &&
      store.kind == TowerEventKind.merchant &&
      towerStrangerRoll(run.seed, floor, memory: run.memory) &&
      // Rules 23: a rare merchant's stall is not his.
      towerRareKeeperAt(run, floor) == null;
}

/// The rare merchant (rules 23, tower_rare_merchants.dart) keeping the
/// merchant met by chance after [floor] of [run], or null: a chance
/// merchant the Stranger could keep (never a fixed shop or a Market; in a
/// Green Descent, a new one's trader's stop only), whose keeper draw falls in a rare merchant's share
/// (towerRareKeeperOfRoll), that merchant keeping no earlier stall of the
/// climb.
TowerRareKeeper? towerRareKeeperAt(TowerRun run, int floor) {
  final keeper = _rareKeeperDrawnAt(run, floor);
  if (keeper == null) return null;
  for (var f = 1; f < floor; f++) {
    if (_rareKeeperDrawnAt(run, f) == keeper) return null;
  }
  return keeper;
}

/// [towerRareKeeperAt] before the once-a-climb rule. A Green Descent begun
/// on v2.10.452's numbers (TowerRun.descentGate) meets them too at its
/// trader's stop, on rules 23's draw; never the Hooded Stranger
/// (towerStrangerAt), and a descent begun before keeps none.
TowerRareKeeper? _rareKeeperDrawnAt(TowerRun run, int floor) {
  final rules = run.isDescent ? towerRareMerchantRules : run.rules;
  if (rules < towerRareMerchantRules ||
      (run.isDescent && !run.descentGate) ||
      !towerStrangerFloorFits(floor, rules, floor9: run.floor9Stall) ||
      towerIsMarketAt(run, floor)) {
    return null;
  }
  final keeper = towerRareKeeperOfRoll(
    towerStrangerRollValue(run.seed, floor, memory: run.memory),
    floor,
  );
  if (keeper == null) return null;
  final store = _storeOf(run, floor);
  return store != null && store.kind == TowerEventKind.merchant ? keeper : null;
}

/// Whether the merchant after [floor] of [run] keeps a stall of his own
/// wares, not the trader's: the Stranger or a rare merchant.
bool towerOwnWaresAt(TowerRun run, int floor) =>
    towerStrangerAt(run, floor) || towerRareKeeperAt(run, floor) != null;

/// Whether the store after [floor] of [run] is a Market (v2.10.275, the
/// Market screen, tower_market.dart): a fixed shop's floor
/// (towerShopFloorsOf), or a fork's landing on a door climb, whose store is
/// the Market door's. A merchant met by chance on a landing is none (the
/// bonfire's keeper). Never on a Green Descent.
bool towerIsMarketAt(TowerRun run, int floor) =>
    !run.isDescent &&
    (towerShopFloorsOf(run.rules, floor9: run.floor9Stall).contains(floor) ||
        (run.doorsOn && towerForkQuiet(floor)));

/// The first rules whose Markets keep one keeper usually, two at most (the
/// user's "1 merchant, max 2", 9 December 2026): towerMarketKeepersAt.
const int towerMarketKeeperRules = 20;

/// Who keeps the Market after [floor] of [run]: the trader (salve, potions,
/// the boon and its extras) and the smith (one hone). Before rules 20 the
/// trader everywhere and the smith from landing towerSmithFirstFloor. On
/// rules 20 (the user's "1 merchant, max 2"): the two only at the floor-20
/// shop (the last before the Crown, where the smith's hone matters); every
/// other Market the trader alone (the late Market doors of forks 22 and 27
/// lose the smith: measured, every cell of the sweep within 0.3 of rules
/// 19). A merchant met by chance by the bonfire is no Market: as before.
({bool trader, bool smith}) towerMarketKeepersAt(TowerRun run, int floor) {
  final smithFloor = floor + 1 >= towerSmithFirstFloor && run.coinSink;
  if (run.rules < towerMarketKeeperRules || !towerIsMarketAt(run, floor)) {
    return (trader: true, smith: smithFloor);
  }
  return (
    trader: true,
    smith: smithFloor &&
        towerShopFloorsOf(run.rules, floor9: run.floor9Stall).contains(floor),
  );
}

/// Who keeps the merchant's stall after [floor] of [run]: on rules 19 the
/// hooded one exactly when he is the Stranger; before, the look of v2.10.271
/// (towerKeeperLookOf, keyed on the landing the stall stands on, [floor] +
/// 1, as v2.10.271 keyed it).
TowerKeeper towerKeeperOf(TowerRun run, int floor) {
  // A rare merchant first: a Green Descent keeps rules 16, under the
  // Stranger's, and its rare merchant's stall showed the old two looks
  // while it sold his wares (v2.10.540). It changes no draw, so a descent
  // under way shows him too.
  switch (towerRareKeeperAt(run, floor)) {
    case TowerRareKeeper.skills:
      return TowerKeeper.skillSeller;
    case TowerRareKeeper.dice:
      return TowerKeeper.diceSeller;
    case TowerRareKeeper.relics:
      return TowerKeeper.relicSeller;
    case null:
      break;
  }
  // A Descent's plain stall is always the trader's (v2.10.540): the
  // Stranger never comes down, and the old look drew the hooded one half the
  // time. A descent under way too (no draw changes).
  if (run.isDescent) return TowerKeeper.bearded;
  if (run.rules < towerStrangerRules) {
    return towerKeeperLookOf(run.seed, floor + 1);
  }
  return towerStrangerAt(run, floor) ? TowerKeeper.hooded : TowerKeeper.bearded;
}

/// Who keeps the trader's stop a descent [run] stands on, before its store
/// is opened ("Approcher"): the keeper the stall will have once it is
/// (towerKeeperOf at the stop's own depth, as if traded with), so the
/// figure by the fire is the one who sells (v2.10.540).
TowerKeeper descentStopKeeperOf(TowerRun run) => towerKeeperOf(
      run.copyWith(descentStops: {...run.descentStops, run.floor: 'shop:0'}),
      run.floor,
    );

/// The event the seed draws on [floor] of [run] (a floor event, else the
/// peaceful draw's), before the climb's state is read.
TowerEventKind? towerFloorEventKindAt(TowerRun run, int floor) =>
    _floorDrawn(run, floor)?.kind;

/// What a map scrap shows on [floor] of [run] (towerMapScrapOf): the event
/// its landing will hold as the climb stands now (_eventOf, as the landing
/// reads it: the calm first fight, a straight ambush, a rival's reason, the
/// setbacks left, a fork's door), else the store that opens after it
/// (_storeOf: a merchant or a bargain, a fixed shop). Null when it holds
/// none, or none the climb can know yet (a fork's door not taken). The scrap
/// read the seed's draw before v2.10.341 (#1616: 64% of its lines never
/// came).
TowerEventKind? towerMapEventKindAt(TowerRun run, int floor) {
  if (floor < 1 || floor > towerTop) return null;
  final at = run.copyWith(floor: floor);
  final event = _eventOf(at)?.kind;
  if (event != null || floor >= towerTop) return event;
  // A floor climbed again after a fall opens no store (_withStore), but a
  // fixed shop not reached yet (#1842).
  if (towerIsRevisit(at) && !_fixedShopUnseen(run, floor)) return null;
  return _storeOf(run, floor)?.kind;
}

/// [run] with ware [id] sold at the Stranger's stall of [floor]: [price]
/// off the coins, the id in TowerRun.bought, the sale in TowerRun.lastEvent.
TowerRun _strangerSold(TowerRun run, int floor, String id, int price) {
  final sold = run.bought[floor] ?? const [];
  final last = run.lastEvent;
  final before =
      last != null && last.kind == TowerEventKind.merchant && last.from == floor
          ? last
          : null;
  return run.copyWith(
    coins: run.coins - price,
    bought: {
      ...run.bought,
      floor: [...sold, id],
    },
    lastEvent: TowerEventResult(
      kind: TowerEventKind.merchant,
      passed: true,
      from: floor,
      to: floor + 1,
      bought: [...sold, id],
      paid: (before?.paid ?? 0) + price,
      healed: before?.healed ?? 0,
    ),
  );
}

/// [run] buying the Stranger's ware [id] (towerStrangerWareIds) at his
/// stall: one he lays out (towerStrangerWaresOf), once, within the coins;
/// [run] as it is otherwise (the blood price is towerBloodHone's). The rare
/// card and the sealed gear are the stall's cards (TowerRun.stallExtra,
/// replayed by towerHeroOf); the charm clears the next towerCharmFloors
/// floors (TowerRun.skyClearUntil), the scrap shows the next towerMapFloors
/// (TowerRun.mapUntil).
TowerRun _strangerBuy(
  TowerRun run,
  TowerData data,
  String id, {
  SimCharacter? hero,
}) {
  final floor = run.store!;
  final kind = towerStrangerWareIds[id];
  if (kind == null ||
      kind == TowerStockKind.bloodPrice ||
      !towerStrangerWaresOf(run.seed, floor).contains(kind) ||
      (run.bought[floor] ?? const []).contains(id)) {
    return run;
  }
  final price = towerStrangerPriceOf(kind);
  if (price > run.coins) return run;
  TowerRun card(TowerReward reward) => run.copyWith(
        stallExtra: {
          ...run.stallExtra,
          floor: [...?run.stallExtra[floor], reward],
        },
      );
  final TowerRun next;
  switch (kind) {
    case TowerStockKind.rareCard:
      final rare = towerStrangerRareOf(
        run,
        floor,
        hero ?? towerHeroOf(run, data),
      );
      if (rare == null) return run;
      next = card(TowerReward(TowerRewardKind.rare, id: rare));
    case TowerStockKind.sealedGear:
      final gear = towerSealedGearOf(
        run,
        data,
        floor,
        hero ?? towerHeroOf(run, data),
      );
      if (gear == null) return run;
      next = card(TowerReward(TowerRewardKind.gear, id: gear));
    case TowerStockKind.weatherCharm:
      next = run.copyWith(
        skyClearUntil: max(run.skyClearUntil, floor + towerCharmFloors),
      );
    case TowerStockKind.mapScrap:
      next = run.copyWith(mapUntil: max(run.mapUntil, floor + towerMapFloors));
    default:
      return run;
  }
  return _strangerSold(next, floor, id, price);
}

// ---------------------------------------------------------------------------
// The rare merchants (rules 23, tower_rare_merchants.dart).

/// Whether rare ware [kind] has something for [hero] at the stall after
/// [floor] of [run] (a recipe to fuse, a skill to raise, a die not owned, a
/// face to hone, a Relic left, health to win back).
bool _rareUsable(
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  int floor,
  TowerStockKind kind,
) =>
    switch (kind) {
      TowerStockKind.fuseSkills => towerRareFuseCards(
          hero,
          data,
          merge: run.mergeRules,
        ).isNotEmpty,
      TowerStockKind.chosenRank =>
        towerRareRankCards(run, hero, data).isNotEmpty,
      TowerStockKind.freshSkills => towerRareFreshCards(
          run,
          hero,
          data,
          floor,
        ).isNotEmpty,
      TowerStockKind.masteryDie => towerRareMasteryDieOf(hero, data) != null,
      TowerStockKind.clanDie => towerRareClanDiceCards(
          run,
          hero,
          data,
          floor,
        ).isNotEmpty,
      TowerStockKind.trueCut => [
          for (var d = 0; d < towerSmithDiceOf(hero).length; d++)
            ...towerSmithFacesOf(run, hero, d, data),
        ].any((f) => f.honesLeft > 0),
      TowerStockKind.relic => towerRareRelicOf(run, hero, data, floor) != null,
      TowerStockKind.phoenixSigil => data.items[towerPhoenixSigilId] != null &&
          !hero.ownedItemIds.contains(towerPhoenixSigilId),
      TowerStockKind.lastLight => run.health < hero.maxHealth,
      _ => false,
    };

/// The stock of the rare merchant [keeper]'s stall after [floor] of [run]
/// (TowerEventView.stock): his three wares, each once, each when it has
/// something for the hero and the coins pay it.
List<TowerStockView> _rareStockOf(
  TowerRun run,
  TowerData data,
  SimCharacter hero,
  int floor,
  TowerRareKeeper keeper,
) {
  final sold = run.bought[floor] ?? const [];
  return [
    for (final kind in towerRareWaresOf(keeper))
      () {
        final id = towerRareWareId(kind);
        final price = towerRarePriceOf(kind);
        final usable = _rareUsable(run, data, hero, floor, kind);
        return TowerStockView(
          id: id,
          kind: kind,
          price: price,
          amount: switch (kind) {
            TowerStockKind.lastLight => hero.maxHealth - run.health,
            TowerStockKind.trueCut => towerTrueCutHones,
            TowerStockKind.fuseSkills ||
            TowerStockKind.chosenRank ||
            TowerStockKind.freshSkills ||
            TowerStockKind.clanDie =>
              towerRareChoiceCards,
            _ => 1,
          },
          bought: sold.contains(id),
          affordable: !sold.contains(id) &&
              usable &&
              price <= run.coins &&
              run.stallOffer.isEmpty,
          cardId: switch (kind) {
            // Sold: the one bought here, not the next draw (#1729).
            TowerStockKind.relic when sold.contains(id) => towerRareRelicSoldAt(
                run,
                data,
                floor,
              ),
            TowerStockKind.masteryDie when sold.contains(id) =>
              towerRareMasteryDieIdOf(hero),
            TowerStockKind.relic => towerRareRelicOf(run, hero, data, floor),
            TowerStockKind.phoenixSigil => towerPhoenixSigilId,
            TowerStockKind.masteryDie => towerRareMasteryDieOf(hero, data),
            _ => null,
          },
        );
      }(),
  ];
}

/// [run] buying the rare ware [id] (towerRareWareIds) at the rare
/// merchant's stall open on its landing: one of his, once, within the
/// coins, something in it for the hero, no choice of cards still open;
/// [run] as it is otherwise (the true cut is [towerTrueCut]'s). A choice
/// ware lays its cards out (TowerRun.stallOffer, one taken with
/// towerTakeStallBoon); the mastery die and the gear are the stall's cards
/// (TowerRun.stallExtra, replayed by towerHeroOf); Last light sets the
/// health to the max.
TowerRun _rareBuy(
  TowerRun run,
  TowerData data,
  String id, {
  SimCharacter? hero,
}) {
  final floor = run.store!;
  final keeper = towerRareKeeperAt(run, floor);
  final kind = towerRareWareIds[id];
  if (keeper == null ||
      kind == null ||
      kind == TowerStockKind.trueCut ||
      !towerRareWaresOf(keeper).contains(kind) ||
      run.stallOffer.isNotEmpty ||
      (run.bought[floor] ?? const []).contains(id)) {
    return run;
  }
  final price = towerRarePriceOf(kind);
  if (price > run.coins) return run;
  final built = hero ?? towerHeroOf(run, data);
  TowerRun card(TowerReward reward) => run.copyWith(
        stallExtra: {
          ...run.stallExtra,
          floor: [...?run.stallExtra[floor], reward],
        },
      );
  TowerRun offer(List<TowerReward> cards) => run.copyWith(stallOffer: cards);
  final TowerRun next;
  var healed = 0;
  switch (kind) {
    case TowerStockKind.fuseSkills:
      final cards = towerRareFuseCards(built, data, merge: run.mergeRules);
      if (cards.isEmpty) return run;
      next = offer(cards);
    case TowerStockKind.chosenRank:
      final cards = towerRareRankCards(run, built, data);
      if (cards.isEmpty) return run;
      next = offer(cards);
    case TowerStockKind.freshSkills:
      final cards = towerRareFreshCards(run, built, data, floor);
      if (cards.isEmpty) return run;
      next = offer(cards);
    case TowerStockKind.clanDie:
      final cards = towerRareClanDiceCards(run, built, data, floor);
      if (cards.isEmpty) return run;
      next = offer(cards);
    case TowerStockKind.masteryDie:
      final die = towerRareMasteryDieOf(built, data);
      if (die == null) return run;
      next = card(TowerReward(TowerRewardKind.die, id: die));
    case TowerStockKind.relic:
      final relic = towerRareRelicOf(run, built, data, floor);
      if (relic == null) return run;
      next = card(towerRareWornGear(relic));
    case TowerStockKind.phoenixSigil:
      if (!_rareUsable(run, data, built, floor, kind)) return run;
      next = card(towerRareWornGear(towerPhoenixSigilId));
    case TowerStockKind.lastLight:
      if (run.health >= built.maxHealth) return run;
      healed = built.maxHealth - run.health;
      next = run.copyWith(health: built.maxHealth);
    default:
      return run;
  }
  return _rareSold(next, floor, id, price, healed: healed);
}

/// [run] with rare ware [id] sold at the stall of [floor]: [price] off the
/// coins, the id in TowerRun.bought, the sale (and [healed]) in
/// TowerRun.lastEvent.
TowerRun _rareSold(
  TowerRun run,
  int floor,
  String id,
  int price, {
  int healed = 0,
}) {
  final sold = _strangerSold(run, floor, id, price);
  if (healed == 0) return sold;
  final last = sold.lastEvent!;
  return sold.copyWith(
    lastEvent: TowerEventResult(
      kind: last.kind,
      passed: last.passed,
      from: last.from,
      to: last.to,
      bought: last.bought,
      paid: last.paid,
      healed: last.healed + healed,
    ),
  );
}

/// Whether the dice seller's true cut is on offer at the stall open on
/// [run]'s landing (his stall, not bought yet, the coins there).
bool towerTrueCutOffered(TowerRun run) {
  final floor = run.store;
  return floor != null &&
      _openStore(run)?.kind == TowerEventKind.merchant &&
      towerRareKeeperAt(run, floor) == TowerRareKeeper.dice &&
      !(run.bought[floor] ?? const []).contains('dice_cut') &&
      run.coins >= towerRareTrueCutPrice;
}

/// [run] buying the dice seller's true cut: face [face] of the hero's die
/// [dieIndex] (towerSmithDiceOf's order, towerSmithableFaces) honed
/// [towerTrueCutHones] times, as many as it takes (TowerRun.smithed). [run]
/// as it is when the cut is not on offer or the face takes no hone.
TowerRun towerTrueCut(
  TowerRun run,
  TowerData data,
  int dieIndex,
  int face, {
  SimCharacter? hero,
}) {
  if (!towerTrueCutOffered(run)) return run;
  final built = hero ?? towerHeroOf(run, data);
  final faces = towerSmithFacesOf(run, built, dieIndex, data);
  if (face < 0 || face >= faces.length || faces[face].honesLeft <= 0) {
    return run;
  }
  final hones = min(towerTrueCutHones, faces[face].honesLeft);
  final key = towerSmithKey(towerSmithDiceOf(built)[dieIndex], face);
  return _rareSold(
    run.copyWith(
      smithed: {...run.smithed, key: (run.smithed[key] ?? 0) + hones},
    ),
    run.store!,
    'dice_cut',
    towerRareTrueCutPrice,
  );
}

/// The max health the Stranger's blood price costs [run]'s hero now, or
/// null when no stall of his laying it out is open, or it is sold.
int? towerBloodCostOf(TowerRun run, TowerData data, {SimCharacter? hero}) {
  final floor = run.store;
  if (floor == null ||
      _openStore(run)?.kind != TowerEventKind.merchant ||
      !towerStrangerAt(run, floor) ||
      !towerStrangerWaresOf(
        run.seed,
        floor,
      ).contains(TowerStockKind.bloodPrice) ||
      (run.bought[floor] ?? const []).contains('blood')) {
    return null;
  }
  return towerBloodCostFor(hero ?? towerHeroOf(run, data));
}

/// [run] paying the Stranger's blood price: face [face] of the hero's die
/// [dieIndex] (towerSmithDiceOf's order, towerSmithableFaces) honed +1, as
/// the smith hones it (TowerRun.smithed), its cost ([towerBloodCostOf]) cut
/// from the max health for the rest of the climb (TowerRun.bloodCuts), the
/// health held within the new max. [run] as it is when the price is not on
/// offer, the face can take no hone, or the cut would leave no health.
TowerRun towerBloodHone(
  TowerRun run,
  TowerData data,
  int dieIndex,
  int face, {
  SimCharacter? hero,
}) {
  final built = hero ?? towerHeroOf(run, data);
  final cost = towerBloodCostOf(run, data, hero: built);
  if (cost == null || built.maxHealth - cost < 1) return run;
  final faces = towerSmithFacesOf(run, built, dieIndex, data);
  if (face < 0 || face >= faces.length || faces[face].honesLeft <= 0) {
    return run;
  }
  final floor = run.store!;
  final key = towerSmithKey(towerSmithDiceOf(built)[dieIndex], face);
  return _strangerSold(
    run.copyWith(
      smithed: {...run.smithed, key: (run.smithed[key] ?? 0) + 1},
      bloodCuts: {...run.bloodCuts, floor: cost},
      health: min(run.health, built.maxHealth - cost),
    ),
    floor,
    'blood',
    0,
  );
}

/// [run] after its bargain's choice (floor events PR 4): only while the
/// bargain is open on its landing, and once; [run] as it is otherwise.
/// Taken ([accept]): its cut ([towerBargainCostOf] as the hero stands now)
/// saved in TowerRun.bargains, which towerHeroOf replays with the stat
/// point, the health held within the new max. Refused: 0 saved. Either way
/// the choice is TowerRun.lastEvent, and the store stays open until left.
/// [hero], when given, is [run]'s hero already built (towerHeroOf).
TowerRun towerChooseBargain(
  TowerRun run,
  TowerData data,
  bool accept, {
  SimCharacter? hero,
}) {
  final store = _openStore(run);
  if (store == null || store.kind != TowerEventKind.bargain) return run;
  final floor = run.store!;
  if (run.bargains.containsKey(floor)) return run;
  // Fresher Bargains (tower_bargains.dart): another character's deal.
  final deal = towerBargainDealAt(run, floor);
  if (deal != TowerBargainDeal.tally) {
    final took = towerTakeFreshBargain(
      run,
      data,
      floor,
      deal,
      accept,
      hero: hero,
    );
    if (!took.bargains.containsKey(floor)) return run;
    final after = towerHeroOf(took, data).maxHealth;
    return took.copyWith(
      health: min(took.health, after),
      lastEvent: TowerEventResult(
        kind: TowerEventKind.bargain,
        passed: accept,
        from: floor,
        to: floor + 1,
      ),
    );
  }
  // Clan rank 3 with the Tally-Clerk's clan: the cut one step lower.
  final cut = accept
      ? towerClanBargainCostOf(
          run,
          TowerBargainDeal.tally,
          towerBargainCostOf(hero ?? towerHeroOf(run, data)),
        )
      : 0;
  final chosen = run.copyWith(
    bargains: {...run.bargains, floor: cut},
    lastEvent: TowerEventResult(
      kind: TowerEventKind.bargain,
      passed: accept,
      from: floor,
      to: floor + 1,
    ),
  );
  if (!accept) return chosen;
  final after = towerHeroOf(chosen, data).maxHealth;
  return chosen.copyWith(health: min(chosen.health, after));
}

/// [run] taking card [index] of the stall's boon it bought
/// (TowerRun.stallOffer, v2.10.0): applied to the hero as a card of the
/// store's floor (TowerRun.stallBoons, replayed by towerHeroOf after that
/// floor's own card), the offer cleared. [run] as it is when no boon waits,
/// the store is closed, or there is no such card. (A boon raises no max
/// health away: the health stands.)
TowerRun towerTakeStallBoon(TowerRun run, int index) {
  final floor = run.store;
  if (floor == null ||
      run.stallOffer.isEmpty ||
      index < 0 ||
      index >= run.stallOffer.length) {
    return run;
  }
  final card = run.stallOffer[index];
  // The coin sink's 2nd and 3rd boon: after the first, in TowerRun.stallExtra;
  // a rare merchant's cards too (rules 23: he sells no boon).
  if (run.stallBoons.containsKey(floor) ||
      towerRareKeeperAt(run, floor) != null) {
    return run.copyWith(
      stallExtra: {
        ...run.stallExtra,
        floor: [...?run.stallExtra[floor], card],
      },
      stallOffer: const [],
    );
  }
  return run.copyWith(
    stallBoons: {...run.stallBoons, floor: card},
    stallOffer: const [],
  );
}

/// [run] with the store on its landing left (floor events PR 4): closed,
/// the landing's own event next; [run] as it is when none is open. A
/// stall's boon bought and not chosen is given its first card (so the
/// climb never stalls).
TowerRun towerLeaveStore(TowerRun run) {
  if (run.store == null) return run;
  if (run.stallOffer.isNotEmpty) run = towerTakeStallBoon(run, 0);
  return run.copyWith(clearStore: true);
}

/// [run] choosing the card on a shortcut's landing (floor events PR 2):
/// its floor the one below the landing, already counted in TowerRun.crest,
/// its offer on the table.
bool towerIsShortcutLanding(TowerRun run) =>
    run.status == TowerStatus.choosing &&
    run.floor <= run.crest &&
    run.hasTable;

/// [run]'s floor is met again (at or below TowerRun.crest): it pays
/// nothing (towerAfterFight) and holds no event. (A shortcut's landing
/// card is not a floor met again.)
bool towerIsRevisit(TowerRun run) =>
    !run.isOver &&
    run.crest > 0 &&
    run.floor <= run.crest &&
    !towerIsShortcutLanding(run) &&
    !towerSkippedUnpaid(run);

/// Whether [run]'s floor was jumped over and never paid (#1838): a fall
/// brought the climb down to it, and its first win pays as any floor's. A
/// shortcut's landing table was the one of the floor below the landing:
/// that floor is paid.
bool towerSkippedUnpaid(TowerRun run) =>
    run.skippedFloors.contains(run.floor) &&
    !run.loot.containsKey(run.floor) &&
    !run.taken.containsKey(run.floor) &&
    !run.refused.contains(run.floor);

/// The event on [run]'s floor, as the run stands: none when its events are
/// off (TowerRun.events 0), on a floor met again, or a test with no setback
/// left.
///
/// On a door climb (rules 12, tower_doors.dart) a fork's floor and the
/// floor after it draw none: a fork's landing holds the event of the Event
/// door taken there (towerDoorEventOn), its numbers the fork's
/// (towerDoorNumbersOf).
_Drawn? _eventOf(TowerRun run) {
  if (run.events < 1 || run.isOver || run.floor <= run.crest) return null;
  final quiet = run.doorsOn && towerForkQuiet(run.floor);
  final drawn = quiet
      ? _doorDrawn(run)
      : _floorDrawn(run, run.floor) ??
          // The calm first fight's parleys and shortcuts, drawn again higher
          // (tower_calm_first.dart, the user's pick).
          (run.calmFirst ? _calmMovedTo(run)[run.floor] : null);
  // A store is not the floor's: it opens on the landing above it.
  if (drawn == null || _isStore(drawn.kind)) return null;
  // The calm first fight holds none; an ambush taken straight into its
  // fight none that asks a choice before it (tower_calm_first.dart).
  if (towerCalmFloor(run)) return null;
  if (towerStraightAmbush(run) &&
      (drawn.kind == TowerEventKind.parley ||
          drawn.kind == TowerEventKind.shortcut)) {
    return null;
  }
  if (drawn.kind == TowerEventKind.test &&
      run.setbacks >= towerSetbacksPerRun) {
    return null;
  }
  // Rules 22: a rival only from floor 4 and for a reason (tower_grudges.dart);
  // one chosen through the Rival door always holds (the December review:
  // the door promised a skip that never came when no grudge held).
  if (drawn.kind == TowerEventKind.rival && !quiet && !towerRivalHolds(run)) {
    return null;
  }
  return drawn;
}

/// The event the seed draws on [floor] of [run] (a floor event, else the
/// peaceful draw's), before the run's state is read.
_Drawn? _floorDrawn(TowerRun run, int floor) =>
    _drawn(run.seed, floor) ??
    (run.events >= towerPeacefulEvents
        ? _peacefulDrawn(run.seed, floor, run.rules, memory: run.memory)
        : null);

/// The floors at most the calm climb's moved events need: the first ones.
const int _towerCalmMovedFirst = 4;

/// The parleys and shortcuts [run]'s first floors would hold but its calm
/// first fight and straight ambushes drop (tower_calm_first.dart), each
/// drawn again, in order, on the first ordinary floor from
/// [_towerCalmMovedFirst] up that holds no event of its own (a shortcut
/// only where its skip fits, not on a door's fork): the climb keeps as many
/// of each. By floor, as drawn.
/// The floors [run]'s calm climb moved a parley or a shortcut to
/// (_calmMovedTo), by floor: the event's kind.
Map<int, TowerEventKind> towerCalmMovedOf(TowerRun run) => {
      for (final MapEntry(:key, :value) in _calmMovedTo(run).entries)
        key: value.kind,
    };

Map<int, _Drawn> _calmMovedTo(TowerRun run) {
  final lost = [
    for (var f = 1; f < _towerCalmMovedFirst; f++)
      if (!(run.doorsOn && towerForkQuiet(f)))
        if (_floorDrawn(run, f) case final d?
            when (d.kind == TowerEventKind.parley ||
                    d.kind == TowerEventKind.shortcut) &&
                (f == 1 || towerEarlyFloorOf(run.rules, f)))
          d,
  ];
  final moved = <int, _Drawn>{};
  var floor = _towerCalmMovedFirst;
  for (final d in lost) {
    while (floor < towerTop) {
      final f = floor++;
      if (_isGate(f) ||
          _floorDrawn(run, f) != null ||
          (run.doorsOn && towerForkQuiet(f))) {
        continue;
      }
      if (d.kind == TowerEventKind.shortcut &&
          (f + 2 >= towerTop || _isGate(f + 1) || _isGate(f + 2))) {
        continue;
      }
      moved[f] = d;
      break;
    }
  }
  return moved;
}

/// The event an Event door set on [run]'s floor (rules 12), as drawn.
_Drawn? _doorDrawn(TowerRun run) {
  final kind = towerDoorEventOn(run);
  if (kind == null) return null;
  final numbers = towerDoorNumbersOf(run.seed, towerForkAt(run.floor)!);
  return _Drawn(kind, numbers.fall, numbers.roll, clanId: numbers.clanId);
}

/// Where the shortcut on [run]'s [floor] lands (_towerShortcutLandsOn; one
/// taken through a door, towerDoorShortcutLandsOn).
int _shortcutLandsOn(TowerRun run, int floor, int fall) =>
    towerDoorEventOn(run) == TowerEventKind.shortcut
        ? towerDoorShortcutLandsOn(floor, fall)
        : _towerShortcutLandsOn(floor, fall);

/// The kind of event on [run]'s floor, or none (see towerEventOf).
TowerEventKind? towerEventKindOf(TowerRun run) => _eventOf(run)?.kind;

/// The ability a setback on [floor] checks ([towerSetbackAbilities] in
/// turn: floor 1 strength, 2 dexterity, 3 wisdom, 4 strength...).
String towerSetbackAbilityOf(int floor) =>
    towerSetbackAbilities[(floor - 1) % towerSetbackAbilities.length];

/// The ability a parley's talk on [floor] checks ([towerParleyAbilities]
/// in turn: floor 1 charisma, 2 wisdom, 3 dexterity, 4 charisma...).
String towerParleyAbilityOf(int floor) =>
    towerParleyAbilities[(floor - 1) % towerParleyAbilities.length];

/// The DC of a setback on [floor]: 10, one more every 6 floors (10 to 14).
/// A parley's talk is checked against it too.
int towerSetbackDcOf(int floor) =>
    towerSetbackDcBase + (floor - 1) ~/ towerSetbackDcFloors;

/// The modifier [hero] brings to a setback's or a parley's check of
/// [ability] (checkBonusFor its score): the one read the roll
/// (towerAfterEvent, towerChooseParley) and the view (towerEventOf) share.
int towerCheckModifierOf(SimCharacter hero, String ability) =>
    checkBonusFor(hero.abilityScore(ability));

/// The stat picks [run] will take before the setback on its floor is
/// rolled (TowerEventView.picksBeforeCheck): those its height earns once
/// the floor is won, less those it took. 0 when the floor's win gives no
/// level and none waits, or once the Level Up is done (choosing).
int towerPicksBeforeSetback(TowerRun run) {
  // Rules 2 has no stat picks (its Level Up is a card table).
  if (run.rules >= 2) return 0;
  final height = max(run.floor, run.crest);
  final earned = (towerLevelAfter(height) - 1) * levelStatPicks;
  return max(0, earned - run.statPicks.length);
}

/// The first gate (warden or boss) above [floor], or the top.
int _nextGate(int floor) {
  for (var g = floor + 1; g < towerTop; g++) {
    if (_isGate(g)) return g;
  }
  return towerTop;
}

/// Where a shortcut on [floor] skipping [skip] floors lands: [skip] floors
/// past the next one, never past the floor before the next gate.
int _towerShortcutLandsOn(int floor, int skip) =>
    min(floor + 1 + skip, _nextGate(floor) - 1);

/// [floor] made tougher for a shortcut (the proposal's option (a)): a lone
/// foe made an Elite (eliteStatMultiplier); a lone foe already an Elite
/// stays one, its extra times eliteStatMultiplier; a pack the same foes as
/// an Elite pack ([TowerFloor.elitePack]): its extra times
/// eliteStatMultiplier, no foe added (one more foe made the late packs'
/// shortcut lost 39% of the time and took floors 21 and 22 over 10% of
/// the runs, seeds 1 to 2000).
TowerFloor towerShortcutFloor(TowerFloor floor) => TowerFloor(
      floor: floor.floor,
      kind: floor.kind,
      chapter: floor.chapter,
      extra: floor.isPack || floor.elite
          ? floor.extra * eliteStatMultiplier
          : floor.extra,
      enemyIds: floor.enemyIds,
      affixes: floor.affixes,
      elite: !floor.isPack,
      elitePack: floor.isPack,
      events: floor.events,
      heat: floor.heat,
      rules: floor.rules,
      foeScale: floor.foeScale,
      armour: floor.armour,
      quietEarly: floor.quietEarly,
      lateDamage: floor.lateDamage,
    );

/// [run] with its shortcut taken ([accept]) or declined: only before the
/// fight of a floor that offers one, and once; [run] as it is otherwise.
/// Taken, the floor's fight is towerShortcutFloor's (towerFloorOf).
TowerRun towerChooseShortcut(TowerRun run, TowerData data, bool accept) {
  if (run.status != TowerStatus.climbing ||
      run.shortcut != null ||
      _eventOf(run)?.kind != TowerEventKind.shortcut) {
    return run;
  }
  return run.copyWith(shortcut: accept);
}

/// The guardian's clan of the parley on [run]'s floor; null when it holds
/// none (towerEventOf).
@visibleForTesting
String? towerParleyClanOf(TowerRun run) {
  final event = _eventOf(run);
  return event?.kind == TowerEventKind.parley ? event!.clanId : null;
}

/// [run] after its parley's choice (floor events PR 3): only before the
/// fight of a floor that offers one, and once; [run] as it is otherwise.
/// The fight chosen ([talk] false): TowerRun.parley false, the floor's
/// fight. Talked: sworn to the guardian's clan, passed with no roll; else
/// the setback's d20 check (towerParleyAbilityOf, towerSetbackDcOf).
/// Passed, the run lands on the next floor, the floor counted in
/// TowerRun.crest (its level arrives, its max health added; its picks
/// wait; its marks paid by height), its spoils, card and recovery given
/// up. Failed, TowerRun.parley true and the floor's fight. Either way the
/// talk's end is TowerRun.lastEvent. [hero], when given, is [run]'s hero
/// already built (towerHeroOf): the check's modifier is read from it.
TowerRun towerChooseParley(
  TowerRun run,
  TowerData data,
  bool talk, {
  SimCharacter? hero,
}) {
  if (run.status != TowerStatus.climbing || run.parley != null) return run;
  final event = _eventOf(run);
  if (event == null || event.kind != TowerEventKind.parley) return run;
  if (!talk) return run.copyWith(parley: false);
  final from = run.floor;
  final TowerEventResult result;
  if (run.clanIds.contains(event.clanId)) {
    result = TowerEventResult(
      kind: TowerEventKind.parley,
      passed: true,
      from: from,
      to: from + 1,
    );
  } else {
    final ability = towerParleyAbilityOf(from);
    final dc = towerSetbackDcOf(from);
    // Clan rank 2: +1 against the clan's own guardian.
    final modifier =
        towerCheckModifierOf(hero ?? towerHeroOf(run, data), ability) +
            towerClanParleyEdgeOf(run, event.clanId);
    final passed = checkPasses(event.roll, modifier, dc);
    result = TowerEventResult(
      kind: TowerEventKind.parley,
      roll: event.roll,
      total: event.roll + modifier,
      ability: ability,
      modifier: modifier,
      dc: dc,
      passed: passed,
      from: from,
      to: passed ? from + 1 : from,
    );
  }
  if (!result.passed) return run.copyWith(parley: true, lastEvent: result);
  // The parley's floor was stood on (talked past, not jumped over): it is
  // not among TowerRun.skippedFloors.
  final landed = _land(
    run.copyWith(
      lastEvent: result,
      parleyClans: {
        ...run.parleyClans,
        event.clanId: (run.parleyClans[event.clanId] ?? 0) + 1,
      },
      clearShortcut: true,
      clearParley: true,
      clearStore: true,
    ),
    from,
    from + 1,
    data,
  );
  // The last landing: a Level Up earned by the talk is dealt here, no floor
  // won is left to deal it (#1842).
  if (landed.rules >= 2 &&
      landed.floor >= towerTop &&
      towerLevelUpsPending(landed) > 0) {
    final dealt = towerDealTable(
      landed.copyWith(floor: from, status: TowerStatus.choosing),
      data,
      towerHeroOf(landed, data),
      TowerTableKind.levelUp,
    );
    if (dealt.hasTable) return dealt;
  }
  // A fixed shop is on the landing however its floor was passed (#1808).
  final shop = run.events >= towerPeacefulEvents &&
      _fixedShopUnseen(run, from) &&
      _storeOf(run, from) != null;
  return towerDealDoors(
    data: data,
    shop ? towerNoteStoreSeen(landed.copyWith(store: from)) : landed,
  );
}

/// The floor after the last gate (warden or boss) below [floor]: 1 when
/// none is: a fall never goes below it.
int towerFloorAfterGate(int floor) {
  for (var g = floor - 1; g >= 1; g--) {
    if (_isGate(g)) return g + 1;
  }
  return 1;
}

/// Where a setback on [floor] falling [fall] floors lands: the next floor
/// would be [floor] + 1, so [fall] floors down is [floor] - [fall] + 1,
/// never below the floor after the last gate.
int _towerSetbackFallTo(int floor, int fall) =>
    max(towerFloorAfterGate(floor), floor - fall + 1);

/// The fall a failed test of [run] takes: one floor (the one failed, to
/// replay) on rules [towerReplayOneRules] and up, the drawn [fall] before.
int towerSetbackFallOf(TowerRun run, int fall) =>
    run.rules >= towerReplayOneRules ? 1 : fall;

/// What the floor screen shows of [run]'s floor and its event (floor events
/// PR 1, the proposal's "State for UX-2"). Null when the run's events are
/// off (TowerRun.events 0, a run saved before) or over, or when there is
/// nothing to show (no event, not a floor met again, no last result). A
/// floor met again gives a view with [TowerEventView.kind] null and
/// [TowerEventView.revisit] true. [hero], when given, is [run]'s hero
/// already built (towerHeroOf): a test's modifier is read from it.
TowerEventView? towerEventOf(
  TowerRun run,
  TowerData data, {
  SimCharacter? hero,
}) {
  // A descent has no floor events (events 0) but its stops open stores.
  if ((run.events < 1 && !run.isDescent) || run.isOver) return null;
  final store = _openStore(run);
  if (store != null) return _storeView(run, data, store, hero);
  if (run.events < 1) return null;
  // A shortcut's landing card: no event, the shortcut's result.
  final event = towerIsShortcutLanding(run) ? null : _eventOf(run);
  final revisit = towerIsRevisit(run);
  if (event == null && !revisit && run.lastEvent == null) return null;
  final setbacksLeft = max(0, towerSetbacksPerRun - run.setbacks);
  final floor = run.floor;
  switch (event?.kind) {
    case TowerEventKind.test:
      final ability = towerSetbackAbilityOf(floor);
      final dc = towerSetbackDcOf(floor);
      final modifier = towerCheckModifierOf(
        hero ?? towerHeroOf(run, data),
        ability,
      );
      return TowerEventView(
        kind: TowerEventKind.test,
        floor: floor,
        revisit: false,
        setbacksLeft: setbacksLeft,
        ability: ability,
        dc: dc,
        modifier: modifier,
        picksBeforeCheck: towerPicksBeforeSetback(run),
        chance: checkChance(modifier: modifier, dc: dc),
        fallTo: _towerSetbackFallTo(
          floor,
          towerSetbackFallOf(run, event!.fall),
        ),
        gain: 1,
        background: _towerEventBackgroundOf(TowerEventKind.test),
        result: run.lastEvent,
      );
    case TowerEventKind.rival:
      return TowerEventView(
        kind: TowerEventKind.rival,
        floor: floor,
        revisit: false,
        setbacksLeft: setbacksLeft,
        rounds: towerRivalRounds,
        landsOn: floor + 2,
        background: _towerEventBackgroundOf(TowerEventKind.rival),
        result: run.lastEvent,
      );
    case TowerEventKind.shortcut:
      final tough = towerShortcutFloor(
        towerFloorsFor(
          run.seed,
          data.enemies,
          heat: run.heat,
          rules: run.rules,
          armour: run.armourMeter,
        )[floor - 1],
      );
      final landsOn = _shortcutLandsOn(run, floor, event!.fall);
      return TowerEventView(
        kind: TowerEventKind.shortcut,
        floor: floor,
        revisit: false,
        setbacksLeft: setbacksLeft,
        foeIds: tough.enemyIds,
        elite: tough.elite,
        elitePack: tough.elitePack,
        skip: landsOn - floor - 1,
        landsOn: landsOn,
        lossEndsRun: true,
        accepted: run.shortcut,
        background: _towerEventBackgroundOf(TowerEventKind.shortcut),
        result: run.lastEvent,
      );
    case TowerEventKind.parley:
      final ability = towerParleyAbilityOf(floor);
      final dc = towerSetbackDcOf(floor);
      final modifier =
          towerCheckModifierOf(hero ?? towerHeroOf(run, data), ability) +
              towerClanParleyEdgeOf(run, event!.clanId);
      return TowerEventView(
        kind: TowerEventKind.parley,
        floor: floor,
        revisit: false,
        setbacksLeft: setbacksLeft,
        ability: ability,
        dc: dc,
        modifier: modifier,
        picksBeforeCheck: 0,
        chance: checkChance(modifier: modifier, dc: dc),
        clanId: event.clanId,
        oathPass: run.clanIds.contains(event.clanId),
        landsOn: floor + 1,
        forgoes: towerParleyForgoes,
        accepted: run.parley,
        background: _towerEventBackgroundOf(TowerEventKind.parley),
        result: run.lastEvent,
      );
    // A store is shown by _storeView (_eventOf never holds one).
    case TowerEventKind.merchant:
    case TowerEventKind.bargain:
    case null:
      return TowerEventView(
        kind: null,
        floor: floor,
        revisit: revisit,
        setbacksLeft: setbacksLeft,
        result: run.lastEvent,
      );
  }
}

/// The view of the store [store] open on [run]'s landing (floor events
/// PR 4): TowerEventView.storeOpen.
TowerEventView _storeView(
  TowerRun run,
  TowerData data,
  _Drawn store,
  SimCharacter? hero,
) {
  final floor = run.store!;
  final built = hero ?? towerHeroOf(run, data);
  final setbacksLeft = max(0, towerSetbacksPerRun - run.setbacks);
  if (store.kind == TowerEventKind.bargain) {
    final chosen = run.bargains[floor];
    final deal = towerBargainDealAt(run, floor);
    final numbers = towerBargainNumbersOf(deal, floor, built, run: run);
    return TowerEventView(
      kind: TowerEventKind.bargain,
      floor: run.floor,
      revisit: false,
      setbacksLeft: setbacksLeft,
      maxHealthCost: towerClanBargainCostOf(
        run,
        TowerBargainDeal.tally,
        towerBargainCostOf(built),
      ),
      deal: deal,
      dealCost: numbers.cost,
      dealGain: numbers.gain,
      healthFull: run.health >= built.maxHealth,
      stat: built.preferredStat,
      points: towerBargainPoints,
      accepted: chosen == null
          ? null
          : chosen > 0 || run.bargainTaken.contains(floor),
      storeOpen: true,
      background: _towerEventBackgroundOf(TowerEventKind.bargain),
      result: run.lastEvent,
    );
  }
  final wallet = run.coins;
  final sold = run.bought[floor] ?? const [];
  // The Hooded Stranger (rules 19): his three wares, no clan's half price,
  // no boon.
  if (towerStrangerAt(run, floor)) {
    final bloodCost = towerBloodCostFor(built);
    return TowerEventView(
      kind: TowerEventKind.merchant,
      floor: run.floor,
      revisit: false,
      setbacksLeft: setbacksLeft,
      clanId: store.clanId,
      discount: false,
      wallet: wallet,
      stranger: true,
      keeper: TowerKeeper.hooded,
      stock: [
        for (final kind in towerStrangerWaresOf(run.seed, floor))
          () {
            final id = towerStrangerWareId(kind);
            final price = towerStrangerPriceOf(kind);
            final rare = kind == TowerStockKind.rareCard
                ? towerStrangerRareOf(run, floor, built)
                : null;
            final usable = switch (kind) {
              // A rare card only while the climb holds none.
              TowerStockKind.rareCard => rare != null,
              TowerStockKind.bloodPrice => built.maxHealth - bloodCost >= 1,
              _ => true,
            };
            return TowerStockView(
              id: id,
              kind: kind,
              price: price,
              amount: switch (kind) {
                TowerStockKind.weatherCharm => towerCharmFloors,
                TowerStockKind.mapScrap => towerMapFloors,
                _ => 1,
              },
              bought: sold.contains(id),
              affordable: !sold.contains(id) && usable && price <= wallet,
              cardId: rare,
              healthCost: kind == TowerStockKind.bloodPrice ? bloodCost : 0,
            );
          }(),
      ],
      storeOpen: true,
      background: _towerEventBackgroundOf(TowerEventKind.merchant),
      result: run.lastEvent,
    );
  }
  // A rare merchant (rules 23): his three wares, no clan's half price, no
  // boon.
  if (towerRareKeeperAt(run, floor) case final keeper?) {
    return TowerEventView(
      kind: TowerEventKind.merchant,
      floor: run.floor,
      revisit: false,
      setbacksLeft: setbacksLeft,
      clanId: store.clanId,
      discount: false,
      wallet: wallet,
      rareKeeper: keeper,
      keeper: towerKeeperOf(run, floor),
      stock: _rareStockOf(run, data, built, floor, keeper),
      storeOpen: true,
      background: _towerEventBackgroundOf(TowerEventKind.merchant),
      result: run.lastEvent,
    );
  }
  final boonPrice = towerStockPriceOf(run, TowerStockKind.boon, store.clanId);
  return TowerEventView(
    kind: TowerEventKind.merchant,
    floor: run.floor,
    revisit: false,
    setbacksLeft: setbacksLeft,
    clanId: store.clanId,
    discount: run.clanIds.contains(store.clanId),
    wallet: wallet,
    keeper: towerKeeperOf(run, floor),
    stock: [
      for (final MapEntry(key: id, value: kind) in _towerStockIds.entries)
        TowerStockView(
          id: id,
          kind: kind,
          price: towerStockPriceOf(run, kind, store.clanId),
          amount: switch (kind) {
            TowerStockKind.salve => _towerSalveHealOf(built),
            TowerStockKind.potions => towerBundlePotions,
            TowerStockKind.boon => towerBoonKinds.length,
            _ => 1,
          },
          bought: sold.contains(id),
          affordable: !sold.contains(id) &&
              _canTake(run, kind, built) &&
              towerStockPriceOf(run, kind, store.clanId) <= wallet,
        ),
    ],
    boon: TowerStockView(
      id: towerStallBoonId,
      kind: TowerStockKind.boon,
      price: boonPrice,
      amount: towerBoonKinds.length,
      bought: sold.contains(towerStallBoonId),
      affordable: !sold.contains(towerStallBoonId) && boonPrice <= wallet,
    ),
    storeOpen: true,
    background: _towerEventBackgroundOf(TowerEventKind.merchant),
    result: run.lastEvent,
  );
}

/// [next] (climbing) landed on floor [to] from floor [from] (the floor
/// the hero stood on), the floors below it counted in TowerRun.crest: their
/// level-ups arrive (their max health added; their picks wait), their
/// spoils and cards are lost. The floors between [from] and [to], jumped
/// over, join TowerRun.skippedFloors.
///
/// On rules 2 the floors passed pay their Tower XP here (towerXpFor): their
/// levels' max health arrives, their Level Up tables wait for the next
/// floor won (towerDealTable).
TowerRun _land(TowerRun next, int from, int to, TowerData data) {
  final before = towerHeroOf(next, data).maxHealth;
  final skipped = {
    ...next.skippedFloors,
    for (var f = from + 1; f < to; f++) f,
  };
  var landed = next.copyWith(
    floor: to,
    crest: max(next.crest, to - 1),
    skippedFloors: skipped.length == next.skippedFloors.length
        ? null
        : (skipped.toList()..sort()),
  );
  if (next.rules >= 2) {
    final floors = towerFloorsFor(
      next.seed,
      data.enemies,
      events: next.events,
      heat: next.heat,
      rules: next.rules,
      armour: next.armourMeter,
    );
    landed = landed.copyWith(
      xp: {
        ...next.xp,
        for (var f = next.heightCleared + 1; f <= to - 1; f++)
          if (!next.xp.containsKey(f)) f: towerXpFor(floors[f - 1]),
      },
    );
  }
  final after = towerHeroOf(landed, data).maxHealth;
  return landed.copyWith(
    health: (next.health + after - before).clamp(1, after),
  );
}

/// The rival's end after [run]'s fight of its floor, won in [rounds]
/// (null: not counted, so not in time); null when the floor holds no rival
/// (towerAfterFight saves it, towerPick lands by it).
TowerEventResult? towerRivalResultOf(TowerRun run, int? rounds) {
  if (_eventOf(run)?.kind != TowerEventKind.rival) return null;
  final passed = rounds != null && rounds <= towerRivalRounds;
  return TowerEventResult(
    kind: TowerEventKind.rival,
    passed: passed,
    from: run.floor,
    to: passed ? run.floor + 2 : run.floor + 1,
  );
}

/// [next] (the run moved on from [won], its floor won and its card
/// applied) after [won]'s floor's event: a setback's test rolled (pass, a
/// potion, to the bag or drunk when it is full; fail, the fall, the height
/// kept in TowerRun.crest), a rival beaten in time landing two floors up
/// (the skipped floor's level-ups arrive here, their max health added; its
/// spoils and card are lost). [next] as it is when there is no event.
///
/// With the event modal on (towerEventModalOn), a setback's test is not
/// rolled here: [next] is held on [won]'s floor, TowerStatus.choosing with
/// no card on the table and TowerRun.checkPending (so its height, its hero
/// and its marks are [next]'s), until towerResolveCheck rolls it.
TowerRun towerAfterEvent(TowerRun won, TowerRun next, TowerData data) {
  if (towerIsShortcutLanding(won)) return next;
  final event = _eventOf(won);
  if (event == null) return next;
  final from = won.floor;
  switch (event.kind) {
    // A parley's floor won: its fight was fought (the talk failed, or the
    // fight chosen), the climb as usual.
    case TowerEventKind.parley:
    // A store is never the floor's own event (_eventOf).
    case TowerEventKind.merchant:
    case TowerEventKind.bargain:
      return next;
    case TowerEventKind.rival:
      final result = won.lastEvent;
      if (result == null ||
          result.kind != TowerEventKind.rival ||
          result.from != from ||
          !result.passed) {
        return next;
      }
      return _land(next, from, from + 2, data);
    case TowerEventKind.shortcut:
      if (won.shortcut != true) return next;
      final to = _shortcutLandsOn(won, from, event.fall);
      final landed = _land(next, from, to, data).copyWith(
        lastEvent: TowerEventResult(
          kind: TowerEventKind.shortcut,
          passed: true,
          from: from,
          to: to,
        ),
      );
      // The card on landing (the proposal's "card on landing"): the floor
      // below the landing deals its offer, as the one just won would.
      final hero = towerHeroOf(landed, data);
      // Rules 2: the floor below the landing deals its loot table (and the
      // Level Ups waiting), as a floor won does.
      if (landed.rules >= 2) {
        final dealt = towerDealTable(
          landed.copyWith(floor: to - 1, status: TowerStatus.choosing),
          data,
          hero,
          TowerTableKind.loot,
        );
        return dealt.hasTable ? dealt : landed;
      }
      final offer = towerRunOfferFor(landed, data, to - 1, hero);
      if (offer.isEmpty) return landed;
      return landed.copyWith(
        floor: to - 1,
        status: TowerStatus.choosing,
        offer: offer,
      );
    case TowerEventKind.test:
      if (towerEventModalOn &&
          !won.checkPending &&
          next.status == TowerStatus.climbing &&
          next.floor == from + 1) {
        return next.copyWith(
          status: TowerStatus.choosing,
          floor: from,
          offer: const [],
          checkPending: true,
        );
      }
      final hero = towerHeroOf(next, data);
      final ability = towerSetbackAbilityOf(from);
      final dc = towerSetbackDcOf(from);
      // The hero after the floor's Level Up picks, spoils and card (the
      // view's modifier is the same read: towerCheckModifierOf; see
      // TowerEventView.picksBeforeCheck).
      final modifier = towerCheckModifierOf(hero, ability);
      final passed = checkPasses(event.roll, modifier, dc);
      final to = passed
          ? from + 1
          : _towerSetbackFallTo(from, towerSetbackFallOf(next, event.fall));
      final result = TowerEventResult(
        kind: TowerEventKind.test,
        roll: event.roll,
        total: event.roll + modifier,
        ability: ability,
        modifier: modifier,
        dc: dc,
        passed: passed,
        from: from,
        to: to,
      );
      if (passed) {
        // The potion: to the bag, or drunk when it is full.
        return next.potions < towerBagCapOf(next)
            ? next.copyWith(potions: next.potions + 1, lastEvent: result)
            : next.copyWith(
                // The rare Brimming card's too (#1837).
                health: min(
                  hero.maxHealth,
                  next.health + towerOverflowHealOf(next, 1),
                ),
                coins: next.coins + towerOverflowCoinsOf(next, 1),
                coinsEarned: next.coinsEarned + towerOverflowCoinsOf(next, 1),
                lastEvent: result,
              );
      }
      return next.copyWith(
        floor: to,
        crest: max(next.crest, from),
        setbacks: next.setbacks + 1,
        lastEvent: result,
        // Purse's pedlar asks again on the landings climbed again (#1842).
        pedlarAsked: {
          for (final f in next.pedlarAsked)
            if (f < to) f,
        },
      );
  }
}

/// [run] with the setback's check waiting on its floor rolled (the event
/// modal, TowerRun.checkPending): exactly what towerAfterEvent rolls with
/// the modal off, then the store on the landing (towerOpenStore), as the
/// run moving on from the floor would. The roll is the floor's d20 from
/// the seed and the modifier is read from the hero as it stands (after the
/// floor's picks and cards), so the same result however often the run is
/// saved and loaded. [run] as it is when no check waits.
TowerRun towerResolveCheck(TowerRun run, TowerData data) {
  if (!run.checkPending || run.status != TowerStatus.choosing) return run;
  final next = run.copyWith(
    status: TowerStatus.climbing,
    floor: run.floor + 1,
    checkPending: false,
  );
  return towerOpenStore(run, towerAfterEvent(run, next, data), data: data);
}
