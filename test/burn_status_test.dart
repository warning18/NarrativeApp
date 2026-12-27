import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/combat_engine.dart';
import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/data/weather_effects.dart';

void main() {
  late Map<String, dynamic> skills;
  setUpAll(() {
    skills = jsonDecode(
      File('assets/gamedata/skills.json').readAsStringSync(),
    ) as Map<String, dynamic>;
  });
  tearDown(() {
    burnOverride = null;
    burnSkyOverride = null;
    burnTradesOverride = null;
    burnFoesOverride = null;
  });

  Map<String, dynamic> skill(String id, [int tier = 0]) =>
      applySkillTier(skills[id] as Map<String, dynamic>, tier);

  StatusEffect? fire(
    String id, {
    int tier = 0,
    int base = 10,
    int dealt = 10,
  }) =>
      burnForStrike(
        faceType: 'Skill',
        element: 'Fire',
        skill: skill(id, tier),
        baseDamage: base,
        dealt: dealt,
      );

  test('Burn is live (v2.10.326); switched off, nothing burns', () {
    expect(burnLive, isTrue);
    expect(burnSkyLive, isTrue);
    burnOverride = false;
    expect(fire('fireball'), isNull);
    // Off, the trading skills keep their full hit.
    expect(skill('mage_emberwife_coal')['damageMultiplier'], 1.5);
  });

  test(
    'the more a skill hits, the less it burns (10 × (2 − m) %, 2 turns)',
    () {
      burnOverride = true;
      // Base 25: Forgeheart (m 1.0, +1) 10 % of 26 = 3; Fireball (m 1.5, +1)
      // 5 % = 1; Meteor (m 1.8, +4) the floor, 2 % of 29 = 1.
      expect(fire('dwarf_forgeheart', base: 25)!.magnitude, 3);
      expect(fire('fireball', base: 25)!.magnitude, 1);
      expect(fire('mage_meteor', base: 25)!.magnitude, 1);
      expect(fire('fireball')!.remainingTurns, burnTurns);
      // A level adds a quarter, as to its damageMod.
      expect(fire('dwarf_forgeheart', base: 25, tier: 2)!.magnitude, 4);
      // A Fire heal (no strike) never burns; nothing dealt, no burn.
      expect(fire('cauterize_wound'), isNull);
      expect(fire('fireball', dealt: 0), isNull);
      expect(statusEffectTypeFromString('Burn'), StatusEffectType.burn);
    },
  );

  test('a plain Fire face or a spell burns 5 % of the base', () {
    burnOverride = true;
    for (final type in ['Attack', 'Spell']) {
      final b = burnForStrike(
        faceType: type,
        element: 'Fire',
        baseDamage: 40,
        dealt: 12,
      )!;
      expect([b.magnitude, b.remainingTurns], [2, 2], reason: type);
    }
    expect(
      burnForStrike(
        faceType: 'Attack',
        element: 'Water',
        baseDamage: 40,
        dealt: 12,
      ),
      isNull,
    );
  });

  test('Ember Coal and Scorched Hymn trade their hit for a big burn', () {
    burnOverride = true;
    for (final id in ['mage_emberwife_coal', 'cleric_scorched_hymn']) {
      expect(skill(id)['damageMultiplier'], 0.0, reason: id);
      expect(skill(id, 2)['damageMultiplier'], 0.0, reason: id);
      // Base 10 + damageMod 2: 60 % a turn for 3 turns, with no hit at all.
      final b = fire(id, dealt: 0)!;
      expect([b.magnitude, b.remainingTurns], [7, 3], reason: id);
    }
    // Pyre Heart, half and half: 1.7 → 1.1, 36 % a turn for 2 turns.
    expect(skill('mage_pyre_heart')['damageMultiplier'], 1.1);
    expect(fire('mage_pyre_heart')!.magnitude, 4);
    // Without the trades, the three hit in full and burn as any other.
    burnTradesOverride = false;
    expect(skill('mage_emberwife_coal')['damageMultiplier'], 1.5);
    expect(fire('mage_emberwife_coal', dealt: 0), isNull);
    expect(fire('mage_emberwife_coal')!.magnitude, 1);
  });

  test('another Fire hit keeps the bigger burn and starts the turns again', () {
    burnOverride = true;
    const big = StatusEffect(
      type: StatusEffectType.burn,
      remainingTurns: 2,
      magnitude: 10,
    );
    const small = StatusEffect(
      type: StatusEffectType.burn,
      remainingTurns: 2,
      magnitude: 2,
    );
    var effects = tickStatusEffects(burnAfterStrike(const [], big));
    expect(burnTurnsLeft(effects), 1);
    effects = burnAfterStrike(effects, small);
    expect(burnDamageFor(effects), 10);
    expect(burnTurnsLeft(effects), 2);
    expect(effects.where((e) => e.type == StatusEffectType.burn), hasLength(1));
  });

  test('Water and Ice put it out; other elements leave it and the poison', () {
    burnOverride = true;
    final start = [
      const StatusEffect(
        type: StatusEffectType.poison,
        remainingTurns: 3,
        magnitude: 1,
      ),
      const StatusEffect(
        type: StatusEffectType.burn,
        remainingTurns: 2,
        magnitude: 4,
      ),
    ];
    for (final element in ['Water', 'Ice']) {
      final out = burnAfterHit(start, element, 5);
      expect(burnDamageFor(out), 0, reason: element);
      expect(poisonDamageFor(out), 1);
    }
    expect(burnAfterHit(start, 'Earth', 5), same(start));
  });

  test('rain dampens a Burn on its tick only, once its switch is on', () {
    burnOverride = true;
    burnSkyOverride = false;
    const effects = [
      StatusEffect(
        type: StatusEffectType.burn,
        remainingTurns: 2,
        magnitude: 4,
      ),
    ];
    final rain = WeatherEffects.of(WeatherKind.rain);
    final off = nextTickFor(effects, StatusEffectType.burn, sky: rain);
    expect([off.base, off.amount, off.turnsLeft, off.reasons], [4, 4, 2, []]);
    burnSkyOverride = true;
    final wet = nextTickFor(effects, StatusEffectType.burn, sky: rain);
    expect(
      [wet.base, wet.amount, wet.reasons],
      [
        4,
        3,
        ['weather_rain'],
      ],
    );
    expect(
      nextTickFor(
        effects,
        StatusEffectType.burn,
        sky: WeatherEffects.of(WeatherKind.ash),
      ).amount,
      5,
    );
    // A legendary fire ignores the sky.
    const legend = [
      StatusEffect(
        type: StatusEffectType.burn,
        remainingTurns: 2,
        magnitude: 4,
        ignoresWeather: true,
      ),
    ];
    expect(nextTickFor(legend, StatusEffectType.burn, sky: rain).amount, 4);
    // Poison never reads the sky.
    const poison = [
      StatusEffect(
        type: StatusEffectType.poison,
        remainingTurns: 3,
        magnitude: 4,
      ),
    ];
    expect(nextTickFor(poison, StatusEffectType.poison, sky: rain).amount, 4);
  });

  test('a rain storm puts the burns out, unless they ignore the weather', () {
    burnOverride = true;
    burnSkyOverride = true;
    const burning = [
      StatusEffect(
        type: StatusEffectType.burn,
        remainingTurns: 2,
        magnitude: 4,
      ),
    ];
    final storm = WeatherEffects.of(WeatherKind.rain, storm: true);
    expect(storm.storm, isTrue);
    expect(WeatherEffects.of(WeatherKind.dust, storm: true).storm, isFalse);
    expect(burnDamageFor(stormDouse(burning, storm)), 0);
    // So the tip promises the one tick that comes, not both (#1826).
    expect(
      nextTickFor(burning, StatusEffectType.burn, sky: storm).doused,
      isTrue,
    );
    expect(
      nextTickFor(burning, StatusEffectType.burn, sky: storm).turnsLeft,
      1,
    );
    expect(
      nextTickFor(
        burning,
        StatusEffectType.burn,
        sky: WeatherEffects.of(WeatherKind.rain),
      ).turnsLeft,
      2,
    );
    expect(
      stormDouse(burning, WeatherEffects.of(WeatherKind.rain)),
      same(burning),
    );
    const legend = [
      StatusEffect(
        type: StatusEffectType.burn,
        remainingTurns: 2,
        magnitude: 4,
        ignoresWeather: true,
      ),
    ];
    expect(stormDouse(legend, storm), same(legend));
    expect(nextTickFor(legend, StatusEffectType.burn, sky: storm).turnsLeft, 2);
    burnSkyOverride = false;
    expect(stormDouse(burning, storm), same(burning));
  });

  test('the sky tags a hit: rain feeds Electricity and dampens Fire', () {
    final rain = WeatherEffects.of(WeatherKind.rain);
    expect(rain.modFor('Electricity'), WeatherMod.boosted);
    expect(rain.modFor('Fire'), WeatherMod.reduced);
    expect(rain.modFor('Earth'), WeatherMod.none);
    expect(WeatherEffects.of(null).modFor('Fire'), WeatherMod.none);
  });

  test('a foe burns the hero as the hero burns a foe (the same rule)', () {
    burnOverride = true;
    // A foe's Fireball: strike base 10 + 1, 5 % a turn, 2 turns.
    final burnt = burnAfterFoeBlow(
      const [],
      skillId: 'fireball',
      element: 'Fire',
      skill: skill('fireball'),
      foeDamage: 30,
      dealt: 20,
    );
    expect([burnDamageFor(burnt), burnTurnsLeft(burnt)], [2, 2]);
    // A plain blow never burns; a Water blow puts the burn out.
    expect(
      burnAfterFoeBlow(
        const [],
        skillId: '',
        element: 'Fire',
        foeDamage: 30,
        dealt: 20,
      ),
      isEmpty,
    );
    expect(
      burnDamageFor(
        burnAfterFoeBlow(
          burnt,
          skillId: 'cleric_tidal_wash',
          element: 'Water',
          foeDamage: 30,
          dealt: 5,
        ),
      ),
      0,
    );
    // A fighter who plays a Water or Ice skill puts out their own burn.
    expect(burnDamageFor(selfDouse(burnt, 'Ice')), 0);
    expect(selfDouse(burnt, 'Earth'), same(burnt));
    // The sweep can turn the foes' side off alone.
    burnFoesOverride = false;
    expect(
      burnAfterFoeBlow(
        const [],
        skillId: 'fireball',
        element: 'Fire',
        skill: skill('fireball'),
        foeDamage: 30,
        dealt: 20,
      ),
      isEmpty,
    );
  });
}
