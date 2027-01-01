// Figures drawn from their native sprite (the user's yes of 31 December
// 2026, "version B"): a people whose drawing is larger than the human's is
// never shrunk in a file; the game draws its full drawing at a display scale
// of its own (the goblin's 47 px at the height of 38 beside the human's 43,
// art/handoff/warriors-stills/SIZES.md), nearest-neighbour, its origin on a
// whole device pixel so the pixels stay put. Every other figure is drawn as
// before: this only answers for the figures listed here.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';

import 'hero_anim.dart' show heroAnimOn;

/// One people's native drawing and how the game shows it.
@immutable
class NativeHeroFigure {
  const NativeHeroFigure({
    required this.prefix,
    required this.directions,
    required this.scale,
    required this.width,
    required this.height,
    required this.feetRow,
    required this.headRow,
    required this.halfWidth,
    this.strips = const {},
    this.sitEast,
    this.walkEast,
    this.sitDownEast,
    this.seatedEast,
  });

  /// Sitting down by the fire, once; then breathing seated (east): Art's
  /// clips; null: it stands by the fire.
  final NativeStrip? sitDownEast, seatedEast;

  /// Walking to the right (east): Art's frames; null: the side still
  /// slides.
  final NativeStrip? walkEast;

  /// Seated by the fire, facing the fire (east): Art's still; null: the
  /// standing side view stands there.
  final String? sitEast;

  /// The first row of the head (a portrait shows the face where the doll's
  /// was).
  final int headRow;

  /// Art's frames by direction (a breath, an idle): played in place of the
  /// still where there is one; the still where there is none.
  final Map<String, NativeStrip> strips;

  /// The files, `<prefix>_<direction>.png` (heroDollDirections' names).
  final String prefix;

  /// The directions drawn, in the doll's ring order (the front first).
  final List<String> directions;

  /// Display pixels per native pixel, beside the human's 43 (SIZES.md).
  final double scale;

  /// The canvas, in native pixels.
  final int width, height;

  /// The row under the feet (the same in every direction).
  final int feetRow;

  /// How far the figure reaches either side of its middle, in display
  /// pixels (the hero's plate starts after it).
  final double halfWidth;

  String asset(String direction) => '${prefix}_$direction.png';

  /// The direction a turn of [step] steps shows: the drawn ones in turn
  /// (front, side, back... when the people has no diagonals).
  String turn(int step) => directions[step % directions.length];
}

/// A strip of native frames side by side (any count, each the canvas's
/// size, the feet on the same row), each shown for its own time.
@immutable
class NativeStrip {
  const NativeStrip(this.asset,
      {required this.frames,
      required this.times,
      this.width,
      this.feetRow,
      this.stride = 0,
      this.glide = false});

  final String asset;
  final int frames;

  /// A frame's width and the row under the feet, in native pixels, when
  /// they differ from the still's (Art's walk: 72 px frames, feet on 57).
  final int? width, feetRow;

  /// How far a planted foot travels in one frame, in native pixels: a walk
  /// slides at this pace so the feet never skate (0: it stands in place).
  final double stride;

  /// The slide's speed in logical pixels a second, at [k] display pixels a
  /// native pixel.
  double speedAt(double k) => stride * k / (_time(0) / 1000);

  /// A slide with no feet (the Naga's glide): it keeps [stride] as its
  /// average pace but starts slow and ends slow ([along]).
  final bool glide;

  /// How far along a slide of [t] (0..1) has gone: straight for a walk,
  /// slow in and slow out for a glide.
  double along(double t) {
    final c = t.clamp(0.0, 1.0);
    return glide ? Curves.easeInOut.transform(c) : c;
  }

  /// How far (logical pixels) a slide leaving at [speed] has gone after
  /// [ms]: a glide eases in over its first [glideEaseMs].
  double leftAfter(double ms, double speed) {
    if (!glide || ms >= glideEaseMs) {
      return (glide ? ms - glideEaseMs / 2 : ms) / 1000 * speed;
    }
    return ms * ms / (2 * glideEaseMs) / 1000 * speed;
  }

  static const double glideEaseMs = 400;

  /// Milliseconds per frame: one for every frame, or one per frame.
  final List<int> times;

  int _time(int i) => times.length == 1 ? times.first : times[i % times.length];

