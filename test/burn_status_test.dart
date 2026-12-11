import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/weather_effects.dart';

void main() {
  tearDown(() {
    burnOverride = null;
    burnSkyOverride = null;
  });

  test('Burn is off until the sweep is read', () {
    expect(burnLive, isFalse);
    expect(burnAfterHit(const [], 'Fire', 40), isEmpty);
  });

  test('a Fire hit sets 2 turns at 5% of the hit, at least 1', () {
    burnOverride = true;
    final burnt = burnAfterHit(const [], 'Fire', 40);
    expect(burnDamageFor(burnt), 2);
    expect(burnTurnsLeft(burnt), 2);
    expect(burnDamageFor(burnAfterHit(const [], 'Fire', 2)), 1);
    expect(burnAfterHit(const [], 'Fire', 0), isEmpty);
    expect(statusEffectTypeFromString('Burn'), StatusEffectType.burn);
  });

  test('another Fire hit keeps the bigger burn and starts the turns again', () {
    burnOverride = true;
    var effects = burnAfterHit(const [], 'Fire', 200); // 10 a turn
    effects = tickStatusEffects(effects);
    expect(burnTurnsLeft(effects), 1);
    effects = burnAfterHit(effects, 'Fire', 40); // a small hit: 2
    expect(burnDamageFor(effects), 10);
    expect(burnTurnsLeft(effects), 2);
    expect(effects.where((e) => e.type == StatusEffectType.burn), hasLength(1));
  });

  test('Water and Ice put it out; other elements leave it and the poison', () {
    burnOverride = true;
    final start = [
      const StatusEffect(
          type: StatusEffectType.poison, remainingTurns: 3, magnitude: 1),
      ...burnAfterHit(const [], 'Fire', 40),
    ];
    for (final element in ['Water', 'Ice']) {
      final out = burnAfterHit(start, element, 5);
      expect(burnDamageFor(out), 0, reason: element);
      expect(poisonDamageFor(out), 1);
    }
    expect(burnAfterHit(start, 'Earth', 5), same(start));
  });

  test('it burns out after its turns', () {
    burnOverride = true;
    var effects = burnAfterHit(const [], 'Fire', 40);
    effects = tickStatusEffects(tickStatusEffects(effects));
    expect(burnDamageFor(effects), 0);
  });

  test('the next tick: rain dampens a Burn once its switch is on', () {
    burnOverride = true;
    final effects = burnAfterHit(const [], 'Fire', 80); // 4 a turn
    final rain = WeatherEffects.of(WeatherKind.rain);
    final off = nextTickFor(effects, StatusEffectType.burn, sky: rain);
    expect([off.base, off.amount, off.turnsLeft, off.reasons], [4, 4, 2, []]);
    burnSkyOverride = true;
    final wet = nextTickFor(effects, StatusEffectType.burn, sky: rain);
    expect([
      wet.base,
      wet.amount,
      wet.reasons
    ], [
      4,
      3,
      ['weather_rain']
    ]);
    final dry = nextTickFor(effects, StatusEffectType.burn,
        sky: WeatherEffects.of(WeatherKind.ash));
    expect(dry.amount, 5);
    expect(nextTickFor(const [], StatusEffectType.burn, sky: rain).amount, 0);
    // Poison never reads the sky.
    const poison = [
      StatusEffect(
          type: StatusEffectType.poison, remainingTurns: 3, magnitude: 4),
    ];
    expect(nextTickFor(poison, StatusEffectType.poison, sky: rain).amount, 4);
  });

  test('the sky tags a hit: rain feeds Electricity and dampens Fire', () {
    final rain = WeatherEffects.of(WeatherKind.rain);
    expect(rain.modFor('Electricity'), WeatherMod.boosted);
    expect(rain.modFor('Fire'), WeatherMod.reduced);
    expect(rain.modFor('Earth'), WeatherMod.none);
    expect(WeatherEffects.of(null).modFor('Fire'), WeatherMod.none);
  });
}
