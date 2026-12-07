// "Try the armour meter" (UX-2): a Settings switch that turns the armour
// meter on for this phone before the game flips it (armourMeterLive), so the
// user can try it in the Tower and in story fights. It only sets
// armourMeterOverride (combat/armour_meter.dart), which a new climb and every
// new fight already read through [armourMeterOn]; a climb under way keeps its
// own switch (TowerRun.armourMeter). Saved with the other settings; off by
// default.
import 'package:flutter_riverpod/legacy.dart';

import '../../combat/armour_meter.dart' show armourMeterOverride;
import '../../providers/combat_settings_provider.dart'
    show PersistedFlagNotifier;

class ArmourTryNotifier extends PersistedFlagNotifier {
  ArmourTryNotifier() : super('armour_meter_try', defaultValue: false) {
    loaded.then((_) => _apply());
  }

  /// Whether this setting is what turned the meter on (so off puts it back
  /// to the game's own switch, and leaves a test's override alone).
  bool _mine = false;

  void _apply() {
    if (!mounted) return;
    if (state) {
      armourMeterOverride = true;
      _mine = true;
    } else if (_mine) {
      armourMeterOverride = null;
      _mine = false;
    }
  }

  @override
  Future<void> setEnabled(bool enabled) async {
    await super.setEnabled(enabled);
    _apply();
  }
}

final armourTryProvider = StateNotifierProvider<ArmourTryNotifier, bool>(
    (ref) => ArmourTryNotifier());
