// Two December fixes, no number moved (2.10.474):
// - a Bastion art that would spend Fury for nothing is dimmed with its
//   reason (bastionArtDud: Shoulder In under 4 armour, Brace at the cap);
// - the Tower's rule texts are read only for the rules the fight plays
//   (#1876: a Green Descent's Kindler has the core, not the spells).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_bastion.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';

void main() {
  test('bastionArtDud: only an art that would do nothing', () {
    // Shoulder In adds a quarter of the meter: nothing under 4.
    expect(
      bastionArtDud(BastionSkill.shoulderIn, meter: 0, cap: 20),
      'bastion_dud_shoulder',
    );
    expect(
      bastionArtDud(BastionSkill.shoulderIn, meter: 3, cap: 20),
      'bastion_dud_shoulder',
    );
    expect(bastionArtDud(BastionSkill.shoulderIn, meter: 4, cap: 20), isNull);
    // Brace adds 3 to the meter: nothing at the cap.
    expect(
      bastionArtDud(BastionSkill.brace, meter: 20, cap: 20),
      'bastion_dud_brace',
    );
    expect(bastionArtDud(BastionSkill.brace, meter: 19, cap: 20), isNull);
    // Ram before the roll: never refused. Once the die is on the table an
    // empty meter stays empty to the strike (the heal and mana fill it
    // after): Ram would take 4 Fury for nothing.
    expect(bastionArtDud(BastionSkill.ram, meter: 0, cap: 20), isNull);
    expect(
      bastionArtDud(BastionSkill.ram, meter: 0, cap: 20, rolled: true),
      'bastion_dud_ram',
    );
    expect(
      bastionArtDud(BastionSkill.ram, meter: 1, cap: 20, rolled: true),
      isNull,
    );
    for (final key in [
      'bastion_dud_shoulder',
      'bastion_dud_brace',
      'bastion_dud_ram',
    ]) {
      for (final lang in AppLanguage.values) {
        expect(trFor(lang, key), isNot(key), reason: '$key $lang');
      }
    }
  });

  group('the Tower\'s rule texts, by the rules that play (#1876)', () {
    tearDown(() {
      labelTower = false;
      labelTowerCores = true;
      labelTowerSpells = true;
      labelTowerArmour = true;
      labelTowerPresence = true;
    });
    String tip(String key) => trFor(AppLanguage.en, key);

    test('a climb on the live rules: the Tower\'s words', () {
      labelTower = true;
      expect(
        tip('watchfire_tip'),
        trFor(AppLanguage.en, 'watchfire_tip_tower'),
      );
      expect(tip('fury_tip'), trFor(AppLanguage.en, 'fury_tip_tower'));
      expect(tip('block_tip'), contains('armour meter'));
    });

    test('a new Green Descent: the core, not the spells', () {
      labelTower = true;
      labelTowerSpells = false;
      expect(
        tip('watchfire_tip'),
        trFor(AppLanguage.en, 'watchfire_tip_tower_nospell'),
      );
      expect(tip('watchfire_tip'), isNot(contains('spell')));
    });

    test('a descent begun before: no core, no meter, the old words', () {
      labelTower = true;
      labelTowerCores = false;
      labelTowerSpells = false;
      labelTowerArmour = false;
      labelTowerPresence = false;
      labelTower = false;
      final old = {for (final k in towerRuleKeys) k: trFor(AppLanguage.en, k)};
      labelTower = true;
      for (final k in towerRuleKeys) {
        expect(tip(k), old[k], reason: k);
      }
    });
  });
}
