// The Tower's discovery (the user's picks of 7 December 2026, UX-2's
// timeline docs/ux-shots/round-discovery/): a new player meets the Tower's
// systems one at a time.
//
// - The clans' oaths come after the first floor-10 boss is beaten: on a
//   player's first climbs no oath is offered (nor sworn at the start) until
//   the climb has won floor [towerOathsOpenFloor]; once any climb has gone
//   past it ([TowerProgress.bestFloor]) every new climb offers them as
//   before.
// - The Marks shop opens after the first climb ended, by a death or a win
//   ([TowerProgress.runs]).
// - Heat and the Green Descent appear after the first win
//   ([TowerProgress.wins]).
//
// Not locked: the hero's pick (people and calling) from the first climb,
// and Reroll and Banish in the first fight.
//
// Read from the progress the game already keeps, so a save that already
// passed these points counts as unlocked; nothing new is saved but the
// climb's own [TowerRun.oathsLate], set as it begins. The screens ask
// [towerFeatureUnlocked]; the rules ask [towerOathsOpenIn].

import 'tower_progress.dart';
import 'tower_run.dart';

/// Whether a new player meets the systems one at a time: on.
const bool towerDiscoveryLive = true;

/// Test hook: when set, wins over [towerDiscoveryLive].
bool? towerDiscoveryOverride;

bool get towerDiscoveryOn => towerDiscoveryOverride ?? towerDiscoveryLive;

/// The floor whose boss, beaten, opens the clans' oaths: from its win on, a
/// climb deals them.
const int towerOathsOpenFloor = 10;

/// What the discovery holds back until its moment.
enum TowerFeature {
  /// The clans' oaths (sworn on the way up, or at the start).
  oaths,

  /// The Marks shop (the unlocks bought with marks).
  marksShop,

  /// The Heat ladder on the start screen.
  heat,

  /// The Green Descent beside the climb.
  descent,
}

/// Whether [feature] is open for a player of [progress]; with [run] (the
/// climb under way) the oaths open in it too once it has won
/// [towerOathsOpenFloor]. Everything is open with the discovery off.
bool towerFeatureUnlocked(
  TowerFeature feature,
  TowerProgress progress, {
  TowerRun? run,
}) {
  if (!towerDiscoveryOn) return true;
  switch (feature) {
    case TowerFeature.oaths:
      return !towerOathsLateFor(progress) ||
          (run != null && towerOathsOpenIn(run));
    case TowerFeature.marksShop:
      return progress.runs > 0;
    case TowerFeature.heat:
    case TowerFeature.descent:
      return progress.wins > 0;
  }
}

/// Whether a climb begun by a player of [progress] holds its oaths back
/// until floor [towerOathsOpenFloor] is won: no climb of theirs has gone
/// past it yet, nor won.
bool towerOathsLateFor(TowerProgress progress) =>
    towerDiscoveryOn &&
    progress.bestFloor <= towerOathsOpenFloor &&
    // The floor-10 boss beaten and the climb left at its table (#1842).
    !progress.embersOpen &&
    progress.wins == 0;

/// Whether [run] deals the clans' oaths now: always, but on a climb begun
/// with them held back ([TowerRun.oathsLate]), only from floor
/// [towerOathsOpenFloor] won.
bool towerOathsOpenIn(TowerRun run) =>
    !run.oathsLate || run.floor >= towerOathsOpenFloor;
