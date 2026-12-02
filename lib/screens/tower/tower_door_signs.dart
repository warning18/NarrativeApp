// The signs of the Tower's four door kinds (rules 12), shared by the door
// step's cards and the rail's fork marks: stand-ins until Art's four icons
// (a "?" for an Event, a coin, a flame, a skull).
import 'package:flutter/material.dart';

import '../../data/tower/tower_doors.dart' show TowerDoorKind;
import 'ink/ink_palette.dart';

/// The sign of a door kind (the rail's fork marks and the door cards use it).
IconData towerDoorGlyph(TowerDoorKind kind) => switch (kind) {
      TowerDoorKind.event => Icons.question_mark,
      TowerDoorKind.market => Icons.monetization_on,
      TowerDoorKind.rest => Icons.local_fire_department,
      TowerDoorKind.elite => Icons.dangerous,
    };

/// The colour of a door kind's sign: not the only difference between the
/// four (the glyphs differ), but a quiet help.
Color towerDoorColor(TowerDoorKind kind) => switch (kind) {
      TowerDoorKind.event => inkPaper,
      TowerDoorKind.market => inkGold,
      TowerDoorKind.rest => inkSand,
      TowerDoorKind.elite => inkRed,
    };
