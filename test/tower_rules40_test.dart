// Rules 40, the goblin's machine (2.10.570, the user's yes of 2 January 2027;
// goblin_machine.dart): a new climb plays it, and only a goblin has it. A
// climb or a descent begun on rules 39 keeps the old goblins, saved or not.
// The weapon itself: goblin_machine_test.dart; the clans' cards:
// goblin_offers_test.dart.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_goblin_offers.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  TowerRun climb(String race, [int? rules]) => towerStart(
      seed: 3,
      raceId: race,
      professionId: 'warrior',
      data: data,
      rules: rules ?? towerRulesLive);

  test('the switch: on, live is 40 and the newest', () {
    expect(towerGoblinMachineLive, isTrue);
    expect(towerRulesLive, 40);
    expect(towerRulesMax, 40);
    expect(towerGoblinMachineRules, 40);
  });

  test('a new climb and a new descent have it; those begun on 39 do not', () {
    expect(climb('dwarf').goblinMachine, isTrue);
    expect(climb('dwarf', 39).goblinMachine, isFalse);
    for (final (rules, on) in [(40, true), (39, false)]) {
      final descent = descentStart(
          seed: 3,
          raceId: 'dwarf',
          professionId: 'warrior',
          data: data,
          rules: rules);
      expect(descent.goblinMachine, on, reason: 'descent, rules $rules');
      expect(TowerRun.fromJson(descent.toJson()).goblinMachine, on);
      expect(
          TowerRun.fromJson(climb('dwarf', rules).toJson()).goblinMachine, on,
          reason: 'saved, rules $rules');
    }
  });

  test('the clans\' machine cards are a goblin\'s, from rules 40', () {
    bool dealt(TowerRun run) => [
          for (var floor = 1; floor <= 30; floor++)
            for (final clan in towerGoblinOffers.values.expand((o) => o.clans))
              towerGoblinOfferFor(run.copyWith(floor: floor), clan),
        ].any((c) => c != null);
    expect(dealt(climb('dwarf')), isTrue);
    expect(dealt(climb('dwarf', 39)), isFalse);
    expect(dealt(climb('orc')), isFalse);
  });
}
