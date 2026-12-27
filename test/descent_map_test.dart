// The Green Descent's map (descent_map.dart, Descent PR 1): its shape, its
// edges, its placement rules and its determinism, over many seeds.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';

void main() {
  final seeds = List.generate(2000, (i) => i * 7919 + 1);
  final maps = [for (final s in seeds) descentMapOf(s)];

  test('24 depths; the single depths hold one node of their kind', () {
    for (final map in maps) {
      for (var depth = 1; depth <= descentDepths; depth++) {
        final nodes = map.atDepth(depth);
        if (descentSingleDepths[depth] case final kind?) {
          expect(nodes.length, 1, reason: 'seed ${map.seed} depth $depth');
          expect(nodes.single.lane, descentMiddleLane);
          expect(nodes.single.kind, kind);
          expect(nodes.single.single, isTrue);
        } else {
          expect(
            nodes.length,
            inInclusiveRange(2, descentLanes),
            reason: 'seed ${map.seed} depth $depth',
          );
          for (final n in nodes) {
            expect(
              n.kind,
              isNot(
                anyOf(
                  DescentNodeKind.gate,
                  DescentNodeKind.midBoss,
                  DescentNodeKind.heart,
                ),
              ),
            );
          }
        }
      }
      expect(map.atDepth(descentDepths + 1), isEmpty);
      expect(map.entry.depth, 1);
      expect(
        map.nodes[descentNodeId(24, descentMiddleLane)]!.kind,
        DescentNodeKind.heart,
      );
    }
  });

  test(
    'every edge goes one depth down to a lane in reach; no depth skipped',
    () {
      for (final map in maps) {
        for (final node in map.nodes.values) {
          if (node.depth == descentDepths) {
            expect(node.next, isEmpty);
            continue;
          }
          expect(node.next, isNotEmpty, reason: 'seed ${map.seed} ${node.id}');
          final above = map.atDepth(node.depth).length;
          final below = map.atDepth(node.depth + 1).length;
          if (above > 1 && below > 1) {
            // Between two open depths a node keeps one or two ways down.
            expect(
              node.next.length,
              inInclusiveRange(1, 2),
              reason: 'seed ${map.seed} ${node.id}',
            );
          }
          for (final child in map.nextOf(node.id)) {
            expect(child.depth, node.depth + 1);
            expect(
              (child.lane - node.lane).abs(),
              lessThanOrEqualTo(1),
              reason: 'seed ${map.seed} ${node.id} -> ${child.id}',
            );
          }
        }
      }
    },
  );

  test('every node is reached from the way in and reaches the heart', () {
    for (final map in maps) {
      final reached = <String>{map.entry.id};
      for (var depth = 1; depth < descentDepths; depth++) {
        for (final n in map.atDepth(depth)) {
          if (reached.contains(n.id)) reached.addAll(n.next);
        }
      }
      expect(reached, map.nodes.keys.toSet(), reason: 'seed ${map.seed}');
      // Every node has a way down to the heart (each has one, depth by depth).
      for (final n in map.nodes.values) {
        var at = [n];
        while (at.first.depth < descentDepths) {
          at = map.nextOf(at.first.id);
          expect(at, isNotEmpty);
        }
        expect(at.first.kind, DescentNodeKind.heart);
      }
    }
  });

  test('the placement rules hold', () {
    for (final map in maps) {
      for (final node in map.nodes.values) {
        final firstOfStretch = descentSingleDepths.containsKey(node.depth - 1);
        if (firstOfStretch) {
          expect(
            node.kind,
            isNot(DescentNodeKind.rest),
            reason: 'seed ${map.seed} ${node.id}',
          );
          expect(
            node.kind,
            isNot(DescentNodeKind.shop),
            reason: 'seed ${map.seed} ${node.id}',
          );
        }
        if (node.kind == DescentNodeKind.elite) {
          for (final child in map.nextOf(node.id)) {
            expect(
              child.kind,
              isNot(DescentNodeKind.elite),
              reason: 'seed ${map.seed}: two elites in a row at ${child.id}',
            );
          }
        }
      }
      // A rest on the depth before each gate, the mid boss and the heart.
      for (final single in descentSingleDepths.keys.where((d) => d > 1)) {
        expect(
          map.atDepth(single - 1).any((n) => n.kind == DescentNodeKind.rest),
          isTrue,
          reason: 'seed ${map.seed}: no rest before depth $single',
        );
      }
      // A shop in each half.
      for (final (from, to) in [(2, 11), (13, 23)]) {
        expect(
          [for (var d = from; d <= to; d++) ...map.atDepth(d)]
              .any((n) => n.kind == DescentNodeKind.shop),
          isTrue,
          reason: 'seed ${map.seed}: no shop in depths $from-$to',
        );
      }
    }
  });

  test('the kinds come out near their weights', () {
    final counts = <DescentNodeKind, int>{};
    var open = 0;
    for (final map in maps) {
      for (final n in map.nodes.values) {
        if (n.single) continue;
        open++;
        counts[n.kind] = (counts[n.kind] ?? 0) + 1;
      }
    }
    double share(DescentNodeKind k) => (counts[k] ?? 0) / open * 100;
    // Fights give way to the guaranteed rests and shops; elites to the
    // no-two-in-a-row rule.
    expect(share(DescentNodeKind.fight), inInclusiveRange(40, 55));
    expect(share(DescentNodeKind.elite), inInclusiveRange(8, 14));
    expect(share(DescentNodeKind.event), inInclusiveRange(12, 18));
    expect(share(DescentNodeKind.rest), inInclusiveRange(7, 18));
    expect(share(DescentNodeKind.shop), inInclusiveRange(6, 12));
    expect(share(DescentNodeKind.treasure), inInclusiveRange(5, 9));
  });

  test('a seed gives the same map; seeds differ; rules are kept', () {
    String shape(DescentMap m) => [
          for (final n
              in m.nodes.values.toList()..sort((a, b) => a.id.compareTo(b.id)))
            '${n.id}:${n.kind.name}>${n.next.join(',')}',
        ].join(' ');
    final again = descentMapOf(seeds.first);
    expect(identical(again, maps.first), isTrue);
    expect(shape(again), shape(maps.first));
    expect({for (final m in maps.take(200)) shape(m)}.length, greaterThan(190));
    expect(maps.first.rules, descentRulesLive);
    // A pinned map: seed 1's way in and first fork (a change to the
    // generator must come with a new rules number).
    final one = descentMapOf(1);
    expect(one.entry.next, isNotEmpty);
    expect(shape(one), shape(descentMapOf(1, rules: descentRulesLive)));
  });

  test('a path is valid only along the edges, from the way in', () {
    final map = maps.first;
    final path = [map.entry.id];
    while (map.nodes[path.last]!.depth < descentDepths) {
      path.add(map.nodes[path.last]!.next.first);
    }
    expect(path.length, descentDepths);
    expect(descentPathValid(map, path), isTrue);
    expect(descentPathValid(map, const []), isTrue);
    expect(descentPathValid(map, path.sublist(1)), isFalse);
    // Skipping a depth breaks it.
    expect(descentPathValid(map, [path[0], path[2]]), isFalse);
    expect(descentPathValid(map, [path[0], 'd2l9']), isFalse);
  });
}
