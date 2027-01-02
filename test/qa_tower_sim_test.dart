// QA, the Tower's balance (phase 2 of docs/proposals/the-tower-wave.md): the
// seeded batch of Core's bot over the whole climb, and the guards that hold
// what the design asks of it (docs/proposals/tower-mechanics.md §11).
//
// The bot is Core's (lib/data/tower/tower_bot.dart: playTowerRun); this test
// only plays it, over seeds, with no unlocks and with all of them, and reads
// what it reaches. Nothing here changes a number of the Tower.
//
//   flutter test test/qa_tower_sim_test.dart            the guards (CI)
//   TOWER_SEEDS=2000 TOWER_FIRST=1 TOWER_OUT=build/tower.json \
//     flutter test test/qa_tower_sim_test.dart --plain-name batch
//   python3 tool/qa_tower_report.py build/tower.json   docs/qa/tower-balance.md
//
// TOWER_SEEDS (default 500) seeds from TOWER_FIRST (default 1) are played in
// each of the two cases; TOWER_OUT is where the batch's JSON goes.
// TOWER_EVENTS (default 1) is the floor events' version the bot plays
// (floor events PR 2: the curve is set with them on; 0, as before them).
// TOWER_HEAT (default 0) is the Heat the batch's runs climb at (v2.9.0,
// docs/simulation/tower-heat.md); the guards always climb at 0.
// TOWER_PERKS (default none: a perk id, v2.10.0,
// docs/simulation/tower-coins.md) is the perk the batch's runs wear (one
// slot: of a comma list only the first known id is worn), and
// TOWER_BOT_COINS (default full; stall) how the bot spends its coins; the
// guards wear none and spend in full.
// TOWER_RULES (default towerRulesLive, 3: rules 2 with the survival curve,
// docs/simulation/tower-difficulty-survival.md; 2, Tower XP, the Level Up
// card table and the loot table; 1, the stat picks and the spoils chest,
// Core's rules PR, docs/simulation/tower-levelup-loot.md) is the rules the
// batch and the guards play (the bands are set for the live rules).
// TOWER_POUCH, TOWER_LOOT_POUCH and TOWER_GEAR_POUCH (1 on, 0 off; unset,
// as the app: tower_pouch.dart's switches) force rules 7's pouches, the
// loot's pouches and the Gear pouch, for the batch and the guards.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_levelup_loot.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'support/tower_data.dart';

