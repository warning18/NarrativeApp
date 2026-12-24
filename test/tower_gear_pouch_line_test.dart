// The Gear pouch's line says the count it deals (#1830's sibling, the
// players' December report): two for a Drawer, a Kindler or a Tracker,
// three for a Carver or an Inker. Words only: what it deals is unchanged.
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

import 'support/tower_data.dart';

void main() {
  final data = towerDataFromAssets();

  test('the count the line gives is the count dealt, every calling', () {
    for (final calling in ['warrior', 'rogue', 'cleric', 'mage', 'ranger']) {
      final run = towerStart(
              seed: 3, raceId: 'human', professionId: calling, data: data)
          .copyWith(floor: 2);
      final count = towerGearPouchCountOf(run);
      expect(count, calling == 'warrior' || calling == 'rogue' ? 3 : 2,
          reason: calling);
      const pouch = TowerPouch(kind: TowerPouchKind.gear, id: 'gear', tier: 2);
      expect(
          towerDealPouch(run, data, towerHeroOf(run, data), pouch,
                  random: Random(1))
              .offer
              .length,
          count,
          reason: calling);
    }
  });

  test('a line for each count a pouch can deal, both languages', () {
    for (final key in [
      'tower_pouch_gear_hint',
      'tower_pouch_gear_hint_1',
      'tower_pouch_gear_hint_2',
      'tower_pouch_gear_hint_4',
    ]) {
      expect(hasStringKey(key), isTrue, reason: key);
      expect(trFor(AppLanguage.en, key), isNot(key), reason: key);
      expect(trFor(AppLanguage.fr, key), isNot(key), reason: key);
    }
  });
}
