// The Green Descent's map (Descent PR 1, docs/proposals/descent-rules.md
// §1; the user's decisions of 5 December 2026): 24 depths in four stretches,
// up to three lanes that open after a single node and close again at the
// next, paths that cross and rejoin. Data and rules only: no screen reads it
// yet, and no climb plays it (the run is Descent PR 2, behind its switch).
//
// The map is a pure function of the run's seed and its rules number
// ([descentMapOf]): it is never saved. A run saves the path it took (the
// node ids, [descentPathValid]); each node's contents come from its id, so a
// node is the same whichever path reaches it and a resumed run rebuilds it
// exactly.

import 'dart:math';

import 'tower_floors.dart' show TowerStream, towerRandom;

/// The rules the map is built under. A later change to how maps are laid
/// out makes a new number, so a saved descent replays the map it began on.
const int descentRulesLive = 1;

/// The depths of a descent: the run ends at the heart, the last one.
const int descentDepths = 24;

/// The most nodes a depth holds: three lanes, never a fourth.
const int descentLanes = 3;

/// The lane a single node stands on: the middle one.
const int descentMiddleLane = 1;

/// What a node holds.
enum DescentNodeKind {
  /// An ordinary fight: the Tower's ordinary floor.
  fight,

  /// An Elite or an Elite pack, a better card.
  elite,

  /// One of the Descent's events (Narrative's), the Tower's event mechanics.
  event,

  /// Heal or train: one choice.
  rest,

  /// The Tower's merchant.
  shop,

  /// A card table with no fight.
  treasure,

  /// A warden's gate (depths 6 and 18), as the Tower's wardens.
  gate,

  /// The mid boss (depth 12).
  midBoss,

  /// The heart (depth 24): the Gardener.
  heart,
}

/// The depths every path passes through, each with its one node and its
/// kind: the way in, the two gates, the mid boss and the heart.
const Map<int, DescentNodeKind> descentSingleDepths = {
  1: DescentNodeKind.fight,
  6: DescentNodeKind.gate,
  12: DescentNodeKind.midBoss,
  18: DescentNodeKind.gate,
  24: DescentNodeKind.heart,
};

/// The kinds drawn on the open depths, and their weights (out of 100, the
/// proposal's shares; to tune from the sweeps).
const Map<DescentNodeKind, int> descentKindWeights = {
  DescentNodeKind.fight: 50,
  DescentNodeKind.elite: 12,
  DescentNodeKind.event: 15,
  DescentNodeKind.rest: 8,
  DescentNodeKind.shop: 8,
  DescentNodeKind.treasure: 7,
};

/// The chance a node with one way down is given a second, where its depth
/// below has another node in reach.
const double descentSecondWayChance = 0.4;

/// One node of the map.
class DescentNode {
  const DescentNode({
    required this.depth,
    required this.lane,
    required this.kind,
    required this.next,
  });

  final int depth;

  /// 0, 1 or 2, left to right. A single node stands on [descentMiddleLane].
  final int lane;
  final DescentNodeKind kind;

  /// The ids of the nodes one depth below this one reaches, by lane.
  final List<String> next;

  /// The node's id, stable for a seed and rules: what a saved path holds
  /// and what its contents are drawn from.
  String get id => descentNodeId(depth, lane);

  /// Whether every path passes through it.
  bool get single => descentSingleDepths.containsKey(depth);
}

/// The id of the node at [depth] on [lane].
String descentNodeId(int depth, int lane) => 'd${depth}l$lane';

/// One descent's map.
class DescentMap {
  const DescentMap._(this.seed, this.rules, this.nodes);

  final int seed;
  final int rules;

  /// Every node, by id.
  final Map<String, DescentNode> nodes;

  /// The nodes of [depth], by lane.
  List<DescentNode> atDepth(int depth) => [
        for (var lane = 0; lane < descentLanes; lane++)
          if (nodes[descentNodeId(depth, lane)] case final node?) node,
      ];

  /// The way in: the single node of depth 1.
  DescentNode get entry => nodes[descentNodeId(1, descentMiddleLane)]!;

  /// The nodes [id] leads to (none from the heart, or for an id not here).
  List<DescentNode> nextOf(String id) => [
        for (final n in nodes[id]?.next ?? const <String>[]) nodes[n]!,
      ];
}

