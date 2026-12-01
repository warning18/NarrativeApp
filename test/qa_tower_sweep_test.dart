// QA: a sweep of Tower climbs on the bot, for bugs and for numbers (docs/qa/
// tower-sweep-*.md). Inert without TOWER_SWEEP_OUT=<file.jsonl>: it then plays
// seeds x heats x policies x unlocks on the live ruleset (rules towerRulesLive,
// events towerEventsLive) and writes one JSON line a climb: its end, where it
// died and to what, the offers it was dealt and what it took, the events it
// met, and every problem found on the way (an exception, a stuck climb, an
// impossible number, a table with a repeated gift, a pending gear or check
// left unresolved, a run that does not read back the same after a save).
//
// TOWER_SWEEP_FIRST (1), TOWER_SWEEP_COUNT (100), TOWER_SWEEP_HEATS (0,1,2,3),
// TOWER_SWEEP_POLICIES (greedy,random,first,last,refuse), TOWER_SWEEP_UNLOCKS
// (none,all), TOWER_SWEEP_RESUME (8: every seed divisible by it is also saved
// and read back at each choice).
//
// The policies vary what is taken at a table: `greedy` is the bot's own
// (balance), `random` picks a card (one time in ten, none), `first` and `last`
// take the first or the last card, `refuse` takes none where it may, and `die`,
// `spell` and `gamble` take that kind of card whenever one is dealt (the
// bot's own choice otherwise), to see what a card the bot never takes is
// worth.
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';

String _env(String k, String d) {
  final v = Platform.environment[k];
  return v == null || v.isEmpty ? d : v;
}

String _gift(TowerReward c) => switch (c.kind) {
      TowerRewardKind.skill || TowerRewardKind.rankUp => 'skill:${c.id}',
      _ => '${c.kind.name}:${c.id}',
    };

void main() {
  final out = Platform.environment['TOWER_SWEEP_OUT'];
  final career = Platform.environment['TOWER_CAREER_OUT'];
  if ((out == null || out.isEmpty) && (career == null || career.isEmpty)) {
    test('the Tower sweep runs only with TOWER_SWEEP_OUT', () {});
    return;
  }
  final data = towerDataFromAssets();
  if (career != null && career.isNotEmpty) _careers(career, data);
  if (out == null || out.isEmpty) return;
  final first = int.parse(_env('TOWER_SWEEP_FIRST', '1'));
  final count = int.parse(_env('TOWER_SWEEP_COUNT', '100'));
  final heats = _env('TOWER_SWEEP_HEATS', '0,1,2,3').split(',').map(int.parse);
  final policies = _env('TOWER_SWEEP_POLICIES',
          'greedy,random,first,last,refuse,die,spell,gamble')
      .split(',');
  final unlocksSet = _env('TOWER_SWEEP_UNLOCKS', 'none,all').split(',');
  final resumeEvery = int.parse(_env('TOWER_SWEEP_RESUME', '8'));
  test('the Tower sweep', () {
    final sink = File(out)..createSync(recursive: true);
    final lines = StringBuffer();
    var runs = 0;
    for (var seed = first; seed < first + count; seed++) {
      for (final heat in heats) {
        for (final policy in policies) {
          for (final unlocks in unlocksSet) {
            final progress =
                unlocks == 'all' ? towerAllUnlocked : const TowerProgress();
            final callings = progress.professions.toList()..sort();
            final calling = callings[seed % callings.length];
            lines.writeln(jsonEncode(_climb(
                seed,
                heat,
                policy,
                unlocks,
                progress,
                calling,
                data,
                resumeEvery > 0 && seed % resumeEvery == 0)));
            runs++;
          }
        }
      }
      if (lines.length > 1 << 20) {
        sink.writeAsStringSync(lines.toString(), mode: FileMode.append);
        lines.clear();
      }
    }
    sink.writeAsStringSync(lines.toString(), mode: FileMode.append);
    // ignore: avoid_print
    print('SWEEP $runs climbs');
  }, timeout: const Timeout(Duration(minutes: 55)));
}

