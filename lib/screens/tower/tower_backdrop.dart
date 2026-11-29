// The Tower floor's backdrop (v1.895; in the ink greys from v1.1004, the
// recolours of the same plates): a PixelLab picture of the tower's room
// for the band the party climbs in (floors 1 to 10, 11 to 20, 21 to 30),
// cover-fitted behind the floor screen with the page's own colour laid over it,
// so the text and panels on top read as they always did (the layout is not
// touched; only what is drawn behind it).
import 'package:flutter/material.dart';

/// The band of a floor: 1 for floors 1 to 10, 2 for 11 to 20, 3 above.
int towerBandOf(int floor) => floor <= 10
    ? 1
    : floor <= 20
        ? 2
        : 3;

/// The snowless twins of the plates that have snow painted in (Art's repaints,
/// `<name>_thaw.png` beside the plate): the floors with no snow in their sky
/// wear the twin. Empty until the files exist; adding a file name here is all
/// that wires it.
const Set<String> towerSnowlessTwins = {};

/// [plate] for a floor whose sky has snow ([snowy]), or its snowless twin when
/// it has one (towerSnowlessTwins), else [plate] as it is.
String towerPlateFor(String plate, {bool snowy = true}) {
  if (snowy) return plate;
  final twin = plate.replaceFirst(RegExp(r'\.png$'), '_thaw.png');
  return towerSnowlessTwins.contains(twin) ? twin : plate;
}

/// The picture of [band] (1 to 3).
String towerBackdropAsset(int band, {bool snowy = true}) =>
    towerPlateFor('assets/visuals/tower_ink/tower_band${band.clamp(1, 3)}.png',
        snowy: snowy);

/// The painted scene of the fight on [floor] (Art's ink scenes, 360 x 640:
/// Lower Stairs, Middle Halls, the Crown), cropped into the foes' and the
/// hero's panels; and the dice plate of the same band, the ground seen from
/// above, under the dice (v1.1008).
String towerFightScene(int floor, {bool snowy = true}) => towerPlateFor(
    'assets/visuals/tower_ink/fight_band${towerBandOf(floor)}_scene.png',
    snowy: snowy);
String towerFightDicePlate(int floor, {bool snowy = true}) => towerPlateFor(
    'assets/visuals/tower_ink/fight_band${towerBandOf(floor)}_dice.png',
    snowy: snowy);

/// The picture of a special floor: the wardens (5, 15, 25) and the bosses (10,
/// 20, 30) each have their own; null for an ordinary floor.
String? towerFloorPlate(int floor, {bool snowy = true}) => switch (floor) {
      5 || 15 || 25 => towerPlateFor(
          'assets/visuals/tower_ink/tower_ward$floor.png',
          snowy: snowy),
      10 || 20 || 30 => towerPlateFor(
          'assets/visuals/tower_ink/tower_boss$floor.png',
          snowy: snowy),
      _ => null,
    };

/// The picture of a floor's event while it is on offer (TowerEventView's
/// `background`: 'parley', 'merchant' (the shop, the Stair-Chandler's) or
/// 'bargain' (the Tally-Clerk's alcove)); null for the floor's own. One line per plate, so a plate is swapped
/// by changing a file name here (the user picks among Art's versions).
String? towerEventPlate(String background) => switch (background) {
      'parley' => 'assets/visuals/tower_ink/tower_parley.png',
      'merchant' => 'assets/visuals/tower_ink/tower_shop.png',
      'bargain' => 'assets/visuals/tower_ink/tower_bargain.png',
      _ => null,
    };

/// The end of a run: the picture of a won run, of a lost one.
String towerEndPlate({required bool won}) =>
    'assets/visuals/tower_ink/tower_${won ? 'win' : 'lose'}.png';

/// How much of the page's colour lies over the picture.
const double _towerBackdropVeil = 0.58;

class TowerBackdrop extends StatelessWidget {
  const TowerBackdrop(
      {super.key, required this.floor, required this.child, this.asset});

  final int floor;

  /// A picture to wear in place of the floor's (the end of a run).
  final String? asset;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ground = Theme.of(context).colorScheme.surface;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          asset ??
              towerFloorPlate(floor) ??
              towerBackdropAsset(towerBandOf(floor)),
          key: const Key('tower_backdrop'),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.none,
          gaplessPlayback: true,
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
        ),
        ColoredBox(color: ground.withValues(alpha: _towerBackdropVeil)),
        child,
      ],
    );
  }
}
