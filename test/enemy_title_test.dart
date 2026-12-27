// A foe's title with its affixes and Elite (enemy_title.dart): in English
// before the name, as before; in French after it, agreed with the foe's
// gender (enemies.json's gender_fr) and in lower case, with "d’élite".
// Over every foe that can carry an affix (not soloOnlyEnemyIds), each
// affix, with and without Elite, in both languages.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show soloOnlyEnemyIds;
import 'package:narrative_data_app/combat/enemy_affix.dart';
import 'package:narrative_data_app/combat/enemy_title.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';

void main() {
  final enemies = jsonDecode(
    File('assets/gamedata/enemies.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final affixable = {
    for (final e in enemies.entries)
      if (!soloOnlyEnemyIds.contains(e.key))
        e.key: e.value as Map<String, dynamic>,
  };

  const masculine = {
    EnemyAffix.venomous: 'venimeux',
    EnemyAffix.armored: 'cuirassé',
    EnemyAffix.skittish: 'craintif',
    EnemyAffix.frenzied: 'enragé',
    EnemyAffix.packLeader: 'chef de meute',
  };
  const feminine = {
    EnemyAffix.venomous: 'venimeuse',
    EnemyAffix.armored: 'cuirassée',
    EnemyAffix.skittish: 'craintive',
    EnemyAffix.frenzied: 'enragée',
    EnemyAffix.packLeader: 'chef de meute',
  };

  test('the feminine foes named are marked, the rest masculine', () {
    const named = {
      'rat_matriarch',
      'void_wisp',
      'angel_sentinel',
      'catacomb_ghoul',
      'void_manifestation',
      // Named foes, feminine too (the manager's go, 3 December).
      'vigil_candlebearer_ysel',
      'compact_anvil_deaf_tove',
      'champion_dominion',
      'champion_vigil',
      'champion_crows',
      'champion_penitents',
      'champion_mire',
    };
    for (final id in named) {
      expect(
        enemyFeminineFr(enemies[id] as Map<String, dynamic>),
        isTrue,
        reason: id,
      );
    }
    for (final e in enemies.entries) {
      final g = (e.value as Map<String, dynamic>)['gender_fr'];
      expect(g == null || g == 'f', isTrue, reason: '${e.key}: $g');
    }
  });

  test('French: the name first, the agreed adjective, then d’élite', () {
    expect(affixable.length, greaterThan(20));
    for (final MapEntry(key: id, value: raw) in affixable.entries) {
      final name =
          raw['enemyName_fr']?.toString() ?? raw['enemyName'] as String;
      final fem = enemyFeminineFr(raw);
      final words = fem ? feminine : masculine;
      for (final affix in EnemyAffix.values) {
        expect(
          enemyTitledName(
            name,
            lang: AppLanguage.fr,
            affixes: [affix],
            feminine: fem,
          ),
          '$name ${words[affix]}',
          reason: id,
        );
        expect(
          enemyTitledName(
            name,
            lang: AppLanguage.fr,
            affixes: [affix],
            elite: true,
            feminine: fem,
          ),
          '$name ${words[affix]} d’élite',
          reason: id,
        );
      }
      expect(
        enemyTitledName(name, lang: AppLanguage.fr, elite: true, feminine: fem),
        '$name d’élite',
        reason: id,
      );
      expect(enemyTitledName(name, lang: AppLanguage.fr, feminine: fem), name);
    }
  });

  test('the manager’s examples', () {
    expect(
      enemyTitledName(
        'Sentinelle du Chœur',
        lang: AppLanguage.fr,
        affixes: [EnemyAffix.venomous],
        feminine: true,
      ),
      'Sentinelle du Chœur venimeuse',
    );
    expect(
      enemyTitledName('Rat des quais', lang: AppLanguage.fr, elite: true),
      'Rat des quais d’élite',
    );
    expect(
      enemyTitledName(
        'Chandelle grise',
        lang: AppLanguage.fr,
        affixes: [EnemyAffix.frenzied],
        feminine: true,
      ),
      'Chandelle grise enragée',
    );
  });

  test('English is as before: the words in front, whatever the gender', () {
    for (final MapEntry(key: id, value: raw) in affixable.entries) {
      final name = raw['enemyName'] as String;
      final fem = enemyFeminineFr(raw);
      expect(
        enemyTitledName(
          name,
          lang: AppLanguage.en,
          affixes: [EnemyAffix.venomous],
          feminine: fem,
        ),
        'Venomous $name',
        reason: id,
      );
      expect(
        enemyTitledName(name, lang: AppLanguage.en, elite: true, feminine: fem),
        'Elite $name',
        reason: id,
      );
      expect(
        enemyTitledName(
          name,
          lang: AppLanguage.en,
          affixes: [EnemyAffix.armored],
          elite: true,
          feminine: fem,
        ),
        'Armoured Elite $name',
        reason: id,
      );
    }
  });
}
