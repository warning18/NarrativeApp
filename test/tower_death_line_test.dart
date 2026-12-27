// The death screen's line (tower_death_line.dart, v2.10.168): the facts of
// the killing blow on the run's end record, the picker's order, and every
// key it can return in English and French.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_death_line.dart';
import 'package:narrative_data_app/data/tower/tower_recap.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

void main() {
  TowerKiller killer(
    int floor, {
    String foeKind = 'beast',
    String element = '',
    String tick = '',
    bool hexed = false,
  }) =>
      TowerKiller(
        floor: floor,
        foeId: 'x',
        cause: TowerDeathCause.values.first,
        foeKind: foeKind,
        element: element,
        tick: tick,
        hexed: hexed,
      );

  test('every key the picker can return, in English and French', () {
    final keys = [
      towerDeathTitleKey,
      for (final MapEntry(key: group, value: n) in towerDeathLineCounts.entries)
        for (var i = 1; i <= n; i++) 'tower_death_${group}_$i',
    ];
    for (final key in keys) {
      expect(hasStringKey(key), isTrue, reason: key);
      expect(trFor(AppLanguage.en, key), isNot(key), reason: key);
      expect(trFor(AppLanguage.fr, key), isNot(key), reason: key);
    }
    for (final group in towerDeathElementGroups.values) {
      expect(towerDeathLineCounts, contains(group));
    }
  });

  test('Warden, boss and the first floors win; the rest is a seeded pick', () {
    expect(towerDeathGroupsOf(killer(5)), ['warden']);
    expect(towerDeathGroupsOf(killer(10)), ['boss']);
    expect(towerDeathGroupsOf(killer(2)), ['early']);
    expect(towerDeathGroupsOf(killer(7, element: 'Fire')), [
      'fire',
      'beast',
      'generic',
    ]);
    expect(towerDeathGroupsOf(killer(12)), [
      'physical',
      'beast',
      'mid',
      'generic',
    ]);
    expect(towerDeathGroupsOf(killer(22, tick: 'poison', hexed: true)), [
      'poison',
      'hex',
      'top',
      'generic',
    ]);
    // The same seed and floor: the same line.
    final k = killer(13, element: 'Ice', foeKind: 'undead');
    expect(towerDeathLineKeyOf(k, 41), towerDeathLineKeyOf(k, 41));
    final seen = {for (var s = 0; s < 200; s++) towerDeathLineKeyOf(k, s)};
    expect(seen.map((key) => key.split('_')[2]).toSet(), {
      'ice',
      'undead',
      'mid',
      'generic',
    });
    for (final key in seen) {
      expect(hasStringKey(key), isTrue, reason: key);
    }
  });

  test('the facts are saved with the record', () {
    final k = killer(14, element: 'Void', tick: '', hexed: true);
    final back = TowerKiller.fromJson(
      jsonDecode(jsonEncode(k.toJson())) as Map<String, dynamic>,
    )!;
    expect(
      [back.foeKind, back.element, back.tick, back.hexed],
      ['beast', 'Void', '', true],
    );
    // A record saved before: no facts, the generic pool still fits.
    final old = TowerKiller.fromJson(const {'floor': 14, 'foe': 'x'})!;
    expect(old.foeKind, isEmpty);
    expect(towerDeathGroupsOf(old), contains('generic'));
  });
}
