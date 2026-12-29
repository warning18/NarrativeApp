// The last hero a player climbed with (UX-3's page changes, 29 December
// 2026): their people, their calling and their look, saved as a climb
// begins, so a returning player opens on the Tower with that hero already
// picked. The people and the calling keep the keys the start screen has used
// since v2.10.145 (tower_last_race, tower_last_calling), so a player who
// climbed before keeps theirs; the look is new.

import 'package:shared_preferences/shared_preferences.dart';

/// The start screen's keys (race_profession_screen.dart, v2.10.145).
const String towerLastRaceKey = 'tower_last_race';
const String towerLastCallingKey = 'tower_last_calling';

/// The hero's look: an id the page gives it ('' for none).
const String towerLastLookKey = 'tower_last_look';

/// The last hero: [raceId], [professionId] and [look] ('' for none).
class TowerLastHero {
  const TowerLastHero({
    required this.raceId,
    required this.professionId,
    this.look = '',
  });

  final String raceId;
  final String professionId;
  final String look;

  /// The saved hero in [prefs], or null when no people and calling were
  /// saved (a first visit).
  static TowerLastHero? readFrom(SharedPreferences prefs) {
    final race = prefs.getString(towerLastRaceKey);
    final calling = prefs.getString(towerLastCallingKey);
    if (race == null || race.isEmpty || calling == null || calling.isEmpty) {
      return null;
    }
    return TowerLastHero(
      raceId: race,
      professionId: calling,
      look: prefs.getString(towerLastLookKey) ?? '',
    );
  }

  /// Saves this hero in [prefs] (the look removed when it is '').
  Future<void> writeTo(SharedPreferences prefs) async {
    await prefs.setString(towerLastRaceKey, raceId);
    await prefs.setString(towerLastCallingKey, professionId);
    if (look.isEmpty) {
      await prefs.remove(towerLastLookKey);
    } else {
      await prefs.setString(towerLastLookKey, look);
    }
  }

  /// The saved hero, or null on a first visit.
  static Future<TowerLastHero?> load() async =>
      readFrom(await SharedPreferences.getInstance());

  /// Saves this hero.
  Future<void> save() async => writeTo(await SharedPreferences.getInstance());

  @override
  bool operator ==(Object other) =>
      other is TowerLastHero &&
      other.raceId == raceId &&
      other.professionId == professionId &&
      other.look == look;

  @override
  int get hashCode => Object.hash(raceId, professionId, look);

  @override
  String toString() => 'TowerLastHero($raceId, $professionId, $look)';
}
