// The Bastion Carver's die as the fight rolls it (#1902), for the Tower's
// pages: from floor 2 its first Guard is Carved (1 more), from floor 3
// Bastion Slam takes Heavy Blow's face (on the new dice, failing that the
// last plain Attack). The fight puts them on at its start
// (carver_bastion.dart, bastionFaces); the pages read the same function so
// they show what will be rolled.
import '../../combat/carver_bastion.dart';
import '../../data/sim_combat.dart' show SimCharacter;
import '../../data/tower/tower_run.dart';

/// The Bastion kit [hero] fights with on [run]'s floor (none for another
/// calling).
Set<BastionSkill> towerBastionKitOf(TowerRun run, SimCharacter hero) =>
    carverBastionFor(hero.professionId)
        ? bastionKitAt(run.floor)
        : const <BastionSkill>{};

/// [faces] as the fight rolls them for a hero holding [kit], the skills
/// [assignments] set on them; [faces] itself when the kit changes nothing.
List<Map<String, dynamic>> towerFacesAsRolled(
  List<Map<String, dynamic>> faces,
  Map<String, String> assignments,
  Set<BastionSkill> kit,
) =>
    kit.isEmpty ? faces : bastionFaces(faces, assignments, kit);

/// Where Bastion Slam goes when a skill is placed on face [at]: null when the
/// Slam is not on that face (nothing to say), -1 when it is lost, else the
/// face it moves to.
int? towerSlamAfterPlacing(
  List<Map<String, dynamic>> faces,
  Map<String, String> assignments,
  Set<BastionSkill> kit,
  int at, {
  required String skillId,
}) {
  if (!kit.contains(BastionSkill.bastionSlam)) return null;
  if (bastionSlamFace(faces, assignments) != at) return null;
  return bastionSlamFace(faces, {...assignments, '$at': skillId});
}
