// Rules 30, the Descent's correction (the user's go of 25 December 2026):
// rules 28's Descent scales were measured with a bot that kept the Empty
// Face; measured again with the bot rerolling it, the warrior's depths past
// 5 are x0.99 (was 0.97) and the cleric's x1.065 (was 1.05). A descent
// begun before keeps its scales (TowerRun.descentRetune); the Tower plays as
// on rules 29.
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_descent.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  const node = TowerFloor(
    floor: 6,
    kind: TowerFloorKind.fight,
    chapter: 1,
    extra: 1,
    enemyIds: [],
  );

  // A descent begun on rules 31 (rules 32's update has its own scales,
  // tower_rules32_test.dart).
  TowerRun descent(String calling, {int? rules}) => rules == null
      ? descentStart(
          seed: 7,
          raceId: 'human',
          professionId: calling,
          data: data,
          rules: 31,
        )
      : descentStart(
          seed: 7,
          raceId: 'human',
          professionId: calling,
          data: data,
          rules: rules,
        );

  double depthScale(TowerRun d, int depth) =>
      towerEmptyFaceFloorOf(d.copyWith(floor: depth), node).foeScale;

  test('live and the newest', () {
    // Rules 31 (the foretold sky) is live and the newest: rules 30's
    // Descent scales hold for every descent begun since
    // (tower_rules31_test.dart).
    expect(towerRulesLive, greaterThanOrEqualTo(towerDescentRetuneRules));
    expect(towerRulesMax, greaterThanOrEqualTo(towerDescentRetuneRules));
    expect(towerDescentRetuneRules, 30);
  });

  test('a descent begun now meets the corrected depths', () {
    for (final (calling, scale) in [
      ('warrior', 0.99),
      ('cleric', 1.065),
      ('mage', 1.10),
      ('rogue', 1.0),
      ('ranger', 1.0),
    ]) {
      final d = descent(calling);
      expect(d.descentRetune, isTrue, reason: calling);
      expect(d.emptyFace, isTrue, reason: calling);
      expect(depthScale(d, 6), closeTo(scale, 1e-9), reason: calling);
      expect(depthScale(d, 5), 1.0, reason: '$calling at depth 5');
    }
    // The app's own descent fight (towerFloorOf) carries them.
    for (final (calling, scale) in [('warrior', 0.99), ('cleric', 1.065)]) {
      final d = descent(calling).copyWith(floor: 6);
      final plain = TowerRun.fromJson({...d.toJson()}..remove('emptyFace'));
      expect(
        towerFloorOf(d, data).foeScale / towerFloorOf(plain, data).foeScale,
        closeTo(scale, 1e-9),
        reason: calling,
      );
    }
  });

  test('a descent begun before keeps rules 28 depths', () {
    for (final (calling, scale) in [('warrior', 0.97), ('cleric', 1.05)]) {
      // Begun on rules 29.
      final before = descent(calling, rules: 29);
      expect(before.descentRetune, isFalse, reason: calling);
      expect(depthScale(before, 6), closeTo(scale, 1e-9), reason: calling);
      // Saved before the flag existed, read back.
      final saved = TowerRun.fromJson(
        jsonDecode(
          jsonEncode(descent(calling).toJson()..remove('descentRetune')),
        ) as Map<String, dynamic>,
      );
      expect(saved.descentRetune, isFalse, reason: calling);
      expect(depthScale(saved, 6), closeTo(scale, 1e-9), reason: calling);
    }
    // The flag is saved and read back.
    final now = TowerRun.fromJson(
      jsonDecode(jsonEncode(descent('warrior').toJson()))
          as Map<String, dynamic>,
    );
    expect(now.descentRetune, isTrue);
  });

  test("a Tower climb on rules 30 meets rules 29's foes", () {
    for (final calling in ['warrior', 'cleric', 'mage']) {
      final thirty = towerStart(
        seed: 7,
        raceId: 'human',
        professionId: calling,
        data: data,
        rules: 30,
      );
      final twentyNine = towerStart(
        seed: 7,
        raceId: 'human',
        professionId: calling,
        data: data,
        rules: 29,
      );
      expect(thirty.rules, 30);
      expect(thirty.descentRetune, isFalse, reason: calling);
      for (final floor in [1, 6, 12, 18, 24, 30]) {
        expect(
          towerFloorOf(thirty.copyWith(floor: floor), data).foeScale,
          towerFloorOf(twentyNine.copyWith(floor: floor), data).foeScale,
          reason: '$calling floor $floor',
        );
      }
    }
  });
}
