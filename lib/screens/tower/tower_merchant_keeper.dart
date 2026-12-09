// Who keeps a Tower merchant's stall (v2.10.271, the user's two shopkeepers: a
// bearded trader in a wide-brimmed hat, and a hooded, cloaked one). Core's
// pick since v2.10.272 (tower_stranger.dart, towerKeeperOf): on rules 19 the
// hooded one is the Hooded Stranger, with his own wares, so his face always
// matches his stock; a climb begun before keeps v2.10.271's look.
import '../../data/tower/tower_events.dart' show towerKeeperOf;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../data/tower/tower_stranger.dart'
    show TowerKeeper, towerKeeperLookOf;

export '../../data/tower/tower_stranger.dart' show TowerKeeper;

/// The keeper of the merchant open on [run]'s landing (Core's pick).
TowerKeeper towerMerchantKeeperOf(TowerRun run) =>
    towerKeeperOf(run, run.store ?? run.floor - 1);

/// v2.10.271's look of the merchant on landing [floor] of the climb [seed]
/// (a climb begun before rules 19).
TowerKeeper towerMerchantKeeper(int seed, int floor) =>
    towerKeeperLookOf(seed, floor);

/// The keeper's sitting-down sheet (9 frames of 64 px, facing the fire).
String towerKeeperSheet(TowerKeeper keeper) =>
    'assets/visuals/tower_bonfire/merchant_${keeper.name}_sit_east.png';