Map<String, dynamic> _climb(int seed, int heat, String policy, String unlocks,
    TowerProgress progress, String calling, TowerData data, bool resume) {
  final problems = <String>[];
  final offers = <Map<String, dynamic>>[];
  final events = <Map<String, dynamic>>[];
  final rng = Random(seed * 7919 + heat * 31 + policy.hashCode % 1000);
  var decisions = 0;
  String? lastEvent;
  TowerRun? last;
  TowerGambleOutcome? gambled;
  final floorsSeen = <int>{};
  final gambles = <Map<String, dynamic>>[];
  void problem(String where, String what) {
    if (problems.length < 12) {
      problems.add('floor ${last?.floor ?? '?'} $where: $what');
    }
  }

  int? pick(TowerRun run) {
    decisions++;
    if (decisions > 1500) throw StateError('stuck: over 1500 choices');
    last = run;
    final hero = towerHeroOf(run, data);
    // --- the invariants of the state a choice is asked in ---
    if (run.coins < 0) problem('state', 'negative coins ${run.coins}');
    if (run.coinsEarned < 0) problem('state', 'negative coinsEarned');
    if (run.health < 0 || run.health > hero.maxHealth) {
      problem('state', 'health ${run.health} of ${hero.maxHealth}');
    }
    if (hero.currentHealth < 0 || hero.currentHealth > hero.maxHealth) {
      problem(
          'state', 'hero health ${hero.currentHealth} of ${hero.maxHealth}');
    }
    if (run.potions < 0 || run.potions > towerBagCapOf(run)) {
      problem('state', 'potions ${run.potions} (cap ${towerBagCapOf(run)})');
    }
    if (run.floor < 1 || run.floor > towerTop) {
      problem('state', 'floor ${run.floor} out of 1..$towerTop');
    }
    if (run.checkPending) problem('state', 'a check still pending at a choice');
    if (run.pendingGear != null) {
      problem('state', 'a gear choice still pending at a choice');
    }
    final seen = <String>{};
    for (final c in run.offer) {
      if (!seen.add(_gift(c))) {
        problem(
            'offer',
            'the gift ${_gift(c)} twice in ${[
              for (final x in run.offer) '${x.kind.name}:${x.id}'
            ]}');
        break;
      }
    }
    // (A table with no card is a floor that deals none: the player goes on.)
    // --- what was taken was granted ---
    for (final e in run.taken.entries) {
      final c = e.value;
      final owned = switch (c.kind) {
        TowerRewardKind.skill => hero.unlockedSkillIds.contains(c.id),
        TowerRewardKind.rankUp => (hero.skillTiers[c.id] ?? 0) >= 1,
        TowerRewardKind.die => hero.ownedDice.containsKey(c.id),
        TowerRewardKind.spell => hero.knownSpells.any((x) => x.id == c.id),
        _ => true,
      };
      if (!owned) {
        problem('granted',
            'floor ${e.key}: the ${c.kind.name} ${c.id} taken is not the hero\'s');
      }
    }
    // --- resume: saved and read back, it is the same run ---
    if (resume) {
      final back = TowerRun.fromJson(jsonDecode(jsonEncode(run.toJson())));
      if (jsonEncode(back.toJson()) != jsonEncode(run.toJson())) {
        problem('resume', 'the run does not read back the same');
      }
      final h2 = towerHeroOf(back, data);
      if (h2.maxHealth != hero.maxHealth ||
          h2.currentHealth != hero.currentHealth ||
          h2.unlockedSkillIds.length != hero.unlockedSkillIds.length ||
          h2.knownSpells.length != hero.knownSpells.length) {
        problem(
            'resume',
            'the hero differs after a save: hp '
                '${h2.currentHealth}/${h2.maxHealth} against '
                '${hero.currentHealth}/${hero.maxHealth}, skills '
                '${h2.unlockedSkillIds.length} against '
                '${hero.unlockedSkillIds.length}');
      }
      if (jsonEncode(back.offer) != jsonEncode(run.offer)) {
        problem('resume', 'the offer differs after a save');
      }
    }
    // --- the events the climb has met ---
    final ev = run.lastEvent;
    final key =
        ev == null ? null : '${ev.kind.name}/${ev.from}/${ev.passed}/${ev.to}';
    if (ev != null && key != lastEvent) {
      lastEvent = key;
      events.add({
        'kind': ev.kind.name,
        'from': ev.from,
        'passed': ev.passed,
        'to': ev.to,
        'roll': ev.roll,
      });
    }
    // The event the floor holds (the result of a check or a store is cleared
    // by the next fight before a choice sees it: the floor's own kind is read
    // here, once a floor).
    if (floorsSeen.add(run.floor)) {
      final k = towerEventKindOf(run);
      if (k != null) {
        events.add({'kind': k.name, 'from': run.floor, 'planned': true});
      }
    }
    // A gamble taken last time shows what it gave (lastGamble): it is what
    // was drawn under the card.
    if (gambled != null &&
        run.lastGamble != null &&
        run.lastGamble != gambled) {
      problem('gamble',
          'took ${gambled!.name}, the reveal says ${run.lastGamble!.name}');
    }
    if (run.lastGamble != null) gambled = null;
    // --- the policy ---
    int? index;
    if (run.offer.isNotEmpty) {
      index = switch (policy) {
        'random' => rng.nextInt(10) == 0 ? null : rng.nextInt(run.offer.length),
        'first' => 0,
        'last' => run.offer.length - 1,
        'refuse' => null,
        'die' || 'spell' || 'gamble' => _preferring(
            policy,
            run,
            towerRoundTwoOf(run.rules)
                ? towerBotRoundTwoChoice(run, hero, data)
                : towerBotChoice(run, clans: data.clans)),
        _ => towerRoundTwoOf(run.rules)
            ? towerBotRoundTwoChoice(run, hero, data)
            : run.table == TowerTableKind.loot
                ? towerBotLootChoice(run, hero, data)
                : towerBotChoice(run, clans: data.clans),
      };
    }
    final tookCard =
        index == null || index >= run.offer.length ? null : run.offer[index];
    if (run.gambleOutcome != null &&
        run.offer.any((c) => c.kind == TowerRewardKind.gamble)) {
      final took = tookCard?.kind == TowerRewardKind.gamble;
      gambles.add({
        'floor': run.floor,
        'table': run.table?.name,
        'outcome': run.gambleOutcome!.name,
        'took': took,
      });
      if (took) gambled = run.gambleOutcome;
    }
    offers.add({
      'floor': run.floor,
      'table': run.table?.name,
      'cards': [for (final c in run.offer) c.kind.name],
      'took': index == null || index >= run.offer.length
          ? null
          : run.offer[index].kind.name,
    });
    return index;
  }

  final fights = <Map<String, dynamic>>[];
  final records = <Map<String, dynamic>>[];
  TowerRun? end;
  String? error;
  String? trace;
  try {
    end = playTowerRun(
        onFight: (run, f) => fights.add({
              'floor': f.floor,
              'won': f.won,
              'rounds': f.rounds,
              'lost': f.healthBefore - f.healthAfter,
              'max': f.maxHealth,
              'kind': f.kind.name,
              'ambush': f.ambush,
              'elite': f.elite,
              'shortcut': f.shortcut,
            }),
        onEvent: (run, e) => records.add(e.toJson()),
        seed: seed,
        data: data,
        progress: progress,
        professionId: calling,
        events: towerEventsLive,
        rules: towerRulesLive,
        heat: heat,
        choice: pick);
  } catch (e, st) {
    error = '${e.runtimeType}: $e';
    trace = st.toString().split('\n').take(6).join(' | ');
  }
  final rec = <String, dynamic>{
    'seed': seed,
    'heat': heat,
    'policy': policy,
    'unlocks': unlocks,
    'calling': calling,
    'decisions': decisions,
    'problems': problems,
    'events': events,
    'offers': offers,
    'gambles': gambles,
    'fights': fights,
    'records': records,
  };
  if (error != null) {
    rec['error'] = error;
    rec['trace'] = trace;
    rec['floor'] = last?.floor;
    return rec;
  }
  final run = end!;
  rec['race'] = run.raceId;
  rec['status'] = run.status.name;
  rec['floorReached'] = run.floorReached;
  rec['floorsCleared'] = run.floorsCleared;
  rec['marks'] = run.marks;
  rec['coinsEarned'] = run.coinsEarned;
  rec['coinsLeft'] = run.coins;
  rec['setbacks'] = run.setbacks;
  if (run.status == TowerStatus.won && run.floorsCleared != towerTop) {
    problem('end', 'won with ${run.floorsCleared} floors cleared');
  }
  if (run.status == TowerStatus.dead) {
    final floors = towerFloorsFor(seed, data.enemies,
        events: towerEventsLive, heat: heat, rules: run.rules);
    final f = floors[run.floor - 1];
    rec['deathFloor'] = run.floor;
    rec['deathFoes'] = f.enemyIds;
    rec['deathAffixes'] = [for (final a in f.affixes) a.name];
    rec['deathElite'] = f.elite;
    rec['deathAmbush'] = f.ambush;
    rec['deathKind'] = f.kind.name;
  }
  if (!run.isOver) problem('end', 'the climb ended not over');
  return rec;
}

