// The death screen's one line (Narrative's tower-death-lines proposal,
// v2.10.168): a key `tower_death_<group>_<n>` picked from the facts of the
// killing blow on the run's end record ([TowerKiller]). No rule changes.
import 'dart:math';

import 'tower_fresh.dart' show towerBandOf;
import 'tower_recap.dart';
import 'tower_tables.dart' show TowerFloorKind, towerBudgetOf, towerTop;

/// The heading over the line.
const String towerDeathTitleKey = 'tower_death_title';

/// How many lines each group has (`tower_death_<group>_1` to `_<n>`).
const Map<String, int> towerDeathLineCounts = {
  'generic': 6,
  'person': 2,
  'beast': 2,
  'undead': 2,
  'construct': 1,
  'void': 1,
  'angel': 1,
  'demon': 1,
  'giant': 1,
  'fire': 1,
  'ice': 1,
  'water': 1,
  'earth': 1,
  'wind': 1,
  'light': 1,
  'voidel': 1,
  'electric': 1,
  'physical': 1,
  'poison': 1,
  'hex': 1,
  'early': 3,
  'mid': 2,
  'top': 2,
  'warden': 2,
  'boss': 2,
};

/// A skill's element (skills.json) → its group. A plain blow (no element)
/// is `physical`.
const Map<String, String> towerDeathElementGroups = {
  'Fire': 'fire',
  'Ice': 'ice',
  'Water': 'water',
  'Earth': 'earth',
  'Wind': 'wind',
  'Light': 'light',
  'Void': 'voidel',
  'Electricity': 'electric',
};

/// The very first floors, where the early group wins.
const int towerDeathEarlyLastFloor = 3;

/// The groups that fit [killer]'s death, the one that wins first when it
/// wins alone (a Warden's or boss's floor, the very first floors).
List<String> towerDeathGroupsOf(TowerKiller killer) {
  final floor = killer.floor.clamp(1, towerTop);
  final kind = towerBudgetOf(floor).kind;
  if (kind == TowerFloorKind.warden) return const ['warden'];
  if (kind == TowerFloorKind.boss) return const ['boss'];
  if (floor <= towerDeathEarlyLastFloor) return const ['early'];
  final groups = <String>[
    if (killer.tick == 'poison') 'poison',
    if (killer.hexed) 'hex',
    if (killer.tick.isEmpty && killer.foeKind.isNotEmpty) ...[
      towerDeathElementGroups[killer.element] ?? 'physical',
      if (towerDeathLineCounts.containsKey(killer.foeKind)) killer.foeKind,
    ],
    if (towerBandOf(floor) == 1) 'mid',
    if (towerBandOf(floor) == 2) 'top',
    'generic',
  ];
  return groups;
}

/// The line's key for [killer]'s death, the same each time for the same
/// [seed] (the run's seed) and floor.
String towerDeathLineKeyOf(TowerKiller killer, int seed) {
  final groups = towerDeathGroupsOf(killer);
  final rng = Random(seed * 1000 + killer.floor);
  final group = groups[rng.nextInt(groups.length)];
  final n = rng.nextInt(towerDeathLineCounts[group]!) + 1;
  return 'tower_death_${group}_$n';
}
