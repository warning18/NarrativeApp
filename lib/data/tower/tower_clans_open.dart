// The Tower's clans from the hero, as in the story (the user's request of
// 5 December 2026, the union picked): every clan open from the start, a
// climb's pool the story's "first courtiers" for its race and calling, the
// clans behind its people's heritage or its calling's branches (3 to 5),
// read off the same ClanAffinityMatrix (clan_affinity.dart). No clan is
// bought with Ash Marks. A trial, off by default: off, the pool is the
// record's (TowerProgress.clans: the start's three and the clans bought).
// A climb keeps the pool it began with (TowerRun.clanPool, saved).
//
// Its sibling (the user's request of 5 December 2026): every calling open
// from the first climb, for every people (towerCallingsOpenOn); the
// cleric's and the ranger's unlocks are then not sold. A rule of the game
// since v2.10.236 (the user's call of 7 December 2026); the marks paid for
// them are given back once (TowerProgress.withCallingsRefunded).

import 'tower_oath_terms.dart' show towerOathsSetAside;
import 'package:flutter/foundation.dart' show visibleForTesting;

import '../clan_affinity.dart' show buildAffinityMatrix;
import 'tower_clan_rank.dart' show towerClanRanksFor, towerClanStartOathsOf;
import 'tower_hero.dart' show TowerData;
import 'tower_progress.dart';
import 'tower_run.dart' show towerClanOathPaceOn;
import 'tower_tables.dart';

const bool towerClansOpenLive =
    true; // A rule of the game since v2.10.201 (the user's call).
@visibleForTesting
bool? towerClansOpenOverride;
bool get towerClansOpenOn => towerClansOpenOverride ?? towerClansOpenLive;

const bool towerCallingsOpenLive =
    true; // A rule of the game since v2.10.236 (the user's call).
@visibleForTesting
bool? towerCallingsOpenOverride;
bool get towerCallingsOpenOn =>
    towerCallingsOpenOverride ?? towerCallingsOpenLive;

/// The callings a new climb may take: all of [professions] (the game's,
/// TowerData.professions' ids) with the trial [on], else [progress]' (the
/// start's three and those bought).
Set<String> towerOpenCallingsFor(
        TowerProgress progress, Iterable<String> professions,
        {bool? on}) =>
    (on ?? towerCallingsOpenOn) ? professions.toSet() : progress.professions;

/// The four heroes the matrix gives only three clans, each courted by a
/// fourth (v2.10.447, the user's go on the clans study; Narrative's lore
/// picks, docs/proposals/tower-complexity-by-floor.md section 5). A climb
/// keeps the pool it began with (TowerRun.clanPool), so a climb under way
/// keeps its three.
const Map<String, String> towerFourthClans = {
  'dwarf:warrior': 'crows',
  'elf:rogue': 'vigil',
  'human:cleric': 'crows',
  'human:mage': 'mire',
};

/// The clans the story's matrix puts behind [raceId] or [professionId]
/// (ChoiceBook.firstCourtiers' set), with [towerFourthClans]' (unless
/// [fourth] is false; on with the oath's own pace, new climbs only), in the
/// Tower's clan order.
List<String> towerClanPoolOf(String raceId, String professionId, TowerData data,
    {bool fourth = towerClanOathPaceOn}) {
  final matrix = buildAffinityMatrix(
      data: data.clanData,
      skillTrees: data.skillTrees,
      raceIds: [raceId],
      professionIds: [professionId]);
  final backed = {
    ...matrix.clansOfRace(raceId),
    ...matrix.clansOfProfession(professionId),
    if (fourth && towerFourthClans['$raceId:$professionId'] != null)
      towerFourthClans['$raceId:$professionId']!,
  };
  return [
    for (final c in towerClans)
      if (backed.contains(c)) c,
  ];
}

/// The pool a new climb of [raceId] [professionId] starts with: the hero's
/// clans ([towerClanPoolOf]) with the trial [on], else [progress]' clans.
List<String> towerStartPoolFor(TowerProgress progress, String raceId,
        String professionId, TowerData data,
        {bool? on}) =>
    (on ?? towerClansOpenOn)
        ? towerClanPoolOf(raceId, professionId, data)
        : [
            for (final c in towerClans)
              if (progress.clans.contains(c)) c,
          ];

/// The clans a new climb of [raceId] [professionId] may start sworn to
/// (clan rank 4, tower_clan_rank.dart): the ranked clans of the climb's own
/// pool ([towerStartPoolFor]). The start screen offers these and the climb
/// keeps the one picked only among them (the December review: the sheet
/// read the record's clans, so some oaths were dropped and some never
/// offered). [clansOpen] and [ranked] as towerStartPoolFor's and
/// towerClanRanksFor's switches.
List<String> towerStartOathsFor(TowerProgress progress, String raceId,
        String professionId, TowerData data,
        {bool? clansOpen, bool ranked = true}) =>
    towerClanStartOathsOf(towerClanRanksFor(progress.favour, on: ranked),
        pool: towerStartPoolFor(progress, raceId, professionId, data,
            on: clansOpen),
        // A new climb plays the live rules: rules 38 sets oaths aside.
        setAside: towerRulesLive >= towerOathTermsRules
            ? towerOathsSetAside
            : const {});

/// Whether unlock [unlock] is offered in the Ash Marks shop: not a clan's
/// with the clans open ([on], towerClansOpenOn: every clan opens with the
/// hero who fits it), nor a calling's with the callings open ([callings],
/// towerCallingsOpenOn: every calling is open).
bool towerUnlockOffered(TowerUnlock unlock, {bool? on, bool? callings}) =>
    switch (unlock.kind) {
      TowerUnlockKind.clan => !(on ?? towerClansOpenOn),
      TowerUnlockKind.profession => !(callings ?? towerCallingsOpenOn),
      _ => true,
    };
