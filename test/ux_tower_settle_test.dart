// The seasons on the pieces and the sandstorm (UX-2): leaves and petals rest
// on a panel's top edge (never a pile), a tap knocks them off, summer rests
// nothing, winter frosts the corners; floors 15 and 20 are a sandstorm.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/screens/tower/ink/ink_kit.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_season_settle.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_seasons.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_storm.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';

Widget _app(
  TowerSeason season, {
  bool reduce = false,
  WeatherKind kind = WeatherKind.clear,
}) =>
    MaterialApp(
      theme: ThemeData(fontFamily: InkFonts.prose),
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: Scaffold(
          body: Center(
            child: WeatherScope(
              id: 'settle',
              kind: kind,
              fall: 0.7,
              season: season,
              child: InkButton(label: 'Fight', onPressed: () {}),
            ),
          ),
        ),
      ),
    );

InkSeasonSettleState _settle(WidgetTester t) =>
    t.state<InkSeasonSettleState>(find.byType(InkSeasonSettle).first);

Future<void> _load(WidgetTester t) => t.runAsync(() async {
      for (final s in [TowerSeason.autumn, TowerSeason.spring]) {
        await InkSeasonLayer.preload(s);
      }
    });

void main() {
  // The leaves are off in the game since v2.10.391; this file judges them,
  // so it turns them back on.
  towerSeasonLeavesOn = true;
  setUp(InkWeatherStore.reset);

  test('falling leaves keep off the ladder column', () {
    for (var x = -500.0; x < 900; x += 7) {
      final px = inkSeasonFallX(x, 412);
      expect(px, greaterThanOrEqualTo(64));
      expect(px, lessThan(412));
    }
  });

  // The floor-by-floor sky (rules 13 to 17); from rules 18 the sandstorm
  // comes only inside a dust spell (tower_rules18_test.dart).
  test('floors 15 and 20 are a sandstorm, whatever the seed (rules 17)', () {
    for (var seed = 0; seed < 60; seed++) {
      for (final f in [15, 20]) {
        final sky = towerSkyOf(seed, f, rules: 17);
        expect(sky.sandstorm, isTrue, reason: 'seed $seed floor $f');
        expect(sky.kind, WeatherKind.dust);
        expect(towerSeasonFits(sky), isFalse);
      }
      // The floors next to them are as before: no storm of any kind.
      for (final f in [11, 12, 13, 14, 16, 17, 18, 19]) {
        expect(
          towerSkyOf(seed, f, rules: 17).storm,
          isFalse,
          reason: 'floor $f',
        );
      }
    }
  });

  testWidgets('autumn rests three leaves at most, a tap knocks them off', (
    t,
  ) async {
    await _load(t);
    await t.pumpWidget(_app(TowerSeason.autumn));
    final most = inkSettleMost(_settle(t).widget.seed, 3);
    expect(_settle(t).resting, 0);
    await t.pump(const Duration(seconds: 12));
    expect(_settle(t).resting, 1);
    await t.pump(const Duration(seconds: 60));
    expect(_settle(t).resting, most);
    await t.tap(find.text('Fight'));
    await t.pump();
    expect(_settle(t).knocking, isTrue);
    await t.pump(const Duration(milliseconds: 600));
    expect(_settle(t).knocking, isFalse);
    expect(_settle(t).resting, 0);
    await t.pump(const Duration(seconds: 10));
    expect(_settle(t).resting, 1);
    await t.pump(const Duration(seconds: 120));
    expect(_settle(t).resting, most, reason: 'never a pile');
    expect(most, inInclusiveRange(1, 3));
  });

  testWidgets('spring rests two petals at most', (t) async {
    await _load(t);
    await t.pumpWidget(_app(TowerSeason.spring));
    await t.pump(const Duration(seconds: 90));
    expect(_settle(t).resting, inkSettleMost(_settle(t).widget.seed, 2));
    expect(_settle(t).resting, inInclusiveRange(1, 2));
  });

  testWidgets('summer rests nothing; winter frosts and takes no knock', (
    t,
  ) async {
    await t.pumpWidget(_app(TowerSeason.summer));
    await t.pump(const Duration(seconds: 60));
    expect(find.byType(InkSeasonSettle), findsNothing);
    await t.pumpWidget(_app(TowerSeason.winter));
    await t.pump(const Duration(seconds: 60));
    expect(find.byType(InkSeasonSettle), findsOneWidget);
    expect(_settle(t).resting, 0);
    await t.tap(find.text('Fight'));
    await t.pump(const Duration(milliseconds: 600));
    expect(t.takeException(), isNull);
  });

  testWidgets('reduce motion: a fixed state, no clock', (t) async {
    await _load(t);
    await t.pumpWidget(_app(TowerSeason.autumn, reduce: true));
    final fixed = math.min(2, inkSettleMost(_settle(t).widget.seed, 3));
    expect(_settle(t).resting, fixed);
    await t.pump(const Duration(seconds: 30));
    expect(_settle(t).resting, fixed);
  });

  testWidgets('the sandstorm has no lightning and gusts the pieces', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: WeatherScope(
          id: 'sand',
          kind: WeatherKind.dust,
          fall: 1,
          child: InkStormLayer(seed: 8, sand: true),
        ),
      ),
    );
    var gusted = false;
    for (var i = 0; i < 400; i++) {
      await t.pump(const Duration(milliseconds: 100));
      expect(towerFlash.value, 0);
      if (towerGust.value > 0.5) gusted = true;
    }
    expect(find.byKey(const Key('tower_sandstorm')), findsOneWidget);
    expect(gusted, isTrue);
    await t.pumpWidget(const SizedBox());
  });
}
