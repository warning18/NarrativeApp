// Rules 24 (v2.10.427, the user's go): the Kindler's spells feed the
// Watchfire (kindler_core.dart's kindlerSpellKindle), the bot wants four
// spells for a Kindler, and the Kindler's foes are scaled 1.11 (rules 11's
// 1.10 before). A climb begun on rules 23 keeps its Kindler.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/kindler_core.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

void main() {
  test('rules 24 was live (25 since v2.10.46x)', () {
    expect(towerRulesLive, greaterThanOrEqualTo(24));
    expect(towerRulesMax, greaterThanOrEqualTo(24));
    expect(towerKindlerSpellRules, 24);
  });

  test('a Kindler spell adds one fire', () {
    expect(kindlerSpellKindle, 1);
  });

  test('the Kindler\'s foes: 1.11 on rules 24, 1.10 on rules 23', () {
    final now = towerRulesScaleOf(24, 'cleric', floor: 12);
    final before = towerRulesScaleOf(23, 'cleric', floor: 12);
    expect(now / before, closeTo(1.11 / 1.10, 1e-9));
    // Every other calling is unchanged.
    for (final calling in ['mage', 'warrior', 'rogue', 'ranger']) {
      expect(
        towerRulesScaleOf(24, calling, floor: 12),
        towerRulesScaleOf(23, calling, floor: 12),
      );
    }
  });

  test('the bot wants four spells for a Kindler, two for the others', () {
    expect(towerBotSpellsWantedFor('cleric'), 4);
    expect(towerBotSpellsWantedFor('mage'), towerBotSpellsWanted);
    expect(towerBotSpellsWantedFor('ranger'), towerBotSpellsWanted);
  });

  test('a fight is told whether the spells kindle (a rules-23 climb: no)', () {
    expect(EncounterModifiers.none.towerKindlerSpells, isTrue);
    expect(
      const EncounterModifiers(towerKindlerSpells: false).towerKindlerSpells,
      isFalse,
    );
  });
}
