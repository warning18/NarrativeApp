// The Tower sweep's climb: one climb on the bot with the invariants checked at
// every choice (test/qa_tower_sweep_test.dart writes it for a sweep,
// test/qa_tower_sweep_slice_test.dart runs a short one on every PR).
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show difficultyCurveFor, isBossEnemy;
import 'package:narrative_data_app/combat/armour_meter.dart' show armourMeterOn;
import 'package:narrative_data_app/data/sim_combat.dart' show SimCharacter;
import 'package:narrative_data_app/data/tower/tower_card_rarity.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_coins.dart';
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show towerTopOf;
import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_floors.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_pouch.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rare_cards.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart'
    show towerLostSkillsOf;
import 'package:narrative_data_app/data/tower/tower_tables.dart';

String sweepEnv(String k, String d) {
  final v = Platform.environment[k];
  return v == null || v.isEmpty ? d : v;
}

String sweepGift(TowerReward c) => switch (c.kind) {
      TowerRewardKind.skill || TowerRewardKind.rankUp => 'skill:${c.id}',
      // A purse pouch's cards are sums: the same sum twice is a duplicate.
      TowerRewardKind.purse => 'purse:${c.id}:${c.amount}',
      _ => '${c.kind.name}:${c.id}',
    };

/// The pouch the sweep forces open (TOWER_SWEEP_FORCE): null, the bot's own
/// pick. A forced kind or clan id is opened whenever it is dealt; `never_gear`
/// opens the bot's pick unless it is the Gear pouch, then the first other.
TowerPouchChoice? sweepPouchChoice;

/// [sweepPouchChoice] for [force]: `gear`, `supplies`, `purse`, `gamble`, a
/// clan's id, or `never_gear`; empty, the bot's own.
/// The perks every climb wears (TOWER_SWEEP_PERKS); null, the record's.
List<String>? sweepPerks;

TowerPouchChoice? sweepPouchForce(String force) {
  if (force.isEmpty) return null;
  return (run, pouches, bot) {
    if (force == 'never_gear') {
      if (pouches[bot].kind != TowerPouchKind.gear) return bot;
      final other = pouches.indexWhere((p) => p.kind != TowerPouchKind.gear);
      return other >= 0 ? other : bot;
    }
    final i = pouches.indexWhere((p) => p.id == force);
    return i >= 0 ? i : bot;
  };
}

/// A policy of the speed sweep: the card to take (an index, or null to refuse)
/// from [run]'s table, given the bot's own pick [bot].
typedef SweepCustomPick = int? Function(
    TowerRun run, SimCharacter hero, TowerData data, int? bot);

