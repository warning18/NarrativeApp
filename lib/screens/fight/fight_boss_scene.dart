// The boss scene of the Tower's fights: the boss FACES THE VIEWER (Art's south
// frame) standing whole in its tall panel, and the hero is seen FROM BEHIND
// (Art's north frame) in the strip under it, looking up at it, so the two
// panels read as one scene from top to bottom. A boss with no south frame (or a
// hero with no north frame) keeps its side view in the usual layout.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../widgets/fight_sprites.dart' show FightSpriteSet;
import '../tower/ink/ink_sprites.dart';

/// The bosses and wardens with a south frame
/// (`assets/visuals/boss_south/<id>.png`, Art's hand-off): one line per id.
const Set<String> bossSouthIds = {
  'rat_matriarch',
  'dock_overseer',
  'smuggler_captain',
  'plague_hound',
  'kroll_the_branded',
  'brine_jack',
  'inquisition_legate',
  'hollow_court_zealot',
  'hollow_court_inquisitor',
  'knell_keeper',
  'horn_taker',
  'purifier_vell',
  'claimant_morrow',
  'strand_colossus',
  'glass_shepherd',
  'white_admiral',
  'tear_spawn',
  'void_manifestation',
  'inquisition_penitent',
  'void_sovereign',
  // The Green Descent's guardians (Art's hand-off for QA #1728, 2.10.438),
  // drawn facing the left where the hero stands: never flipped in code.
  'descent_moss_warden',
  'descent_stone_sentinel',
  'descent_bone_keeper',
  'descent_waking_finger',
  'descent_gardener',
};

/// The bosses with a still east frame for the floor screen's foe band
/// (`assets/visuals/boss_east/<id>.png`, 48 px): they have no walking sheet, so
/// the band draws this frame, the same figure as the fight's.
const Set<String> _bossEastIds = {
  'kroll_the_branded',
  'hollow_court_zealot',
  'hollow_court_inquisitor',
  'purifier_vell',
  'inquisition_penitent',
};

/// The still figure of the boss [enemyId] for the foe band, or null.
FightSpriteSet? bossEastSprite(String enemyId) => _bossEastIds.contains(enemyId)
    ? FightSpriteSet(
        id: 'boss_east_$enemyId',
        idleAsset: 'assets/visuals/boss_east/$enemyId.png',
        frameWidth: 48,
        frameHeight: 48,
      )
    : null;

/// The heroes with a north frame (`assets/visuals/hero_north/<name>.png`), by
/// the name `heroWalkName` gives.
const Set<String> heroNorthNames = {
  'warrior',
  'mage',
  'rogue',
  'cleric',
  'ranger',
  'dwarf',
  'orc',
};

/// The south frame of the boss [enemyId], or null (it keeps its side view).
String? bossSouthAsset(String enemyId) => bossSouthIds.contains(enemyId)
    ? 'assets/visuals/boss_south/$enemyId.png'
    : null;

/// A figure whose opaque pixels average under this brightness (0 to 1) gets a
/// 1 px warm rim (the voidkin heroes, the elf rogue): a rule by darkness.
const double darkFigureLimit = 0.165;

/// The north frame of the hero [name], or null.
String? heroNorthAsset(String name) => heroNorthNames.contains(name)
    ? 'assets/visuals/hero_north/$name.png'
    : null;

/// The back view of the hero the player chose: the turning figure's own north
/// file (every people with every calling has one), or null.
String? heroDollNorthAsset(String race, String calling) {
  const people = {'human', 'elf', 'dwarf', 'orc', 'voidkin'};
  const callings = {'warrior', 'mage', 'rogue', 'cleric', 'ranger'};
  return people.contains(race) && callings.contains(calling)
      ? 'assets/visuals/heroes/doll/${race}_${calling}_north.png'
      : null;
}

/// How far a chosen hero's back view reaches either side of its middle, in
/// the figure's own pixels (the widest of the people's callings, a rim
/// included): the hero's plate starts after it, so it never lies on a hand, a
/// sleeve or an ear.
double heroHalfWidthPx(String race, String calling) =>
    heroDollNorthAsset(race, calling) == null
        ? 12
        : switch (race) {
            'dwarf' => 22,
            'voidkin' => 21,
            'orc' => 15,
            _ => 16,
          };

class BossFrame {
  BossFrame(this.image, this.box, {this.dark = false});

  final ui.Image image;

  /// A figure too dark for the floor it stands on (its mean brightness is
  /// under [darkFigureLimit]): drawn with a 1 px warm rim.
  final bool dark;

  /// The figure's own rectangle in the image (the rest is empty).
  final Rect box;
}

/// The figure's rectangle in each frame, worked out once (the image itself
/// comes from [InkSprites], which keeps and recolours it).
final Map<String, Rect> _boxes = {};

Future<BossFrame> bossFrameOf(String asset) async {
  final image = await InkSprites.of(asset);
  final known = _boxes[asset];
  if (known != null) return BossFrame(image, known);
  final data = (await image.toByteData())!.buffer.asUint8List();
  var minX = image.width, minY = image.height, maxX = -1, maxY = -1;
  for (var y = 0; y < image.height; y++) {
    for (var x = 0; x < image.width; x++) {
      if (data[(y * image.width + x) * 4 + 3] > 8) {
        if (x < minX) minX = x;
        if (x > maxX) maxX = x;
        if (y < minY) minY = y;
        if (y > maxY) maxY = y;
      }
    }
  }
  final box = maxX < 0
      ? Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble())
      : Rect.fromLTRB(minX.toDouble(), minY.toDouble(), maxX + 1.0, maxY + 1.0);
  _boxes[asset] = box;
  return BossFrame(image, box);
}

/// One figure of the scene, [height] tall, standing on the bottom edge of its
/// box, centred. Never takes a touch.
class BossSceneFigure extends StatelessWidget {
  const BossSceneFigure({super.key, required this.asset, required this.height});

  final String asset;
  final double height;

  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: FutureBuilder<BossFrame>(
          future: bossFrameOf(asset),
          builder: (context, snap) {
            final f = snap.data;
            if (f == null) return SizedBox(height: height);
            final w = height * f.box.width / f.box.height;
            return SizedBox(
              width: w,
              height: height,
              child: CustomPaint(painter: _FigurePainter(f)),
            );
          },
        ),
      );
}

class _FigurePainter extends CustomPainter {
  _FigurePainter(this.frame);

  final BossFrame frame;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawImageRect(
      frame.image,
      frame.box,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false,
    );
  }

  @override
  bool shouldRepaint(_FigurePainter old) => old.frame != frame;
}
