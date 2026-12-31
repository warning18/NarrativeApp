// The oaths of rules 38 as a run plays them (tower_oath_terms.dart: the
// terms themselves; docs/proposals/tower-oaths-v2.md).

import 'tower_oath_terms.dart';
import 'tower_run.dart';

export 'tower_oath_terms.dart';

/// The oath [run] fights under on [floor] (the one it stands on by
/// default): its main clan's, at the level of that floor; null before rules
/// 38 (TowerRun.oathTerms) or with no oath sworn.
TowerOathTerms? towerOathTermsOf(TowerRun run, {int? floor}) {
  if (!run.oathTerms) return null;
  final oath = towerOathOf(run.mainClanId);
  if (oath == null) return null;
  return TowerOathTerms.of(
      oath, towerOathLevelAt(floor ?? run.floor, descent: run.isDescent));
}

/// What [run]'s floor panel shows of its oath, null with none (rules 38).
TowerOathView? towerOathViewOf(TowerRun run) => towerOathTermsOf(run)
    ?.view(nextGrowth: towerOathNextGrowth(run.floor, descent: run.isDescent));
