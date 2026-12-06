// "Try the Green Descent" (UX-2): a Settings switch that turns the Descent on
// for this phone before the game flips it (descentLive), so the user can try
// its entry and its run. It only sets descentOverride (tower_descent.dart),
// which every screen already reads through [descentOn]; saved with the other
// settings. Off by default.
import 'package:flutter_riverpod/legacy.dart';

import '../../data/tower/tower_descent.dart' show descentOverride;
import '../../providers/combat_settings_provider.dart'
    show PersistedFlagNotifier;

class DescentTryNotifier extends PersistedFlagNotifier {
  DescentTryNotifier() : super('descent_try', defaultValue: false) {
    loaded.then((_) => _apply());
  }

  /// Whether this setting is what turned the Descent on (so off puts it back
  /// to the game's own switch, and leaves a test's override alone).
  bool _mine = false;

  void _apply() {
    if (!mounted) return;
    if (state) {
      descentOverride = true;
      _mine = true;
    } else if (_mine) {
      descentOverride = null;
      _mine = false;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    await super.setEnabled(enabled);
    _apply();
  }
}

final descentTryProvider = StateNotifierProvider<DescentTryNotifier, bool>(
    (ref) => DescentTryNotifier());
