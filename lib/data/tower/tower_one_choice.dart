// One choice a screen (the user's rule of 3 December 2026, the screens UX
// drew and the user approved on 4 December): the Tower's landing shows one
// decision at a time, in a fixed order, and the store sells one good at a
// time. This file says which step a landing is at and what a store sells;
// it changes no rule and no number.
//
// The landing's order: the doors (a fork), the merchant's store (or the
// bargain, a store with one choice), the floor's own event when it asks a
// choice (a shortcut, a parley: a landing with a store holds its event
// after it, towerLeaveStore), the pedlar's potion (Purse), then the fight.
// A step with nothing to choose is skipped.

import 'tower_coin_sink.dart';
import 'tower_coins.dart' show towerStallBoonId;
import 'tower_calm_first.dart' show towerStraightAmbush;
import 'tower_doors.dart' show towerDoorPending;
import 'tower_events.dart';
import 'tower_hero.dart' show TowerData;
import 'tower_rules4.dart' show towerCanBuyPotion;
import 'tower_run.dart';
import 'tower_skill_face.dart' show towerPendingSkillOf;

/// The step a landing is at (towerLandingStepOf).
enum TowerLandingStep {
  /// A new skill waiting for its face (tower_skill_face.dart, the trial
  /// on): placed before anything else, wherever the climb stands.
  placeSkill,

  /// The fork's doors (towerDoorPending).
  doors,

  /// The merchant's store, open until left, or its boon still to take
  /// (TowerRun.stallOffer).
  store,

  /// The floor's event asking a choice: a bargain (a store of one choice)
  /// or, once any store is left, a shortcut or a parley not chosen yet.
  event,

  /// Purse's pedlar: a potion for towerPedlarPrice, asked once a landing
  /// (TowerRun.pedlarAsked), while one can be bought (towerCanBuyPotion).
  pedlar,

  /// Nothing left to choose: the fight (its die picked with it,
  /// TowerController.fight).
  fight,
}

/// The step [run]'s landing is at, or null when it is not on a landing (a
/// table to choose, a check to roll, a fight begun, the climb over).
TowerLandingStep? towerLandingStepOf(TowerRun run, TowerData data) {
  // A new skill waiting for its face comes first, an ambush's floor too:
  // the reward is placed (or declined) and saved before the ambush's banner
  // and fight (v2.10.332, the user's hand test: "the player is sent to the
  // ambush before applying the die to the face or not").
  if (towerPendingSkillOf(run, data) != null) {
    return TowerLandingStep.placeSkill;
  }
  // An ambush taken straight into its fight (tower_calm_first.dart): the
  // fight at once, only its die and gear to pick; the pedlar waits for the
  // landing after it.
  if (towerStraightAmbush(run) &&
      run.status == TowerStatus.climbing &&
      !towerDoorPending(run)) {
    return TowerLandingStep.fight;
  }
  if (run.status != TowerStatus.climbing || run.fightBegun) {
    return run.status == TowerStatus.climbing ? TowerLandingStep.fight : null;
  }
  if (towerDoorPending(run)) return TowerLandingStep.doors;
  final event = towerEventOf(run, data);
  if (event != null && event.accepted == null) {
    switch (event.kind) {
      case TowerEventKind.shortcut || TowerEventKind.parley:
        return TowerLandingStep.event;
      case TowerEventKind.bargain when event.storeOpen:
        return TowerLandingStep.event;
      default:
    }
  }
  if (run.stallOffer.isNotEmpty ||
      (event?.kind == TowerEventKind.merchant && event!.storeOpen)) {
    return TowerLandingStep.store;
  }
  if (towerCanBuyPotion(run) && !run.pedlarAsked.contains(run.floor)) {
    return TowerLandingStep.pedlar;
  }
  return TowerLandingStep.fight;
}

/// [run] with the pedlar declined on its landing ("Go on"): asked, nothing
/// bought. Buying (towerBuyPotion) answers it too.
TowerRun towerDeclinePedlar(TowerRun run) => run.pedlarAsked.contains(run.floor)
    ? run
    : run.copyWith(pedlarAsked: {...run.pedlarAsked, run.floor});

/// What a store sells (towerStoreGoodsOf).
enum TowerStoreGoodKind {
  /// Heals a share of max health (TowerStockKind.salve).
  salve,

  /// Potions in the bag (TowerStockKind.potions).
  potions,

  /// The stall's first boon: three cards, one taken (TowerStockKind.boon).
  boon,

  /// The coin sink's second and third boon (towerBuyExtraBoon), once the
  /// first is bought.
  extraBoon,

  /// The coin sink's smith (towerSmith): one face of a die honed, from
  /// towerSmithFirstFloor, once a stall. Its die and face are chosen in
  /// their own pop-ins (towerSmithDiceOf, towerSmithableFaces).
  smith,

  /// The Hooded Stranger's wares (rules 19, tower_stranger.dart): a rare
  /// rule card (TowerStoreGood.cardId), sealed gear, a weather charm, a map
  /// scrap, and the blood price (a hone paid in max health,
  /// TowerStoreGood.healthCost: its die and face chosen as the smith's,
  /// towerBloodHone).
  rareCard,
  sealedGear,
  weatherCharm,
  mapScrap,
  bloodPrice,

  /// A rare merchant's ware (rules 23, tower_rare_merchants.dart): its id's
  /// texts (tower_ware_ID), bought with Buy; a choice of cards opens as a
  /// boon's. [TowerStoreGood.cardId] the Relic, the Sigil or the die it is.
  rareWare,

  /// The dice seller's true cut: two hones on one face (towerTrueCut), its
  /// die and face picked as the smith's.
  trueCut,
}

