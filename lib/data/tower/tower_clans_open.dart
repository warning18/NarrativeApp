// The Tower's clans from the hero, as in the story (the user's request of
// 5 December 2026, the union picked): every clan open from the start, a
// climb's pool the story's "first courtiers" for its race and calling, the
// clans behind its people's heritage or its calling's branches (3 to 5),
// read off the same ClanAffinityMatrix (clan_affinity.dart). No clan is
// bought with Ash Marks. A trial, off by default: off, the pool is the
// record's (TowerProgress.clans: the start's three and the clans bought).
// A climb keeps the pool it began with (TowerRun.clanPool, saved).

import 'package:flutter/foundation.dart' show visibleForTesting;

import '../clan_affinity.dart' show buildAffinityMatrix;
import 'tower_hero.dart' show TowerData;
import 'tower_progress.dart';
import 'tower_tables.dart';

const bool towerClansOpenLive = false;
@visibleForTesting
bool? towerClansOpenOverride;
bool get towerClansOpenOn => towerClansOpenOverride ?? towerClansOpenLive;

/// The clans the story's matrix puts behind [raceId] or [professionId]
/// (ChoiceBook.firstCourtiers' set), in the Tower's clan order.
List<String> towerClanPoolOf(
    String raceId, String professionId, TowerData data) {
  final matrix = buildAffinityMatrix(
      data: data.clanData,
      skillTrees: data.skillTrees,
      raceIds: [raceId],
      professionIds: [professionId]);
  final backed = {
    ...matrix.clansOfRace(raceId),
    ...matrix.clansOfProfession(professionId),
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

/// Whether unlock [unlock] is offered in the Ash Marks shop: a clan's
/// unlock is not with the trial [on] (every clan opens with the hero who
/// fits it).
bool towerUnlockOffered(TowerUnlock unlock, {bool? on}) =>
    unlock.kind != TowerUnlockKind.clan || !(on ?? towerClansOpenOn);
