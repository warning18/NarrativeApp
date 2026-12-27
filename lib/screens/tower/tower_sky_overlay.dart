// The Tower's sky over its floors (UX-2): the layers of a floor's weather (a
// storm, or the drizzle, ash and dust that drift between the pieces), moving
// the way story mode's weather does (data/climate.dart: clouds and falls that
// swell and ease as time goes by, never a snap):
//
//  - between two floors the old sky eases out as the new one eases in (about
//    a second and a half), so rain thins into fog and dust settles before
//    ash instead of the layers popping;
//  - within a floor the fall drifts: its strength rises and falls slowly
//    (a drizzle that swells, a lull), on a smooth noise of the run's seed and
//    the clock;
//  - a storm builds up on entry (the streaks thicken, the wind rises, then
//    the lightning), instead of starting at full.
//
// A look only: it reads the sky of tower_sky.dart and changes no rule. Under
// reduce motion the layers are not drawn (as before) and nothing here runs.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../data/climate.dart' show WeatherKind;
import 'ink/ink_storm.dart';
import 'tower_sky.dart';

/// Seconds a sky takes to ease in over the one before it.
const double towerSkyEaseSeconds = 1.5;

/// Seconds a storm takes to build up on entry.
const double towerStormBuildSeconds = 5;

/// The least and the most a drifting fall shows of its strength: a lull never
/// empties the sky.
const double towerFallLow = 0.55;

/// How long, in seconds, the fall's drift takes to go from one swell to the
/// next, about.
const double towerFallDriftSeconds = 22;

double _smooth(double x) {
  final t = x.clamp(0.0, 1.0);
  return t * t * (3 - 2 * t);
}

double _hash(int n) {
  var h = n * 374761393 + 668265263;
  h = (h ^ (h >> 13)) * 1274126177;
  h = h ^ (h >> 16);
  return (h & 0xFFFF) / 0xFFFF;
}

/// The strength of a fall of the run [seed] at [seconds]: between
/// [towerFallLow] and 1, a smooth noise (value noise on a slow clock), the
/// same every time it is asked.
double towerFallDrift(int seed, double seconds) {
  final x = seconds / towerFallDriftSeconds;
  final i = x.floor();
  final f = _smooth(x - i);
  final a = _hash(seed * 31 + i), b = _hash(seed * 31 + i + 1);
  return towerFallLow + (1 - towerFallLow) * (a + (b - a) * f);
}

/// How built a storm is [seconds] after it began: 0 to 1, slowly at first.
double towerStormBuild(double seconds) =>
    _smooth(seconds / towerStormBuildSeconds);

/// What a sky shows in the overlay: a storm, a drizzle of one kind, or
/// nothing (a clear or foggy floor).
enum _Layer { none, storm, sand, rain, ash, dust }

_Layer _layerOf(TowerSky? sky, bool drift) {
  if (sky == null) return _Layer.none;
  if (sky.storm) return sky.sandstorm ? _Layer.sand : _Layer.storm;
  if (!drift || !towerDriftOn) return _Layer.none;
  return switch (sky.kind) {
    WeatherKind.rain => _Layer.rain,
    WeatherKind.ash => _Layer.ash,
    WeatherKind.dust => _Layer.dust,
    _ => _Layer.none,
  };
}

class TowerSkyOverlay extends StatefulWidget {
  const TowerSkyOverlay({
    super.key,
    required this.sky,
    required this.seed,
    required this.floor,
    this.drift = true,
  });

  final TowerSky? sky;
  final int seed;
  final int floor;

  /// Whether the drizzle layers show at all (the picture's switch).
  final bool drift;

  @override
  State<TowerSkyOverlay> createState() => _TowerSkyOverlayState();
}

class _TowerSkyOverlayState extends State<TowerSkyOverlay>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;

  /// Seconds since this overlay mounted.
  final ValueNotifier<double> _now = ValueNotifier(0);

  /// The sky that eased out, and when the current one began (seconds).
  _Layer _before = _Layer.none;
  int _beforeSeed = 0;
  double _since = -1000;
  double _eased = -1000;

  late _Layer _layer;

  @override
  void initState() {
    super.initState();
    _layer = _layerOf(widget.sky, widget.drift);
    _since = 0;
    _ticker = createTicker((d) {
      final t = d.inMicroseconds / 1e6;
      _now.value = t;
      // Done easing: the old sky goes, and the clock stops when there is
      // nothing left that moves.
      if (_before != _Layer.none && t - _eased >= towerSkyEaseSeconds) {
        setState(() => _before = _Layer.none);
      }
    });
    if (_layer != _Layer.none) _ticker.start();
  }

  @override
  void didUpdateWidget(TowerSkyOverlay old) {
    super.didUpdateWidget(old);
    final next = _layerOf(widget.sky, widget.drift);
    if (next == _layer && widget.floor == old.floor) return;
    if (next == _layer) {
      // The same sky on another floor: it carries on, no ease.
      return;
    }
    // Another sky: the one that was eases out while the new one eases in.
    final t = _now.value;
    _before = _layer;
    _beforeSeed = old.seed + old.floor;
    _layer = next;
    _eased = t;
    _since = t;
    if (!_ticker.isActive) _ticker.start();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _now.dispose();
    super.dispose();
  }

  Widget _layerWidget(_Layer layer, int seed, double t, double enter) {
    final life = layer == _Layer.storm || layer == _Layer.sand
        ? towerStormBuild(t - _since)
        : 1.0;
    switch (layer) {
      case _Layer.none:
        return const SizedBox.shrink();
      case _Layer.storm:
        return InkStormLayer(seed: seed, intensity: life);
      case _Layer.sand:
        return InkStormLayer(seed: seed, sand: true, intensity: life);
      case _Layer.rain:
        return const InkDriftLayer(kind: WeatherKind.rain);
      case _Layer.ash:
        return const InkDriftLayer(kind: WeatherKind.ash);
      case _Layer.dust:
        return const InkDriftLayer(kind: WeatherKind.dust);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_layer == _Layer.none && _before == _Layer.none) {
      return const SizedBox.shrink();
    }
    final seed = widget.seed + widget.floor;
    return ValueListenableBuilder<double>(
      valueListenable: _now,
      builder: (context, t, _) {
        final enter = _smooth((t - _since) / towerSkyEaseSeconds);
        final drifting = towerFallDrift(widget.seed, t);
        // A storm's strength is its build; a drizzle's is the drift.
        double strength(_Layer l) => l == _Layer.storm || l == _Layer.sand
            ? 0.3 + 0.7 * towerStormBuild(t - _since)
            : drifting;
        return Stack(
          fit: StackFit.passthrough,
          children: [
            if (_before != _Layer.none)
              Opacity(
                opacity: ((1 - enter) * strength(_before)).clamp(0.0, 1.0),
                child: _layerWidget(_before, _beforeSeed, t, 1),
              ),
            if (_layer != _Layer.none)
              Opacity(
                opacity: (math.min(1.0, enter) * strength(_layer)).clamp(
                  0.0,
                  1.0,
                ),
                child: _layerWidget(_layer, seed, t, enter),
              ),
          ],
        );
      },
    );
  }
}
