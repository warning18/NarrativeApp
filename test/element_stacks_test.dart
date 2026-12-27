import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/element_stacks.dart';
import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/weather_effects.dart';

void main() {
  tearDown(() {
    chillOverride = null;
    shockOverride = null;
    foeCritOverride = null;
  });

  List<StatusEffect> ice(
    List<StatusEffect> e, {
    int power = 1,
    bool resists = false,
    WeatherEffects? sky,
  }) =>
      stackAfterHit(
        e,
        'Ice',
        landed: 5,
        power: power,
        resists: resists,
        sky: sky,
      ).effects;

  test('all off: no hit stacks, no foe crits', () {
    // Chill and Shock live since v2.10.326; foe crits off (the user's
    // "remove enemy crit for now").
    expect([chillLive, shockLive, foeCritLive], [true, true, false]);
    chillOverride = false;
    shockOverride = false;
    expect(stackAfterHit(const [], 'Ice', landed: 5).events, isEmpty);
    expect(stackAfterHit(const [], 'Electricity', landed: 5).events, isEmpty);
    var asked = false;
    expect(
      foeCritBlow(10, () {
        asked = true;
        return 0;
      }).crit,
      isFalse,
    );
    expect(asked, isFalse, reason: 'no die drawn while off');
  });

  test('Chill: each Ice hit stacks, cuts hits 10 % each, freezes at 3', () {
    chillOverride = true;
    var e = ice(const []);
    expect(stacksOf(e, StatusEffectType.chill), 1);
    expect(applyWeaken(100, e), 90);
    e = ice(e);
    expect(applyWeaken(100, e), 80);
    e = ice(e);
    expect(isFrozen(e), isTrue);
    expect(isStunned(e), isTrue, reason: 'Frozen loses the turn');
    expect(stacksOf(e, StatusEffectType.chill), 0);
    // A skill of 2 (Rime Lance): 2 then frozen.
    expect(stacksOf(ice(const [], power: 2), StatusEffectType.chill), 2);
    // Under snow, 2 freezes.
    expect(
      isFrozen(
        ice(
          ice(const [], sky: WeatherEffects.of(WeatherKind.snow)),
          sky: WeatherEffects.of(WeatherKind.snow),
        ),
      ),
      isTrue,
    );
  });

  test('a boss resists the freeze: it stays at the cap', () {
    chillOverride = true;
    var e = const <StatusEffect>[];
    for (var i = 0; i < 5; i++) {
      e = ice(e, resists: true);
    }
    expect(isFrozen(e), isFalse);
    expect(stacksOf(e, StatusEffectType.chill), 3);
    expect(applyWeaken(100, e), 70);
  });

  test('a physical hit shatters the ice: a sure critical, the freeze ends', () {
    chillOverride = true;
    final frozen = ice(ice(ice(const [])));
    final out = stackAfterHit(frozen, 'None', landed: 20);
    expect(out.crit, isTrue);
    expect(out.bonus, 10);
    expect(isFrozen(out.effects), isFalse);
    expect(out.events.single.kind, StackEventKind.shattered);
    // An elemental hit does not shatter.
    expect(stackAfterHit(frozen, 'Earth', landed: 20).bonus, 0);
    // Fire melts the chill and the freeze.
    final melted = stackAfterHit(ice(const []), 'Fire', landed: 5);
    expect(stacksOf(melted.effects, StatusEffectType.chill), 0);
    expect(melted.events.single.kind, StackEventKind.melted);
  });

  test('a Shock stun carries its source, either way, through its tick', () {
    shockOverride = true;
    var e = const <StatusEffect>[];
    for (var i = 0; i < 3; i++) {
      e = stackAfterHit(e, 'Electricity', landed: 5).effects;
    }
    final stun = e.singleWhere((s) => s.type == StatusEffectType.stun);
    expect(stun.source, statusSourceElectricity);
    expect(isShockStunned(e), isTrue);
    expect(stun.tick().source, statusSourceElectricity);
    // The same rule on a hero (stackAfterHit doesn't know the side): the
    // stun is the same, one turn, nothing else changed.
    expect(stun.remainingTurns, 1);
    expect(isStunned(e), isTrue);
  });

  test('Charge: shocked at 3 (2 under rain); a boss takes 20 % instead', () {
    shockOverride = true;
    List<StatusEffect> bolt(List<StatusEffect> e, {WeatherEffects? sky}) =>
        stackAfterHit(e, 'Electricity', landed: 5, sky: sky).effects;
    var e = bolt(bolt(const []));
    expect(stacksOf(e, StatusEffectType.shock), 2);
    expect(isStunned(e), isFalse);
    e = bolt(e);
    expect(isStunned(e), isTrue);
    expect(stacksOf(e, StatusEffectType.shock), 0);
    final rain = WeatherEffects.of(WeatherKind.rain);
    expect(isStunned(bolt(bolt(const [], sky: rain), sky: rain)), isTrue);
    final boss = stackAfterHit(
      [
        const StatusEffect(
          type: StatusEffectType.shock,
          remainingTurns: 99,
          magnitude: 2,
        ),
      ],
      'Electricity',
      landed: 5,
      resists: true,
      strikerBase: 30,
    );
    expect(isStunned(boss.effects), isFalse);
    expect(boss.bonus, 6);
  });

  test('the stacks fall by one a turn', () {
    chillOverride = true;
    shockOverride = true;
    var e = ice(ice(const []));
    e = stackAfterHit(e, 'Electricity', landed: 5).effects;
    e = decayStacks(e);
    expect(stacksOf(e, StatusEffectType.chill), 1);
    expect(stacksOf(e, StatusEffectType.shock), 0);
  });

  test('storms: a snow storm may freeze at once, a rain storm may crit', () {
    chillOverride = true;
    shockOverride = true;
    final snowstorm = WeatherEffects.of(WeatherKind.snow, storm: true);
    expect(snowstorm.storm, isTrue);
    final instant = stackAfterHit(
      const [],
      'Ice',
      landed: 5,
      sky: snowstorm,
      roll: () => 0,
    );
    expect(isFrozen(instant.effects), isTrue);
    final calm = stackAfterHit(
      const [],
      'Ice',
      landed: 5,
      sky: snowstorm,
      roll: () => 0.5,
    );
    expect(isFrozen(calm.effects), isFalse);
    final rainstorm = WeatherEffects.of(WeatherKind.rain, storm: true);
    final crit = stackAfterHit(
      const [],
      'Electricity',
      landed: 10,
      sky: rainstorm,
      roll: () => 0,
    );
    expect([crit.crit, crit.bonus], [true, 5]);
  });

  test('a foe strikes critical 5 % of the time, ×1.5', () {
    foeCritOverride = true;
    expect(foeCritBlow(10, () => 0.01), (damage: 15, crit: true));
    expect(foeCritBlow(10, () => 0.5), (damage: 10, crit: false));
  });
}