/// What the design asks of a naive bot (tower-mechanics.md §11): the median
/// floor it reaches, how many reach floor 20, how many win floor 30.
/// v1.848 (the user's calls on #834): the professions evened out, the median
/// moved to 17 and the top with no unlocks to about 10%.
// v1.855 (the user's call): no clan at the start, the clans offer their
// oaths on the way up (a die each, at once): floor 20 about 2 points more
// often (34.4% to 36.8% over the 500 guard seeds), the top unchanged.
// v1.860 (the user's call: the main game's spoils chest after every floor,
// a boon of a skill, a die or a spell on 5, 10, 15, 20 and 25, no heal
// cards): the median and the top hold, but more climbs end between 10 and
// 20 (floor 20 at 24.6% over the 500 guard seeds).
// Re-banded when the bot came to play the app's Tower fight (the user's
// call on the Tower review, docs/proposals/tower-mechanics-review.md §1.9:
// the clans' standings and the main die's Resonance, the floors' affixes
// rolled and forced, the real Elite, no goal, a weak face rerolled within
// the round's three rolls). No number of the Tower moved; the bot's batch
// did. Seeds 1 to 2000, no unlocks: median 17 to 18, floor 20 36.2% to
// 42.4%, the top 12.3% to 17.5% (the affixes and the Elite alone take it
// to 7.2%, the rerolls give back more); every unlock: the top 22.6% to
// 27.0%. On the 500 guard seeds: median 18, floor 20 45.2%, the top 21.0%,
// and 24.6% with every unlock. The bands sit around those, as wide as
// before.
// Re-banded when a die gained went to the bag (the Tower review §1.5: the
// hero keeps its calling's die, the bot tries a new one before it rolls
// it), the bot's fights lent the die's own skills as the app's are, and
// the three Tower dice got their Tower faces (§2.1 (c)). Seeds 1 to 2000,
// no unlocks: median 18 to 21, floor 20 42.4% to 52.5%, the top 17.5% to
// 22.1% (a mage 14.5% to 31.1%: it keeps its apprentice die); every
// unlock: the top 27.0% to 38.5%. On the 500 guard seeds: median 21,
// floor 20 52.8%, the top 23.0%, and 37.8% with every unlock. The bands
// sit around those, as wide as before.
// Re-banded for the Tower curve review (fix #5: less healing between
// floors, the foes 1.14 and the floors' extras re-spread, the bosses and
// wardens made peaks, the mage, warrior and rogue evened). Seeds 1 to 2000,
// no unlocks: median 21 to 17, floor 20 52.5% to 41.5%, the top 22.1% to
// 13.6%; every unlock: the top 38.5% to 28.7%. On the 500 guard seeds:
// median 17, floor 20 43.2%, the top 13.2%, and 30.8% with every unlock.
// The bands sit around those, as wide as before.
// Re-banded for rules 3, the survival curve (docs/simulation/
// tower-difficulty-survival.md, the user's call: a struggle from floor 1,
// really hard to finish on a first try; Core's PR, for new climbs only).
// On 2,000 seeds: no unlocks, median 20 to 8, floor 20 50.1% to 4.2%, the
// top 13.9% to 0.1%; every unlock: the top 22.7% to 10.5%. On the 500
// guard seeds: median 8, floor 20 4.4%, the top 0.0%, and 10.2% with every
// unlock (events off: 8, 2.6%, 0.4%, 8.4%). The bands were 14 to 20, 0.33
// to 0.53 and 0.07 to 0.20 (rules 2).
// The clan pouches on (towerPouchLive, v2.10.82, the user's call after
// QA's rules 9 sweep, docs/qa/tower-pouch-2.10.81.md, which gave a new
// player's reach of floor 20 as 3.8% off and 12.0% on): on 2,000 seeds,
// no unlocks, median 10, floor 20 11.5%, the top 0.65%; every unlock, the
// top 14.85%. On the 500 guard seeds: median 10, floor 20 12.8%, the top
// 0.6%, and 16.2% with every unlock. Floor 20's band re-centred for a
// climb with the pouches, as wide as before; a climb without them (begun
// before, saved so) keeps 0.02 to 0.08. The median and the top with none
// hold both.
// v2.10.162, a gentler start (the user's "all recommended" of 4 December
// 2026: the new-player trials on, a blow cap on floors 1 to 10, mastery on):
// on the 500 guard seeds, no unlocks, the median floor 10 -> 14, floor 20
// 12.8% -> 19.6%, the top 1.0%; every unlock, the top 21.6%. The median's
// band and floor 20's (with the pouches) moved up with it, as wide as before
// or wider; the top with none to 2%. With the floor events off: median 11.
// v2.10.200 to v2.10.204, the seven trials made rules (the user's "all
// yellow become integrated in the game": a new skill on a face, the riskier
// gamble, Presence, the coin sink, the calm first fight, the clans from the
// hero, clan rank; the mage's rank-ups kept with the skill face, v2.10.204).
// The guards played them off until now (test/support/tower_old_rules.dart).
// On the 500 guard seeds, off -> on: no unlocks, the median floor 14 -> 13,
// floor 20 19.6% -> 20.4%, the top 1.0% -> 3.0%; every unlock, the top
// 21.6% -> 23.4% (the bands below). With the floor events off: median 11
// both, floor 20 7.8% -> 7.0%, the top 0.0% -> 0.2% and 7.6% -> 6.8%. On
// 2,000 seeds (the same both ways): the top 2.2% -> 2.6% and 24.0% -> 23.9%,
// floor 20 19.9% -> 20.8% and 68.9% -> 69.2%: the guard seeds' 2 points of
// top are mostly theirs. The median's band and floor 20's hold the new
// numbers; the top with none got its own band for a climb with the pouches,
// re-centred, as wide as before (it was 0.0 to 0.02 for both; a climb
// without them keeps that).
// v2.10.443, rules 24 (the Kindler's spells feed the Watchfire, its foes
// 1.11): with none, floor 20 on the guard seeds 0.262, over the band's edge
// (the cleric's climbs reach it more often; the top with none 0.020, still
// within its own band). Re-centred, as wide as before (it was 0.14 to 0.24).
const _medianFloor = (min: 8, max: 16);
// Rules 27 (#1854, the user's go of 24 December 2026: no spell dealt to the
// Carver, who cannot cast one): the game, not the instrument. 0.280 -> 0.306
// on the guard seeds (0.264 with main's bot made unable to cast for the
// Carver, as a player cannot); the Carver's floor 20 with no unlocks
// 22.9 -> 29.1% on 2,000 climbs, its top 1.1 -> 2.1%. Re-centred, as wide as
// before (it was 0.18 to 0.28).
// Rules 40 (the goblin's machine): the top of the band 0.36 -> 0.38, the
// user's decision of 2 January 2027 (0.358 -> 0.372 on the guard seeds; on
// 12,000 climbs 35.2 -> 36.4 %, the goblins alone 39.4 -> 45.2 %).
const _floor20Pouches = (min: 0.26, max: 0.38);
// v2.10.238, every calling open for good (the cleric and the ranger climb
// with no unlocks; their foes and health an unlock retuned for the 2% cap):
// with the floor events off, floor 20 on the guard seeds 0.086, over the
// band's edge. Re-centred, as wide as before (it was 0.02 to 0.08).
// v2.10.256, the armour meter live: with the floor events off, floor 20 on
// the guard seeds 0.116, over the band's edge. Re-centred, as wide as before
// (it was 0.05 to 0.11).
// v2.10.440, the preselected face rates a plain face (the bot sets new skills
// on a plain Guard or Strike instead of overwriting one it holds): with the
// floor events off, floor 20 on the guard seeds 0.152, over the band's edge.
// Re-centred, as wide as before (it was 0.09 to 0.15).
// 2.10.543, the simulator plays the app's fight (momentum, Echo, the shield's
// ward, Windwalker; the user's yes of 28 December 2026): with the floor
// events off, floor 20 on the guard seeds 0.184, over the band's edge.
// Re-centred, as wide as before (QA's OK; it was 0.12 to 0.18).
const _floor20 = (min: 0.15, max: 0.21);
// v2.10.250 (rules 17, the loot every 3 floors, the user's "fewer,
// richer"): the top with none 0.014 on the guard seeds (1.72% on 1,000 seeds
// a calling, under the 2% cap); floor 20 0.190 and the top with all 0.202
// stay in their bands. Re-centred, as wide as before (it was 0.02 to 0.04).
// v2.10.272 (rules 19, the Hooded Stranger): 13 of these 500 seeds win
// with no unlocks (2.6%; 11 before); over 5,000 climbs (1,000 seeds a
// calling) the top with no unlocks is 1.84%, as on rules 18. Re-centred, as
// wide as before (it was 0.005 to 0.025).
// v2.10.335, rules 22 (no ambush on floors 1 to 3, the calm first floor
// played by the bot, rivals with a reason, more merchants): 0.004 on the
// guard seeds, the band re-centred at its width (was 0.01 to 0.03).
// The new-player cap 2% -> 4%: the user's decision of 24 December 2026,
// read with the honest bot (the simulator places a new skill on the face
// the app offers, and plays the four fight conditions); it was 0.0 to 0.02.
const _topNonePouches = (min: 0.0, max: 0.04);
const _topNone = (min: 0.0, max: 0.04);
// Re-banded for the Tower briefs 1 to 3 (v2.4.0, docs/simulation/
// tower-roguelike-briefs.md: floors 11 to 29 harder, a dead skill card a
// rank-up, boons on floors 13, 23 and 28; Core's PR, the user's call).
// On 2,000 seeds: no unlocks, the top 14.5% to 12.9%, median 19 to 17,
// floor 20 48.2% to 42.3%; every unlock: the top 26.8% to 25.4%. On the
// 500 guard seeds: median 17, floor 20 41.6%, the top 11.4%, and 25.4% with
// every unlock. Every unlock's band re-centred, as wide as before (it was
// 0.23 to 0.37); the others still hold the new numbers.
// Re-banded for the clans' offers (docs/simulation/tower-clan-offers.md:
// up to three clans' skill gifts on the oath's floors, the oath at
// standing 6, one a run; Core's PR, the user's calls; no Tower number
// moved). On 2,000 seeds: no unlocks, the top 11.95% to 16.0%, median 17
// to 19, floor 20 42.3% to 48.0%; every unlock: the top 23.65% to 31.15%.
// On the 500 guard seeds: median 19, floor 20 47.0%, the top 14.0%, and
// 32.2% with every unlock (33.4% with the floor events off). Every
// unlock's band re-centred, as wide as before (it was 0.18 to 0.32); the
// others still hold the new numbers. With the user's payback B (the
// Tower's foes 1.17 to 1.23, towerPeacefulFoeScale): on 2,000 seeds the
// top 11.3% and 23.8%, median 17, floor 20 42.6%; on the guard seeds
// median 17, floor 20 41.4%, the top 9.8% and 25.0%. Every unlock's band
// back to 0.18 to 0.32 (it was 0.26 to 0.40 as first built).
// Rules 3 (above): every unlock's top 10.2% on the guard seeds (8.4% with
// the floor events off); the band was 0.18 to 0.32.
// Rules 5 (docs/simulation/tower-early-floors.md: floors 1 to 3 harder,
// Core's PR, the user's call), no re-band: on the 500 guard seeds median 8,
// floor 20 3.0%, the top 0.0%, and 8.0% with every unlock (events off: 8,
// 3.0%, 0.0%, 7.2%); rules 4 had median 8, floor 20 3.8%, the top 0.2%
// and 8.6%.
// The clan pouches on (v2.10.82, the user's call, docs/qa/
// tower-pouch-2.10.81.md: about +3.5 points of top with every unlock, the
// approved design): every unlock's top 14.85% on 2,000 seeds, 16.2% on the
// guard seeds. The band re-centred for a climb with the pouches, as wide
// as before; a climb without them keeps 0.06 to 0.15.
// doors on: +1.5 points of top (the user's decision), guard seeds read 0.202
// (0.206 with weather); docs/qa/l3-2.10.101.md
// The rules of v2.10.200 (above): every unlock's top 21.6% -> 23.4% on the
// guard seeds, over the band's edge. Re-centred for a climb with the
// pouches, as wide as before (it was 0.12 to 0.22).
// v2.10.321, rules 21 (the user's harder Tower, the retune's r3: the foes
// +8 % damage from floor 11, +8 % health from floor 21; Smite the Wicked 4
// mana ×1.25): every unlock's top on the guard seeds 0.106, under the band's
// edge. Re-centred, as wide as before (it was 0.18 to 0.28).
// v2.10.440, the preselected face rates a plain face: every unlock's top on
// the guard seeds 0.182, over the band's edge (the sweep: +3.2 points at
// Heat 0, docs/proposals/tower-complexity-by-floor.md section 4).
// Re-centred, as wide as before (it was 0.06 to 0.16).
// 25 December 2026, rules 31 (#1917): read on [_topSeeds] seeds, no longer on
// the 500 guard seeds, whose chance alone (two standard deviations, 3.8
// points) nearly filled the band's half (5). On 8,000 seeds this file's
// climbs win 23.97 % on rules 31 and 23.60 % on rules 30: the band was off
// its centre before rules 31 (the dice of 2.10.489 and the weather of 495
// were meant to lift it, the user's targets of 25 December). Centred on 24 %,
// as wide as before (it was 0.13 to 0.23).
// 2 January 2027, rules 40 (the goblins' machine): the user's decision, "release
// the Goblins with the 30% limit". Every unlock's top is 29.3 % on this file's
// 1,000 seeds, and 28.0 -> 29.1 % on 12,000 climbs (QA agreed in writing): the
// maximum goes from 0.29 to 0.30 (the minimum stays).
const _topAllPouches = (min: 0.19, max: 0.30);

