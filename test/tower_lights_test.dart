// The tower lights up (the user's decision of 26 December 2026): which
// place shows which light, the second after a guardian's win (a tap skips
// it, Reduce Motion draws no halo), and the picture's label for a screen
// reader.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_map.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/widgets/tower_lights.dart';

import 'support/pump.dart';

void main() {
  test('won floors burn, the best climb stays as embers, the fall is red', () {
    final lights = towerLightsOf(won: 8, best: 12, fell: 9);
    expect(lights, hasLength(towerTop));
    expect(lights[0], TowerLight.fire);
    expect(lights[4], TowerLight.fire, reason: 'one flame, a warden\'s too');
    expect(lights[8], TowerLight.fell);
    expect(lights[9], TowerLight.ember);
    expect(lights[11], TowerLight.ember);
    expect(lights[12], isNull);
    expect(towerLightsOf(won: 30), everyElement(TowerLight.fire));
    expect(towerLightsOf(won: 30).whereType<TowerLight>(), hasLength(30));
    expect(towerLightsOf(won: 0), everyElement(isNull));
  });

  test('the Descent has one lamp for each depth', () {
    final lamps = towerLightsOf(won: 12, best: 15, descent: true);
    expect(lamps, hasLength(descentDepths));
    expect(lamps[5], TowerLight.fire);
    expect(lamps[11], TowerLight.fire);
    expect(lamps[14], TowerLight.ember);
    expect(lamps[15], isNull);
    expect(towerLightsLamps, hasLength(descentDepths));
    expect(towerLightsWindows, hasLength(towerTop));
  });

  test('the second plays after guardians only', () {
    final after = [
      for (var f = 1; f <= towerTop; f++)
        if (towerLightsGuardian(f, descent: false)) f,
    ];
    expect(after, [5, 10, 15, 20, 25, 30]);
    expect(
      [
        for (var d = 1; d <= descentDepths; d++)
          if (towerLightsGuardian(d, descent: true)) d,
      ],
      [6, 12, 18, 24],
    );
  });

  test('the new light flares and is gone when the second ends', () {
    expect(towerLightsGlowAt(0), 0);
    expect(towerLightsGlowAt(0.2), 1);
    expect(towerLightsGlowAt(0.6), closeTo(0.5, 0.01));
    expect(towerLightsGlowAt(1), 0);
  });

  Future<void> open(
    WidgetTester tester,
    Size size, {
    bool reduce = false,
    bool descent = false,
  }) async {
    usePhone(tester, size);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: reduce),
          child: child!,
        ),
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                onPressed: () => showTowerLightsMoment(
                  context,
                  won: descent ? 6 : 5,
                  best: 12,
                  descent: descent,
                  label: 'Floor 5 of 30',
                ),
                child: const Text('win'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('win'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  for (final size in const [Size(384, 832), Size(360, 640)]) {
    testWidgets(
        'the second after a guardian at ${size.width.toInt()}: shown, '
        'labelled, gone by itself', (tester) async {
      await open(tester, size);
      expect(find.byKey(const Key('tower_lights_moment')), findsOneWidget);
      expect(find.byKey(const Key('tower_lights_glow')), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const Key('tower_lights'))).label,
        'Floor 5 of 30',
      );
      expect(tester.takeException(), isNull);
      await tester.pump(towerLightsMoment);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byKey(const Key('tower_lights_moment')), findsNothing);
    });
  }

  testWidgets('a tap skips the second', (tester) async {
    await open(tester, const Size(384, 832), descent: true);
    await tester.tap(find.byKey(const Key('tower_lights_moment')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_lights_moment')), findsNothing);
  });

  testWidgets('Reduce Motion: the window is lit, no halo', (tester) async {
    await open(tester, const Size(384, 832), reduce: true);
    expect(find.byKey(const Key('tower_lights_moment')), findsOneWidget);
    expect(find.byKey(const Key('tower_lights_glow')), findsNothing);
    await tester.pump(towerLightsMoment);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('tower_lights_moment')), findsNothing);
  });
}
