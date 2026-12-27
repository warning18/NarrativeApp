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

import 'package:narrative_data_app/data/tower/tower_bargains.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_doors.dart';
import 'package:narrative_data_app/data/tower/tower_floor_effects.dart';
import 'package:narrative_data_app/data/tower/tower_fresh.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_early.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

import 'support/tower_data.dart';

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

/// The English text of every string key (the text between its English
/// and French lines, quotes and all), for the placeholders it names.
Map<String, String> _enTexts() {
  final src = File('lib/l10n/app_strings.dart').readAsStringSync();
  final head = RegExp(r"^  '([a-zA-Z0-9_]+)': \{", multiLine: true);
  final heads = head.allMatches(src).toList();
  final out = <String, String>{};
  for (var i = 0; i < heads.length; i++) {
    final to = i + 1 < heads.length ? heads[i + 1].start : src.length;
    final chunk = src.substring(heads[i].end, to);
    final en = chunk.indexOf('AppLanguage.en:');
    final fr = chunk.indexOf('AppLanguage.fr:');
    if (en < 0) continue;
    out[heads[i].group(1)!] = en < fr || fr < 0
        ? chunk.substring(en, fr < 0 ? chunk.length : fr)
        : chunk.substring(en);
  }
  return out;
}

void main() {
  final keys = _stringKeys();

  void has(Iterable<String> wanted, String what) {
    final missing = [
      for (final k in wanted)
        if (!keys.contains(k)) k,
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
        'tower_door_${id}_line',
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
        'tower_rare_${id}_text',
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
        if (e.value is Map && (e.value as Map)['sponsors'] is List) e.key,
    };
    final slots = {
      for (final v in _json('items').values)
        if (v is Map && v['equipSlot'] != null) '${v['equipSlot']}',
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
      expect(
        value.skill + value.stat + value.gear,
        100,
        reason: '$key: weights do not add up to 100',
      );
      expect(value.stats.length, 2, reason: '$key: two stats');
      expect(
        stats.containsAll(value.stats),
        isTrue,
        reason: '$key: ${value.stats}',
      );
      expect(
        slots.containsAll(value.slots),
        isTrue,
        reason: '$key: slots ${value.slots} (items have $slots)',
      );
    }
    // Every clan the unlock tree opens has a pouch of its own.
    for (final u in towerUnlocks.where((u) => u.kind == TowerUnlockKind.clan)) {
      expect(
        towerClanPouchSpecs,
        contains(u.value),
        reason: 'unlock ${u.id}: no pouch spec',
      );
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
      expect(
        skills,
        contains('${r['resultSkillID']}'),
        reason: 'recipe $key: result',
      );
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

  // ---------------------------------------------------------------------
  // Since v2.10.101: fresher Bargains and doors, floor effects, early Embers.

  test('every Bargain character has its seven texts', () {
    const parts = [
      'title',
      'body',
      'gain_text',
      'cost_text',
      'accept',
      'refuse',
      'refuse_text',
    ];
    expect(TowerBargainDeal.values.length, 6, reason: 'six characters');
    has([
      for (final d in TowerBargainDeal.values)
        for (final part in parts)
          d == TowerBargainDeal.tally
              ? 'tower_bargain_$part'
              : 'tower_bargain_${d.name}_$part',
    ], 'the Bargain characters');
  });

  test(
    'the Shrine and the Cache are doors with their name, line and taken text',
    () {
      expect(towerDoorIds['shrine'], TowerDoorKind.shrine);
      expect(towerDoorIds['cache'], TowerDoorKind.cache);
      has([
        for (final id in ['shrine', 'cache']) ...[
          'tower_door_$id',
          'tower_door_${id}_line',
          'tower_door_${id}_taken',
        ],
      ], 'Shrine and Cache');
      expect(towerCacheCoins.length, 3, reason: 'one amount a band');
      expect(towerCacheCoins.every((c) => c > 0), isTrue);
      expect(towerShrineHealShare, inExclusiveRange(0, 1));
    },
  );

  test('a Bargain is drawn by its guards, on every floor and seed', () {
    final data = towerDataFromAssets();
    final seen = <int, Set<TowerBargainDeal>>{};
    var drawn = 0;
    for (var seed = 1; seed <= 60; seed++) {
      final base = towerStart(
        seed: seed,
        raceId: 'human',
        professionId: [
          'warrior',
          'mage',
          'cleric',
          'rogue',
          'ranger',
        ][seed % 5],
        data: data,
        startUnlocks: towerAllUnlocked.startUnlocks,
        unlocksOwned: towerAllUnlocked.unlocksOwned,
      );
      for (var floor = 1; floor <= towerTop; floor++) {
        for (final coins in [0, 99]) {
          for (final potions in [0, 3]) {
            for (final shrine in [false, true]) {
              final run = base.copyWith(
                floor: floor,
                coins: coins,
                potions: potions,
                freshBargains: true,
              );
              final next = towerDrawBargain(
                run,
                data,
                floor,
                shrineOnFork: shrine,
              );
              final deal = towerBargainDealAt(next, floor);
              drawn++;
              final where =
                  'seed $seed floor $floor coins $coins potions '
                  '$potions shrine $shrine: ${deal.name}';
              if (floor <= towerBargainTallyOnlyFloorMax) {
                expect(deal, TowerBargainDeal.tally, reason: where);
              }
              if (deal == TowerBargainDeal.broker) {
                expect(
                  floor,
                  greaterThanOrEqualTo(towerBrokerFirstFloor),
                  reason: where,
                );
              }
              if (deal == TowerBargainDeal.ember) {
                expect(shrine, isFalse, reason: '$where: beside a Shrine');
                expect(
                  coins,
                  greaterThanOrEqualTo(towerEmberCoins[towerBandOf(floor)]),
                  reason: '$where: without her price',
                );
              }
              if (deal == TowerBargainDeal.croupier) {
                expect(
                  potions,
                  greaterThanOrEqualTo(1),
                  reason: '$where: without a potion',
                );
              }
              // Kept once drawn: drawing again changes nothing.
              expect(
                towerDrawBargain(
                  next,
                  data,
                  floor,
                  shrineOnFork: !shrine,
                ).bargainDeals[floor],
                next.bargainDeals[floor],
                reason: where,
              );
              if (coins == 99 && potions == 3 && !shrine && floor > 5) {
                seen.putIfAbsent(floor, () => {}).add(deal);
              }
            }
          }
        }
      }
    }
    expect(drawn, 14400);
    // With every guard met, every character shows on the upper floors.
    final all = {for (final d in seen.values) ...d};
    expect(
      all.length,
      TowerBargainDeal.values.length,
      reason: 'a character is never drawn: $all',
    );
    // And without the trial, the Tally-Clerk plays as before.
    final off = towerStart(
      seed: 3,
      raceId: 'human',
      professionId: 'warrior',
      data: data,
    ).copyWith(freshBargains: false);
    expect(identical(towerDrawBargain(off, data, 12), off), isTrue);
  });

  test(
    'every floor effect has its texts and the words fill their placeholders',
    () {
      final data = towerDataFromAssets();
      final en = _enTexts();
      final ph = RegExp(r'\{([a-z_]+)\}');
      final kinds = <TowerFloorEffectKind>{};
      var rows = 0;
      for (var seed = 1; seed <= 25; seed++) {
        for (final heat in [0, 3, 5]) {
          for (var floor = 1; floor <= towerTop; floor++) {
            final run = towerStart(
              seed: seed,
              raceId: 'human',
              professionId: 'warrior',
              data: data,
              heat: heat,
            ).copyWith(floor: floor);
            final effects = towerFloorEffectsOf(run, data);
            final names = <String>{};
            for (final e in effects) {
              rows++;
              kinds.add(e.kind);
              final where = 'seed $seed Heat $heat floor $floor: ${e.nameKey}';
              expect(keys, contains(e.nameKey), reason: where);
              expect(keys, contains(e.lineKey), reason: where);
              expect(
                names.add('${e.kind.name}/${e.nameKey}'),
                isTrue,
                reason: '$where: twice in one list',
              );
              for (final m in ph.allMatches(en[e.lineKey] ?? '')) {
                expect(
                  e.args,
                  contains(m[1]),
                  reason: '$where: {${m[1]}} has no value (${e.lineKey})',
                );
              }
              for (final m in ph.allMatches(en[e.nameKey] ?? '')) {
                expect(e.args, contains(m[1]), reason: '$where: {${m[1]}}');
              }
            }
            if (floor == 10 || floor == 20 || floor == 30) {
              expect(effects.first.kind, TowerFloorEffectKind.boss);
            }
            if (floor == 5 || floor == 15 || floor == 25) {
              expect(effects.first.kind, TowerFloorEffectKind.warden);
            }
          }
        }
      }
      expect(rows, greaterThan(1000));
      for (final k in [
        TowerFloorEffectKind.boss,
        TowerFloorEffectKind.warden,
        TowerFloorEffectKind.affix,
        TowerFloorEffectKind.heat,
      ]) {
        expect(kinds, contains(k), reason: '$k never came up');
      }
    },
  );

  test(
    'an old save past the floor-10 boss opens Embers; a shorter one does not',
    () {
      TowerProgress save(Map<String, dynamic> extra) =>
          TowerProgress.fromJson({...const TowerProgress().toJson(), ...extra});
      expect(save({'bestFloor': towerEarlyEmbersFloor + 1}).embersOpen, isTrue);
      expect(save({'bestFloor': towerEarlyEmbersFloor}).embersOpen, isFalse);
      expect(save({'bestFloor': 3}).embersOpen, isFalse);
      expect(save({}).embersOpen, isFalse, reason: 'no best floor: shut');
      expect(save({'bestFloor': 2, 'embersOpen': true}).embersOpen, isTrue);
      expect(save({'bestFloor': 30}).heatOpen, greaterThanOrEqualTo(1));
    },
  );
}
