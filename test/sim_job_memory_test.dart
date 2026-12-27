import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentNodeOf;
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/sim_combat.dart' show simSpellFirst;
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_memory.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_merchants.dart'
    show TowerRareKeeper;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart'
    show towerRulesLive, towerUnlocks;
import 'support/tower_data.dart';
import 'support/tower_sweep.dart' show sweepClimb;

// The memory study (rules 36, no PR): what each game puts on screen. One
// line a game: its seed, won or not, the floor, then every element met.
// Skipped unless RN is set. RU new/mid/all, RC a calling or any, RDESC 1
// for descents, RR rules, RS first seed, RN count, ROUT out file.
// RMEM 1: the memory on, the games in series of RG (20) a player, the
// weights +RSTEP (.5) a game unmet, at most RCAP (3.5), RJUST (.8) the game
// after one met. RCAREFUL greedy/spell: the careful player's sweep
// (sweepClimb, every spell cast) of calling RC.

/// The first floor a game must reach for [id] to count as a game it could
/// have been met in.
int _firstFloorOf(String id) => switch (id) {
      'rival' || 'test' || 'shortcut' => 1,
      'skills' || 'dice' => 7,
      'relics' => 22,
      'door:market' || 'door:rest' => 4,
      'door:elite' => 13,
      _ => 2,
    };

/// The memory's id of a sighting, or null.
String? _idOf(String seen) => switch (seen) {
      'keeper:trader' => 'trader',
      'keeper:stranger' => 'stranger',
      'keeper:skillSeller' => 'skills',
      'keeper:diceSeller' => 'dice',
      'keeper:relicSeller' => 'relics',
      'bargain' => 'bargain',
      'door:merchant' || 'door:bargain' => 'door:market',
      'door:rest' || 'door:elite' => seen,
      _ when seen.startsWith('ev:') => seen.substring(3),
      _ when seen.startsWith('dev:') => seen,
      _ => null,
    };

const _towerIds = [
  'rival', 'test', 'shortcut', 'parley', 'bargain', 'trader', 'stranger', //
  'skills', 'dice', 'relics', 'door:market', 'door:rest', 'door:elite',
];
const _descentIds = [
  'skills', 'dice', 'relics', //
  'dev:lostPath', 'dev:collapse', 'dev:inscription', 'dev:figFruit', //
  'dev:bridge', 'dev:den', 'dev:camp', 'dev:pool', 'dev:seed', 'dev:diary',
];
TowerProgress _progressOf(String? u) => switch (u) {
      'all' => towerAllUnlocked,
      // An average player: the unlocks of 20 marks or less (six of ten),
      // a best floor of 14.
      'mid' => TowerProgress(unlocked: {
          for (final u in towerUnlocks)
            if (u.cost <= 20) u.id
        }, bestFloor: 14),
      _ => const TowerProgress(),
    };

