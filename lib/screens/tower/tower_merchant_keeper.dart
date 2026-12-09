// Who keeps a Tower merchant's stall (v2.10.271, the user's two shopkeepers: a
// bearded trader in a wide-brimmed hat, and a hooded, cloaked one). A look only:
// the pick is a function of the climb's seed and the floor, so a merchant floor
// keeps its keeper on a resume and the climb's merchants look varied. It changes
// no rule and no stock; Core may take the pick over later (the hooded one will
// sell other goods) by changing this one function or by feeding it.
import 'dart:math' as math;

enum TowerKeeper { bearded, hooded }

/// The keeper of the merchant on [floor] of the climb [seed].
TowerKeeper towerMerchantKeeper(int seed, int floor) {
  final h = math.Random(seed * 7919 + floor * 104729).nextInt(2);
  return h == 0 ? TowerKeeper.bearded : TowerKeeper.hooded;
}

/// The keeper's sitting-down sheet (9 frames of 64 px, facing the fire).
String towerKeeperSheet(TowerKeeper keeper) =>
    'assets/visuals/tower_bonfire/merchant_${keeper.name}_sit_east.png';