  /// The frame shown [ms] milliseconds into the loop.
  int frameAt(int ms) {
    var total = 0;
    for (var i = 0; i < frames; i++) {
      total += _time(i);
    }
    if (total <= 0) return 0;
    var t = ms % total;
    for (var i = 0; i < frames; i++) {
      t -= _time(i);
      if (t < 0) return i;
    }
    return frames - 1;
  }
}

/// The Carver goblin (Art's goblin8/native64: 47 px tall, feet on row 53),
/// at the height of 38.
const NativeHeroFigure goblinCarverFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/goblin_warrior',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 38 / 47,
  width: 64,
  height: 64,
  feetRow: 54,
  headRow: 7,
  halfWidth: 13,
  // Art's final walk (goblin-walk-final: 8 frames of 72 px, 110 ms, the
  // feet on row 57; a planted foot goes back 4 px a frame).
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_warrior_walk_east.png',
      frames: 8,
      times: [110],
      width: 72,
      feetRow: 57,
      stride: 4),
  // Art's clips (goblin-clips): the breaths, back for the fights, side for
  // the band, front where he faces us; there and back, 190 ms a frame, the
  // feet on row 58.
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/goblin_warrior_breath_north.png',
        frames: 14,
        times: [190],
        width: 72,
        feetRow: 58),
    'east': NativeStrip(
        'assets/visuals/heroes/native/goblin_warrior_breath_east.png',
        frames: 16,
        times: [190],
        width: 72,
        feetRow: 58),
    'south': NativeStrip(
        'assets/visuals/heroes/native/goblin_warrior_breath_south.png',
        frames: 14,
        times: [190],
        width: 72,
        feetRow: 58),
  },
  // By the fire: sitting down once (140 ms a frame), then the seated
  // breath (190 ms), the seat on row 61.
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_warrior_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 72,
      feetRow: 61),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_warrior_seated_east.png',
      frames: 16,
      times: [190],
      width: 72,
      feetRow: 61),
);

/// The Carver Naga (Art's naga_mix4_final: a slim sea dragon 41 x 58, the
/// feet on row 62), at 0.9 so the troll stays the tallest.
const NativeHeroFigure nagaCarverFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/naga_warrior',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 0.9,
  width: 64,
  height: 64,
  feetRow: 63,
  headRow: 3,
  halfWidth: 21,
  // Art's naga-clips (88 px frames, the body's lowest row 75): a glide in
  // place of a walk, a steady slide (3 px a frame, slow in and slow out);
  // the breaths there and back at 190 ms; settling by the fire once at
  // 140 ms, then the rest breath.
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/naga_warrior_walk_east.png',
      frames: 9,
      times: [110],
      width: 88,
      feetRow: 75,
      stride: 3,
      glide: true),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/naga_warrior_breath_north.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
    'east': NativeStrip(
        'assets/visuals/heroes/native/naga_warrior_breath_east.png',
        frames: 16,
        times: [190],
        width: 88,
        feetRow: 75),
    'south': NativeStrip(
        'assets/visuals/heroes/native/naga_warrior_breath_south.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/naga_warrior_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 88,
      feetRow: 75),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/naga_warrior_seated_east.png',
      frames: 16,
      times: [190],
      width: 88,
      feetRow: 75),
);

/// The Carver troll (Art's troll_blue_horns_final2: lean, blue, horned,
/// 33 x 58, the feet on row 61), at its own size.
const NativeHeroFigure trollCarverFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/troll_warrior',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 1,
  width: 64,
  height: 64,
  feetRow: 62,
  headRow: 4,
  // His body is 17 each side; 20 leaves his health plate a clear gap.
  halfWidth: 20,
  // Art's troll-clips (84 px frames, the feet on row 72): heavy steps, a
  // planted foot going back 3 px a frame at 110 ms; the breaths there and
  // back at 190 ms; sitting down once at 140 ms, then the seated breath.
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/troll_warrior_walk_east.png',
      frames: 9,
      times: [110],
      width: 84,
      feetRow: 72,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/troll_warrior_breath_north.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
    'east': NativeStrip(
        'assets/visuals/heroes/native/troll_warrior_breath_east.png',
        frames: 16,
        times: [190],
        width: 84,
        feetRow: 72),
    'south': NativeStrip(
        'assets/visuals/heroes/native/troll_warrior_breath_south.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/troll_warrior_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 84,
      feetRow: 72),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/troll_warrior_seated_east.png',
      frames: 16,
      times: [190],
      width: 84,
      feetRow: 72),
);

