// The basic faces as skills, as the screens show them (v2.10.280, the user's
// answer of 9 December 2026: "turn on and build", the picture of
// docs/ux-shots/round-basic-faces): a numbered face (Attack, Defend, Heal,
// Mana) keeps its number and wears a small badge of its basic skill (Strike,
// Guard, Mend, Focus), ringed in gold once the skill has a rank. The rules
// are Core's (tower_basic_skills.dart, TowerRun.basicSkills); this only reads
// them: nothing here computes a number the engine does not.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/tower/tower_basic_skills.dart' show basicSkillsOf;
import '../../data/tower/tower_hero.dart' show towerHeroOf;
import 'tower_providers.dart' show towerDataProvider, towerProvider;

/// A basic skill a numbered face plays and its rank now.
typedef TowerBasicMark = ({String skillId, int rank});

/// The basic skill of each numbered face type of the climb in hand
/// ('Attack' -> basic_strike, ...), with its rank; empty when the climb plays
/// without basic skills (or none is in hand).
final towerBasicMarksProvider = Provider<Map<String, TowerBasicMark>>((ref) {
  final run = ref.watch(towerProvider).value?.run;
  final data = ref.watch(towerDataProvider).value;
  if (run == null || data == null || !run.basicSkills) return const {};
  final tiers = towerHeroOf(run, data).skillTiers;
  return {
    for (final MapEntry(:key, :value) in basicSkillsOf(data.skills).entries)
      key: (skillId: value, rank: tiers[value] ?? 0),
  };
});

/// The words of what a rank of a basic skill adds to its faces, by the skill's
/// face type: the unit under the number ("damage", "block", "health", "mana").
String towerBasicUnitKey(String faceType) =>
    'tower_basic_unit_${faceType.toLowerCase()}';
