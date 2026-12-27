// What the player has seen arrive (the user's yes of 26 December, no sentence:
// a gold dot on the button that opens something new, a gold tag on the row
// that arrived). A spell that opened on a floor is new until the list was
// opened once; the ids are kept in the save, so a restart does not bring the
// dot back. Looks only: what opens, and when, is Core's.
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String newThingsSeenKey = 'new_things_seen_v1';

/// The ids seen so far; null until the save has been read.
final newThingsSeenProvider =
    StateNotifierProvider<NewThingsSeen, Set<String>?>(
        (ref) => NewThingsSeen());

class NewThingsSeen extends StateNotifier<Set<String>?> {
  NewThingsSeen() : super(null) {
    _load();
  }

  /// No save yet: a first climb, or a player who predates the dots.
  bool absent = false;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    absent = !prefs.containsKey(newThingsSeenKey);
    state = {...?prefs.getStringList(newThingsSeenKey)};
  }

  /// A player who was already past the first floors when the dots came knows
  /// what they hold: [ids] are seen at once, silently (no save yet, floor 3
  /// or higher), so nothing they have had a long time is tagged new.
  void seedVeteran(Iterable<String> ids) {
    if (!absent) return;
    absent = false;
    markSeen(ids);
  }

  /// The player has had [ids] in view.
  Future<void> markSeen(Iterable<String> ids) async {
    final now = state;
    if (now == null) return;
    absent = false;
    final next = {...now, ...ids};
    if (next.length == now.length && now.isNotEmpty) return;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(newThingsSeenKey, next.toList()..sort());
  }
}
