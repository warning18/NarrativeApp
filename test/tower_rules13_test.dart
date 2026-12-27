// Tower rules 13, the floors' weather (docs/proposals/tower-weather.md,
// lib/data/tower/tower_weather.dart): the sky table moved to Core gives the
// same skies as UX's v2.10.53 table, byte for byte; with the switch off a
// climb on rules 13 plays as rules 11; with it on, the floor's sky and its
// anomaly reach the fight (the app's, through EncounterModifiers, and the
// bot's); the climb saves whether it was on, and an older save reads off.
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/field_anomaly.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/providers/fight_random_provider.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight_screen.dart';
import 'package:narrative_data_app/screens/tower/tower_sky.dart'
    show towerSkyOf;

import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// UX's table as it stood on v2.10.90 (tower_sky.dart's towerSkyOf), frozen
/// here: what the moved table must give, floor for floor.
(WeatherKind, bool, double) _skyBefore(int seed, int floor) {
  final roll = math.Random(seed * 7919 + floor * 104729).nextDouble();
  final band = floor <= 10
      ? 0
      : floor <= 20
      ? 1
      : 2;
  final fall = const [0.5, 0.75, 1.0][band];
  final WeatherKind kind;
  switch (band) {
    case 0:
      kind = roll < 0.4
          ? WeatherKind.rain
          : roll < 0.7
          ? WeatherKind.fog
          : WeatherKind.clear;
    case 1:
      kind = roll < 0.35
          ? WeatherKind.dust
          : roll < 0.7
          ? WeatherKind.ash
          : WeatherKind.fog;
    default:
      kind = roll < 0.6
          ? WeatherKind.snow
          : roll < 0.85
          ? WeatherKind.ash
          : WeatherKind.clear;
  }
  final storm = kind == WeatherKind.rain && band < 2 && floor % 5 == 0;
  if (band == 1 && floor % 5 == 0) return (WeatherKind.dust, true, 1.0);
  return (kind, storm, storm ? 1.0 : fall);
}