/// One good of the store open on a landing: one line of the store's menu,
/// its own pop-in when tapped.
class TowerStoreGood {
  const TowerStoreGood({
    required this.kind,
    required this.id,
    required this.price,
    required this.amount,
    required this.soldOut,
    required this.affordable,
    this.cardId,
    this.healthCost = 0,
  });

  final TowerStoreGoodKind kind;

  /// Its id in TowerRun.bought ('salve', 'potions', 'boon', 'boon2',
  /// 'boon3'), or 'smith'.
  final String id;

  /// Its price in coins, the sworn discount applied.
  final int price;

  /// What it gives: the health a salve heals, the potions a bundle adds,
  /// the cards a boon shows; 1 for the smith (one step on one face).
  final int amount;

  /// Bought already at this store, nothing more of it here.
  final bool soldOut;

  /// Can be bought now: not sold out, of use (room in the bag), within the
  /// coins.
  final bool affordable;

  /// The Stranger's rare card: the card it is (tower_rare_cards.dart).
  final String? cardId;

  /// The Stranger's blood price: the max health it costs.
  final int healthCost;
}

/// The goods of the merchant's store open on [run]'s landing, in the
/// menu's order: the stock, the boon, the next extra boon (coin sink, once
/// the first is bought), the smith (coin sink, late floors). Empty when no
/// merchant is open (a bargain is an event, not a store).
List<TowerStoreGood> towerStoreGoodsOf(TowerRun run, TowerData data) {
  final view = towerEventOf(run, data);
  if (view == null || view.kind != TowerEventKind.merchant || !view.storeOpen) {
    return const [];
  }
  final extra = towerExtraBoonPrice(run);
  return [
    for (final stock in view.stock ?? const <TowerStockView>[])
      TowerStoreGood(
        kind: switch (stock.kind) {
          TowerStockKind.salve => TowerStoreGoodKind.salve,
          TowerStockKind.rareCard => TowerStoreGoodKind.rareCard,
          TowerStockKind.sealedGear => TowerStoreGoodKind.sealedGear,
          TowerStockKind.weatherCharm => TowerStoreGoodKind.weatherCharm,
          TowerStockKind.mapScrap => TowerStoreGoodKind.mapScrap,
          TowerStockKind.bloodPrice => TowerStoreGoodKind.bloodPrice,
          TowerStockKind.trueCut => TowerStoreGoodKind.trueCut,
          TowerStockKind.potions ||
          TowerStockKind.boon =>
            TowerStoreGoodKind.potions,
          _ => TowerStoreGoodKind.rareWare,
        },
        id: stock.id,
        price: stock.price,
        amount: stock.amount,
        soldOut: stock.bought,
        affordable: stock.affordable,
        cardId: stock.cardId,
        healthCost: stock.healthCost,
      ),
    if (view.boon case final boon?)
      TowerStoreGood(
        kind: TowerStoreGoodKind.boon,
        id: boon.id,
        price: boon.price,
        amount: boon.amount,
        soldOut: boon.bought,
        affordable: boon.affordable,
      ),
    if (extra != null)
      TowerStoreGood(
        kind: TowerStoreGoodKind.extraBoon,
        id: '$towerStallBoonId${towerBoonsBoughtAt(run, run.store!) + 1}',
        price: extra,
        amount: view.boon?.amount ?? 3,
        soldOut: false,
        affordable: extra <= run.coins,
      ),
    if (towerSmithOffered(run))
      TowerStoreGood(
        kind: TowerStoreGoodKind.smith,
        id: 'smith',
        price: towerSmithPriceOf(run),
        amount: 1,
        soldOut: towerSmithUsedHere(run),
        affordable:
            !towerSmithUsedHere(run) && towerSmithPriceOf(run) <= run.coins,
      ),
  ];
}

/// What the fire must settle before its banner says "Fight" (2.10.522, the
/// direct path fire → fight): the landing's step when it is not the fight
/// (a skill to place, the doors, a store, an event asking a choice, the
/// pedlar), in [towerLandingStepOf]'s order; null when the fight is next or
/// the run is not on a landing. A floor with a real choice keeps it. A
/// floor's setback is no choice and no step: it is told on the banner
/// ([towerSetbackOnBanner]) and rolled after the win, as ever.
TowerLandingStep? towerChoiceBeforeFight(TowerRun run, TowerData data) {
  final step = towerLandingStepOf(run, data);
  return step == TowerLandingStep.fight ? null : step;
}

/// The setback [run]'s floor holds, to tell on the fire's banner (2.10.523,
/// the user's yes to "the floor 2 test shown on the banner"): the floor's
/// event view (towerEventOf) when it is a setback still to come, null
/// otherwise (no setback, a floor met again, none left to take, or the
/// banner not up: not on a landing, or the fight begun). Its fields: the
/// [TowerEventView.ability] checked, the [TowerEventView.dc], the hero's
/// [TowerEventView.modifier] as it stands, the [TowerEventView.chance] to
/// pass, the floor a fail lands on ([TowerEventView.fallTo]) and the potions
/// a pass gives ([TowerEventView.gain]); [TowerEventView.picksBeforeCheck]
/// above 0 says a Level Up pick still to come may move the modifier.
/// Nothing is rolled here and the rule does not move: the floor's fight
/// comes first, the check after its win, its picks and its card
/// (TowerRun.checkPending, rolled by towerResolveCheck).
TowerEventView? towerSetbackOnBanner(TowerRun run, TowerData data) {
  if (towerLandingStepOf(run, data) != TowerLandingStep.fight ||
      run.fightBegun) {
    return null;
  }
  final event = towerEventOf(run, data);
  if (event == null ||
      event.kind != TowerEventKind.test ||
      event.revisit ||
      event.setbacksLeft <= 0) {
    return null;
  }
  return event;
}
