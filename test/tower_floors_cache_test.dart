// The floors built once per climb (docs/proposals/tower-round-core.md,
// item 1): towerFloorsFor keeps the last sets it built, by every argument,
// and what it returns can't be changed by a caller.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

void main() {
  final data = towerDataFromAssets();
  setUp(towerForgetFloors);

  String shape(List<TowerFloor> floors) => [
        for (final f in floors)
          '${f.floor}:${f.enemyIds}:${f.affixes}:${f.elite}:${f.extra}:'
              '${f.events}:${f.heat}:${f.rules}',
      ].join('|');

  test('the same arguments give the same floors, built once', () {
    final one = towerFloorsFor(7, data.enemies, events: 2, heat: 1, rules: 7);
    final two = towerFloorsFor(7, data.enemies, events: 2, heat: 1, rules: 7);
    expect(identical(one, two), isTrue);
    towerForgetFloors();
    final fresh = towerFloorsFor(7, data.enemies, events: 2, heat: 1, rules: 7);
    expect(identical(one, fresh), isFalse);
    expect(shape(fresh), shape(one));
  });

  test('each argument is part of the key', () {
    final base = towerFloorsFor(7, data.enemies, events: 2, heat: 1, rules: 7);
    for (final other in [
      towerFloorsFor(8, data.enemies, events: 2, heat: 1, rules: 7),
      towerFloorsFor(7, data.enemies, events: 0, heat: 1, rules: 7),
      towerFloorsFor(7, data.enemies, events: 2, heat: 0, rules: 7),
      towerFloorsFor(7, data.enemies, events: 2, heat: 1, rules: 1),
      towerFloorsFor(7, {...data.enemies}, events: 2, heat: 1, rules: 7),
    ]) {
      expect(identical(other, base), isFalse);
    }
    final rules1 = towerFloorsFor(7, data.enemies, events: 2, heat: 1);
    expect(rules1.first.rules, 1);
    expect(base.first.rules, 7);
  });

  test('a few sets are kept, the last used longest', () {
    final first = towerFloorsFor(1, data.enemies, rules: 7);
    for (var seed = 2; seed <= 5; seed++) {
      towerFloorsFor(seed, data.enemies, rules: 7);
    }
    // Used again: kept.
    expect(identical(towerFloorsFor(1, data.enemies, rules: 7), first), isTrue);
    for (var seed = 10; seed <= 30; seed++) {
      towerFloorsFor(seed, data.enemies, rules: 7);
    }
    final again = towerFloorsFor(1, data.enemies, rules: 7);
    expect(identical(again, first), isFalse);
    expect(shape(again), shape(first));
  });

  test('what it returns cannot be changed', () {
    final floors = towerFloorsFor(3, data.enemies, events: 2, rules: 7);
    expect(floors.removeLast, throwsUnsupportedError);
    expect(() => floors.first.enemyIds.add('x'), throwsUnsupportedError);
    final affixed = floors.firstWhere((f) => f.affixes.isNotEmpty);
    expect(affixed.affixes.clear, throwsUnsupportedError);
    expect(floors, hasLength(towerTop));
  });
}