/// The stretch [depth] stands in: 0 to 3, each from the single node above
/// it down to the next (depths 1–6, 7–12, 13–18, 19–24).
int descentStretchOf(int depth) => ((depth - 1) ~/ 6).clamp(0, 3);

/// Whether [depth] is the first open depth of its stretch: just below a
/// single node, where no rest or shop is placed.
bool _firstOfStretch(int depth) => descentSingleDepths.containsKey(depth - 1);

/// The map of the descent of [seed] under [rules]. Pure: the same seed and
/// rules give the same map on every device.
DescentMap descentMapOf(int seed, {int rules = descentRulesLive}) =>
    _cache.putIfAbsent((seed, rules), () => _build(seed, rules));

final Map<(int, int), DescentMap> _cache = {};

DescentMap _build(int seed, int rules) {
  // 1. The lanes of each depth: one node on a single depth, else two or
  //    three, never a lane left empty on both sides of a three-lane depth.
  final lanes = <int, List<int>>{};
  for (var depth = 1; depth <= descentDepths; depth++) {
    if (descentSingleDepths.containsKey(depth)) {
      lanes[depth] = const [descentMiddleLane];
      continue;
    }
    final random = towerRandom(seed, depth * 4, TowerStream.descentMap);
    lanes[depth] = random.nextInt(3) == 0
        ? const [0, 1, 2]
        : (const [
            [0, 1],
            [1, 2],
            [0, 2],
          ])[random.nextInt(3)];
  }

  // 2. The edges, depth by depth: each node one way down to a lane in
  //    reach (its own or a neighbour), then each node below given a way in,
  //    then some second ways. A single node reaches every node below it and
  //    every node above one reaches it.
  final next = <String, List<int>>{};
  for (var depth = 1; depth < descentDepths; depth++) {
    final above = lanes[depth]!;
    final below = lanes[depth + 1]!;
    final random = towerRandom(seed, depth * 4 + 1, TowerStream.descentMap);
    List<int> reach(int lane) => [
          for (final b in below)
            if ((b - lane).abs() <= 1) b,
        ];
    final ways = {for (final a in above) a: <int>{}};
    if (above.length == 1 || below.length == 1) {
      for (final a in above) {
        ways[a]!.addAll(reach(a));
      }
    } else {
      for (final a in above) {
        final options = reach(a);
        ways[a]!.add(options[random.nextInt(options.length)]);
      }
      for (final b in below) {
        if (ways.values.any((w) => w.contains(b))) continue;
        final from = [
          for (final a in above)
            if ((b - a).abs() <= 1) a,
        ];
        final open = [
          for (final a in from)
            if (ways[a]!.length < 2) a,
        ];
        if (open.isNotEmpty) {
          ways[open[random.nextInt(open.length)]]!.add(b);
          continue;
        }
        // Every node in reach already has two ways down: one of them trades
        // a way another node also takes for this one, so none has three.
        final a = from[random.nextInt(from.length)];
        final shared = [
          for (final w in ways[a]!)
            if (ways.entries.any((e) => e.key != a && e.value.contains(w))) w,
        ];
        if (shared.isNotEmpty) ways[a]!.remove(shared.first);
        ways[a]!.add(b);
      }
      for (final a in above) {
        final more = [
          for (final b in reach(a))
            if (!ways[a]!.contains(b)) b,
        ];
        if (ways[a]!.length == 1 &&
            more.isNotEmpty &&
            random.nextDouble() < descentSecondWayChance) {
          ways[a]!.add(more[random.nextInt(more.length)]);
        }
      }
    }
    for (final a in above) {
      next[descentNodeId(depth, a)] = ways[a]!.toList()..sort();
    }
  }

  // 3. The kinds: the single depths fixed, the rest drawn by weight under
  //    the placement rules, then the guarantees (a rest before each single
  //    node below the way in, a shop in each half) made where missing.
  final kinds = <String, DescentNodeKind>{};
  final parents = <String, List<String>>{};
  for (final MapEntry(key: from, value: to) in next.entries) {
    final depth = int.parse(from.substring(1, from.indexOf('l')));
    for (final lane in to) {
      (parents[descentNodeId(depth + 1, lane)] ??= []).add(from);
    }
  }
  bool eliteAbove(String id) =>
      (parents[id] ?? const []).any((p) => kinds[p] == DescentNodeKind.elite);
  for (var depth = 1; depth <= descentDepths; depth++) {
    if (descentSingleDepths[depth] case final kind?) {
      kinds[descentNodeId(depth, descentMiddleLane)] = kind;
      continue;
    }
    final random = towerRandom(seed, depth * 4 + 2, TowerStream.descentMap);
    for (final lane in lanes[depth]!) {
      final id = descentNodeId(depth, lane);
      final allowed = {
        for (final MapEntry(key: kind, value: weight)
            in descentKindWeights.entries)
          if (!(_firstOfStretch(depth) &&
                  (kind == DescentNodeKind.rest ||
                      kind == DescentNodeKind.shop)) &&
              !(kind == DescentNodeKind.elite && eliteAbove(id)))
            kind: weight,
      };
      kinds[id] = _drawKind(allowed, random);
    }
  }
  for (final single in descentSingleDepths.keys.where((d) => d > 1)) {
    _ensure(
      seed,
      kinds,
      lanes[single - 1]!,
      single - 1,
      DescentNodeKind.rest,
      0,
    );
  }
  for (final (half, depths) in [
    (0, [for (var d = 2; d < 12; d++) d]),
    (1, [for (var d = 13; d < 24; d++) d]),
  ]) {
    final has = depths.any(
      (d) => lanes[d]!.any(
        (l) => kinds[descentNodeId(d, l)] == DescentNodeKind.shop,
      ),
    );
    if (has) continue;
    final random = towerRandom(seed, 1000 + half, TowerStream.descentMap);
    final spots = [
      for (final d in depths)
        if (!_firstOfStretch(d))
          for (final l in lanes[d]!)
            if (kinds[descentNodeId(d, l)] == DescentNodeKind.fight)
              descentNodeId(d, l),
    ];
    if (spots.isNotEmpty) {
      kinds[spots[random.nextInt(spots.length)]] = DescentNodeKind.shop;
    }
  }

  return DescentMap._(seed, rules, {
    for (final MapEntry(key: depth, value: depthLanes) in lanes.entries)
      for (final lane in depthLanes)
        descentNodeId(depth, lane): DescentNode(
          depth: depth,
          lane: lane,
          kind: kinds[descentNodeId(depth, lane)]!,
          next: [
            for (final l in next[descentNodeId(depth, lane)] ?? const <int>[])
              descentNodeId(depth + 1, l),
          ],
        ),
  });
}

