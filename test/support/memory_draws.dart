// QA (rules 36, the encounter memory): what a climb's or a descent's seed
// draws, read off the run through the game's own functions, with no hero and
// no fight in the way. One line a place.
import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

/// Every place of the climb [run], by its name ('event:7', 'store:7', the
/// landing after floor 7, 'keeper:7' who keeps it, 'doors:2' fork 2's three
/// doors in order).
Map<String, String> towerDrawsOf(TowerRun run) {
  final at0 = run.copyWith(crest: 0, status: TowerStatus.climbing);
  return {
    for (var f = 1; f < towerTop; f++)
      if (towerFloorEventKindAt(at0, f) case final kind?) ...{
        if (kind == TowerEventKind.merchant || kind == TowerEventKind.bargain)
          'store:$f': kind.name
        else
          'event:$f': kind.name,
        if (kind == TowerEventKind.merchant && !towerIsMarketAt(at0, f))
          'keeper:$f': towerKeeperOf(at0, f).name,
      },
    for (var k = 0; k < towerForkFloors.length; k++)
      'doors:$k': towerDoorOfferOf(at0.copyWith(
              floor: towerForkFloors[k] + 1,
              crest: towerForkFloors[k],
              doors: [for (var i = 0; i < k; i++) 'rest'],
              clearDoorOffer: true))
          .join(' '),
  };
}

/// Every stop of the descent [run]: its events by node, and the store and
/// keeper of each depth with a trader's stop, as if visited.
Map<String, String> descentDrawsOf(TowerRun run) => {
      for (final node in descentMapNodesOf(run))
        ...switch (descentStopKindOf(node)) {
          DescentStopKind.event => {
              'event:${node.id}': descentEventAt(run, node).name
            },
          DescentStopKind.shop => {
              'keeper:${node.depth}':
                  towerKeeperOf(descentShopAt(run, node.depth), node.depth)
                      .name,
            },
          _ => const <String, String>{},
        },
    };

/// Every node of [run]'s map.
Iterable<DescentNode> descentMapNodesOf(TowerRun run) =>
    descentMapOf(run.seed, rules: run.descentRules).nodes.values;

/// [run] having opened the trader's stop at [depth] (and those of [shopsAbove]:
/// the once-a-descent rule reads them).
TowerRun descentShopAt(TowerRun run, int depth,
        {Set<int> shopsAbove = const {}}) =>
    run.copyWith(descentStops: {
      for (final d in shopsAbove) d: 'shop:0',
      depth: 'shop:0',
    }, floor: depth + 1, store: depth);

/// [lines] as one short number (FNV-1a), the same on every machine.
String digestOf(Iterable<String> lines) {
  var h = 0x811c9dc5;
  for (final c in lines.join('\n').codeUnits) {
    h = ((h ^ c) * 0x01000193) & 0xffffffff;
  }
  return h.toRadixString(16).padLeft(8, '0');
}
