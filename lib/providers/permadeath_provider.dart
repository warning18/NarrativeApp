import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _permadeathPrefsKey = 'permadeath_enabled';

class _PermadeathNotifier extends StateNotifier<bool> {
  _PermadeathNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_permadeathPrefsKey) ?? false;
  }

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_permadeathPrefsKey, enabled);
  }
}

/// Whether losing a fight resets the player to the start of the story
/// (keeping level, XP, gold and stats; losing items, the skill build back
/// to the starter skills, signs, standing and titles: see
/// `applyPermadeath`). Off by default; persisted via [SharedPreferences].
final permadeathEnabledProvider =
    StateNotifierProvider<_PermadeathNotifier, bool>(
      (ref) => _PermadeathNotifier(),
    );