// The other callings of the three peoples (Art's goblin-, naga- and
// troll-outfits, the user's yes of 1 January 2027): the Drawer (mage), the
// Inker (rogue), the Kindler (cleric) and the Tracker (ranger), each at its
// people's size and feet row, eight views and six clips (their own frame
// sizes and feet rows; a walk's planted foot, or the Naga's glide, 3 px a
// frame).

const NativeHeroFigure goblinMageFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/goblin_mage',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 38 / 47,
  width: 64,
  height: 64,
  feetRow: 54,
  headRow: 6,
  halfWidth: 16,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_mage_walk_east.png',
      frames: 9,
      times: [110],
      width: 76,
      feetRow: 60,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/goblin_mage_breath_north.png',
        frames: 14,
        times: [190],
        width: 76,
        feetRow: 60),
    'east': NativeStrip(
        'assets/visuals/heroes/native/goblin_mage_breath_east.png',
        frames: 16,
        times: [190],
        width: 76,
        feetRow: 60),
    'south': NativeStrip(
        'assets/visuals/heroes/native/goblin_mage_breath_south.png',
        frames: 14,
        times: [190],
        width: 72,
        feetRow: 58),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_mage_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 76,
      feetRow: 64),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_mage_seated_east.png',
      frames: 16,
      times: [190],
      width: 76,
      feetRow: 63),
);

const NativeHeroFigure goblinRogueFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/goblin_rogue',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 38 / 47,
  width: 64,
  height: 64,
  feetRow: 54,
  headRow: 6,
  halfWidth: 16,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_rogue_walk_east.png',
      frames: 9,
      times: [110],
      width: 76,
      feetRow: 60,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/goblin_rogue_breath_north.png',
        frames: 14,
        times: [190],
        width: 76,
        feetRow: 60),
    'east': NativeStrip(
        'assets/visuals/heroes/native/goblin_rogue_breath_east.png',
        frames: 16,
        times: [190],
        width: 76,
        feetRow: 60),
    'south': NativeStrip(
        'assets/visuals/heroes/native/goblin_rogue_breath_south.png',
        frames: 14,
        times: [190],
        width: 72,
        feetRow: 58),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_rogue_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 76,
      feetRow: 63),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_rogue_seated_east.png',
      frames: 16,
      times: [190],
      width: 76,
      feetRow: 63),
);

const NativeHeroFigure goblinClericFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/goblin_cleric',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 38 / 47,
  width: 64,
  height: 64,
  feetRow: 54,
  headRow: 7,
  halfWidth: 16,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_cleric_walk_east.png',
      frames: 9,
      times: [110],
      width: 76,
      feetRow: 60,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/goblin_cleric_breath_north.png',
        frames: 14,
        times: [190],
        width: 68,
        feetRow: 56),
    'east': NativeStrip(
        'assets/visuals/heroes/native/goblin_cleric_breath_east.png',
        frames: 16,
        times: [190],
        width: 76,
        feetRow: 60),
    'south': NativeStrip(
        'assets/visuals/heroes/native/goblin_cleric_breath_south.png',
        frames: 14,
        times: [190],
        width: 72,
        feetRow: 58),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_cleric_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 76,
      feetRow: 62),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_cleric_seated_east.png',
      frames: 16,
      times: [190],
      width: 76,
      feetRow: 62),
);

const NativeHeroFigure goblinRangerFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/goblin_ranger',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 38 / 47,
  width: 64,
  height: 64,
  feetRow: 54,
  headRow: 6,
  halfWidth: 17,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_ranger_walk_east.png',
      frames: 9,
      times: [110],
      width: 76,
      feetRow: 60,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/goblin_ranger_breath_north.png',
        frames: 14,
        times: [190],
        width: 76,
        feetRow: 60),
    'east': NativeStrip(
        'assets/visuals/heroes/native/goblin_ranger_breath_east.png',
        frames: 16,
        times: [190],
        width: 76,
        feetRow: 60),
    'south': NativeStrip(
        'assets/visuals/heroes/native/goblin_ranger_breath_south.png',
        frames: 14,
        times: [190],
        width: 72,
        feetRow: 58),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_ranger_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 76,
      feetRow: 63),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/goblin_ranger_seated_east.png',
      frames: 16,
      times: [190],
      width: 76,
      feetRow: 63),
);

