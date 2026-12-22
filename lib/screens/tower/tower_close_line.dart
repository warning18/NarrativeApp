// The honest "so close" line after a fall (2.10.437, the user's study): one
// line, only when the fall truly was close, with real numbers. It sits in the
// end band, under the floor ("Floor 12 of 30"). Never comforting falsely:
// nothing when the fall was not close, when the numbers were not seen (an old
// save), or when more than one foe still stood.
//
// The facts are Core's (TowerKiller.foeHealthLeft / foeMaxHealth /
// foesStanding / biggestBlow, TowerEventResult's total and dc); the words are
// Narrative's (tower_close_*).
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_run.dart';
import '../../gamedata/db_schema.dart';
import '../../l10n/app_strings.dart';
import '../../providers/game_db_providers.dart';

/// At most this share of a boss's health left counts as close.
const double towerCloseBossShare = 0.10;

/// At most this share of another foe's health left counts as close.
const double towerCloseFoeShare = 0.15;

/// Which "so close" line [run] earns, if any.
enum TowerCloseKind { oneMoreHit, boss, had, check }

/// The line [run]'s fall earns: its kind, the foe and the health left; null
/// when the fall was not close or its numbers were not kept.
({TowerCloseKind kind, String foeId, int left})? towerCloseOf(TowerRun run) {
  if (run.status != TowerStatus.dead) return null;
  final k = run.killer;
  if (k == null) {
    // A check that ended the climb, failed by one point.
    final e = run.lastEvent;
    if (e == null || e.passed || e.total == null || e.dc == null) return null;
    return e.dc! - e.total! == 1
        ? (kind: TowerCloseKind.check, foeId: '', left: 0)
        : null;
  }
  // One foe left standing, its numbers seen, and the killer named.
  if (k.foesStanding != 1 ||
      k.foeMaxHealth.length != k.foeHealthLeft.length ||
      k.foeId.isEmpty) {
    return null;
  }
  final i = k.foeHealthLeft.indexWhere((h) => h > 0);
  final left = k.foeHealthLeft[i];
  final max = k.foeMaxHealth[i];
  if (max <= 0) return null;
  // One more hit: only with the hero's real biggest blow of that fight.
  if (k.biggestBlow > 0 && left <= k.biggestBlow) {
    return (kind: TowerCloseKind.oneMoreHit, foeId: k.foeId, left: left);
  }
  final share = left / max;
  if (share > (k.boss ? towerCloseBossShare : towerCloseFoeShare)) return null;
  return (
    kind: k.boss ? TowerCloseKind.boss : TowerCloseKind.had,
    foeId: k.foeId,
    left: left,
  );
}

/// [run]'s "so close" line in the reader's language, or null.
String? towerCloseLine(WidgetRef ref, TowerRun run) {
  final close = towerCloseOf(run);
  if (close == null) return null;
  final enemies = ref.watch(localizedDbProvider(enemiesSchema)).value ??
      const <String, dynamic>{};
  final name = '${(enemies[close.foeId] as Map?)?['enemyName'] ?? close.foeId}';
  final key = switch (close.kind) {
    TowerCloseKind.oneMoreHit => 'tower_close_one_more',
    TowerCloseKind.boss => 'tower_close_boss',
    TowerCloseKind.had => 'tower_close_had',
    TowerCloseKind.check => 'tower_close_check',
  };
  return tr(ref, key)
      .replaceAll('{enemy}', name)
      .replaceAll('{n}', '${close.left}');
}
