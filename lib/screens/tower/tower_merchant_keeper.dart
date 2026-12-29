// Who keeps a Tower merchant's stall (v2.10.271, the user's two shopkeepers: a
// bearded trader in a wide-brimmed hat, and a hooded, cloaked one). Core's
// pick since v2.10.272 (tower_stranger.dart, towerKeeperOf): on rules 19 the
// hooded one is the Hooded Stranger, with his own wares, so his face always
// matches his stock; a climb begun before keeps v2.10.271's look.
import '../../data/tower/tower_events.dart'
    show descentStopKeeperOf, towerKeeperOf;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../data/tower/tower_stranger.dart'
    show TowerKeeper, towerKeeperLookOf;

export '../../data/tower/tower_stranger.dart' show TowerKeeper;

/// The keeper of the merchant open on [run]'s landing (Core's pick).
TowerKeeper towerMerchantKeeperOf(TowerRun run) =>
    towerMerchantKeeperOverride ??
    // A descent's trader's stop before its store opens: the stall's own
    // keeper (v2.10.540; floor - 1 read another depth's).
    (run.isDescent && run.store == null
        ? descentStopKeeperOf(run)
        : towerKeeperOf(run, run.store ?? run.floor - 1));

/// Tests and pictures: every merchant's landing kept by this keeper.
TowerKeeper? towerMerchantKeeperOverride;

/// v2.10.271's look of the merchant on landing [floor] of the climb [seed]
/// (a climb begun before rules 19).
TowerKeeper towerMerchantKeeper(int seed, int floor) =>
    towerKeeperLookOf(seed, floor);

/// The keeper's sitting-down sheet (9 frames of 64 px, facing the fire).
String towerKeeperSheet(TowerKeeper keeper) =>
    'assets/visuals/tower_bonfire/merchant_${keeper.name}_sit_east.png';

/// Whether [keeper] walks in to the fire once the hero sits (v2.10.406): the
/// Hooded Stranger comes in from the stair; the Stair-Chandler keeps his
/// place by the fire and is there when the hero arrives. A look only.
bool towerKeeperWalksIn(TowerKeeper keeper) =>
    towerKeeperWalksInOverride ?? keeper != TowerKeeper.bearded;

/// Tests and pictures: every keeper walks in (true) or is seated (false).
bool? towerKeeperWalksInOverride;

/// How [keeper] looks by the fire of a merchant's landing (v2.10.405, the
/// user's picks of 21 December): the bearded Stair-Chandler sits (his sitting
/// sheet); the hooded Stranger is now the caped keeper holding his black and
/// neon-green banner on a pole (Art's 64 x 84 sheets): he walks in, then
/// stands by the fire breathing. A look only.
({String sheet, String? walk, int walkCell, bool stands}) towerKeeperRest(
        TowerKeeper keeper) =>
    switch (keeper) {
      TowerKeeper.hooded => (
          sheet: 'assets/visuals/tower_bonfire/merchant_caped_idle_east.png',
          walk: 'assets/visuals/tower_bonfire/merchant_caped_walk_east.png',
          walkCell: 64,
          stands: true,
        ),
      // The rare merchants (rules 23), Art's sheets (v2.10.407): each holds
      // his own banner, walks in and stands by the fire.
      TowerKeeper.skillSeller => _standing('scribe'),
      TowerKeeper.diceSeller => _standing('knot_mender'),
      TowerKeeper.relicSeller => _standing('reliquarist'),
      TowerKeeper.bearded => (
          sheet: towerKeeperSheet(keeper),
          walk: 'assets/visuals/tower_bonfire/merchant_bearded_walk_east.png',
          walkCell: 48,
          stands: false,
        ),
    };

/// A keeper who walks in and stands by the fire: Art's idle and walk sheets
/// (6 frames of 64 x 84 each) for [name].
({String sheet, String? walk, int walkCell, bool stands}) _standing(
        String name) =>
    (
      sheet: 'assets/visuals/tower_bonfire/merchant_${name}_idle_east.png',
      walk: 'assets/visuals/tower_bonfire/merchant_${name}_walk_east.png',
      walkCell: 64,
      stands: true,
    );