const NativeHeroFigure nagaMageFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/naga_mage',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 0.9,
  width: 64,
  height: 64,
  feetRow: 63,
  headRow: 3,
  halfWidth: 23,
  walkEast: NativeStrip('assets/visuals/heroes/native/naga_mage_walk_east.png',
      frames: 9, times: [110], width: 88, feetRow: 75, stride: 3, glide: true),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/naga_mage_breath_north.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
    'east': NativeStrip(
        'assets/visuals/heroes/native/naga_mage_breath_east.png',
        frames: 16,
        times: [190],
        width: 88,
        feetRow: 75),
    'south': NativeStrip(
        'assets/visuals/heroes/native/naga_mage_breath_south.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/naga_mage_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 88,
      feetRow: 75),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/naga_mage_seated_east.png',
      frames: 16,
      times: [190],
      width: 88,
      feetRow: 75),
);

const NativeHeroFigure nagaRogueFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/naga_rogue',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 0.9,
  width: 64,
  height: 64,
  feetRow: 63,
  headRow: 3,
  halfWidth: 24,
  walkEast: NativeStrip('assets/visuals/heroes/native/naga_rogue_walk_east.png',
      frames: 5, times: [110], width: 88, feetRow: 75, stride: 3, glide: true),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/naga_rogue_breath_north.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
    'east': NativeStrip(
        'assets/visuals/heroes/native/naga_rogue_breath_east.png',
        frames: 16,
        times: [190],
        width: 88,
        feetRow: 75),
    'south': NativeStrip(
        'assets/visuals/heroes/native/naga_rogue_breath_south.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/naga_rogue_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 88,
      feetRow: 75),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/naga_rogue_seated_east.png',
      frames: 16,
      times: [190],
      width: 88,
      feetRow: 75),
);

const NativeHeroFigure nagaClericFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/naga_cleric',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 0.9,
  width: 64,
  height: 64,
  feetRow: 63,
  headRow: 3,
  halfWidth: 23,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/naga_cleric_walk_east.png',
      frames: 9,
      times: [110],
      width: 88,
      feetRow: 75,
      stride: 3,
      glide: true),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/naga_cleric_breath_north.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
    'east': NativeStrip(
        'assets/visuals/heroes/native/naga_cleric_breath_east.png',
        frames: 16,
        times: [190],
        width: 88,
        feetRow: 75),
    'south': NativeStrip(
        'assets/visuals/heroes/native/naga_cleric_breath_south.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/naga_cleric_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 88,
      feetRow: 75),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/naga_cleric_seated_east.png',
      frames: 16,
      times: [190],
      width: 88,
      feetRow: 75),
);

const NativeHeroFigure nagaRangerFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/naga_ranger',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 0.9,
  width: 64,
  height: 64,
  feetRow: 63,
  headRow: 3,
  halfWidth: 23,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/naga_ranger_walk_east.png',
      frames: 9,
      times: [110],
      width: 88,
      feetRow: 75,
      stride: 3,
      glide: true),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/naga_ranger_breath_north.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
    'east': NativeStrip(
        'assets/visuals/heroes/native/naga_ranger_breath_east.png',
        frames: 16,
        times: [190],
        width: 88,
        feetRow: 75),
    'south': NativeStrip(
        'assets/visuals/heroes/native/naga_ranger_breath_south.png',
        frames: 14,
        times: [190],
        width: 88,
        feetRow: 75),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/naga_ranger_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 88,
      feetRow: 75),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/naga_ranger_seated_east.png',
      frames: 16,
      times: [190],
      width: 88,
      feetRow: 75),
);

const NativeHeroFigure trollMageFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/troll_mage',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 1,
  width: 64,
  height: 64,
  feetRow: 62,
  headRow: 3,
  halfWidth: 19,
  walkEast: NativeStrip('assets/visuals/heroes/native/troll_mage_walk_east.png',
      frames: 9, times: [110], width: 84, feetRow: 72, stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/troll_mage_breath_north.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
    'east': NativeStrip(
        'assets/visuals/heroes/native/troll_mage_breath_east.png',
        frames: 16,
        times: [190],
        width: 84,
        feetRow: 72),
    'south': NativeStrip(
        'assets/visuals/heroes/native/troll_mage_breath_south.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/troll_mage_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 84,
      feetRow: 72),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/troll_mage_seated_east.png',
      frames: 16,
      times: [190],
      width: 84,
      feetRow: 72),
);

