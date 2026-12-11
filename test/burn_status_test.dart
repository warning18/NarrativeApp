import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/status_effect.dart';

void main() {
  tearDown(() => burnOverride = null);

  test('Burn is off until the sweep is read', () {
    expect(burnLive, isFalse);
    expect(burnAfterHit(const [], 'Fire', 40), isEmpty);
  });

  test('a Fire hit sets 2 turns at 15% of the hit, at least 1', () {
    burnOverride = true;
    final burnt = burnAfterHit(const [], 'Fire', 40);
    expect(burnDamageFor(burnt), 6);
    expect(burnTurnsLeft(burnt), 2);
    expect(burnDamageFor(burnAfterHit(const [], 'Fire', 2)), 1);
    expect(burnAfterHit(const [], 'Fire', 0), isEmpty);
    expect(statusEffectTypeFromString('Burn'), StatusEffectType.burn);
  });

  test('another Fire hit keeps the bigger burn and starts the turns again', () {
    burnOverride = true;
    var effects = burnAfterHit(const [], 'Fire', 100); // 15 a turn
    effects = tickStatusEffects(effects);
    expect(burnTurnsLeft(effects), 1);
    effects = burnAfterHit(effects, 'Fire', 10); // a small hit: 2
    expect(burnDamageFor(effects), 15);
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
}
