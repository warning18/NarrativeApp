// The ring of faces round a small die on "Place your new skill" (v2.10.307, the
// user's pick A of 11 December): every face of the die in play is a plate of
// the die's own material (DieFaceTile) on a ring round the turning die. A die
// of 4 to 10 faces has one ring; 11 and more have two (an outer ring and an
// inner one), so a d12 or a d20 still reads. The layout is a pure function of
// the face count and the width, so a test can read it.
import 'dart:math' as math;

import 'package:flutter/material.dart';

/// One ring of the layout: its radius, the plate side and how many plates.
typedef PlaceRing = ({double radius, double tile, int count});

/// The layout of [n] faces in a stage [width] wide: the rings, outermost first
/// (the first face at the top, clockwise; the inner ring's plates stand between
/// the outer ones), the die's side, and the stage's height.
///
/// With [maxHeight] the rings shrink to stand in it (a short phone: every face
/// in reach without scrolling), never below [placeRingMinTile] a plate.
({List<PlaceRing> rings, double die, double height}) placeRingLayout(
  int n,
  double width, {
  double? maxHeight,
}) {
  final full = _placeRingLayout(n, (width / 360).clamp(0.7, 1.15));
  if (maxHeight == null || full.height <= maxHeight) return full;
  final k = (width / 360).clamp(0.7, 1.15);
  // The height is 30 plus a part in proportion to the scale.
  final fit = k * (maxHeight - 30) / (full.height - 30);
  final smallest =
      full.rings.map((r) => r.tile).reduce(math.min) / k; // at scale 1
  // A smaller die in the middle: the plates stand closer round it.
  return _placeRingLayout(
    n,
    math.max(fit, placeRingMinTile / smallest),
    dieShare: 1.0,
  );
}

/// The smallest plate a short phone may draw: a finger's target.
const double placeRingMinTile = 44;

({List<PlaceRing> rings, double die, double height}) _placeRingLayout(
  int n,
  double k, {
  double dieShare = 1.5,
}) {
  List<PlaceRing> rings;
  if (n <= 4) {
    rings = [(radius: 112 * k, tile: 84 * k, count: n)];
  } else if (n <= 6) {
    rings = [(radius: 122 * k, tile: 70 * k, count: n)];
  } else if (n <= 8) {
    rings = [(radius: 132 * k, tile: 64 * k, count: n)];
  } else if (n <= 10) {
    rings = [(radius: 140 * k, tile: 58 * k, count: n)];
  } else if (n <= 12) {
    rings = [
      (radius: 152 * k, tile: 50 * k, count: n - 4),
      (radius: 80 * k, tile: 46 * k, count: 4),
    ];
  } else {
    rings = [
      (radius: 150 * k, tile: 46 * k, count: n - 8),
      (radius: 92 * k, tile: 42 * k, count: 8),
    ];
  }
  final outer = rings.first;
  final inner = rings.length > 1 ? rings[1] : null;
  // Room in the middle for the die: inside the innermost ring's plates.
  final free = inner != null
      ? inner.radius - inner.tile / 2
      : outer.radius - outer.tile / 2;
  final die = dieShare < 1.5
      ? (free * dieShare).clamp(36.0, 96.0)
      : (free * (inner != null ? 1.25 : 1.5)).clamp(52.0, 96.0);
  // A plate carries its name under it.
  final height = 2 * outer.radius + outer.tile * 1.14 + 30;
  return (rings: rings, die: die, height: height);
}

/// The centre of plate [i] of the ring layout, from the stage's centre.
List<({Offset at, double tile})> placeRingSlots(List<PlaceRing> rings, int n) {
  final out = <({Offset at, double tile})>[];
  for (var r = 0; r < rings.length; r++) {
    final ring = rings[r];
    // The inner ring is turned half an outer step, so its plates stand
    // between the outer ones.
    final turn = r == 0 ? 0.0 : math.pi / rings.first.count;
    for (var j = 0; j < ring.count && out.length < n; j++) {
      final a = -math.pi / 2 + turn + j * 2 * math.pi / ring.count;
      out.add((
        at: Offset(ring.radius * math.cos(a), ring.radius * math.sin(a)),
        tile: ring.tile,
      ));
    }
  }
  return out;
}

/// The stage: [die] in the middle, [plate] (face index, plate side) round it.
class PlaceRingStage extends StatelessWidget {
  const PlaceRingStage({
    super.key,
    required this.count,
    required this.width,
    required this.die,
    required this.plate,
    this.maxHeight,
  });

  final int count;
  final double width;

  /// The room the stage may take: its rings shrink to it (placeRingLayout).
  final double? maxHeight;

  /// The turning die, given the side the layout leaves it.
  final Widget Function(double side) die;

  /// The widget of face [i], [tile] px across (its name hangs under it).
  final Widget Function(int i, double tile) plate;

  @override
  Widget build(BuildContext context) {
    final layout = placeRingLayout(count, width, maxHeight: maxHeight);
    final slots = placeRingSlots(layout.rings, count);
    final cx = width / 2, cy = layout.height / 2 - 8;
    return SizedBox(
      key: const Key('tower_place_ring'),
      width: width,
      height: layout.height,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: cx - layout.die / 2,
            top: cy - layout.die / 2,
            width: layout.die,
            height: layout.die,
            child: die(layout.die),
          ),
          for (var i = 0; i < slots.length; i++)
            Positioned(
              left: cx + slots[i].at.dx - slots[i].tile / 2 - 8,
              top: cy + slots[i].at.dy - slots[i].tile / 2,
              width: slots[i].tile + 16,
              child: Center(child: plate(i, slots[i].tile)),
            ),
        ],
      ),
    );
  }
}