void main() {
  final e = Platform.environment;
  final data = towerDataFromAssets();
  test('memory job',
      timeout: Timeout.none,
      skip: e['RN'] == null ? 'a simulator job: set RN to run it' : false, () {
    final n = int.parse(e['RN']!);
    final s0 = int.parse(e['RS'] ?? '1');
    final out = StringBuffer();
    final met = <String>{};
    final landings = <int>{};
    void see(TowerRun run) {
      if (run.isOver) return;
      // A fork's doors, as the door step shows them.
      if (towerDoorPending(run)) {
        for (final d in towerDoorOfferOf(run)) {
          met.add('door:$d');
        }
      }
      // A descent's stop, entered.
      if (run.isDescent && descentStopPending(run)) {
        final node = descentNodeOf(run)!;
        final kind = descentStopKindOf(node)!;
        met.add('stop:${kind.name}');
        if (kind == DescentStopKind.event) {
          met.add('dev:${descentEventAt(run, node).name}');
        }
      }
      // A test once its check is rolled (it settles in the fight's own
      // step: read from the event it leaves), the others as the landing
      // tells them.
      final ev = towerEventKindOf(run);
      if (ev != null &&
          ev != TowerEventKind.merchant &&
          ev != TowerEventKind.bargain &&
          run.status == TowerStatus.climbing &&
          !run.isDescent) {
        landings.add(run.floor);
      }
      if (ev != null &&
          ev != TowerEventKind.merchant &&
          ev != TowerEventKind.bargain &&
          ev != TowerEventKind.test) {
        met.add('ev:${ev.name}');
      }
      if (run.lastEvent?.kind == TowerEventKind.test) met.add('ev:test');
      // A store open: a bargain, or a merchant and who keeps it.
      final store = towerStoreKindOf(run);
      if (store == TowerEventKind.bargain) met.add('bargain');
      // A descent's stall: the rare merchant his stock says (the keeper's
      // picture reads the Descent's own rules: towerKeeperOf), else the
      // trader (the hooded one there is only the trader's other look).
      final rare = store == TowerEventKind.merchant
          ? towerRareKeeperAt(run, run.store!)
          : null;
      if (run.isDescent && store == TowerEventKind.merchant) {
        met.add(switch (rare) {
          null => 'keeper:trader',
          TowerRareKeeper.skills => 'keeper:skillSeller',
          TowerRareKeeper.dice => 'keeper:diceSeller',
          TowerRareKeeper.relics => 'keeper:relicSeller',
        });
        if (rare != null &&
            !const [
              TowerKeeper.skillSeller,
              TowerKeeper.diceSeller,
              TowerKeeper.relicSeller
            ].contains(towerKeeperOf(run, run.store!))) {
          met.add('lookbug');
        }
      } else if (store == TowerEventKind.merchant) {
        met.add('keeper:${switch (towerKeeperOf(run, run.store!)) {
          TowerKeeper.bearded => 'trader',
          TowerKeeper.hooded => 'stranger',
          final k => k.name,
        }}');
      }
    }

    final memoryOn = e['RMEM'] == '1';
    final perPlayer = int.parse(e['RG'] ?? '20');
    final step = double.parse(e['RSTEP'] ?? '.5');
    final cap = double.parse(e['RCAP'] ?? '3.5');
    final just = double.parse(e['RJUST'] ?? '.8');
    final descent = e['RDESC'] == '1';
    final ids = descent ? _descentIds : _towerIds;
    final since = <String, int>{};
    final metLast = <String>{};
    final careful = e['RCAREFUL'];
    if (careful != null) simSpellFirst = true;
    towerBotStepWatch = see;
    towerMemoryRivalFallThrough = e['RRIVALFALL'] == '1';
    towerMemoryStoresApart = e['RSPLIT'] == '1';
    try {
      for (var s = s0; s < s0 + n; s++) {
        if ((s - s0) % perPlayer == 0) {
          since.clear();
          metLast.clear();
        }
        if (memoryOn) {
          final w = <String, double>{
            for (final id in ids)
              id: metLast.contains(id)
                  ? just
                  : (1 + step * (since[id] ?? 0)).clamp(0, cap).toDouble(),
          };
          if (e['RNOEV'] == '1') {
            w['rival'] = w['test'] = w['shortcut'] = 1;
          }
          final rivalCap = double.tryParse(e['RRIVALCAP'] ?? '');
          if (rivalCap != null && w['rival']! > rivalCap) w['rival'] = rivalCap;
          w['merchant'] = ((w['trader'] ?? 1) + (w['stranger'] ?? 1)) / 2;
          towerMemoryWeights = w;
        }
        met.clear();
        landings.clear();
        final int won, floor;
        if (careful != null) {
          final climb = sweepClimb(s, 0, careful, e['RU'] ?? 'all',
              _progressOf(e['RU'] ?? 'all'), e['RC']!, data, false);
          won = climb['status'] == 'won' ? 1 : 0;
          floor = climb['floorReached'] as int;
        } else {
          final run = playTowerRun(
              seed: s,
              data: data,
              professionId:
                  e['RC'] == null || e['RC'] == 'any' ? null : e['RC'],
              rules: int.parse(e['RR'] ?? '$towerRulesLive'),
              descent: descent,
              progress: _progressOf(e['RU']));
          won = run.status == TowerStatus.won ? 1 : 0;
          floor = run.floor;
        }
        towerMemoryWeights = null;
        final metIds = {for (final m in met) _idOf(m)}..remove(null);
        for (final id in ids) {
          if (!descent && floor < _firstFloorOf(id)) continue;
          if (metIds.contains(id)) {
            since[id] = 0;
            metLast.add(id);
          } else {
            since[id] = (since[id] ?? 0) + 1;
            metLast.remove(id);
          }
        }
        out.writeln('$s $won $floor ${(met.toList()..sort()).join(' ')} '
            'nev:${landings.length}');
      }
    } finally {
      towerBotStepWatch = null;
      towerMemoryWeights = null;
      towerMemoryRivalFallThrough = false;
      towerMemoryStoresApart = false;
      simSpellFirst = false;
    }
    File(e['ROUT']!).writeAsStringSync(out.toString());
  });
}
