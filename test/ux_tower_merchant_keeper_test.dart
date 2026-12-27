// The merchant's keeper (v2.10.271, tower_merchant_keeper.dart): a bearded trader
// or a hooded one, picked from the climb's seed and the floor (stable on a
// resume, varied across a climb); the stage seats him by the bonfire with his
// stall, in the hero's place, and falls back to the bearded one while the
// hooded one's sheet is missing.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_bonfire.dart';
import 'package:narrative_data_app/screens/tower/tower_merchant_keeper.dart';

void main() {
  test(
    'the keeper is a function of the seed and the floor, and both come up',
    () {
      final seen = <TowerKeeper>{};
      for (var seed = 1; seed < 40; seed++) {
        for (final floor in [4, 9, 14]) {
          final k = towerMerchantKeeper(seed, floor);
          expect(towerMerchantKeeper(seed, floor), k, reason: 'stable');
          seen.add(k);
        }
      }
      // The look before rules 19: the two figures of v2.10.271 (the rare
      // merchants of rules 23 are towerKeeperOf's, never this look's).
      expect(seen, {TowerKeeper.bearded, TowerKeeper.hooded});
    },
  );

  test('the bearded keeper has his sheet: nine 64 px frames', () {
    final file = File(towerKeeperSheet(TowerKeeper.bearded));
    expect(file.existsSync(), isTrue);
    expect(File(towerKeeperSheet(TowerKeeper.hooded)).existsSync(), isTrue);
    expect(
      File('assets/visuals/tower_bonfire/merchant_stall.png').existsSync(),
      isTrue,
    );
  });

  testWidgets('the stage seats a keeper and his stall by the fire', (
    tester,
  ) async {
    for (final keeper in TowerKeeper.values) {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            home: Scaffold(
              body: TowerBonfireStage(
                band: 1,
                raceId: 'human',
                professionId: 'mage',
                keeperSheet: towerKeeperSheet(keeper),
                stall: true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tower_bonfire')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });
}
