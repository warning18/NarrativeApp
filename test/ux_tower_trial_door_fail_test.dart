// v2.10.144: the Trial door says what a fail costs on the door itself, in red
// ("Fail: fall to floor N") with the setbacks left under it in grey. Pictures
// with UX_SHOTS=<folder>.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();
  setUp(() => towerDoorsOverride = true);
  tearDown(() => towerDoorsOverride = null);

  testWidgets('the Trial door shows its fail and the setbacks left', (
    tester,
  ) async {
    final seed = [
      for (var s = 1; s < 400; s++)
        if (towerDoorDrawOf(s, 0).contains('test')) s,
    ].first;
    final start = towerStart(
      seed: seed,
      raceId: 'human',
      professionId: 'warrior',
      rules: 12,
      data: data,
    );
    final run = towerDealDoors(
      start.copyWith(floor: 4, doors: [], status: TowerStatus.climbing),
    );
    final test = towerDoorViewOf(
      run,
      data,
    )!
        .doors
        .firstWhere((d) => d.id == 'test');
    expect(test.fallTo, inInclusiveRange(1, 4));
    expect(test.setbacksLeft, greaterThan(0));
    await tester.runAsync(loadAppFonts);
    mockTts();
    SharedPreferences.setMockInitialValues({
      'tower_run_v1': jsonEncode(run.toJson()),
      'tutorial_enabled': false,
    });
    usePhone(tester, const Size(360, 860));
    final key = GlobalKey();
    await tester.pumpWidget(
      ProviderScope(
        child: RepaintBoundary(
          key: key,
          child: const MaterialApp(
            debugShowCheckedModeBanner: false,
            home: TowerFloorScreen(),
          ),
        ),
      ),
    );
    await settleRounds(tester, rounds: 25, realMs: 20);
    expect(find.byKey(const Key('tower_door_fail_test')), findsOneWidget);
    expect(find.byKey(const Key('tower_door_setback_test')), findsOneWidget);
    expect(find.text('Fail: fall to floor ${test.fallTo}'), findsOneWidget);
    // Only the Trial door carries it.
    expect(find.byKey(const Key('tower_door_fail_rest')), findsNothing);
    if (shots != null) {
      await tester.runAsync(() async {
        final b =
            key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
        final image = await b.toImage(pixelRatio: 1.5);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/trial-door-360.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
  });
}
