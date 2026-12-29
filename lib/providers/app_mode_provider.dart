import 'package:flutter_riverpod/flutter_riverpod.dart' show Ref;
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _appModePrefsKey = 'app_mode';

/// Edit mode is the full authoring app (Story/Play/Map/Generate/Data,
/// node editing, GitHub sync, dev tools). In-Game mode is an enclosed,
/// player-only experience — just Story and Play, with every authoring
/// affordance hidden — for handing the app to someone who should only play
/// it, not edit it.
enum AppMode { edit, inGame }

class AppModeNotifier extends StateNotifier<AppMode> {
  AppModeNotifier([this._ref]) : super(AppMode.edit) {
    _load();
  }

  final Ref? _ref;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_appModePrefsKey);
    if (saved == AppMode.inGame.name) {
      state = AppMode.inGame;
    }
    _chosen(saved == AppMode.edit.name);
  }

  Future<void> setMode(AppMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_appModePrefsKey, mode.name);
    state = mode;
    _chosen(mode == AppMode.edit);
  }

  void _chosen(bool edit) {
    if (!mounted) return;
    _ref?.read(appEditChosenProvider.notifier).state = edit;
  }
}

final appModeProvider = StateNotifierProvider<AppModeNotifier, AppMode>(
  AppModeNotifier.new,
);

/// Whether edit mode was chosen in Settings (saved), not only the app's
/// default: the Tower and the Descent hide edit mode's tools from a player
/// who never turned it on (the December review: the fight's win button).
final appEditChosenProvider = StateProvider<bool>((ref) => false);
