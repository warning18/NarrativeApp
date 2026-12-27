// The Hooded Stranger's scrap of map, read (v2.10.273): one line for each
// floor it shows, from the one the hero stands on to mapUntil; the chip that
// opens it only while it still reaches a floor; the sand streaks of the dust
// and the sandstorm, and none for the other weathers.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_stranger.dart';
import 'package:narrative_data_app/screens/tower/tower_map_scrap.dart';
import 'package:narrative_data_app/screens/tower/tower_sand_streaks.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
  );

  testWidgets('the sheet has a line for each floor the scrap shows', (
    tester,
  ) async {
    final run = start.copyWith(floor: 4, mapUntil: 4 + towerMapFloors - 1);
    expect(towerHasMapScrap(run), isTrue);
    expect(towerHasMapScrap(start), isFalse);
    expect(towerHasMapScrap(run.copyWith(floor: 9)), isFalse);
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: TowerMapScrapSheet(run: run, data: data),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(const Key('tower_map_scrap')), findsOneWidget);
    for (var f = 4; f < 4 + towerMapFloors; f++) {
      expect(find.byKey(Key('tower_map_line_$f')), findsOneWidget);
    }
    expect(find.byKey(const Key('tower_map_line_9')), findsNothing);
  });

  test('sand streaks: the dust and the sandstorm only, the storm thicker', () {
    expect(towerSandStreaksOf('dust'), greaterThan(0));
    expect(
      towerSandStreaksOf('sandstorm'),
      greaterThan(towerSandStreaksOf('dust')),
    );
    for (final v in ['rain', 'fog', 'ash', 'snow', 'storm']) {
      expect(towerSandStreaksOf(v), 0, reason: v);
    }
  });

  testWidgets(
    'streaks draw over the picture, and stand still on Reduce Motion',
    (tester) async {
      Widget app({required bool still}) => MediaQuery(
            data: MediaQueryData(disableAnimations: still),
            child: const MaterialApp(
              home: TowerSandStreaks(vignette: 'sandstorm', child: SizedBox()),
            ),
          );
      await tester.pumpWidget(app(still: true));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('tower_sand_streaks')), findsOneWidget);
      await tester.pumpWidget(app(still: false));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('tower_sand_streaks')), findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    },
  );
}
