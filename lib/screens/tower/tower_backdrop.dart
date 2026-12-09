// The Tower floor's backdrop (v1.895; in the ink greys from v1.1004, the
// recolours of the same plates): a PixelLab picture of the tower's room
// for the band the party climbs in (floors 1 to 10, 11 to 20, 21 to 30),
// cover-fitted behind the floor screen with the page's own colour laid over it,
// so the text and panels on top read as they always did (the layout is not
// touched; only what is drawn behind it).
import 'package:flutter/material.dart';
import 'ink/ink_mist.dart';
import 'ink/ink_seasons.dart';
import 'ink/ink_weather.dart' show inkWeatherClockOf;

/// The band of a floor: 1 for floors 1 to 10, 2 for 11 to 20, 3 above.
int towerBandOf(int floor) => floor <= 10
    ? 1
    : floor <= 20
        ? 2
        : 3;

/// The picture of [band] (1 to 3).
String towerBackdropAsset(int band) =>
    'assets/visuals/tower_ink/tower_band${band.clamp(1, 3)}.png';

/// The painted scene of the fight on [floor] (Art's ink scenes, 360 x 640:
/// Lower Stairs, Middle Halls, the Crown), cropped into the foes' and the
/// hero's panels; and the dice plate of the same band, the ground seen from
/// above, under the dice (v1.1008).
String towerFightScene(int floor) =>
    'assets/visuals/tower_ink/fight_band${towerBandOf(floor)}_scene.png';
String towerFightDicePlate(int floor) =>
    'assets/visuals/tower_ink/fight_band${towerBandOf(floor)}_dice.png';

/// The picture of a special floor: the wardens (5, 15, 25) and the bosses (10,
/// 20, 30) each have their own; null for an ordinary floor.
String? towerFloorPlate(int floor) => switch (floor) {
      5 || 15 || 25 => 'assets/visuals/tower_ink/tower_ward$floor.png',
      10 || 20 || 30 => 'assets/visuals/tower_ink/tower_boss$floor.png',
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

/// The market floor's plate (Art's, 180 x 320): the stair-well's landing with
/// a wide empty paved floor, where the stalls and their keepers stand.
const String towerMarketPlate = 'assets/visuals/tower_ink/tower_market.png';

/// The Green Descent's plate of [depth] (Art's six, 180 x 320), by what the
/// depth holds (Core's reading of descent_map.dart): the Overgrown Hall 1-4, the
/// Root-choked Stair 5-8 (the gate at 6), the Flooded Nave 9-12 (the Bone
/// Keeper at 12), the Titan's Hand 13-18 (the Waking Finger at 18), the Glow
/// Cistern 19-23, and the Gardener's chamber at 24 only.
String descentPlate(int depth) {
  final name = depth >= 24
      ? 'gardener'
      : depth >= 19
          ? 'cistern'
          : depth >= 13
              ? 'hand'
              : depth >= 9
                  ? 'nave'
                  : depth >= 5
                      ? 'rootstair'
                      : 'hall';
  return 'assets/visuals/descent/descent_$name.png';
}

/// The end of a run: the picture of a won run, of a lost one.
String towerEndPlate({required bool won}) =>
    'assets/visuals/tower_ink/tower_${won ? 'win' : 'lose'}.png';

/// How much of the page's colour lies over the picture.
const double _towerBackdropVeil = 0.58;

/// The Crown's floors (band 3) lie under a thicker veil: its pale stairs make
/// the text hard to read otherwise.
const double _towerCrownVeil = 0.7;

class TowerBackdrop extends StatelessWidget {
  const TowerBackdrop(
      {super.key,
      required this.floor,
      required this.child,
      this.asset,
      this.stage,
      this.descent = false});

  final int floor;

  /// A Green Descent's depth: its own plates instead of the Tower's.
  final bool descent;

  /// A picture to wear in place of the floor's (the end of a run).
  final String? asset;
  final Widget child;

  /// A scene drawn on the plate itself, under [child] (the bonfire): it fills
  /// the same box as the picture and reads the same cover transform.
  final Widget? stage;

  @override
  Widget build(BuildContext context) {
    final ground = Theme.of(context).colorScheme.surface;
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          asset ??
              (descent
                  ? descentPlate(floor)
                  : towerFloorPlate(floor) ??
                      towerBackdropAsset(towerBandOf(floor))),
          key: const Key('tower_backdrop'),
          fit: BoxFit.cover,
          filterQuality: FilterQuality.none,
          gaplessPlayback: true,
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
        ),
        ColoredBox(
          color: ground.withValues(
            alpha:
                towerBandOf(floor) == 3 ? _towerCrownVeil : _towerBackdropVeil,
          ),
        ),
        if (stage != null) Positioned.fill(child: stage!),
        // The season's leaves and petals: over the picture, under every
        // control and text, never over them (the user's weather rule).
        if (inkWeatherClockOf(context)?.season case final season?
            when season != TowerSeason.winter)
          InkSeasonLayer(season: season),
        // The fog's mist: over the picture, under every control.
        const InkMist(),
        if (towerBandOf(floor) == 3)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: const [0, 0.4],
                colors: [
                  ground.withValues(alpha: 0.5),
                  ground.withValues(alpha: 0)
                ],
              ),
            ),
          ),
        child,
      ],
    );
  }
}