const NativeHeroFigure trollRogueFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/troll_rogue',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 1,
  width: 64,
  height: 64,
  feetRow: 62,
  headRow: 4,
  halfWidth: 17,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/troll_rogue_walk_east.png',
      frames: 9,
      times: [110],
      width: 84,
      feetRow: 72,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/troll_rogue_breath_north.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
    'east': NativeStrip(
        'assets/visuals/heroes/native/troll_rogue_breath_east.png',
        frames: 16,
        times: [190],
        width: 84,
        feetRow: 72),
    'south': NativeStrip(
        'assets/visuals/heroes/native/troll_rogue_breath_south.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/troll_rogue_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 84,
      feetRow: 72),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/troll_rogue_seated_east.png',
      frames: 16,
      times: [190],
      width: 84,
      feetRow: 72),
);

const NativeHeroFigure trollClericFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/troll_cleric',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 1,
  width: 64,
  height: 64,
  feetRow: 62,
  headRow: 4,
  halfWidth: 17,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/troll_cleric_walk_east.png',
      frames: 9,
      times: [110],
      width: 84,
      feetRow: 72,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/troll_cleric_breath_north.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
    'east': NativeStrip(
        'assets/visuals/heroes/native/troll_cleric_breath_east.png',
        frames: 16,
        times: [190],
        width: 84,
        feetRow: 72),
    'south': NativeStrip(
        'assets/visuals/heroes/native/troll_cleric_breath_south.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/troll_cleric_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 84,
      feetRow: 72),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/troll_cleric_seated_east.png',
      frames: 16,
      times: [190],
      width: 84,
      feetRow: 72),
);

