// The Stranger's blood price, picked in one ink sheet (v2.10.273): the dice
// as tags, the faces as ink rows saying what the hone makes of each, one red
// button naming the price, off until a face is chosen; and the chip that
// opens the map scrap while it reaches a floor.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_blood_picker.dart';
import 'package:narrative_data_app/screens/tower/tower_map_scrap.dart';
import 'package:narrative_data_app/screens/tower/tower_providers.dart'
    show towerDataProvider;

import 'support/tower_data.dart';

void main() {
  testWidgets('pick a die, a face, then pay; Back pays nothing', (
    tester,
  ) async {
    ({int die, int face})? picked;
    var asked = 0;
    Future<void> open(BuildContext context) async {
      asked++;
      picked = await showTowerBloodPicker(
        context,
        title: 'The blood price',
        price: '1 max health',
        dice: const [
          (index: 0, name: 'Apprentice Die'),
          (index: 1, name: 'Flame Die'),
        ],
        faces: (die) => [
          for (var f = 0; f < 4; f++)
            (
              face: f,
              type: f == 2 ? 'Skill' : 'Attack',
              value: die + 2,
              honesLeft: f == 3 ? 0 : 1,
            ),
        ],
      );
    }

    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open'),
                onPressed: () => open(context),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tower_blood_picker')), findsOneWidget);
    FilledButton pay() =>
        tester.widget<FilledButton>(find.byKey(const Key('tower_blood_pay')));
    expect(pay().onPressed, isNull, reason: 'no face yet');
    await tester.tap(find.byKey(const Key('tower_blood_die_1')));
    await tester.pumpAndSettle();
    expect(find.text('3 → 4'), findsWidgets);
    // A face that cannot be recut does nothing.
    await tester.tap(find.byKey(const Key('tower_blood_face_3')));
    await tester.pumpAndSettle();
    expect(pay().onPressed, isNull);
    await tester.tap(find.byKey(const Key('tower_blood_face_1')));
    await tester.pumpAndSettle();
    expect(pay().onPressed, isNotNull);
    await tester.tap(find.byKey(const Key('tower_blood_pay')));
    await tester.pumpAndSettle();
    expect(picked, (die: 1, face: 1));

    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('tower_blood_back')));
    await tester.pumpAndSettle();
    expect(asked, 2);
    expect(picked, isNull);
  });

  testWidgets('the map chip shows only while the scrap reaches a floor', (
    tester,
  ) async {
    final data = towerDataFromAssets();
    final start = towerStart(
      seed: 5,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    );
    expect(towerHasMapScrap(start), isFalse);
    expect(towerHasMapScrap(start.copyWith(floor: 3, mapUntil: 7)), isTrue);
    expect(towerHasMapScrap(start.copyWith(floor: 8, mapUntil: 7)), isFalse);
    Future<void> chip(TowerRun run) => tester.pumpWidget(
          ProviderScope(
            overrides: [towerDataProvider.overrideWith((ref) => data)],
            child: MaterialApp(
              home: Scaffold(body: TowerMapScrapChip(run: run)),
            ),
          ),
        );
    await chip(start);
    await tester.pump();
    expect(find.byKey(const Key('tower_map_chip')), findsNothing);
    await chip(start.copyWith(floor: 3, mapUntil: 7));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tower_map_chip')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('tower_map_scrap')), findsOneWidget);
  });
}
