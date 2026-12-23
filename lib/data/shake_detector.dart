// Shake to throw (v2.10.450, the user's "throw the die by shaking the
// phone"): the rule that tells a shake from walking, a bump or the phone
// put down. Pure: it reads accelerometer samples (m/s², gravity included)
// and their times, and says when one shake is complete. How hard or how
// long the phone is shaken changes nothing but whether it counts: the
// throw itself is the button's (fight_rounds.dart's _rollDice).

import 'dart:math' show sqrt;

/// One accelerometer reading: the three axes in m/s² (gravity included,
/// about 9.8 at rest), and when it was taken.
class ShakeSample {
  const ShakeSample(this.x, this.y, this.z, this.at);
  final double x, y, z;
  final Duration at;

  /// The reading's strength in g (1.0 at rest, whatever the phone's angle).
  double get g => sqrt(x * x + y * y + z * z) / shakeGravity;
}

/// Standard gravity, m/s².
const double shakeGravity = 9.80665;

/// A jolt: a reading at least this strong, in g. Walking peaks near 1.5 g,
/// a brisk step near 2 g; a deliberate shake passes 2.7 g on each swing.
const double shakeJoltG = 2.7;

/// The jolts one shake needs, each at least [shakeJoltGap] after the one
/// before, all within [shakeWindow]: a phone put down on a table gives one
/// jolt (or a burst within the gap), never two apart.
const int shakeJolts = 3;
const Duration shakeJoltGap = Duration(milliseconds: 90);
const Duration shakeWindow = Duration(milliseconds: 900);

/// After a shake, the time no other one counts: one shake, one throw.
const Duration shakeRest = Duration(milliseconds: 1500);

/// Tells shakes apart from the rest ([add] each reading, in time order).
class ShakeDetector {
  final List<Duration> _jolts = [];
  Duration? _restUntil;

  /// Takes [s]; true when it completes a shake (then nothing counts for
  /// [shakeRest]).
  bool add(ShakeSample s) {
    final rest = _restUntil;
    if (rest != null && s.at < rest) return false;
    _jolts.removeWhere((t) => s.at - t > shakeWindow);
    if (s.g < shakeJoltG) return false;
    if (_jolts.isNotEmpty && s.at - _jolts.last < shakeJoltGap) return false;
    _jolts.add(s.at);
    if (_jolts.length < shakeJolts) return false;
    _jolts.clear();
    _restUntil = s.at + shakeRest;
    return true;
  }

  /// Forgets the jolts seen and the rest (a new round, the app resumed).
  void reset() {
    _jolts.clear();
    _restUntil = null;
  }
}
