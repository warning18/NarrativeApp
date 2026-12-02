// The signs of the Tower's four door kinds (rules 12), shared by the door
// step's cards and the rail's fork marks: Art's 16 px PixelLab set (a "?" for
// an Event, a gold coin for a Market, a campfire for a Rest, a red skull for
// an Elite), drawn at 1x on the rail and 2x on a card, never smoothed.
import 'package:flutter/material.dart';

import '../../data/tower/tower_doors.dart' show TowerDoorKind;

/// The picture of a door kind's sign (16x16, its own colours).
String towerDoorAsset(TowerDoorKind kind) =>
    'assets/visuals/tower_doors/door_${kind.name}.png';

/// A door kind's sign, [scale] times its 16 px.
class TowerDoorIcon extends StatelessWidget {
  const TowerDoorIcon(this.kind, {super.key, this.scale = 1});

  final TowerDoorKind kind;
  final double scale;

  @override
  Widget build(BuildContext context) => Image.asset(
        towerDoorAsset(kind),
        width: 16 * scale,
        height: 16 * scale,
        fit: BoxFit.fill,
        filterQuality: FilterQuality.none,
        isAntiAlias: false,
        excludeFromSemantics: true,
      );
}
