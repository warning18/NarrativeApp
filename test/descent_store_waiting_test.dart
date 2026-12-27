// The Green Descent's stop stores (v2.10.452): a trader's "Approcher", the
// camp's trade and the pool's bargain leave their store waiting by the
// stop's fire (descentStoreWaiting) until Leave (descentLeaveStore); the way
// down comes after. Saved with the run. The bot shops there too.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  /// A descent of [seed] standing on [node], reached along the map's edges.
  TowerRun on(int seed, DescentNode node) {
    final map = descentMapOf(seed);
    final path = <String>[node.id];
    var up = node;
    while (up.depth > 1) {
      up = map.nodes.values.firstWhere(
        (p) => p.depth == up.depth - 1 && p.next.contains(up.id),
      );
      path.insert(0, up.id);
    }
    final start = descentStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    return start.copyWith(
      floor: node.depth,
      path: path,
      status: TowerStatus.climbing,
    );
  }

  /// The first stop of seeds 1 to 60 where [fits] holds, with its seed.
  (int, DescentNode) first(bool Function(TowerRun run) fits) {
    for (var seed = 1; seed <= 60; seed++) {
      for (final n in descentMapOf(seed).nodes.values) {
        if (descentStopKindOf(n) == null) continue;
        if (fits(on(seed, n))) return (seed, n);
      }
    }
    throw StateError('no such stop');
  }

  bool isEvent(TowerRun run, DescentEvent e) => descentStopOf(run)?.event == e;

  // (what the stop is, its run, the choice that opens its store, the kind).
  final cases = [
    (
      'a trader',
      first((r) => descentNodeOf(r)?.kind == DescentNodeKind.shop),
      0,
      TowerEventKind.merchant,
    ),
    (
      'the camp\'s trade',
      first((r) => isEvent(r, DescentEvent.camp)),
      0,
      TowerEventKind.merchant,
    ),
    (
      'the pool\'s bargain',
      first((r) => isEvent(r, DescentEvent.pool)),
      1,
      TowerEventKind.bargain,
    ),
  ];

  for (final (what, (seed, node), option, kind) in cases) {
    test('$what: the store waits by the stop, Leave, then the way down', () {
      final before = on(seed, node);
      expect(descentStoreWaiting(before), isFalse);
      final chose = descentChooseStop(before, data, option);
      // The stop is resolved; its store waits, the way down after it.
      expect(descentStoreWaiting(chose), isTrue, reason: what);
      expect(towerStoreKindOf(chose), kind);
      expect(descentNeedsRoute(chose), isTrue);
      expect(chose.coins, before.coins, reason: 'nothing spent yet');
      // Saved here and read back: the store still waits.
      final back = TowerRun.fromJson(
        jsonDecode(jsonEncode(chose.toJson())) as Map<String, dynamic>,
      );
      expect(descentStoreWaiting(back), isTrue);
      expect(towerStoreKindOf(back), kind);
      // No way down while it waits: Leave comes first.
      final way = descentWaysOf(chose).first;
      expect(identical(descentStep(chose, way.id, data: data), chose), isTrue);
      // Leave: closed; the way down is next, as before.
      final left = descentLeaveStore(chose);
      expect(descentStoreWaiting(left), isFalse);
      expect(left.store, isNull);
      expect(descentNeedsRoute(left), isTrue);
      expect(descentStep(left, way.id, data: data).path.last, way.id);
      // Leave does nothing where no store waits.
      expect(identical(descentLeaveStore(left), left), isTrue);
    });
  }

  test('a stop with no store leaves none waiting', () {
    final (seed, node) = first((r) => isEvent(r, DescentEvent.diary));
    final chose = descentChooseStop(on(seed, node), data, 0);
    expect(descentStoreWaiting(chose), isFalse);
  });

  test('a Tower climb never has a descent store waiting', () {
    final run = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(floor: 4, store: 3);
    expect(descentStoreWaiting(run), isFalse);
  });

  test('the bot shops in a stop\'s store, then goes down', () {
    towerBotDescentOverride = true;
    addTearDown(() => towerBotDescentOverride = null);
    var visits = 0;
    for (var seed = 1; seed <= 30; seed++) {
      final stores = <int>[];
      final run = playTowerRun(
        seed: seed,
        data: data,
        raceId: 'human',
        professionId: 'warrior',
        onEvent: (r, e) {
          if (e is TowerStoreRecord) stores.add(e.floor);
        },
      );
      expect(run.isOver, isTrue);
      // Each stop store's visit: reported on the depth below the stop.
      for (final MapEntry(key: depth, value: code)
          in run.descentStops.entries) {
        if (code == 'shop:0' || code == 'camp:0') {
          if (stores.contains(depth + 1) || stores.contains(depth)) visits++;
        }
      }
    }
    expect(visits, greaterThan(0));
  });
}