void main() {
  final data = towerDataFromAssets();
  tearDown(() => towerWeatherOverride = null);

  TowerRun start({int seed = 7, int rules = 13, String calling = 'mage'}) =>
      towerStart(
        seed: seed,
        raceId: 'human',
        professionId: calling,
        rules: rules,
        data: data,
      );

  test('rules 13 built (14 live since the late walls); the switch is on, saved per climb', () {
    expect(towerRulesLive, 33);
    expect(towerRulesMax, 33);
    expect(towerWeatherRules, 13);
    towerWeatherOverride = null;
    expect(towerWeatherOn, isTrue);
    expect(start(rules: towerRulesLive).weather, isTrue);
    // A climb saved before the flip (no flag) reads it off, and keeps it off.
    final old = TowerRun.fromJson(
      start(rules: towerRulesLive).toJson()..remove('weather'),
    );
    expect(old.weather, isFalse);
    expect(TowerRun.fromJson(old.toJson()).weather, isFalse);
    // The retune and the certain storms (docs/proposals/tower-weather.md).
    expect(towerWeatherFoeScale, {'snow': 0.98});
    expect(towerCertainStorms, {'thunderstorm', 'sandstorm'});
  });

  test('the sky table is the one the Tower showed, byte for byte', () {
    var checked = 0;
    final seeds = [
      for (var s = 0; s <= 3000; s++) s,
      -1,
      -977,
      1 << 20,
      0x7fffffff,
      1765432109,
    ];
    for (final seed in seeds) {
      for (var floor = 1; floor <= towerTop; floor++) {
        final (kind, storm, fall) = _skyBefore(seed, floor);
        // The floor-by-floor sky of rules 13 to 17 (rules 18 deals it in
        // spells, tower_rules18_test.dart).
        final sky = towerSkyFor(seed, floor, rules: 17);
        expect(
          (sky.kind, sky.storm, sky.fall),
          (kind, storm, fall),
          reason: 'seed $seed floor $floor',
        );
        // UX's look reads the same table.
        final look = towerSkyOf(seed, floor, rules: 17);
        expect((look.kind, look.storm, look.fall), (kind, storm, fall));
        checked++;
      }
    }
    expect(checked, seeds.length * towerTop);
  });

  test('switch off: a climb on rules 13 plays no weather, as rules 12', () {
    towerWeatherOverride = false;
    final run = start();
    expect(run.rules, 13);
    expect(run.weather, isFalse);
    final floor = towerFloorOf(run, data);
    expect(towerFightWeatherOf(run, floor), isNull);
    expect(towerFloorWeatherOf(run, data), isNull);
    final modifiers = floor.modifiersFor(
      run.professionId,
      weather: towerFightWeatherOf(run, floor),
    );
    expect(modifiers.sky, isNull);
    expect(modifiers.forcedAnomaly, isNull);
    expect(modifiers.difficultyMultiplier, floor.extraFor(run.professionId));
    // Whole climbs: rules 13 with the switch off is rules 12 (the doors
    // as live), floor for floor (only the rules number differs in the save).
    for (var seed = 1; seed <= 6; seed++) {
      Map<String, dynamic> climb(int rules) {
        final json = playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          heat: seed % 2 * 3,
          rules: rules,
        ).toJson();
        return jsonDecode(jsonEncode(json..remove('rules')))
            as Map<String, dynamic>;
      }

      expect(climb(13), climb(12), reason: 'seed $seed');
    }
    // An older rules never plays it, whatever the switch.
    towerWeatherOverride = true;
    expect(start(rules: 12).weather, isFalse);
    expect(start(rules: 11).weather, isFalse);
  });

  test('switch on: the floor\'s sky and anomaly reach the fight', () {
    towerWeatherOverride = true;
    var storms = 0, anomalies = 0, clearQuiet = 0;
    for (var seed = 1; seed <= 200; seed++) {
      final base = start(seed: seed);
      expect(base.weather, isTrue);
      for (final at in [4, 5, 10, 12, 15, 20, 25]) {
        final run = base.copyWith(floor: at, status: TowerStatus.climbing);
        final floor = towerFloorOf(run, data);
        final weather = towerFightWeatherOf(run, floor)!;
        final sky = towerSkyFor(seed, at, rules: run.rules);
        expect(weather.sky.kind, sky.kind);
        expect(towerFloorWeatherOf(run, data)!.sky.kind, sky.kind);
        final modifiers = floor.modifiersFor(
          run.professionId,
          weather: weather,
        );
        expect(modifiers.tower, isTrue);
        expect(modifiers.sky, sky.kind);
        expect(modifiers.forcedAnomaly, same(weather.anomaly));
        // The retune: the Crown's snow eases the foes a little.
        expect(
          weather.foeScale,
          sky.kind == WeatherKind.snow && !sky.storm ? 0.98 : 1.0,
        );
        expect(
          modifiers.difficultyMultiplier,
          closeTo(floor.extraFor(run.professionId) * weather.foeScale, 1e-12),
        );
        // The same floor meets the same anomaly on every read.
        final again = towerFightWeatherOf(run, floor)!.anomaly;
        expect(again?.anomaly.id, weather.anomaly?.anomaly.id);
        expect(again?.side, weather.anomaly?.side);
        expect(again?.onset, weather.anomaly?.onset);
        if (sky.storm) {
          storms++;
          expect(weather.stormCertain, isTrue);
          expect(
            weather.anomaly!.anomaly.id,
            sky.sandstorm ? 'sandstorm' : 'thunderstorm',
          );
        } else if (sky.kind == WeatherKind.clear) {
          clearQuiet++;
          expect(weather.anomaly, isNull);
        } else if (weather.anomaly != null) {
          anomalies++;
          expect(weather.stormCertain, isFalse);
          // An anomaly the floor's ground and sky let in.
          expect(
            weather.anomaly!.anomaly.weightUnder(
              towerWeatherStageOf(sky.kind)!,
              sky.kind,
            ),
            greaterThan(0),
          );
        }
      }
    }
    expect(storms, greaterThan(400)); // 15 and 20 always, 5 and 10 on rain
    expect(anomalies, greaterThan(100));
    expect(clearQuiet, greaterThan(10));
    // An ambush floor (the foes first) meets no anomaly, the sky all the
    // same.
    for (var seed = 1; seed <= 50; seed++) {
      final weather = towerFightWeatherFor(seed, 2, ambush: true);
      expect(weather.anomaly, isNull);
      expect(weather.sky.kind, towerSkyFor(seed, 2).kind);
    }
  });

  test('switch on: the bot\'s climbs play it', () {
    var differ = 0;
    for (var seed = 1; seed <= 10; seed++) {
      TowerRun climb(bool on) {
        towerWeatherOverride = on;
        return playTowerRun(
          seed: seed,
          data: data,
          progress: towerAllUnlocked,
          rules: 13,
        );
      }

      final off = climb(false), on = climb(true);
      expect(on.weather, isTrue);
      expect(off.weather, isFalse);
      if (jsonEncode(on.toJson()..remove('weather')) !=
          jsonEncode(off.toJson())) {
        differ++;
      }
    }
    expect(differ, greaterThan(5));
  });

  test('the switch is saved with the climb, and an old save reads off', () {
    towerWeatherOverride = true;
    final on = start();
    final json = jsonDecode(jsonEncode(on.toJson())) as Map<String, dynamic>;
    expect(json['weather'], isTrue);
    final back = TowerRun.fromJson(json);
    expect(back.weather, isTrue);
    expect(back.rules, 13);
    // Turned off after it began: the climb keeps it.
    towerWeatherOverride = false;
    final kept = TowerRun.fromJson(json);
    final floor = towerFloorOf(kept, data);
    expect(towerFightWeatherOf(kept, floor), isNotNull);
    // A climb begun with it off saves nothing of it.
    final off = start();
    expect(off.toJson().containsKey('weather'), isFalse);
    expect(TowerRun.fromJson(off.toJson()).weather, isFalse);
    // A save from before rules 13 (no 'weather'): off.
    final old = jsonDecode(
      jsonEncode(start(rules: 11).toJson()),
    ) as Map<String, dynamic>;
    expect(old.containsKey('weather'), isFalse);
    final read = TowerRun.fromJson(old);
    expect(read.weather, isFalse);
    expect(towerFightWeatherOf(read, towerFloorOf(read, data)), isNull);
    // Even a rules-13 save someone marked on is read by its rules.
    final odd = TowerRun.fromJson({...old, 'weather': true});
    expect(towerFightWeatherOf(odd, towerFloorOf(odd, data)), isNull);
  });

  testWidgets('the app\'s Tower fight takes the floor\'s sky', (tester) async {
    mockTts();
    SharedPreferences.setMockInitialValues({'app_language': 'en'});
    usePhone(tester, const Size(600, 1600));
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          fightRandomProvider.overrideWithValue(() => math.Random(7)),
        ],
        child: const MyApp(),
      ),
    );
    await settleRounds(tester, rounds: 8, realMs: 30);
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    await tester.runAsync(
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
    final thug =
        jsonDecode(
              File('assets/gamedata/enemies.json').readAsStringSync(),
            )['slum_thug']
            as Map<String, dynamic>;
    final navigator = tester.state<NavigatorState>(
      find.byType(Navigator).first,
    );
    // The fight page names its sky in its corner mark (simple_sky_tag, UX-3's
    // page for 2.10.522): the weather's own word, "Rain". The stage is the
    // plate behind it, not written. Null when no sky is named.
    Future<String?> sky(WeatherKind? kind) async {
      navigator.push(
        MaterialPageRoute<bool>(
          builder: (_) => FightScreen(
            enemyId: 'slum_thug',
            enemy: thug,
            modifiers: EncounterModifiers(
              tower: true,
              sky: kind,
              forcedStage: FightStage.hall,
              forcedGoal: FightGoal.slay,
            ),
          ),
        ),
      );
      await settleRounds(tester, rounds: 8, realMs: 30);
      // The page before the fight, while there is one.
      final enter = find.byKey(const Key('fight_enter_battle'));
      if (enter.evaluate().isNotEmpty) {
        await tester.ensureVisible(enter);
        await tester.tap(enter);
        await settleRounds(tester, rounds: 8, realMs: 30);
      }
      final tag = find.byKey(const Key('simple_sky_tag'));
      final words = tag.evaluate().isEmpty
          ? null
          : [
              for (final t in tester.widgetList<Text>(
                find.descendant(of: tag.first, matching: find.byType(Text)),
              ))
                t.data ?? '',
            ].join(' ');
      navigator.pop();
      await settleRounds(tester, rounds: 4, realMs: 30);
      return words;
    }

    // Rules 13: the floor's sky is the fight's, named on its page.
    expect(await sky(WeatherKind.rain), contains('Rain'));
    expect(await sky(WeatherKind.ash), contains('Ash'));
    // Before rules 13 (no sky handed): none, as ever.
    expect(await sky(null), isNull);
    expect(tester.takeException(), isNull);
  });
}
