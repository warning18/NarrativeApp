// The Market (v2.10.275, the user's layout A of 9 December 2026): the store
// of a fixed shop's floor (10, 19, 20, towerShopFloorsOf) or of a Market
// door is its own screen, a room with three stalls in a row; a merchant met
// by chance on a landing stays the bonfire's keeper (towerKeeperOf).
//
// The stalls hold today's goods, split: the trader's (salve, potions, the
// boon and the coin sink's extra boons), the smith's (one hone, from the
// stores of landing towerSmithFirstFloor; closed cloth before), and a third
// place closed for now (scenery). No rule, no price, no number changes here:
// buying is towerBuy, towerBuyExtraBoon and towerSmith, as before.
// Pure, as the rest of lib/data/tower/.

import 'tower_events.dart';
import 'tower_hero.dart' show TowerData;
import 'tower_one_choice.dart';
import 'tower_run.dart';

/// Who keeps a Market stall.
enum TowerStallKeeper {
  /// The bearded trader: salve, potions, the boon and its extras.
  trader,

  /// The Hooded Stranger: never a Market's since v2.10.275 (he sits by the
  /// bonfire), kept for the screen's switch.
  stranger,

  /// The smith: one hone (the coin sink, from towerSmithFirstFloor).
  smith,

  /// A closed stall, cloth down: nothing to tap.
  closed,
}

/// The number of stalls a Market shows, in a row.
const int towerMarketStalls = 3;

/// One stall of the Market.
class TowerStallView {
  const TowerStallView({
    required this.keeper,
    required this.open,
    this.goods = const [],
  });

  final TowerStallKeeper keeper;

  /// Open: it sells something here (the smith before his floor, and the
  /// closed stall, are not).
  final bool open;

  /// Its goods, in the menu's order (towerStoreGoodsOf, split by stall).
  final List<TowerStoreGood> goods;

  /// Every good of an open stall bought: nothing left to buy here.
  bool get soldOut => open && goods.every((g) => g.soldOut);
}

/// The Market open on [run]'s landing.
class TowerMarketView {
  const TowerMarketView({
    required this.floor,
    required this.clanId,
    required this.stalls,
  });

  /// The store's floor (TowerRun.store).
  final int floor;

  /// The trader's clan (the sworn half price, TowerEventView.discount).
  final String? clanId;

  /// The stalls, in the order shown: the trader's, the smith's, a closed one.
  final List<TowerStallView> stalls;
}

/// The Market open on [run]'s landing (towerIsMarketAt), or null: no store,
/// a bargain, or a merchant met by chance (the bonfire's keeper).
TowerMarketView? towerMarketOf(TowerRun run, TowerData data) {
  final floor = run.store;
  if (floor == null || !towerIsMarketAt(run, floor)) return null;
  final view = towerEventOf(run, data);
  if (view == null || view.kind != TowerEventKind.merchant || !view.storeOpen) {
    return null;
  }
  final goods = towerStoreGoodsOf(run, data);
  final trader = [
    for (final g in goods)
      if (g.kind != TowerStoreGoodKind.smith) g,
  ];
  final smith = [
    for (final g in goods)
      if (g.kind == TowerStoreGoodKind.smith) g,
  ];
  return TowerMarketView(
    floor: floor,
    clanId: view.clanId,
    stalls: [
      TowerStallView(
        keeper: TowerStallKeeper.trader,
        open: trader.isNotEmpty,
        goods: trader,
      ),
      TowerStallView(
        keeper: TowerStallKeeper.smith,
        open: smith.isNotEmpty,
        goods: smith,
      ),
      const TowerStallView(keeper: TowerStallKeeper.closed, open: false),
    ],
  );
}
