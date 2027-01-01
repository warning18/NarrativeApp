// The Tower's brutalist backgrounds for floors 1-10 (Art's six plates, the
// user's yes of 1 January 2027): the Roots (floors 1-4) and the Wells (6-9).
// A fight plate alternates by floor between the crushing hall and the
// immense one (a floor always has the same); the floor page shows its zone's
// bonfire room. The wardens' floors (5, 10) and the giants keep their own
// plates, toned to the zone. Floors 11-30 and the Descent are unchanged.
//
// Each plate is drawn fit to width and anchored by its floor: a fight plate's
// floor edge on the foes' feet (anchor B), a room's ground line on the floor
// page's ground line, the fire scene where it stands today.
import 'package:flutter/painting.dart';

/// Off: every floor keeps its old plates (a switch for tests and pictures).
bool towerBrutalPlatesOn = true;

const String towerBrutalDir = 'assets/visuals/tower_plates/brutal';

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
};

/// The plate at [asset] when it is a brutalist one, else null.
BrutalPlate? brutalPlateOf(String? asset) {
  if (asset == null || !asset.startsWith('$towerBrutalDir/')) return null;
  return _plates[asset.substring(towerBrutalDir.length + 1).split('.').first];
}

/// [floor]'s zone: 'roots' (1-5), 'wells' (6-10), or null above.
String? _zoneOf(int floor) => !towerBrutalPlatesOn || floor < 1 || floor > 10
    ? null
    : floor <= 5
        ? 'roots'
        : 'wells';

/// The fight plate of an ordinary floor 1-9 (not the wardens' 5): crushing
/// on the odd floors, immense on the even ones. Null elsewhere.
String? towerBrutalFightPlate(int floor) {
  final zone = _zoneOf(floor);
  if (zone == null || floor == 5 || floor == 10) return null;
  return '$towerBrutalDir/${zone}_${floor.isOdd ? 'crushing' : 'vast'}.png';
}

/// The bonfire room of [floor]'s zone for the floor page (not the wardens').
String? towerBrutalRoom(int floor) {
  final zone = _zoneOf(floor);
  if (zone == null || floor == 5 || floor == 10) return null;
  return '$towerBrutalDir/${zone}_bonfire.png';
}

/// The zone's tone over a plate that keeps its own look on floors 1-10 (the
/// wardens, a giant): the Roots' rust, the Wells' cold green. Null elsewhere.
Color? towerBrutalTone(int floor) => switch (_zoneOf(floor)) {
      'roots' => const Color(0x2E6B3A24),
      'wells' => const Color(0x2E1E4A44),
      _ => null,
    };

/// The near-black the plates fade into above and below.
const Color towerBrutalInk = Color(0xFF0A0B0E);
