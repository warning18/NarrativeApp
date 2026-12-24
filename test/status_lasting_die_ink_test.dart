// Two helpers for the screens: a lasting status prints no count of turns
// (isLastingStatus, #1850), and a die's Ink face for a caster's card
// (towerDieHasInk, #1861).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/status_effect.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';

void main() {
  test('a lasting status is told from one that runs out', () {
    expect(
        isLastingStatus(const StatusEffect(
            type: StatusEffectType.chill,
            remainingTurns: statusLastingTurns,
            magnitude: 2)),
        isTrue);
    // Ticked a few times, still lasting.
    var e = const StatusEffect(
        type: StatusEffectType.chill, remainingTurns: statusLastingTurns);
    for (var i = 0; i < 5; i++) {
      e = e.tick();
    }
    expect(isLastingStatus(e), isTrue);
    expect(
        isLastingStatus(const StatusEffect(
            type: StatusEffectType.poison, remainingTurns: 3, magnitude: 2)),
        isFalse);
  });

  test('four of the six clan dice have no Ink face', () {
    final dice =
        jsonDecode(File('assets/gamedata/dice.json').readAsStringSync())
            as Map<String, dynamic>;
    final clan = {
      for (final MapEntry(:key, :value) in dice.entries)
        if (value is Map && (value['clan'] ?? '').toString().isNotEmpty)
          key: towerDieHasInk(key, dice),
    };
    expect(clan.length, 6);
    expect(
        [
          for (final e in clan.entries)
            if (!e.value) e.key
        ]..sort(),
        ['cinder_die', 'lantern_die', 'ossuary_die', 'tally_die']);
    expect(towerDieHasInk('no_such_die', dice), isFalse);
  });
}
