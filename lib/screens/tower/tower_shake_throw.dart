// Shake to throw (v2.10.450, the user's request): in a Tower fight, with
// the setting on (shakeToThrowProvider), a shake throws the die exactly as
// the "Roll Dice" button does. This widget only listens and says "a shake";
// the fight decides whether a throw is possible ([armed]) and throws with
// the button's own code. It takes no room on the screen.
//
// It listens to the accelerometer only while the setting is on, [armed] is
// true and the app is in front: a paused app, a sheet over the fight, the
// foes' turn or a rolled die stop it. No sensor, or an error: it stops,
// and nothing else changes (the button stays).

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show HapticFeedback;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/shake_detector.dart';
import '../../providers/combat_settings_provider.dart'
    show shakeToThrowProvider;
import '../../providers/shake_sensor_provider.dart';

/// Listens for one shake while [armed]; [onShake] is called once per shake
/// (a light vibration with it).
class TowerShakeThrow extends ConsumerStatefulWidget {
  const TowerShakeThrow(
      {super.key, required this.armed, required this.onShake});

  /// Whether a throw is possible now (the round's first, the button active,
  /// nothing over the fight).
  final bool armed;

  /// The throw (the button's).
  final VoidCallback onShake;

  @override
  ConsumerState<TowerShakeThrow> createState() => _TowerShakeThrowState();
}

class _TowerShakeThrowState extends ConsumerState<TowerShakeThrow>
    with WidgetsBindingObserver {
  final ShakeDetector _detector = ShakeDetector();
  StreamSubscription<ShakeSample>? _sub;
  bool _resumed = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _resumed = state == AppLifecycleState.resumed;
    _sync();
  }

  @override
  void didUpdateWidget(TowerShakeThrow old) {
    super.didUpdateWidget(old);
    _sync();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stop();
    super.dispose();
  }

  bool get _wanted =>
      !_failed && _resumed && widget.armed && ref.read(shakeToThrowProvider);

  void _sync() {
    if (_wanted) {
      _start();
    } else {
      _stop();
    }
  }

  void _start() {
    if (_sub != null) return;
    // A fresh listen: jolts from before (the last throw) never count.
    _detector.reset();
    try {
      _sub = ref.read(shakeSensorProvider).samples().listen(_onSample,
          onError: (Object _) => _fail(), cancelOnError: true);
    } catch (_) {
      _fail();
    }
  }

  void _stop() {
    _sub?.cancel();
    _sub = null;
  }

  void _fail() {
    _failed = true;
    _stop();
  }

  void _onSample(ShakeSample s) {
    if (!_detector.add(s) || !_wanted) return;
    HapticFeedback.lightImpact();
    widget.onShake();
  }

  @override
  Widget build(BuildContext context) {
    // The setting changed while the fight is open: listen, or stop.
    ref.listen<bool>(shakeToThrowProvider, (_, __) => _sync());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
    return const SizedBox.shrink();
  }
}