const NativeHeroFigure trollRangerFigure = NativeHeroFigure(
  prefix: 'assets/visuals/heroes/native/troll_ranger',
  directions: [
    'south',
    'south_east',
    'east',
    'north_east',
    'north',
    'north_west',
    'west',
    'south_west',
  ],
  scale: 1,
  width: 64,
  height: 64,
  feetRow: 62,
  headRow: 4,
  halfWidth: 17,
  walkEast: NativeStrip(
      'assets/visuals/heroes/native/troll_ranger_walk_east.png',
      frames: 9,
      times: [110],
      width: 84,
      feetRow: 72,
      stride: 3),
  strips: {
    'north': NativeStrip(
        'assets/visuals/heroes/native/troll_ranger_breath_north.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
    'east': NativeStrip(
        'assets/visuals/heroes/native/troll_ranger_breath_east.png',
        frames: 16,
        times: [190],
        width: 84,
        feetRow: 72),
    'south': NativeStrip(
        'assets/visuals/heroes/native/troll_ranger_breath_south.png',
        frames: 14,
        times: [190],
        width: 84,
        feetRow: 72),
  },
  sitDownEast: NativeStrip(
      'assets/visuals/heroes/native/troll_ranger_sit_down_east.png',
      frames: 9,
      times: [140],
      width: 84,
      feetRow: 72),
  seatedEast: NativeStrip(
      'assets/visuals/heroes/native/troll_ranger_seated_east.png',
      frames: 16,
      times: [190],
      width: 84,
      feetRow: 72),
);

/// Pictures and tests: the native figures without the Tower's switch.
bool nativeHeroFiguresForTests = false;

/// The native figure of [race] with [calling], or null (drawn as before).
/// [peoples]: a Tower or Descent climb under the peoples' rules (rules 39);
/// the story never draws one.
NativeHeroFigure? nativeHeroFigureOf(String race, String? calling,
    {required bool peoples}) {
  if (!peoples && !nativeHeroFiguresForTests) return null;
  return switch ((race, calling)) {
    ('dwarf', 'warrior') => goblinCarverFigure,
    ('elf', 'warrior') => nagaCarverFigure,
    ('orc', 'warrior') => trollCarverFigure,
    ('dwarf', 'mage') => goblinMageFigure,
    ('dwarf', 'rogue') => goblinRogueFigure,
    ('dwarf', 'cleric') => goblinClericFigure,
    ('dwarf', 'ranger') => goblinRangerFigure,
    ('elf', 'mage') => nagaMageFigure,
    ('elf', 'rogue') => nagaRogueFigure,
    ('elf', 'cleric') => nagaClericFigure,
    ('elf', 'ranger') => nagaRangerFigure,
    ('orc', 'mage') => trollMageFigure,
    ('orc', 'rogue') => trollRogueFigure,
    ('orc', 'cleric') => trollClericFigure,
    ('orc', 'ranger') => trollRangerFigure,
    _ => null,
  };
}

/// The row under the feet of the 48 x 48 doll files (the dwarf's): a native
/// figure stands where the doll's figure stood.
const int dollFeetRow = 46;

/// Paints its child with its origin on a whole device pixel: a figure drawn
/// at a display scale that is not a whole number keeps the same pixels from
/// frame to frame, wherever the page puts it.
class PixelSnap extends SingleChildRenderObjectWidget {
  const PixelSnap({super.key, super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderPixelSnap(MediaQuery.devicePixelRatioOf(context));

  @override
  void updateRenderObject(BuildContext context, RenderPixelSnap renderObject) =>
      renderObject.ratio = MediaQuery.devicePixelRatioOf(context);
}

class RenderPixelSnap extends RenderProxyBox {
  RenderPixelSnap(this._ratio);

  double _ratio;
  set ratio(double v) {
    if (v == _ratio) return;
    _ratio = v;
    markNeedsPaint();
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final child = this.child;
    if (child == null) return;
    double snap(double v) => (v * _ratio).roundToDouble() / _ratio;
    context.paintChild(child, Offset(snap(offset.dx), snap(offset.dy)));
  }
}

/// [figure] facing [direction] in the square a 48 x 48 doll file drawn at
/// [side] (BoxFit.contain) would fill: the same middle, the feet on the
/// doll's feet row, at the figure's display scale. It may reach past the
/// square (a native drawing is larger): nothing clips it.
class NativeHeroPicture extends StatelessWidget {
  const NativeHeroPicture(
      {super.key,
      required this.figure,
      required this.direction,
      required this.side,
      this.opacity = 1,
      this.roomAbove = true,
      this.byHead = false});

  final NativeHeroFigure figure;
  final String direction;
  final double side;
  final double opacity;

  /// A drawing taller than the doll's square: the box grows upward to hold
  /// it (nothing above it is covered); false where the square is fixed (a
  /// tile, a round portrait).
  final bool roomAbove;

  /// A portrait: the head where the doll's head was (row 3), not the feet.
  final bool byHead;

  /// How far [figure]'s head reaches above the doll's square of [side]
  /// (0: it fits), at its display scale, its feet on the doll's feet row.
  static double headAbove(NativeHeroFigure figure, double side) {
    final k = side / 48;
    final s = k * figure.scale;
    return math.max(0, (figure.feetRow - figure.headRow) * s - dollFeetRow * k);
  }

  @override
  Widget build(BuildContext context) {
    final k = side / 48;
    final s = k * figure.scale;
    final w = figure.width * s, h = figure.height * s;
    final top = byHead
        ? 3 * k - figure.headRow * s
        : dollFeetRow * k - figure.feetRow * s;
    final above = roomAbove ? headAbove(figure, side) : 0.0;
    return SizedBox(
        width: side,
        height: side + above,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: (side - w) / 2,
              top: top + above,
              width: w,
              height: h,
              child: PixelSnap(
                  child: NativeFrames(
                      figure: figure,
                      direction: direction,
                      width: w,
                      height: h,
                      still: Image.asset(figure.asset(direction),
                          key: Key('native_hero_$direction'),
                          width: w,
                          height: h,
                          fit: BoxFit.fill,
                          opacity: opacity == 1
                              ? null
                              : AlwaysStoppedAnimation(opacity),
                          filterQuality: FilterQuality.none,
                          isAntiAlias: false)))),
        ]));
  }
}

final Map<String, Future<ui.Image?>> _strips = {};

Future<ui.Image?> _loadStrip(String asset) =>
    _strips.putIfAbsent(asset, () async {
      try {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        return (await codec.getNextFrame()).image;
      } catch (_) {
        return null;
      }
    });

/// [figure]'s frames facing [direction] played in a box of [width] x
/// [height] (the canvas at its display scale), nearest-neighbour; [still]
/// while they load, when there are none, under Reduce Motion, or with the
/// heroes' animation off.
class NativeFrames extends StatefulWidget {
  const NativeFrames(
      {super.key,
      required this.figure,
      required this.direction,
      required this.width,
      required this.height,
      required this.still,
      this.wrap});

  final NativeHeroFigure figure;
  final String direction;
  final double width, height;
  final Widget still;

  /// Where the frames stand (the still's place may differ): around them.
  final Widget Function(Widget frames)? wrap;

  @override
  State<NativeFrames> createState() => _NativeFramesState();
}

