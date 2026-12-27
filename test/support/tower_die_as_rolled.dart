// QA: the die in play of a Tower climb as its next fight rolls it, the one
// truth of the guards on the Dice tab and on the place step.
import 'package:narrative_data_app/combat/carver_bastion.dart'
    show bastionFaces, bastionKitAt, carverBastionFor;
import 'package:narrative_data_app/combat/dice_faces.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_session.dart';

/// The faces of [run]'s die in play and the skills kept on them, as
/// fight_setup.dart builds them: limitedFaceAssignments over the session's
/// diceSkillAssignments, then a Bastion Carver's own faces (#1902: the first
/// Guard carved from floor 2, Bastion Slam from floor 3; the run already
/// stands on the floor it fights next). What a face casts is
/// `faceSkillId(faces[i], kept['$i'])`.
({List<Map<String, dynamic>> faces, Map<String, String> kept}) dieAsRolled(
  TowerRun run,
  TowerData data,
) {
  final hero = towerHeroOf(run, data);
  final session = towerSessionOf(run, data, hero: hero);
  final die = session.equippedDiceId!;
  final faces = hero.ownedDice[die]!;
  final kept = limitedFaceAssignments(
    data.facesOf(die),
    session.diceSkillAssignments[die] ?? const {},
    data.skills,
  );
  return (
    faces: carverBastionFor(run.professionId)
        ? bastionFaces(faces, kept, bastionKitAt(run.floor))
        : faces,
    kept: kept,
  );
}
