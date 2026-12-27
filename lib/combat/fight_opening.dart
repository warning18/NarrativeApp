// The fight's opening, one function for every fight (QA's audit A4, the
// user's go of 5 December 2026, answer 2a): the Elite roll, the doctrine
// and the affixes, in the draws' own order, and a clan die's Resonance.
// The played fight (fight_setup.dart), the Tower's bot (tower_bot.dart) and
// the story's simulator (sim_engine.dart) call them. Each keeps its own
// stat scaling and its rounding (the user's answer: nothing moves).

import 'dart:math';

import '../data/factions.dart' show ClanData, PoliticsState;
import 'clan_dice.dart';
import 'combat_engine.dart' show isBossEnemy, isRandomDrawEnemy;
import 'doctrine.dart';
import 'enemy_affix.dart';

/// Whether a fight of [enemies] (id and record, in fight order) is Elite:
/// a lone foe, forced ([forceElite]) or, a random-draw foe with no
/// [forcedAffixes], one draw of [random] under [chance]. No draw otherwise.
bool rollFightElite({
  required List<MapEntry<String, Map<String, dynamic>>> enemies,
  required bool forceElite,
  required bool forcedAffixes,
  required double chance,
  required Random random,
}) =>
    enemies.length == 1 &&
    (forceElite ||
        (isRandomDrawEnemy(enemies.first.key) &&
            !forcedAffixes &&
            random.nextDouble() < chance));

/// The doctrine [enemies] fight under (none with [noDoctrine]) and each
/// foe's affixes, rolled with [random] (doctrineForFight, then
/// rollEncounterAffixes with the doctrine's taste); [forcedAffixes], when
/// any, are the first foe's. A [lesson] rolls none and draws nothing.
({Doctrine? doctrine, List<List<EnemyAffix>> affixes}) rollFightAffixes({
  required List<MapEntry<String, Map<String, dynamic>>> enemies,
  required bool elite,
  required Random random,
  List<EnemyAffix> forcedAffixes = const [],
  bool lesson = false,
  bool noDoctrine = false,
}) {
  final factions = [
    for (final e in enemies) e.value['faction']?.toString() ?? '',
  ];
  final doctrine = lesson || noDoctrine
      ? null
      : doctrineForFight(
          factions: factions,
          isBoss: [for (final e in enemies) isBossEnemy(e.key, e.value)],
        );
  final affixes = lesson
      ? [for (final _ in enemies) <EnemyAffix>[]]
      : rollEncounterAffixes(
          enemyIds: [for (final e in enemies) e.key],
          isElite: elite,
          random: random,
          tastes: [
            for (final faction in factions)
              if (doctrine != null && faction == doctrine.factionId)
                doctrine.affixes
              else
                const <EnemyAffix>[],
          ],
        );
  if (forcedAffixes.isNotEmpty) affixes[0] = forcedAffixes;
  return (doctrine: doctrine, affixes: affixes);
}

/// [faces] of [die] as they roll this fight for a character of [politics]
/// ([clans]: the clans' tables): a clan's die with its Resonance lit counts
/// its low faces one more (clan_dice.dart). The Resonance, for the tray.
({List<Map<String, dynamic>> faces, Resonance resonance}) resonatingFaces(
  List<Map<String, dynamic>> faces,
  Map<String, dynamic>? die, {
  required PoliticsState politics,
  required ClanData clans,
  List<Map<String, dynamic>>? raw,
}) {
  final resonance = resonanceOf(die, politics: politics, data: clans);
  return (
    faces: resonance == Resonance.lit ? resonantFaces(faces, raw: raw) : faces,
    resonance: resonance,
  );
}
