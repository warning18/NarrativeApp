// Rules 29's weather and told conditions: one sky per five floors, one good and one bad thing each,
// the battlefield condition known before the fight. Climbs on older rules
// and the Descent keep theirs.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/battlefield_condition.dart';
import 'package:narrative_data_app/combat/heal_rules.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_condition.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show towerDescentRules;
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_sky_news.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/data/tower/tower_weather.dart';
import 'package:narrative_data_app/data/weather_effects.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_fight_launcher.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();
  TowerRun start({int seed = 1, int rules = towerStretchWeatherRules}) =>
      towerStart(
        seed: seed,
        data: data,
        raceId: 'human',
        professionId: 'warrior',
        rules: rules,
      );
  TowerRun at(TowerRun run, int floor) =>
      run.copyWith(floor: floor, status: TowerStatus.climbing);

  test(
    'live and the newest; a climb begun before and the Descent keep theirs',
    () {
      // Rules 30 (the Descent's correction) is live and the newest: rules 29
      // holds for every climb from it (tower_rules30_test.dart).
      expect(towerRulesLive, greaterThanOrEqualTo(towerStretchWeatherRules));
      expect(towerRulesMax, greaterThanOrEqualTo(towerStretchWeatherRules));
      expect(towerConditionTold(start(rules: towerRulesLive)), isTrue);
      expect(towerSkiesAhead(start(rules: towerRulesLive)), isNotEmpty);
      expect(towerDescentRules, lessThan(towerStretchWeatherRules));
      // A climb begun on rules 28, saved and loaded, draws the sky it drew.
      for (var floor = 1; floor <= towerTop; floor++) {
        expect(
          towerSkyFor(7, floor, rules: 28).kind,
          towerSpellSkyFor(7, floor).kind,
        );
      }
      final run = TowerRun.fromJson(start(rules: 28).toJson());
      expect(run.rules, 28);
      expect(towerConditionTold(run), isFalse);
      expect(towerSkiesAhead(run), isEmpty);
      for (var floor = 1; floor <= towerTop; floor++) {
        final on = at(run, floor);
        expect(towerConditionOf(on, towerFloorOf(on, data)), isNull);
        expect(
          towerFightWeatherOf(on, towerFloorOf(on, data))!.effects.pair,
          isNull,
        );
      }
    },
  );

  test('a sky holds five floors, changes after a guardian, half clear', () {
    var clear = 0;
    const seeds = 2000;
    for (var seed = 1; seed <= seeds; seed++) {
      WeatherKind? last;
      for (var stretch = 0; stretch < 6; stretch++) {
        final kinds = {
          for (var i = 1; i <= towerSkyStretch; i++)
            towerSkyFor(
              seed,
              stretch * towerSkyStretch + i,
              rules: towerStretchWeatherRules,
            ).kind,
        };
        expect(kinds, hasLength(1));
        final kind = kinds.single;
        if (kind == WeatherKind.clear) {
          clear++;
        } else {
          expect(kind, isNot(last), reason: 'never twice running');
          expect(towerSpellPalettes[stretch ~/ 2].keys, contains(kind));
        }
        last = kind;
      }
    }
    expect(clear / (seeds * 6), closeTo(towerStretchClear, 0.02));
  });

  test('each weather gives one thing and takes one, told with its numbers', () {
    for (final kind in {
      WeatherKind.clear,
      for (final palette in towerSpellPalettes) ...palette.keys,
    }) {
      final sky = WeatherEffects.towerPair(kind);
      if (kind == WeatherKind.clear) {
        expect(sky.effectKey, isNull);
        expect((sky.healFactor, sky.strike(40), sky.foeBlow(40)), (1, 40, 40));
        continue;
      }
      final pair = sky.pair!;
      final touched = [
        pair.heal,
        pair.strikes,
        pair.foes,
        pair.fire,
      ].where((f) => f != 1).length;
      expect(touched + (pair.hides ? 1 : 0), 2, reason: '$kind');
      expect(pair.good.$1, isNot(pair.bad.$1));
      for (final lang in [AppLanguage.en, AppLanguage.fr]) {
        final said = sky.fill(trFor(lang, sky.effectKey!));
        expect(said, isNot(contains('{')));
        expect(said, contains('${pair.good.$2.abs()}'));
      }
    }
    expect(WeatherEffects.towerPair(WeatherKind.rain).damage(100, 'Fire'), 70);
    expect(WeatherEffects.towerPair(WeatherKind.rain).damage(100, 'Ice'), 100);
    expect(WeatherEffects.towerPair(WeatherKind.dust).strike(20), 22);
    expect(WeatherEffects.towerPair(WeatherKind.snow).strike(1), 1);
    expect(WeatherEffects.towerPair(WeatherKind.fog).foeBlow(40), 38);
    // The potion too, before a shrine.
    expect(
      healDealt(
        source: HealSource.potion,
        raw: 20,
        sky: WeatherEffects.towerPair(WeatherKind.ash).healFactor,
        shrine: true,
      ),
      24,
    );
    // Snow no longer eases the foes besides.
    expect(
      const TowerFightWeather(
        sky: TowerSky(WeatherKind.snow),
        pairs: true,
      ).foeScale,
      1,
    );
  });

  test('the condition is known before the fight, a quarter of them', () {
    final seen = <BattlefieldCondition, int>{};
    var fights = 0;
    for (var seed = 1; seed <= 400; seed++) {
      final base = start(seed: seed);
      for (var f = 1; f <= towerTop; f++) {
        final run = at(base, f);
        final floor = towerFloorOf(run, data);
        final condition = towerConditionOf(run, floor);
        expect(towerConditionOf(run, floor), condition);
        final modifiers = floor.modifiersFor(
          run.professionId,
          condition: condition,
          conditionTold: towerConditionTold(run),
        );
        expect(modifiers.forcedCondition, condition);
        expect(modifiers.conditionTold, isTrue);
        if (floor.ambush) {
          expect(condition, BattlefieldCondition.ambush);
          continue;
        }
        if (floor.calm) expect(condition, isNull);
        if (modifiers.noAmbush) {
          expect(condition, isNot(BattlefieldCondition.ambush));
        }
        final told = towerFloorEffectsOf(
          run,
          data,
        ).where((e) => e.kind == TowerFloorEffectKind.condition);
        expect(told.map((e) => e.nameKey), [
          if (condition != null) conditionLabelKey(condition),
        ]);
        fights++;
        if (condition != null) seen[condition] = (seen[condition] ?? 0) + 1;
      }
    }
    expect(seen.values.fold(0, (a, b) => a + b) / fights, closeTo(0.25, 0.02));
    expect(
      seen.keys,
      containsAll([
        BattlefieldCondition.ambush,
        BattlefieldCondition.dark,
        BattlefieldCondition.highGround,
        BattlefieldCondition.shrine,
      ]),
    );
  });

  test('a floor fought again after a fall draws its condition anew', () {
    var other = 0;
    for (var seed = 1; seed <= 100; seed++) {
      final first = at(start(seed: seed), 7);
      final again = first.copyWith(crest: 9, setbacks: 1);
      expect(towerFightDrawOf(again), 7 + towerRevisitSalt);
      expect(towerBotFightDraw(again), towerFightDrawOf(again));
      if (towerConditionOf(first, towerFloorOf(first, data)) !=
          towerConditionOf(again, towerFloorOf(again, data))) {
        other++;
      }
    }
    expect(other, greaterThan(20));
  });

  test('the skies ahead: this one, until which floor, and the next', () {
    for (var seed = 1; seed <= 200; seed++) {
      final run = at(start(seed: seed), 7);
      final spans = towerSkiesAhead(run);
      expect(spans.first.from, 7);
      expect(spans.last.until, towerTop);
      for (var i = 0; i < spans.length; i++) {
        final span = spans[i];
        expect(span.until % towerSkyStretch, 0);
        if (i > 0) expect(span.from, spans[i - 1].until + 1);
        expect(span.pair == null, span.kind == WeatherKind.clear);
        for (var f = span.from; f <= span.until; f++) {
          final sky = towerSkyFor(seed, f, rules: run.rules);
          expect(sky.kind, span.kind);
        }
      }
    }
    // The Stranger's charm: clear until its floor.
    final charmed = at(start(seed: 3), 7).copyWith(skyClearUntil: 9);
    expect(towerSkiesAhead(charmed).first.kind, WeatherKind.clear);
    expect(towerSkiesAhead(charmed).first.until, greaterThanOrEqualTo(9));
  });

  test('the storm foretold is the one the fight plays, on every floor', () {
    // The fight as the app opens it.
    final records = {
      for (final e in data.enemies.entries)
        e.key: (e.value as Map).cast<String, dynamic>(),
    };
    final met = <String, Set<int>>{};
    for (var seed = 1; seed <= 300; seed++) {
      for (final charm in [0, 5, 12]) {
        final run = at(start(seed: seed), 1).copyWith(skyClearUntil: charm);
        // Told from the first floor, and told again on the floor itself.
        for (var f = 1; f <= towerTop; f++) {
          final here = at(run, f);
          final floor = towerFloorOf(here, data);
          final plan = towerFightScreen(
            here,
            floor,
            records,
          ).modifiers.forcedAnomaly;
          final certain = towerFightWeatherOf(here, floor)!.stormCertain;
          for (final spans in [towerSkiesAhead(run), towerSkiesAhead(here)]) {
            final span = spans.firstWhere((s) => s.from <= f && f <= s.until);
            final storm = span.storm?.floor == f ? span.storm : null;
            expect(storm != null, certain, reason: 'seed $seed floor $f');
            if (storm == null) continue;
            expect(storm.id, plan!.anomaly.id);
            expect(storm.onset, plan.onset);
            expect(storm.last, plan.last);
            expect(storm.percent, plan.anomaly.tick!.percent);
            expect((storm.onset, storm.last), (2, 4));
            expect(f, span.until, reason: 'the guardian closes the stretch');
            (met[storm.id] ??= {}).add(f);
          }
        }
      }
    }
    expect(met, {
      'thunderstorm': {5, 10},
      'sandstorm': {15, 20},
    });
  });

  test('whole climbs play on rules 29 and load again', () {
    for (var seed = 1; seed <= 4; seed++) {
      final run = playTowerRun(
        seed: seed,
        data: data,
        rules: towerStretchWeatherRules,
      );
      expect(run.rules, towerStretchWeatherRules);
      expect(TowerRun.fromJson(run.toJson()).rules, run.rules);
    }
    expect(towerBotConditions, isTrue);
  });
}
