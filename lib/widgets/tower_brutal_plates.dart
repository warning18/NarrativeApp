// The Tower's brutalist backgrounds for its 30 floors (Art's 18 plates, the
// user's yes of 1 January 2027): the Roots (floors 1-4), the Wells (6-9), the
// Galleries (11-14), the Great Shaft (16-19), the Outer Wall (21-24) and the
// Crown (26-29).
// A fight plate alternates by floor between the crushing hall and the
// immense one (a floor always has the same); the floor page shows its zone's
// bonfire room. The wardens' and bosses' floors (every fifth) and the giants
// keep their own plates, toned to the zone. The Descent is unchanged.
//
// Each plate is drawn fit to width and anchored by its floor: a fight plate's
// floor edge on the foes' feet (anchor B), a room's ground line on the floor
// page's ground line, the fire scene where it stands today.
import 'package:flutter/painting.dart';

/// Off: every floor keeps its old plates (a switch for tests and pictures).
bool towerBrutalPlatesOn = true;

const String towerBrutalDir = 'assets/visuals/tower_plates/brutal';

/// Floor 5's hall (tower_backdrop.dart's towerFloorPlate).
const String towerWardFivePlate = 'assets/visuals/tower_ink/tower_ward5.png';

/// A brutalist plate: the row (of [rows]) where its floor is, the foes' feet
/// on a fight plate, the fire scene's ground on a room.
typedef BrutalPlate = ({int row, int rows});

/// Art's rows (art/handoff/brutalist/README.md).
const Map<String, BrutalPlate> _plates = {
  'roots_crushing': (row: 430, rows: 640),
  'roots_vast': (row: 395, rows: 640),
  'wells_crushing': (row: 417, rows: 640),
  'wells_vast': (row: 410, rows: 640),
  'roots_bonfire': (row: 680, rows: 780),
  'wells_bonfire': (row: 640, rows: 780),
  'galleries_crushing': (row: 385, rows: 640),
  'galleries_vast': (row: 395, rows: 640),
  'galleries_bonfire': (row: 660, rows: 780),
  'shaft_crushing': (row: 395, rows: 640),
  'shaft_vast': (row: 450, rows: 640),
  'shaft_bonfire': (row: 705, rows: 780),
  'outerwall_crushing': (row: 425, rows: 640),
  'outerwall_vast': (row: 410, rows: 640),
  'outerwall_bonfire': (row: 690, rows: 780),
  'crown_crushing': (row: 485, rows: 640),
  'crown_vast': (row: 415, rows: 640),
  'crown_bonfire': (row: 680, rows: 780),
};

/// The plate at [asset] when it is a brutalist one, else null.
BrutalPlate? brutalPlateOf(String? asset) {
  if (asset == null) return null;
  // The first guardian's hall (floor 5), the same shape as the new plates:
  // laid by its wall line too, so the guardian stands on its floor (QA's
  // read of 2.10.569: the wall runs down to row 223 of its 320).
  if (asset == towerWardFivePlate) return (row: 446, rows: 640);
  if (!asset.startsWith('$towerBrutalDir/')) return null;
  return _plates[asset.substring(towerBrutalDir.length + 1).split('.').first];
}

/// The zones, five floors each (the fifth a warden's or a boss's).
const List<String> _zones = [
  'roots',
  'wells',
  'galleries',
  'shaft',
  'outerwall',
  'crown',
];

/// [floor]'s zone, or null off the Tower's 30 floors.
String? _zoneOf(int floor) => !towerBrutalPlatesOn || floor < 1 || floor > 30
    ? null
    : _zones[(floor - 1) ~/ 5];

/// The fight plate of an ordinary floor (not every fifth, the wardens' and
/// bosses'): crushing on the odd floors, immense on the even ones.
String? towerBrutalFightPlate(int floor) {
  final zone = _zoneOf(floor);
  if (zone == null) return null;
  // A guardian's floor (5, 15, 25) takes its zone's immense plate, darker.
  if (towerIsWardenFloor(floor)) return '$towerBrutalDir/${zone}_vast.png';
  if (floor % 5 == 0) return null;
  return '$towerBrutalDir/${zone}_${floor.isOdd ? 'crushing' : 'vast'}.png';
}

/// The bonfire room of [floor]'s zone for the floor page (not every fifth).
String? towerBrutalRoom(int floor) {
  final zone = _zoneOf(floor);
  if (zone == null || (floor % 5 == 0 && !towerIsWardenFloor(floor))) {
    return null;
  }
  return '$towerBrutalDir/${zone}_bonfire.png';
}

/// The zone's tone over a plate that keeps its own look (the wardens, the
/// bosses, a giant): the Roots' rust, the Wells' cold green, the Galleries'
/// cold grey, the Shaft's night blue, the Outer Wall's pale gold, the
/// Crown's white-gold. Null off the Tower.
Color? towerBrutalTone(int floor) => switch (_zoneOf(floor)) {
      'roots' => const Color(0x2E6B3A24),
      'wells' => const Color(0x2E1E4A44),
      'galleries' => const Color(0x2A5A626E),
      'shaft' => const Color(0x2E1A2A5A),
      'outerwall' => const Color(0x26C8A860),
      'crown' => const Color(0x22F0E2B8),
      _ => null,
    };

/// The guardians' floors: 5, 15 and 25 stand in their own zone's hall (the
/// Roots, the Galleries, the Outer Wall), a little darker (the user's yes of
/// 2 January 2027). The giants of floors 15 and 25 keep their own page.
bool towerIsWardenFloor(int floor) => floor == 5 || floor == 15 || floor == 25;

/// The darker tone over a guardian's plate, to say "guardian".
const Color towerWardenVeil = Color(0x5C000000);

/// The near-black the plates fade into above and below.
const Color towerBrutalInk = Color(0xFF0A0B0E);