/// The seeds the top with every unlock is read on: two standard deviations
/// are 2.7 points there, inside the band's 5 (2,000 seeds: 1.9 points, for
/// 34 s more of the suite instead of 11).
const _topSeeds = 1000;
// v2.10.238, every calling open for good (the cleric's and the ranger's
// foes and health an unlock retuned for the 2% cap): with the floor events
// off, every unlock's top on the guard seeds 0.054, under the band's edge.
// Re-centred, as wide as before (it was 0.06 to 0.15).
// 2.10.487: re-centred as wide as before (it was 0.05 to 0.14) on 0.152,
// the honest bot (it places a learned skill as the app's offer does) on
// rules 16's climbs, which have no Empty Face; read by the events-off test
// alone (the live balance takes _topAllPouches).
// 2.10.543, the simulator plays the app's fight (the user's yes of 28
// December 2026): with the floor events off, every unlock's top on the guard
// seeds 0.192, over the band's edge. Re-centred, as wide as before (QA's OK;
// it was 0.10 to 0.19).
const _topAll = (min: 0.15, max: 0.24);

/// The floor events' version the batch and the guards play (TOWER_EVENTS):
/// the foes' scale and the floors' extras of floor events PR 2 are set for
/// the climb with them on (docs/proposals/tower-snakes-and-ladders.md).
final _events =
    int.tryParse(Platform.environment['TOWER_EVENTS'] ?? '') ?? towerEventsLive;

