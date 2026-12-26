// The shapes of the dice that are not cubes (docs/proposals/dice-looks.md): a
// d4, d8, d10, d12, d20 and the coin. The drawing is `PolyDie3D` (die_poly3d.dart);
// this file keeps the shape names, the shape of a face count, how long a die
// rolls ([dieRollDuration]: a d20 shown large takes a moment to read, a d4
// does not) and the banner a clan's gift die wears.
import 'package:flutter/material.dart';

/// The shapes of the family. The d6 is the cube of `Die3D`; it is here so a
/// still picture (the rail, the middle of the ring) can draw every size.
enum DieShape { coin, d4, d6, d8, d10, d12, d20 }

/// The shape of a die with [faces] faces: the real sizes (4, 6, 8, 10, 12 and
/// a d20 kept for the old gambler's die). Any other count reads as the next
/// size up (a d7 as a d8): a safety net, not a rule the player meets (no die
/// has a count that is not a real size, and none has two faces, so the coin
/// is never drawn for a die).
DieShape dieShapeOf(int faces) {
  if (faces <= 4) return DieShape.d4;
  if (faces <= 6) return DieShape.d6;
  if (faces <= 8) return DieShape.d8;
  if (faces <= 10) return DieShape.d10;
  if (faces <= 12) return DieShape.d12;
  return DieShape.d20;
}

/// How long a die of [faces] faces rolls: the coin and the d4 are quick, the
/// d20 takes its time. A tap on the roll skips to the end (the widgets that
/// roll a die offer it).
Duration dieRollDuration(int faces) => switch (dieShapeOf(faces)) {
      DieShape.coin => const Duration(milliseconds: 600),
      DieShape.d4 => const Duration(milliseconds: 700),
      DieShape.d6 => const Duration(milliseconds: 900),
      DieShape.d8 => const Duration(milliseconds: 1000),
      DieShape.d10 => const Duration(milliseconds: 1150),
      DieShape.d12 => const Duration(milliseconds: 1300),
      DieShape.d20 => const Duration(milliseconds: 1500),
    };

/// The banner a clan's gift die wears on its front: the clan's colour.
class DieClan {
  const DieClan(this.id, this.color);

  final String id;
  final Color color;

  @override
  bool operator ==(Object other) =>
      other is DieClan && other.id == id && other.color == color;

  @override
  int get hashCode => Object.hash(id, color);
}
