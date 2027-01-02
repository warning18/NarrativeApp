// The Tower floor's backdrop (v1.895; in the ink greys from v1.1004, the
// recolours of the same plates): a PixelLab picture of the tower's room
// for the band the party climbs in (floors 1 to 10, 11 to 20, 21 to 30),
// cover-fitted behind the floor screen with the page's own colour laid over it,
// so the text and panels on top read as they always did (the layout is not
// touched; only what is drawn behind it).
import 'package:flutter/material.dart';
import '../../widgets/tower_brutal_plates.dart';
import 'ink/ink_mist.dart';
import 'ink/ink_seasons.dart';
import 'ink/ink_weather.dart' show inkWeatherClockOf;
import 'tower_bonfire.dart' show towerBandGround, towerStageGroundY;

/// The band of a floor as the plates count it: 1 for floors 1 to 10, 2 for
/// 11 to 20, 3 above (the data's towerBandOf, tower_fresh.dart, counts from 0).
int towerPlateBandOf(int floor) => floor <= 10
    ? 1
    : floor <= 20
        ? 2
        : 3;

/// The picture of [band] (1 to 3).
String towerBackdropAsset(int band) =>
    'assets/visuals/tower_ink/tower_band${band.clamp(1, 3)}.png';

/// Art's full set of Tower plates (180 x 320, `assets/visuals/tower_plates/
/// plate_KEY.png`): corridors c, closed rooms r, halls h, stairwells s,
/// shafts v and the specials x. Each band climbs through its own kinds of room
/// (the lower stairs: corridors, cells and stairwells; the middle halls: halls
/// and rooms; the Crown: shafts, great halls and stair towers), one plate per
/// floor, always the same one for a floor. Left out because their floor does
/// not hold the fire: h12 (water), h13 (a bridge, a figure), v4 and s6
/// (diagonal floors), x4 (open sky).
const Map<int, List<String>> towerPlateKeys = {
  1: ['c1', 'c2', 'r1', 'c3', 's1', 'c4', 'r3', 'c5', 's3', 'c6', 'r5', 'r2'],
  2: [
    'h1',
    'r4',
    'h3',
    'h2',
    'r7',
    'h4',
    'h5',
    'r6',
    'h10',
    'h6',
    'r9',
    'h7',
    'r10',
    'r11'
  ],
  3: [
    'v1',
    'h9',
    'v2',
    's2',
    'h11',
    'v3',
    'r12',
    'v5',
    's7',
    'h8',
    'v6',
    's8',
    'r14',
    'h14'
  ],
};

/// The special floors' plates: the wardens' gatehouse (x1), the bosses'
/// arena (x2) and the throne hall of the last boss (x3). Off: those floors
/// keep their own ink plates ([towerFloorPlate]) until the user picks.
const bool towerSpecialPlatesOn = false;
const Map<int, String> towerSpecialPlateKeys = {
  5: 'x1',
  15: 'x1',
  25: 'x1',
  10: 'x2',
  20: 'x2',
  30: 'x3',
};

/// The key of [floor]'s plate in Art's full set, or null (a special floor
/// with its own plate, a floor beyond the set).
String? towerPlateKeyOf(int floor) {
  if (towerSpecialPlatesOn && towerSpecialPlateKeys.containsKey(floor)) {
    return towerSpecialPlateKeys[floor];
  }
  if (towerFloorPlate(floor) != null) return null;
  final keys = towerPlateKeys[towerPlateBandOf(floor)]!;
  return keys[(floor - 1) % keys.length];
}

/// The picture of [floor] from the full set, or null.
String? towerPlateAsset(int floor) {
  final key = towerPlateKeyOf(floor);
  return key == null ? null : 'assets/visuals/tower_plates/plate_$key.png';
}

/// What the bonfire's ground table ([towerBandGround]) is read by on [floor]:
/// the band for the old plates, key 1 (the standard floor line: the fire at
/// x122 of 180, the feet on row 301 of 320, as Art's stage check) for a plate
/// of the full set, which stays so unless a plate needs its own entry.
int towerGroundKeyOf(int floor) =>
    towerPlateKeyOf(floor) == null ? towerPlateBandOf(floor) : 1;

/// The painted scene of the fight on [floor] (Art's ink scenes, 360 x 640:
/// Lower Stairs, Middle Halls, the Crown), cropped into the foes' and the
/// hero's panels; and the dice plate of the same band, the ground seen from
/// above, under the dice (v1.1008).
String towerFightScene(int floor) =>
    'assets/visuals/tower_ink/fight_band${towerPlateBandOf(floor)}_scene.png';
String towerFightDicePlate(int floor) =>
    'assets/visuals/tower_ink/fight_band${towerPlateBandOf(floor)}_dice.png';