Map<String, dynamic> sweepClimb(
    int seed,
    int heat,
    String policy,
    String unlocks,
    TowerProgress progress,
    String calling,
    TowerData data,
    bool resume,
    {int? rules,
    TowerBotCoins coins = TowerBotCoins.full,
    SweepCustomPick? custom,
    String? clanId}) {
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
      if (!seen.add(sweepGift(c))) {
        problem(
            'offer',
            'the gift ${sweepGift(c)} twice in ${[
              for (final x in run.offer) '${x.kind.name}:${x.id}'
            ]}');
        break;
      }
    }
    // (A table with no card is a floor that deals none: the player goes on.)
    // --- what was taken was granted ---
    // (A skill declined or replaced on its face is lost by design, its
    // ranks with it: towerLostSkillsOf in tower_skill_face.dart.)
    final lost = towerLostSkillsOf(run);
    for (final e in run.taken.entries) {
      final c = e.value;
      final owned = switch (c.kind) {
        TowerRewardKind.skill =>
          hero.unlockedSkillIds.contains(c.id) || lost.contains(c.id),
        TowerRewardKind.rankUp =>
          (hero.skillTiers[c.id] ?? 0) >= 1 || lost.contains(c.id),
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
      if (back.coins != run.coins ||
          back.coinsEarned != run.coinsEarned ||
          back.floor != run.floor ||
          back.health != run.health ||
          back.potions != run.potions ||
          back.heat != run.heat ||
          back.taken.length != run.taken.length) {
        problem(
            'resume',
            'the run differs after a save: coins ${back.coins}/${run.coins}, '
                'floor ${back.floor}/${run.floor}, health '
                '${back.health}/${run.health}, potions '
                '${back.potions}/${run.potions}');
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
    // was drawn under the card (with Hexborn taken, a Wound or a Spill
    // shows as the Hex it became: towerHexbornOutcome).
    if (gambled != null &&
        run.lastGamble != null &&
        run.lastGamble != towerHexbornOutcome(run, gambled!)) {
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
        'custom' => custom!(run, hero, data, sweepBotIndex(run, hero, data)),
        'rarehi' ||
        'rarelo' =>
          sweepRarityPick(policy, run, data, sweepBotIndex(run, hero, data)),
        'die' ||
        'spell' ||
        'gamble' =>
          sweepPreferring(policy, run, sweepBotIndex(run, hero, data)),
        _ => sweepBotIndex(run, hero, data),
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
      // Rules 7's pouches: the one opened, and all those dealt.
      if (run.pouch != null) 'pouch': run.pouch,
      if (run.pouches)
        'dealt': [for (final p in towerPouchesOf(run, data, hero: hero)) p.id],
      'cards': [for (final c in run.offer) c.kind.name],
      'ids': [for (final c in run.offer) c.id],
      'took': index == null || index >= run.offer.length
          ? null
          : run.offer[index].kind.name,
      'tookId': index == null || index >= run.offer.length
          ? null
          : run.offer[index].id,
    });
    return index;
  }

  final fights = <Map<String, dynamic>>[];
  final records = <Map<String, dynamic>>[];
  TowerRun? end;
  String? error;
  String? trace;
  // The foes' health as the curve scales it (ESTIMATE: the base health x the
  // chapter and floor curve and the calling's scale; no Elite, affix or
  // refight scaling): the damage a won fight dealt, with the rounds.
  final floorList = towerFloorsFor(seed, data.enemies,
      events: towerEventsLive,
      heat: heat,
      rules: rules ?? towerRulesLive,
      armour: armourMeterOn);
  int foeHp(int floor) {
    if (floor < 1 || floor > floorList.length) return 0;
    final fl = floorList[floor - 1];
    var hp = 0.0;
    for (final id in fl.enemyIds) {
      final e = data.enemies[id] as Map<String, dynamic>;
      hp += ((e['maxHealth'] as num?) ?? 0) *
          difficultyCurveFor(
                  chapter: fl.chapter,
                  zoneMultiplier: fl.extraFor(calling),
                  isBoss: isBossEnemy(id, e))
              .health;
    }
    return hp.round();
  }

  try {
    end = playTowerRun(
        onFight: (run, f) => fights.add({
              'foeHp': foeHp(f.floor),
              'floor': f.floor,
              'won': f.won,
              'rounds': f.rounds,
              'fled': f.fled,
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
        clanId: clanId,
        events: towerEventsLive,
        rules: rules ?? towerRulesLive,
        heat: heat,
        pouchChoice: sweepPouchChoice,
        coins: coins,
        perks: sweepPerks,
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
  // The clans study (E1): the pool, the clan sworn and on which floor, and
  // the standing with each clan at the end.
  rec['clanPool'] = run.clanPool;
  rec['sworn'] = run.mainClanId;
  rec['oathFloor'] = [
    for (final f in run.taken.keys.toList()..sort())
      if (run.taken[f]!.kind == TowerRewardKind.clanOath) f,
  ].firstOrNull;
  rec['standing'] = towerStandingOf(run, data);
  final endHero = towerHeroOf(run, data);
  rec['dieEnd'] = endHero.diceId;
  rec['diceOwned'] = endHero.ownedDice.keys.toList();
  // The specialisations the hero held at the end (its clan's, sworn on the
  // way): the armour meter's twists are a warrior's (Standfast, Vanguard...).
  rec['specs'] = towerHeroOf(run, data).specIds.toList()..sort();
  rec['floorsCleared'] = run.floorsCleared;
  rec['marks'] = run.marks;
  rec['coinsEarned'] = run.coinsEarned;
  rec['coinsLeft'] = run.coins;
  rec['setbacks'] = run.setbacks;
  rec['rerolls'] = run.rerolls.values.fold<int>(0, (a, b) => a + b);
  if (run.status == TowerStatus.won && run.floorsCleared != towerTopOf(run)) {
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

/// The card the bot's own rule takes from [run]'s table: the chain
/// playTowerRun follows when it is given no `choice` (the pouch's cards, the
/// purse pouch, round two's, the loot table's, the clans', then K4's spell
/// first). The sweep's `greedy`, so that what it measures is the bot.
int? sweepBotIndex(TowerRun run, SimCharacter hero, TowerData data) {
  // Rules 10's rare and fuse cards: taken by their own rules, else the plain
  // choice among the others (as playTowerRun does when it is given no choice).
  final hasRare = run.offer.any(towerIsRareCard);
  final rare = hasRare ? towerBotRareChoice(run, hero, data) : null;
  if (rare != null) return rare;
  final plain = hasRare
      ? run.copyWith(offer: [
          for (final c in run.offer)
            if (!towerIsRareCard(c)) c,
        ])
      : run;
  final index = plain.pouches && plain.table == TowerTableKind.levelUp
      ? towerBotPouchCardChoice(plain, hero, data)
      : plain.pouch == TowerPouchKind.purse.name
          ? towerBotPurseChoice(plain, hero, data: data)
          : towerRoundTwoOf(plain.rules)
              ? towerBotRoundTwoChoice(plain, hero, data)
              : plain.table == TowerTableKind.loot
                  ? towerBotLootChoice(plain, hero, data)
                  : towerBotChoice(plain, clans: data.clans);
  return towerBotSpellFirst(plain, hero, index);
}

/// The rarity study (TOWER_SWEEP_RARITY=kind:floorFrom-floorTo): on those
/// floors, among the table's cards of that kind (skill or gear), the rarest
/// ('rarehi') or the most common ('rarelo'); elsewhere, or with none, the
/// bot's own pick.
String sweepRarityKind = 'skill';
int sweepRarityFrom = 1;
int sweepRarityTo = 10;

int? sweepRarityPick(String policy, TowerRun run, TowerData data, int? bot) {
  if (run.floor < sweepRarityFrom || run.floor > sweepRarityTo) return bot;
  final kind =
      sweepRarityKind == 'gear' ? TowerRewardKind.gear : TowerRewardKind.skill;
  int? best;
  int? bestRarity;
  for (var i = 0; i < run.offer.length; i++) {
    final c = run.offer[i];
    if (c.kind != kind) continue;
    final r = towerCardRarityOf(c, data);
    if (best == null ||
        (policy == 'rarehi' ? r > bestRarity! : r < bestRarity!)) {
      best = i;
      bestRarity = r;
    }
  }
  return best ?? bot;
}

/// [policy] (`die`, `spell`, `gamble`): the first card of that kind when the
/// table deals one, else [greedy] (the bot's own pick).
int? sweepPreferring(String policy, TowerRun run, int? greedy) {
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