/// The Heat the batch plays (TOWER_HEAT; the guards play 0).
final _heat = int.tryParse(Platform.environment['TOWER_HEAT'] ?? '') ?? 0;

/// The perk the batch wears (TOWER_PERKS, one slot: towerWornPerks keeps
/// the first known id) and the bot's coin policy (TOWER_BOT_COINS; the
/// guards wear none and spend in full).
final _perks = towerWornPerks([
  for (final p in (Platform.environment['TOWER_PERKS'] ?? '').split(','))
    if (p.trim().isNotEmpty) p.trim(),
]);
final _coins = TowerBotCoins.values
    .byName(Platform.environment['TOWER_BOT_COINS'] ?? TowerBotCoins.full.name);

/// The rules the batch and the guards play (TOWER_RULES).
final _rules =
    int.tryParse(Platform.environment['TOWER_RULES'] ?? '') ?? towerRulesLive;

/// A pouch switch forced by [name] (1 on, 0 off), or null (unset: as the
/// app).
bool? _pouchSwitch(String name) => switch (Platform.environment[name]) {
      '1' => true,
      '0' => false,
      _ => null,
    };

/// The first seeds of the in-suite batch (the full batch is TOWER_SEEDS).
const _guardSeeds = 500;

final _data = towerDataFromAssets();

