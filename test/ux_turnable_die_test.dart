// The turnable die (v2.10.170, the user's "the dice interface from Story in the
// Tower"): the story's rolling die turns to a tapped face and a drag turns it
// freely to read every face; in the Tower's Dice tab it carries each face's own
// content (a value and its kind, or a skill's star) and turns to the face
// tapped on the ring.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/widgets/die_3d.dart';
import 'package:narrative_data_app/widgets/rolling_die.dart';

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  Die3D die(WidgetTester tester) => tester.widget<Die3D>(
        find
            .descendant(
                of: find.byType(RollingDie), matching: find.byType(Die3D))
            .first,
      );

  testWidgets('a drag turns the die, picking a face puts it back', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 600));
    Widget host(int face) => Directionality(
          textDirection: TextDirection.ltr,
          child: Center(child: RollingDie(faceCount: 8, face: face, size: 120)),
        );
    await tester.pumpWidget(host(0));
    await tester.pump(const Duration(seconds: 2));
    expect(die(tester).tumbleAt, isNull);
    // A drag across the die: it is turned, the angles follow the finger.
    await tester.drag(
      find.byKey(const ValueKey('rolling_die')),
      const Offset(60, 20),
    );
    await tester.pump();
    final turned = die(tester).tumbleAt!(1)!;
    expect(turned.y.abs(), greaterThan(0.3));
    expect(turned.x.abs(), greaterThan(0.1));
    // More drag, more turn.
    await tester.drag(
      find.byKey(const ValueKey('rolling_die')),
      const Offset(60, 0),
    );
    await tester.pump();
    expect(die(tester).tumbleAt!(1)!.y.abs(), greaterThan(turned.y.abs()));
    // Another face: it rolls to it afresh.
    await tester.pumpWidget(host(3));
    await tester.pump();
    expect(die(tester).tumbleAt, isNull);
    await tester.pump(const Duration(seconds: 2));
  });

  final data = towerDataFromAssets();
  final start = towerStart(
    seed: 5,
    raceId: 'human',
    professionId: 'warrior',
    data: data,
    rules: towerSurvivalRules,
  );
  final run = start.copyWith(
    floor: 7,
    taken: {1: const TowerReward(TowerRewardKind.die, id: 'flame_die')},
  );

  testWidgets(
    'the Tower\'s Dice tab: the story\'s die, turned to the face tapped',
    (tester) async {
      mockTts();
      SharedPreferences.setMockInitialValues({
        'app_language': 'en',
        'tower_run_v1': jsonEncode(run.toJson()),
        'tutorial_enabled': false,
        'tower_arrival_seen': '${run.seed}:${run.floor}',
      });
      usePhone(tester, const Size(360, 780));
      await tester.pumpWidget(
        const ProviderScope(child: MaterialApp(home: TowerFloorScreen())),
      );
      Future<void> settle([int n = 10]) =>
          settleRounds(tester, rounds: n, realMs: 40);
      await settle(30);
      await tester.tap(find.byKey(const Key('tower_bookmark_dice')));
      await settle();
      await tester.tap(find.byKey(const Key('tower_die_flame_die')));
      await settle(6);
      expect(find.byType(RollingDie), findsOneWidget);
      expect(tester.widget<RollingDie>(find.byType(RollingDie)).face, 0);
      // A face tapped on the ring: the die turns to it.
      await tester.tap(find.byKey(const Key('tower_die_face_1')));
      await settle(30);
      expect(tester.widget<RollingDie>(find.byType(RollingDie)).face, 1);
      // A drag on the die turns it.
      await tester.drag(
        find.byKey(const ValueKey('rolling_die')),
        const Offset(40, 0),
      );
      await tester.pump();
      expect(die(tester).tumbleAt, isNotNull);
    },
  );
}