class _NativeFramesState extends State<NativeFrames>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker((d) {
    final strip = widget.figure.strips[widget.direction];
    if (strip == null) return;
    final f = strip.frameAt(d.inMilliseconds);
    if (f != _frame) setState(() => _frame = f);
  });
  ui.Image? _image;
  int _frame = 0;
  String? _asset;

  void _load() {
    final strip = widget.figure.strips[widget.direction];
    if (strip == null || strip.asset == _asset) return;
    _asset = strip.asset;
    _image = null;
    _loadStrip(strip.asset).then((img) {
      if (!mounted || _asset != strip.asset) return;
      setState(() => _image = img);
      if (img != null && !_ticker.isActive) _ticker.start();
    });
  }

  @override
  void initState() {
    super.initState();
    if (heroAnimOn) _load();
  }

  @override
  void didUpdateWidget(NativeFrames old) {
    super.didUpdateWidget(old);
    if (heroAnimOn) _load();
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strip = widget.figure.strips[widget.direction];
    final image = _image;
    if (strip == null ||
        image == null ||
        !heroAnimOn ||
        MediaQuery.of(context).disableAnimations) {
      return widget.still;
    }
    // A strip's frames may be larger than the still (Art's 72 px clips):
    // centred on it, their feet on the still's feet row.
    final figure = widget.figure;
    final k = widget.width / figure.width;
    final fw = (strip.width ?? figure.width).toDouble();
    final feet = (strip.feetRow ?? figure.feetRow).toDouble();
    final frames = SizedBox(
        key: Key('native_frames_${widget.direction}'),
        width: widget.width,
        height: widget.height,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: (figure.width - fw) / 2 * k,
              top: (figure.feetRow - feet) * k,
              width: fw * k,
              height: image.height * k,
              child: CustomPaint(
                  painter: _FramePainter(
                      image, strip.frames, _frame % strip.frames))),
        ]));
    return widget.wrap?.call(frames) ?? frames;
  }
}

class _FramePainter extends CustomPainter {
  _FramePainter(this.image, this.frames, this.frame);

  final ui.Image image;
  final int frames, frame;

  @override
  void paint(Canvas canvas, Size size) {
    final fw = image.width / frames;
    canvas.drawImageRect(
        image,
        Rect.fromLTWH(fw * frame, 0, fw, image.height.toDouble()),
        Offset.zero & size,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_FramePainter old) =>
      old.image != image || old.frame != frame;
}

/// [figure] standing, facing [direction], at [k] display px per art pixel
/// (the page's scale): the canvas's width, its feet on the box's bottom (the
/// rows under the feet hang below it). Its frames where Art made some,
/// else [still].
class NativeHeroStand extends StatelessWidget {
  const NativeHeroStand(
      {super.key,
      required this.figure,
      required this.direction,
      required this.k,
      required this.still});

  final NativeHeroFigure figure;
  final String direction;
  final double k;
  final Widget still;

  @override
  Widget build(BuildContext context) {
    if (!figure.strips.containsKey(direction)) return still;
    final s = k * figure.scale;
    final w = figure.width * s, h = figure.height * s;
    return NativeFrames(
        figure: figure,
        direction: direction,
        width: w,
        height: h,
        still: still,
        wrap: (frames) => SizedBox(
            width: w,
            height: figure.feetRow * s,
            child: Stack(clipBehavior: Clip.none, children: [
              Positioned(left: 0, top: 0, width: w, height: h, child: frames),
            ])));
  }
}

/// The hero's native figure on the screens below (the Tower's floor and a
/// Tower or Descent fight under the peoples' rules): the bands, the heads
/// and the fire read it; the story never sets one.
class NativeHeroScope extends InheritedWidget {
  const NativeHeroScope(
      {super.key, required this.figure, required super.child});

  final NativeHeroFigure? figure;

  static NativeHeroFigure? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NativeHeroScope>()?.figure;