List<TowerRun> _play(int first, int count, TowerProgress progress,
        {int? events,
        int? rules,
        int heat = 0,
        List<String> perks = const [],
        TowerBotCoins coins = TowerBotCoins.full}) =>
    [
      for (var seed = first; seed < first + count; seed++)
        playTowerRun(
            seed: seed,
            data: _data,
            progress: progress,
            events: events ?? _events,
            heat: heat,
            perks: perks,
            coins: coins,
            rules: rules ?? _rules),
    ];

int _median(List<int> values) {
  final sorted = [...values]..sort();
  return sorted[sorted.length ~/ 2];
}

double _share(List<TowerRun> runs, bool Function(TowerRun) test) =>
    runs.where(test).length / runs.length;

Map<String, dynamic> _json(TowerRun run) => {
      'seed': run.seed,
      'race': run.raceId,
      'profession': run.professionId,
      'clan': run.mainClanId,
      'clans': run.clanIds,
      'status': run.status.name,
      'floorReached': run.floorReached,
      'floorsCleared': run.floorsCleared,
      'marks': run.marks,
      'crest': run.crest,
      'setbacks': run.setbacks,
      'refused': run.refused.length,
      'spoils': run.spoils.values.fold<int>(0, (n, items) => n + items.length),
      'taken': {
        for (final e in run.taken.entries) '${e.key}': e.value.kind.name,
      },
      'coinsEarned': run.coinsEarned,
      'coinsLeft': run.coins,
      'rerolls': run.rerolls.values.fold<int>(0, (n, r) => n + r),
      'stallBoons': run.stallBoons.length,
      'bought': [for (final ids in run.bought.values) ...ids],
      'perks': run.perks,
      'rules': run.rules,
      'levelUps':
          run.rules >= 2 ? towerLevelUpsTaken(run) : run.statPicks.length,
      'loot': {
        for (final kind in {for (final c in run.loot.values) c.kind.name})
          kind: run.loot.values.where((c) => c.kind.name == kind).length,
      },
    };

