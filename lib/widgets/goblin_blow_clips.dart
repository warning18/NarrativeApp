// The goblins' blows, as Art drew them frame by frame (UX, 2.10.567): one clip
// a weapon, played on the aimed foe when the weapon fires. Everything a clip
// needs is here, in one place, so a clip is easy to change or to swap for
// another: its frames, how long each stays, and the point of the picture that
// lands on the foe's feet.
import 'package:flutter/material.dart';

class GoblinBlowClip {
  const GoblinBlowClip({
    required this.frames,
    required this.durations,
    required this.size,
    required this.impact,
    this.swingFrames = 0,
    this.swingShift = Offset.zero,
  });

  /// The frames' assets, in order, and how long each stays (ms).
  final List<String> frames;
  final List<int> durations;

  /// The picture's size in dp (1 art px = 1 dp) and the point in it that
  /// stands on the foe's feet (the ground line under the blow, in the middle).
  final Size size;
  final Offset impact;

  /// The first [swingFrames] frames (the hammer in the air, before it lands)
  /// are shifted by [swingShift] more, so the head comes down on the foe and
  /// the swing starts above his head.
  final int swingFrames;
  final Offset swingShift;

  int get totalMs => durations.fold(0, (a, b) => a + b);

  /// Where frame [i]'s top-left stands, the foe's feet being at [feet].
  Offset originOf(int i, Offset feet) =>
      feet - impact + (i < swingFrames ? swingShift : Offset.zero);

  /// The frame shown [ms] into the clip.
  int frameAt(int ms) {
    var at = 0;
    for (var i = 0; i < frames.length; i++) {
      at += durations[i];
      if (ms < at) return i;
    }
    return frames.length - 1;
  }
}

/// The Boom Hammer's blow: the hammer comes down, the flash, the stone slabs
/// and the ink dust, then it thins out (Art's v3, its GIF's timing).
final GoblinBlowClip boomHammerBlow = GoblinBlowClip(
  frames: [
    for (var i = 0; i < 17; i++)
      'assets/visuals/goblin_weapons/blow/boom_hammer_$i.png'
  ],
  durations: const [
    180, 70, 70, 70, 260, 60, 40, 40, 60, 250, 70, 70, 90, 90, 90, 90, 60 //
  ],
  size: const Size(160, 128),
  // The crater's base on the foe's ground line, slabs around his feet; the
  // swing lifted above his head and moved onto him.
  impact: const Offset(80, 94),
  swingFrames: 6,
  swingShift: const Offset(22, -30),
);

/// The clip of [weaponId]'s blow, or null (the weapon's own picture comes
/// down on the foe instead until Art draws its clip).
GoblinBlowClip? goblinBlowClipOf(String weaponId) =>
    weaponId == 'boom_hammer' ? boomHammerBlow : null;
