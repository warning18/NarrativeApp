// PICTURES (UX_SHOTS=<folder>) of the Tower's weather (v2.10.53): a floor in
// rain, ash, fog, snow; the storm with and without the flash; the embers at
// the three Heat levels. Frames for a GIF go to <folder>/<scene>/NN.png.
import 'dart:convert';
import 'dart:math';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart' show FightStage;
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerNight;
import 'package:narrative_data_app/widgets/fight_plates.dart'
    show FightPlateOverride;
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_save.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_storm.dart';
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart';

import 'support/fonts.dart';
import 'support/tower_data.dart';

void main() {
  final shots = Platform.environment['UX_SHOTS'];
  final key = GlobalKey();
  final data = towerDataFromAssets();

  Future<void> pumpFor(
    WidgetTester t,
    double seconds, [
    double step = 0.5,
  ]) async {
    for (var s = 0.0; s < seconds; s += step) {
      await t.pump(Duration(milliseconds: (step * 1000).round()));
    }
  }

  Future<void> boot(
    WidgetTester t,
    TowerSky sky, {
    int heat = 0,
    int floor = 5,
    bool fight = false,
  }) async {
    towerSkyOverride = sky;
    addTearDown(() => towerSkyOverride = null);
    await t.runAsync(loadAppFonts);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('flutter_tts'),
          (c) async => 1,
        );
    final run = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      rules: 4,
      data: data,
    ).copyWith(floor: floor, coins: 12);
    final json = jsonDecode(jsonEncode(run.toJson())) as Map<String, dynamic>;
    json['heat'] = heat;
    SharedPreferences.setMockInitialValues({
      'app_language': 'en',
      'tutorial_enabled': false,
      towerRunPrefsKey: jsonEncode(json),
    });
    rootBundle.clear();
    InkSprites.reset();
    t.view.devicePixelRatio = 1;
    t.view.physicalSize = const Size(412, 860);
    addTearDown(t.view.reset);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(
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
    for (var i = 0; i < 8; i++) {
      await t.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 40)),
      );
      await t.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> shot(WidgetTester t, String name, {double ratio = 1.5}) async {
    if (shots == null) return;
    await t.runAsync(() async {
      final b =
          key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      final image = await b.toImage(pixelRatio: ratio);
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }

  for (final (name, kind, floor) in [
    ('rain', WeatherKind.rain, 3),
    ('ash', WeatherKind.ash, 13),
    ('fog', WeatherKind.fog, 14),
    ('dust', WeatherKind.dust, 12),
    ('snow', WeatherKind.snow, 23),
  ]) {
    testWidgets('weather $name', skip: shots == null, (t) async {
      addTearDown(() => towerDriftOn = true);
      for (final drift in [false, true]) {
        towerDriftOn = drift;
        await boot(t, TowerSky(kind, fall: 0.8), floor: floor);
        await pumpFor(t, 24);
        await shot(t, 'weather-$name${drift ? '-drift' : ''}');
      }
    });
  }

  testWidgets('storm', skip: shots == null, (t) async {
    await boot(t, const TowerSky(WeatherKind.rain, storm: true, fall: 1));
    // The first flash of this run's storm (seed 3 + floor 5).
    const seed = 3 + 5;
    var at = 0.0, peak = 0.0;
    for (var s = 0.0; s < 40; s += 0.01) {
      final f = towerLightningAt(s, seed: seed);
      if (f > peak) {
        peak = f;
        at = s;
      }
    }
    // Build the rain up first; the layer's clock starts with the screen.
    await pumpFor(t, at - 1.1, 0.1);
    await shot(t, 'storm-no-flash');
    for (var i = 0; i < 12; i++) {
      await t.pump(const Duration(milliseconds: 100));
      await shot(t, 'storm/${i.toString().padLeft(2, '0')}', ratio: 1);
    }
  });

  for (final heat in [1, 2, 3]) {
    testWidgets('embers $heat', skip: shots == null, (t) async {
      await boot(t, const TowerSky(WeatherKind.clear), heat: heat);
      await pumpFor(t, 6);
      await shot(t, 'embers-$heat');
      for (var i = 0; i < 12; i++) {
        await t.pump(const Duration(milliseconds: 150));
        await shot(
          t,
          'embers-$heat-gif/${i.toString().padLeft(2, '0')}',
          ratio: 1,
        );
      }
    });
  }

  // The fight (the backdrop shows the floor's sky; the storm layer on top).
  for (final (name, sky) in [
    ('clear', const TowerSky(WeatherKind.clear)),
    ('rain', const TowerSky(WeatherKind.rain, fall: 0.5)),
    ('ash', const TowerSky(WeatherKind.ash, fall: 0.75)),
    ('fog', const TowerSky(WeatherKind.fog, fall: 0.75)),
    ('dust', const TowerSky(WeatherKind.dust, fall: 0.75)),
    ('snow', const TowerSky(WeatherKind.snow, fall: 1)),
    ('storm', const TowerSky(WeatherKind.rain, storm: true, fall: 1)),
  ]) {
    testWidgets('fight $name', skip: shots == null, (t) async {
      towerSkyOverride = sky;
      addTearDown(() => towerSkyOverride = null);
      await t.runAsync(loadAppFonts);
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('flutter_tts'),
            (c) async => 1,
          );
      SharedPreferences.setMockInitialValues({'app_language': 'en'});
      t.view.devicePixelRatio = 1;
      t.view.physicalSize = const Size(412, 860);
      addTearDown(t.view.reset);
      await t.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ProviderScope(
            overrides: [fightRandomProvider.overrideWithValue(() => Random(7))],
            child: const MyApp(),
          ),
        ),
      );
      Future<void> settle([int n = 8]) async {
        for (var i = 0; i < n; i++) {
          await t.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)),
          );
          await t.pump(const Duration(milliseconds: 100));
        }
      }

      await settle();
      final container = ProviderScope.containerOf(
        t.element(find.byType(MaterialApp)),
      );
      await t.runAsync(
        () => container
            .read(playerSessionProvider.notifier)
            .loadSession(
              PlayerSession.fromJson({
                'raceId': 'human',
                'professionId': 'warrior',
                'ownedDiceIds': ['starter_die'],
                'equippedDiceId': 'starter_die',
                'maxHealth': 400,
                'currentHealth': 400,
              }),
            ),
      );
      final enemy = {
        ...jsonDecode(
              File('assets/gamedata/enemies.json').readAsStringSync(),
            )['slum_thug']
            as Map<String, dynamic>,
        'maxHealth': 900,
      };
      final navigator = t.state<NavigatorState>(find.byType(Navigator).first);
      navigator.push(
        MaterialPageRoute<bool>(
          builder: (_) => TowerNight(
            floor: 5,
            frames: false,
            sky: true,
            drift: false,
            child: FightPlateOverride(
              asset: 'assets/visuals/tower_ink/tower_ward5.png',
              boardStage: FightStage.hall,
              floor: 5,
              child: FightScreen(
                enemyId: 'slum_thug',
                enemy: enemy,
                modifiers: const EncounterModifiers(
                  tower: true,
                  forcedStage: FightStage.hall,
                  forcedGoal: FightGoal.slay,
                ),
              ),
            ),
          ),
        ),
      );
      await settle();
      await t.tap(find.text('Enter Battle'));
      for (var i = 0; i < 12; i++) {
        await t.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await t.pump(const Duration(milliseconds: 100));
      }
      await pumpFor(t, 3, 0.1);
      await shot(t, 'fight-$name');
    });
  }
}
