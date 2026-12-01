// The time of a moving layer (UX-2): the weather scope's frame clock, so the
// drift, the storm, the embers and the seasons all move on one timer. Without
// a scope (a picture, a test) the layer keeps a small timer of its own.
//
// A layer mixes this into its State, reads [time] in its painter, and calls
// nothing else: the mixin holds the scope's frame clock while the layer is
// mounted and moving, and gives it back when the layer goes or reduce motion
// is on.
import 'dart:async';

import 'package:flutter/material.dart';

import 'ink_weather.dart';

mixin InkFrameTime<T extends StatefulWidget> on State<T> {
  /// Seconds since the layer was mounted, plus [frameStartAt].
  final ValueNotifier<double> time = ValueNotifier(0);

  /// Seconds into the fall to start at (pictures).
  double get frameStartAt => 0;

  /// Whether reduce motion is on (the layer is still, and holds no clock).
  bool? frameReduce;

  /// The least seconds between two updates of [time]: 0 follows every tick of
  /// the clock (the rain, the storm), a slow layer takes 0.03 (thirty a
  /// second, whatever the display runs at).
  double get frameMinStep => 0;

  /// Called each frame with the layer's time (the storm's wind and flash).
  void onFrame(double t) {}

  InkWeatherClock? _clock;
  double _base = 0;
  Timer? _own;

  void _tick() {
    final t = frameStartAt + _clock!.frames.value - _base;
    if (t - time.value < frameMinStep) return;
    time.value = t;
    onFrame(t);
  }

  void _release() {
    _own?.cancel();
    _own = null;
    final c = _clock;
    if (c != null) {
      c.frames.removeListener(_tick);
      c.releaseFrames();
      _clock = null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final clock = reduce ? null : inkWeatherClockOf(context);
    final wantOwn = clock == null && !reduce;
    if (reduce == frameReduce && clock == _clock && (_own != null) == wantOwn) {
      return;
    }
    frameReduce = reduce;
    _release();
    time.value = frameStartAt;
    if (reduce) return;
    if (clock != null && !clock.reduceMotion) {
      _clock = clock;
      clock.holdFrames();
      _base = clock.frames.value;
      clock.frames.addListener(_tick);
    } else if (clock == null) {
      var t = frameStartAt;
      _own = Timer.periodic(const Duration(milliseconds: 33), (_) {
        t += 0.033;
        time.value = t;
        onFrame(t);
      });
    }
  }

  @override
  void dispose() {
    _release();
    time.dispose();
    super.dispose();
  }
}
