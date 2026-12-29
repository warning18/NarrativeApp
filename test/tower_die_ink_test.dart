// A die's Ink face, for a caster's card (towerDieHasInk, #1861): the
// screens can tell a Drawer that a die leaves its spells dry.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';

void main() {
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
