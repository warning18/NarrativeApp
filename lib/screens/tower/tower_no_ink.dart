// The warning a die without an Ink face carries for a hero who casts
// (#1861): their spells are paid from the die's Ink faces, so a die with none
// pays none of them. Shown on an oath's die, on a die's card and under its
// "Fight with" button; never to a hero with no spell.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_hero.dart' show TowerData, towerHeroOf;
import '../../data/tower/tower_rewards.dart' show towerDieHasInk;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../l10n/app_strings.dart';

/// The line for die [dieId], or null when it has an Ink face or the hero
/// casts no spell.
String? towerNoInkLine(
    WidgetRef ref, TowerRun run, TowerData data, String dieId) {
  if (towerDieHasInk(dieId, data.dice)) return null;
  if (towerHeroOf(run, data).knownSpells.isEmpty) return null;
  return tr(ref, 'tower_die_no_ink');
}