/// The picture of a special floor: the wardens (5, 15, 25) and the bosses (10,
/// 20, 30) each have their own; null for an ordinary floor.
String? towerFloorPlate(int floor) =>
    towerSpecialPlatesOn && towerSpecialPlateKeys.containsKey(floor)
        ? null
        : switch (floor) {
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

/// The veil over a brutalist room: lighter than the old plates', the room's
/// warm light being the point.
const double towerRoomVeil = 0.4;

/// Where the page's words sit (the band, the title, the floor's name, a won
/// floor's choice: the top band), a brutalist room is darkened a little more:
/// the page's colour at [towerRoomTextVeil] down to [towerRoomTextVeilFull]
/// of the height, fading out by [towerRoomTextVeilEnd]; the rest of the room
/// as it is (QA's read of 2.10.566, the manager's notes: protect the words,
/// not the wall; test/ux_tower_brutal_plates_test.dart checks the contrast
/// behind the words on every room).
const double towerRoomTextVeil = 0.55;
const double towerRoomTextVeilFull = 0.22;
const double towerRoomTextVeilEnd = 0.29;

/// The soft dark backing behind the floor page's list headings ("Oaths",
/// "Foes"), which stand lower, over the room's lit wall: the words are
/// protected, not the wall.
const double towerHeadingBacking = 0.5;

/// The text veil's strength at [y], a share of the page's height.
double towerRoomTextVeilAt(double y) => y <= towerRoomTextVeilFull
    ? towerRoomTextVeil
    : y >= towerRoomTextVeilEnd
        ? 0
        : towerRoomTextVeil *
            (towerRoomTextVeilEnd - y) /
            (towerRoomTextVeilEnd - towerRoomTextVeilFull);

/// The top of [plate] in a floor page of [box] on [floor]: its ground row on
/// the fire scene's ground line (tower_bonfire.dart, a cover transform of a
/// 360 x 640 plate), fit to width.
double towerRoomTopOf(Size box, int floor, BrutalPlate plate) {
  final w = box.width, h = box.height;
  final sc = w / 360 > h / 640 ? w / 360 : h / 640;
  final ground =
      towerBandGround[towerGroundKeyOf(floor)] ?? towerBandGround[1]!;
  final gy = towerStageGroundY(ground, (h - 640 * sc) / 2, sc, h);
  return gy - plate.row * w / 360;
}

/// A brutalist bonfire room, fit to width with its ground line on the fire
/// scene's (where the hero and the fire stand today); the rows below fall
/// off the page, and where its top edge falls below the page's a short fade
/// joins it to the near-black above.
class _BrutalRoom extends StatelessWidget {
  const _BrutalRoom({required this.asset, required this.floor});
  final String asset;
  final int floor;

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, box) {
        final plate = brutalPlateOf(asset)!;
        final s = box.maxWidth / 360;
        final top =
            towerRoomTopOf(Size(box.maxWidth, box.maxHeight), floor, plate);
        final veil = Theme.of(context).colorScheme.surface;
        return Stack(fit: StackFit.expand, children: [
          const ColoredBox(color: towerBrutalInk),
          Positioned(
              left: 0,
              right: 0,
              top: top,
              height: plate.rows * s,
              child: Image.asset(asset,
                  key: const Key('tower_backdrop'),
                  fit: BoxFit.fill,
                  filterQuality: FilterQuality.none,
                  gaplessPlayback: true,
                  errorBuilder: (context, error, stack) =>
                      const SizedBox.shrink())),
          if (top > 0)
            Positioned(
                left: 0,
                right: 0,
                top: top,
                height: 60,
                child: DecoratedBox(
                    decoration: BoxDecoration(
                        gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                      towerBrutalInk.withValues(alpha: .88),
                      towerBrutalInk.withValues(alpha: 0),
                    ])))),
          // The page's words in the top band: a little darker there.
          DecoratedBox(
              key: const Key('tower_room_text_veil'),
              decoration: BoxDecoration(
                  gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: const [
                    0,
                    towerRoomTextVeilFull,
                    towerRoomTextVeilEnd
                  ],
                      colors: [
                    veil.withValues(alpha: towerRoomTextVeil),
                    veil.withValues(alpha: towerRoomTextVeil),
                    veil.withValues(alpha: 0),
                  ]))),
        ]);
      });
}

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
    // The Tower (tower_brutal_plates.dart): the zone's bonfire room, or the
    // zone's tone over a warden's own plate.
    final room = asset == null && !descent ? towerBrutalRoom(floor) : null;
    final tone = asset == null && !descent && room == null
        ? towerBrutalTone(floor)
        : null;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (room != null)
          _BrutalRoom(asset: room, floor: floor)
        else
          Image.asset(
            asset ??
                (descent
                    ? descentPlate(floor)
                    : towerFloorPlate(floor) ??
                        towerPlateAsset(floor) ??
                        towerBackdropAsset(towerPlateBandOf(floor))),
            key: const Key('tower_backdrop'),
            fit: BoxFit.cover,
            filterQuality: FilterQuality.none,
            gaplessPlayback: true,
            errorBuilder: (context, error, stack) => const SizedBox.shrink(),
          ),
        if (tone != null) ColoredBox(color: tone),
        if (asset == null && !descent && towerIsWardenFloor(floor))
          const ColoredBox(color: towerWardenVeil),
        ColoredBox(
          color: ground.withValues(
            alpha: room != null
                ? towerRoomVeil
                : towerPlateBandOf(floor) == 3
                    ? _towerCrownVeil
                    : _towerBackdropVeil,
          ),
        ),
        // Its own layer: the fire and the hero repaint without the plate.
        if (stage != null)
          Positioned.fill(child: RepaintBoundary(child: stage)),
        // The season's leaves and petals: over the picture, under every
        // control and text, never over them (the user's weather rule).
        if (inkWeatherClockOf(context)?.season case final season?
            when season != TowerSeason.winter && towerSeasonLeavesOn)
          InkSeasonLayer(season: season),
        // The fog's mist: over the picture, under every control.
        const InkMist(),
        if (towerPlateBandOf(floor) == 3)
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