  @override
  bool updateShouldNotify(NativeHeroScope old) => old.figure != figure;
}

final Map<String, Future<(ui.Image, Rect)?>> _heads = {};

/// [figure]'s head, cut from its side view (east): a square as wide as the
/// figure, from the top of its head, as the other heroes' heads are cut.
Future<(ui.Image, Rect)?> _headOf(NativeHeroFigure figure) =>
    _heads.putIfAbsent(figure.prefix, () async {
      final image = await _loadStrip(figure.asset('east'));
      if (image == null) return null;
      final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (data == null) return null;
      var minX = image.width, minY = image.height, maxX = -1;
      for (var y = 0; y < image.height; y++) {
        for (var x = 0; x < image.width; x++) {
          if (data.getUint8((y * image.width + x) * 4 + 3) > 8) {
            minX = math.min(minX, x);
            maxX = math.max(maxX, x);
            minY = math.min(minY, y);
          }
        }
      }
      if (maxX < 0) return null;
      final side = (maxX - minX + 1).toDouble();
      final cx = (minX + maxX + 1) / 2;
      return (image, Rect.fromLTWH(cx - side / 2, minY - 1.0, side, side));
    });

/// [figure]'s head in a square, nearest-neighbour ([fallback] while it
/// loads).
class NativeHeroHead extends StatelessWidget {
  const NativeHeroHead(
      {super.key, required this.figure, required this.fallback});

  final NativeHeroFigure figure;
  final Widget fallback;

  @override
  Widget build(BuildContext context) => FutureBuilder<(ui.Image, Rect)?>(
      future: _headOf(figure),
      builder: (context, snap) {
        final got = snap.data;
        if (got == null) return fallback;
        return CustomPaint(
            key: const Key('native_hero_head'),
            painter: _HeadCut(got.$1, got.$2));
      });
}

class _HeadCut extends CustomPainter {
  _HeadCut(this.image, this.rect);

  final ui.Image image;
  final Rect rect;

  @override
  void paint(Canvas canvas, Size size) => canvas.drawImageRect(
      image,
      rect,
      Offset.zero & size,
      Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false);

  @override
  bool shouldRepaint(_HeadCut old) => old.image != image || old.rect != rect;
}

/// [figure] walking in from the left on its own walk (east) into the doll's
/// square of [side], at its feet's pace (constant: the feet never skate),
/// after [delayMs]; then its side still. No walk, Reduce Motion or the
/// heroes' animation off: the still at once.
class NativeWalkIn extends StatefulWidget {
  const NativeWalkIn(
      {super.key,
      required this.figure,
      required this.side,
      this.from = 1.2,
      this.delayMs = 0});

  final NativeHeroFigure figure;
  final double side;

  /// How far it starts, in squares to the left.
  final double from;
  final int delayMs;

  @override
  State<NativeWalkIn> createState() => _NativeWalkInState();
}

class _NativeWalkInState extends State<NativeWalkIn>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker = createTicker(_tick);
  ui.Image? _image;
  Duration _now = Duration.zero;
  bool _done = false;

  NativeStrip? get _walk => widget.figure.walkEast;

  @override
  void initState() {
    super.initState();
    final walk = _walk;
    if (walk == null || !heroAnimOn) {
      _done = true;
      return;
    }
    _loadStrip(walk.asset).then((img) {
      if (!mounted) return;
      if (img == null) return setState(() => _done = true);
      setState(() => _image = img);
      _ticker.start();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations) _done = true;
  }

  double get _k => widget.side / 48 * widget.figure.scale;

  int get _walkMs {
    final walk = _walk!;
    final speed = walk.speedAt(_k);
    return speed <= 0 ? 0 : (widget.from * widget.side / speed * 1000).round();
  }

  void _tick(Duration d) {
    if (d.inMilliseconds >= widget.delayMs + _walkMs) {
      _ticker.stop();
      setState(() => _done = true);
      return;
    }
    setState(() => _now = d);
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = NativeHeroPicture(
        figure: widget.figure, direction: 'east', side: widget.side);
    final walk = _walk, image = _image;
    if (_done || walk == null || image == null) return still;
    final t = _now.inMilliseconds - widget.delayMs;
    if (t < 0) {
      return SizedBox(width: widget.side, height: widget.side);
    }
    final walkMs = _walkMs;
    final x = -widget.from * widget.side * (1 - walk.along(t / walkMs));
    final fw = (walk.width ?? widget.figure.width).toDouble();
    final feet = (walk.feetRow ?? widget.figure.feetRow).toDouble();
    final k = _k;
    return SizedBox(
        key: const Key('native_walk_in'),
        width: widget.side,
        height: widget.side,
        child: Stack(clipBehavior: Clip.none, children: [
          Positioned(
              left: x + (widget.side - fw * k) / 2,
              top: dollFeetRow * widget.side / 48 - feet * k,
              width: fw * k,
              height: image.height * k,
              child: PixelSnap(
                  child: CustomPaint(
                      painter:
                          _FramePainter(image, walk.frames, walk.frameAt(t))))),
        ]));
  }
}