/// [policy] (`die`, `spell`, `gamble`): the first card of that kind when the
/// table deals one, else [greedy] (the bot's own pick).
int? _preferring(String policy, TowerRun run, int? greedy) {
  final kind = switch (policy) {
    'die' => TowerRewardKind.die,
    'spell' => TowerRewardKind.spell,
    _ => TowerRewardKind.gamble,
  };
  final i = run.offer.indexWhere((c) => c.kind == kind);
  return i >= 0 ? i : greedy;
}

/// Careers (TOWER_CAREER_OUT=file.json, TOWER_CAREERS=60 players,
/// TOWER_CAREER_CLIMBS=150): a player with nothing climbs with the greedy bot,
/// spending the marks as they come (the cheapest unlock open first, then the
/// perks, then the trims), at Heat 0 or climbing the Heat as it opens; the
/// file holds the climb on which each was reached: the first unlock, the full
/// tree, the whole shop, and the marks a climb paid.
void _careers(String out, TowerData data) {
  final players = int.parse(_env('TOWER_CAREERS', '60'));
  final maxClimbs = int.parse(_env('TOWER_CAREER_CLIMBS', '150'));
  test('the Tower careers', () {
    final rows = <Map<String, dynamic>>[];
    for (final climbHeat in [false, true]) {
      for (var p = 1; p <= players; p++) {
        var progress = const TowerProgress();
        var spent = 0;
        int? firstUnlock, treeFull, shop, firstWin;
        final paid = <int>[];
        for (var c = 1; c <= maxClimbs && shop == null; c++) {
          final heat = climbHeat ? progress.heatOpen : 0;
          final run = playTowerRun(
              seed: p * 1000 + c,
              data: data,
              progress: progress,
              events: towerEventsLive,
              rules: towerRulesLive,
              heat: heat);
          final before = progress.marks;
          progress = progress.afterRun(run);
          paid.add(progress.marks - before);
          if (run.status == TowerStatus.won) firstWin ??= c;
          // Buy: unlocks (cheapest first), then perks, then trims.
          bool bought;
          do {
            bought = false;
            final options = [
              for (final u in towerUnlocks)
                if (progress.canBuy(u.id)) u
            ]..sort((a, b) => a.cost.compareTo(b.cost));
            if (options.isNotEmpty) {
              progress = progress.buy(options.first.id);
              spent += options.first.cost;
              bought = true;
            } else if (progress.treeFull) {
              for (final perk in towerPerks) {
                if (progress.canBuyPerk(perk.id)) {
                  progress = progress.buyPerk(perk.id);
                  spent += perk.cost;
                  bought = true;
                  break;
                }
              }
              if (!bought) {
                for (final trim in towerTrims) {
                  if (progress.canBuyTrim(trim.id)) {
                    progress = progress.buyTrim(trim.id);
                    spent += trim.cost;
                    bought = true;
                    break;
                  }
                }
              }
            }
          } while (bought);
          if (progress.unlocked.isNotEmpty) firstUnlock ??= c;
          if (progress.treeFull) treeFull ??= c;
          if (progress.treeFull &&
              progress.perks.length == towerPerks.length &&
              progress.trims.length == towerTrims.length) {
            shop = c;
          }
        }
        rows.add({
          'player': p,
          'climbHeat': climbHeat,
          'firstUnlock': firstUnlock,
          'treeFull': treeFull,
          'shop': shop,
          'firstWin': firstWin,
          'spent': spent,
          'avgMarks':
              paid.isEmpty ? 0 : paid.reduce((a, b) => a + b) / paid.length,
          'heatWon': progress.heatWon,
          'climbs': paid.length,
        });
      }
    }
    File(out)
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(rows));
  }, timeout: const Timeout(Duration(minutes: 55)));
}