/// A kind drawn from [weights] with [random].
DescentNodeKind _drawKind(Map<DescentNodeKind, int> weights, Random random) {
  final total = weights.values.fold<int>(0, (a, b) => a + b);
  var roll = random.nextInt(total);
  for (final MapEntry(key: kind, value: weight) in weights.entries) {
    roll -= weight;
    if (roll < 0) return kind;
  }
  return weights.keys.last;
}

/// Makes one node of [depth] a [kind] if none is: an ordinary fight there
/// turned into it, drawn with stream [n].
void _ensure(
  int seed,
  Map<String, DescentNodeKind> kinds,
  List<int> lanes,
  int depth,
  DescentNodeKind kind,
  int n,
) {
  final ids = [for (final l in lanes) descentNodeId(depth, l)];
  if (ids.any((id) => kinds[id] == kind)) return;
  final random = towerRandom(seed, depth * 4 + 3 + n, TowerStream.descentMap);
  final fights = [
    for (final id in ids)
      if (kinds[id] == DescentNodeKind.fight) id,
  ];
  final pool = fights.isEmpty ? ids : fights;
  kinds[pool[random.nextInt(pool.length)]] = kind;
}

/// Whether [path] (node ids, the way in first) is a way through [map]: each
/// node one edge below the one before.
bool descentPathValid(DescentMap map, List<String> path) {
  if (path.isEmpty) return true;
  if (path.first != map.entry.id) return false;
  for (var i = 1; i < path.length; i++) {
    final from = map.nodes[path[i - 1]];
    if (from == null || !from.next.contains(path[i])) return false;
  }
  return map.nodes.containsKey(path.last);
}