void main() {
  towerPouchOverride = _pouchSwitch('TOWER_POUCH');
  towerLootPouchOverride = _pouchSwitch('TOWER_LOOT_POUCH');
  towerGearPouchOverride = _pouchSwitch('TOWER_GEAR_POUCH');
  final none = _play(1, _guardSeeds, const TowerProgress());
  final all = _play(1, _guardSeeds, towerAllUnlocked);

  test('batch: the bot over TOWER_SEEDS seeds, with and without the unlocks',
      () {
    final out = Platform.environment['TOWER_OUT'];
    // Without TOWER_OUT this is not the report batch: nothing to do.
    if (out == null) return;
    final count =
        int.tryParse(Platform.environment['TOWER_SEEDS'] ?? '') ?? 500;
    final first = int.tryParse(Platform.environment['TOWER_FIRST'] ?? '') ?? 1;
    final cases = {
      'none': _play(first, count, const TowerProgress(),
          heat: _heat, perks: _perks, coins: _coins),
      'all': _play(first, count, towerAllUnlocked,
          heat: _heat, perks: _perks, coins: _coins),
    };
    File(out)
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode({
        'first': first,
        'count': count,
        'top': towerTop,
        'events': _events,
        'heat': _heat,
        'perks': _perks,
        'coins': _coins.name,
        'rules': _rules,
        'cases': {
          for (final e in cases.entries)
            e.key: [for (final r in e.value) _json(r)],
        },
      }));
  });

  // (That a run ends won or dead, that a seed gives the same tower and run,
  // and that every floor's foes are in their pool are held by Core's
  // test/tower_engine_test.dart: not repeated here.)
  test('a batch ends on the tower: floors 1 to $towerTop, no card left', () {
    for (final run in [...none, ...all]) {
      expect(run.floorReached, inInclusiveRange(1, towerTop),
          reason: 'seed ${run.seed}');
      expect(run.offer, isEmpty, reason: 'seed ${run.seed}: a card is left');
      if (run.status == TowerStatus.won) {
        expect(run.floorsCleared, towerTop, reason: 'seed ${run.seed}');
      }
    }
  });

  // Rules 3 (the survival curve): with no unlocks the top is rare (2 wins
  // in 2,000 seeds, none in the 500 guard seeds), so the top is read with
  // every unlock, and a climb with none must still reach floor 20 (it was
  // "the top is reachable with no unlock" on rules 1 and 2).
  test(
      'the top is reachable with every unlock; with none, floor 20 is '
      'reached', () {
    expect(all.where((r) => r.status == TowerStatus.won), isNotEmpty,
        reason: 'no run of $_guardSeeds seeds, with every unlock, wins the '
            'top');
    expect(none.where((r) => r.floorReached >= 20), isNotEmpty,
        reason: 'no run of $_guardSeeds seeds, with no unlocks, reaches '
            'floor 20');
    // Every floor is fought by someone with every unlock: the climb has no
    // wall.
    final reached = {for (final r in all) r.floorReached};
    for (var floor = 1; floor <= towerTop; floor++) {
      expect(reached.any((f) => f >= floor), isTrue,
          reason: 'floor $floor is never reached');
    }
  });

  /// [none] and [all] played with the pouches as [towerPouchOn] says now.
  void balance(List<TowerRun> none, List<TowerRun> all,
      {List<TowerRun>? noneTop,
      List<TowerRun>? allTop,
      bool topNoneHere = true,
      bool medianHere = true}) {
    final floor20 = towerPouchOn ? _floor20Pouches : _floor20;
    final topAll = towerPouchOn ? _topAllPouches : _topAll;
    final topNone = towerPouchOn ? _topNonePouches : _topNone;
    String line(String name, List<TowerRun> runs) => '$name: median floor '
        '${_median([for (final r in runs) r.floorReached])}, floor 20 '
        '${(100 * _share(runs, (r) => r.floorReached >= 20)).toStringAsFixed(1)}'
        '%, top '
        '${(100 * _share(runs, (r) => r.status == TowerStatus.won)).toStringAsFixed(1)}%';
    final reason = '${line('none', none)}; ${line('all', all)}';
    if (medianHere) {
      final median = _median([for (final r in none) r.floorReached]);
      expect(median, inInclusiveRange(_medianFloor.min, _medianFloor.max),
          reason: reason);
    }
    expect(_share(none, (r) => r.floorReached >= 20),
        inInclusiveRange(floor20.min, floor20.max),
        reason: reason);
    final top = noneTop ?? none;
    if (topNoneHere) {
      expect(_share(top, (r) => r.status == TowerStatus.won),
          inInclusiveRange(topNone.min, topNone.max),
          reason: '$reason; the top with none on ${top.length} seeds '
              '${(100 * _share(top, (r) => r.status == TowerStatus.won)).toStringAsFixed(2)}%');
    }
    final won = _share(allTop ?? all, (r) => r.status == TowerStatus.won);
    expect(won, inInclusiveRange(topAll.min, topAll.max),
        reason: '$reason; the top with all on ${(allTop ?? all).length} seeds '
            '${(100 * won).toStringAsFixed(2)}%');
    // The unlocks help, they do not rule: all of them never lowers the top.
    expect(_share(all, (r) => r.status == TowerStatus.won),
        greaterThanOrEqualTo(_share(none, (r) => r.status == TowerStatus.won)),
        reason: reason);
  }

  // The top with none (the new-player cap, 4%) is read on 8,000 seeds in
  // its own file, qa_tower_new_player_cap_test.dart (the user's decision of
  // 24 December 2026: on 2,000 seeds, about 3.7% against 4% flickered).
  // The median floor with none is read there too, on the same 8,000 climbs
  // (v2.10.565, rules 39, QA's yes of 1 January 2027): on seeds 1 to 8,000
  // it is 16, with 51.7% stopping at floor 16 or lower (52.3% on rules 38),
  // the band's edge, so 500 seeds read 17 about 4 times in 10 (seeds 1 to
  // 500 read 17 on rules 39). The band stays 8 to 16; a 17 there is a
  // question for the user, not for a longer sample. Floor 20 and the tops
  // keep their samples here.
  test('the balance holds what the design asks (tower-mechanics.md §11)', () {
    balance(none, all,
        allTop: [
          ...all,
          ..._play(_guardSeeds + 1, _topSeeds - _guardSeeds, towerAllUnlocked),
        ],
        topNoneHere: false,
        medianHere: false);
  });

  // Today's climb, the floor events off (towerEventsLive 0, floor events
  // PR 2): its own foes' scale, held by the same bands on the same seeds.
  // A climb with the events off began before them, so before the clan
  // pouches too (v2.10.82, saved with the climb): played with them off,
  // unless TOWER_POUCH forces them; and before rules 10's rare cards, fuse
  // card and filler cut (switched on for new climbs, saved with the climb):
  // played with them off.
  test('the balance holds with the floor events off', () {
    if (_events == 0) return;
    final pouch = towerPouchOverride;
    towerPouchOverride = pouch ?? false;
    towerRareCardsOverride = false;
    towerFuseCardOverride = false;
    towerFillerCutOverride = false;
    try {
      // v2.10.250: a climb with the floor events off is one saved before
      // them, so on rules 16 or older: rules 17's loot every 3 floors and
      // its retune (tuned with the events) never meet it.
      const rules = towerLootEveryRules - 1;
      balance(
          _play(1, _guardSeeds, const TowerProgress(), events: 0, rules: rules),
          _play(1, _guardSeeds, towerAllUnlocked, events: 0, rules: rules));
    } finally {
      towerPouchOverride = pouch;
      towerRareCardsOverride = null;
      towerFuseCardOverride = null;
      towerFillerCutOverride = null;
    }
  });
}
