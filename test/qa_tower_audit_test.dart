// QA guard (L3 item 3, docs/qa/l3-2.10.101.md): the Tower's data tables agree
// with each other and with the strings. Every id a Tower table names has the
// English and French text the screens ask for (the keys are built from the
// id: `tower_door_<id>`, `tower_heat_<id>_line`...); the clan pouches name
// clans, stats and gear slots that exist; the fuse recipes name skills that
// exist. Pure data; no screen. A new door, Heat, perk, trim, clan, rare card
// or gamble outcome without its text fails the day it lands.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

Map<String, dynamic> _json(String name) =>
    json.decode(File('assets/gamedata/$name.json').readAsStringSync())
        as Map<String, dynamic>;

/// The string table's keys that have both an English and a French text.
Set<String> _stringKeys() {
  final src = File('lib/l10n/app_strings.dart').readAsStringSync();
  final head = RegExp(r"^  '([a-zA-Z0-9_]+)': \{", multiLine: true);
  final heads = head.allMatches(src).toList();
  final keys = <String>{};
  for (var i = 0; i < heads.length; i++) {
    final to = i + 1 < heads.length ? heads[i + 1].start : src.length;
    final chunk = src.substring(heads[i].end, to);
    if (chunk.contains('AppLanguage.en:') &&
        chunk.contains('AppLanguage.fr:')) {
      keys.add(heads[i].group(1)!);
    }
  }
  return keys;
}

void main() {
  final keys = _stringKeys();

  void has(Iterable<String> wanted, String what) {
    final missing = [
      for (final k in wanted)
        if (!keys.contains(k)) k
    ];
    expect(missing, isEmpty, reason: '$what: no EN+FR text for $missing');
  }

  test('the string table was read', () {
    expect(keys.length, greaterThan(500));
    expect(keys.where((k) => k.startsWith('tower_')).length, greaterThan(400));
  });

  test('every door has its name and line', () {
    has([
      for (final id in towerDoorIds.keys) ...[
        'tower_door_$id',
        'tower_door_${id}_line'
      ],
      for (final k in TowerDoorKind.values) 'tower_door_kind_${k.name}',
      'tower_door_$towerDoorSkipped',
    ], 'doors');
  });

  test('every Heat level and the plain climb have their name and line', () {
    has([
      for (final h in towerHeatLevels) ...[h.nameKey, h.lineKey],
      towerHeatPlainKey,
      towerHeatPlainLineKey,
    ], 'Heat');
  });

  test('every unlock, trim, perk and gamble outcome has its text', () {
    has([
      for (final u in towerUnlocks) 'tower_unlock_${u.id}',
      for (final t in [...towerTrims, towerAshTrim]) t.nameKey,
      for (final p in towerPerks) ...[
        'tower_perk_${p.id}',
        'tower_perk_${p.id}_line',
        'tower_perk_${p.id}_line_r4',
      ],
      for (final o in TowerGambleOutcome.values) ...[
        'tower_gamble_${o.name}',
        'tower_gamble_${o.name}_line',
      ],
    ], 'unlocks, trims, perks, gambles');
  });

  test('every rare card and every clan has its text', () {
    has([
      for (final id in towerRareCardIds) ...[
        'tower_rare_${id}_name',
        'tower_rare_${id}_text'
      ],
      'tower_fuse_text',
      for (final id in towerClanPouchSpecs.keys) ...[
        'tower_oath_line_$id',
        'tower_oath_late_$id',
        'tower_unlock_banner_$id',
      ],
    ], 'rare cards and clans');
  });

  test('the clan pouches name real clans, stats and gear slots', () {
    final sponsors = {
      for (final e in _json('factions').entries)
        if (e.value is Map && (e.value as Map)['sponsors'] is List) e.key
    };
    final slots = {
      for (final v in _json('items').values)
        if (v is Map && v['equipSlot'] != null) '${v['equipSlot']}'
    };
    const stats = {
      'strength',
      'dexterity',
      'constitution',
      'intelligence',
      'wisdom',
      'perception',
      'luck',
    };
    for (final MapEntry(:key, :value) in towerClanPouchSpecs.entries) {
      expect(sponsors, contains(key), reason: 'pouch of $key: not a clan');
      expect(value.skill + value.stat + value.gear, 100,
          reason: '$key: weights do not add up to 100');
      expect(value.stats.length, 2, reason: '$key: two stats');
      expect(stats.containsAll(value.stats), isTrue,
          reason: '$key: ${value.stats}');
      expect(slots.containsAll(value.slots), isTrue,
          reason: '$key: slots ${value.slots} (items have $slots)');
    }
    // Every clan the unlock tree opens has a pouch of its own.
    for (final u in towerUnlocks.where((u) => u.kind == TowerUnlockKind.clan)) {
      expect(towerClanPouchSpecs, contains(u.value),
          reason: 'unlock ${u.id}: no pouch spec');
      expect(sponsors, contains(u.value));
    }
  });

  test('the fuse recipes are made of skills and make a skill', () {
    final skills = _json('skills');
    final merges = _json('skill_merges');
    expect(merges, isNotEmpty);
    for (final MapEntry(:key, :value) in merges.entries) {
      final r = value as Map<String, dynamic>;
      final inputs = [for (final s in r['inputSkillIDs'] as List) '$s'];
      expect(inputs.length, greaterThanOrEqualTo(2), reason: key);
      for (final s in inputs) {
        expect(skills, contains(s), reason: 'recipe $key: input $s');
      }
      expect(skills, contains('${r['resultSkillID']}'),
          reason: 'recipe $key: result');
      expect(inputs, isNot(contains('${r['resultSkillID']}')), reason: key);
    }
  });

  test('every unlock needs one that exists and none loops', () {
    final ids = {for (final u in towerUnlocks) u.id};
    expect(ids.length, towerUnlocks.length, reason: 'a duplicated unlock id');
    for (final u in towerUnlocks) {
      if (u.needs != null) {
        expect(ids, contains(u.needs), reason: '${u.id} needs ${u.needs}');
        final seen = <String>{u.id};
        var n = u.needs;
        while (n != null) {
          expect(seen.add(n), isTrue, reason: 'a loop at $n');
          n = towerUnlockOf(n)?.needs;
        }
      }
    }
  });
}
