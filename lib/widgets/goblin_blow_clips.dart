// The goblins' blows, as Art drew them frame by frame (UX, 2.10.567): one clip
// a weapon, played on the aimed foe when the weapon fires. Everything a clip
// needs is here, in one place, so a clip is easy to change or to swap for
// another: its frames, how long each stays, and the point of the picture that
// lands on the foe's feet.
import 'dart:math';

import 'package:flutter/material.dart';

class GoblinBlowClip {
  const GoblinBlowClip({
    required this.frames,
    required this.durations,
    required this.size,
    required this.impact,
    this.swingFrames = 0,
    this.swingShift = Offset.zero,
    this.impactFrame = 0,
    this.onBench = false,
    this.spread = false,
    this.fadeMs = 0,
    this.wrapFrom = -1,
    this.wrapCentre = Offset.zero,
    this.bolt,
    this.muzzle = Offset.zero,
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

  /// The frame of the flash, when the blow lands: the number, the health
  /// drop and the shake wait for it.
  final int impactFrame;

  /// Played on the weapon's own bench (its foot) rather than the foe's feet:
  /// the crossbow's turn and the backfire.
  final bool onBench;

  /// A burst that covers every foe (the Stink Bomb): frame 0 is the weapon,
  /// alone, on the ground between them; the other frames are the cloud, once
  /// for each foe ([spreadStaggerMs] apart, mirrored on every second), the
  /// last frame fading out over [fadeMs].
  final bool spread;
  final int fadeMs;

  /// From this frame on the clip is drawn on the hero (the Healing Machine's
  /// steam wraps whoever it heals), its [wrapCentre] on the hero's middle;
  /// before it, on the bench. -1: always on the bench.
  final int wrapFrom;
  final Offset wrapCentre;
  static const int spreadStaggerMs = 70;

  /// The whole moment's length for [foes] foes.
  int playMs(int foes, {int parts = 1}) {
    final int own = totalMs +
        fadeMs +
        (spread ? spreadStaggerMs * max<int>(foes - 1, 0) : 0);
    if (bolt == null) return own;
    // The bolts may still be flying when the turn is over.
    return max<int>(own,
        boltsFromMs + boltStaggerMs * (max<int>(parts, 1) - 1) + boltFlightMs);
  }

  /// A clip that fires bolts (the crossbow): the bolt's picture and the
  /// muzzle's place in the frame; one bolt flies per part, from
  /// [GoblinBlowClip.boltsFromMs] after the shot.
  final String? bolt;
  final Offset muzzle;
  static const int boltsFromMs = 260;
  static const int boltStaggerMs = 50;
  static const int boltFlightMs = 260;

  int get impactMs => durations.take(impactFrame).fold(0, (a, b) => a + b);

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
    180, 70, 70, 70, 160, 60, 40, 40, 60, 150, 70, 70, 90, 90, 90, 90, 60 //
  ],
  size: const Size(160, 128),
  // The crater's base on the foe's ground line, slabs around his feet; the
  // swing lifted above his head and moved onto him.
  impact: const Offset(80, 94),
  swingFrames: 6,
  swingShift: const Offset(32, -30),
  impactFrame: 7,
);

const _blow = 'assets/visuals/goblin_weapons/blow';

/// The Stink Bomb: the bomb at the foe's feet bursts into its green cloud
/// (Art's, the cloud's biggest frame on frame 5).
final GoblinBlowClip stinkBombCloud = GoblinBlowClip(
  // Frame 0 is the bomb alone; 1 to 6 the cloud without the bomb (it is
  // spent), which then fades.
  frames: [for (var i = 0; i < 7; i++) '$_blow/stink_bomb_$i.png'],
  durations: const [150, 80, 80, 80, 80, 250, 90],
  size: const Size(160, 128),
  impact: const Offset(80, 112),
  impactFrame: 5,
  spread: true,
  fadeMs: 220,
);

/// The Auto-Crossbow: the weapon turns up on its bench and recoils (Art's
/// frames, no bolts); the game fires the bolts, one for each part.
final GoblinBlowClip autoCrossbowVolley = GoblinBlowClip(
  frames: [for (var i = 0; i < 6; i++) '$_blow/auto_crossbow_$i.png'],
  durations: const [150, 110, 70, 70, 110, 150],
  size: const Size(160, 128),
  impact: const Offset(80, 116),
  impactFrame: 4,
  onBench: true,
  bolt: '$_blow/crossbow_bolt.png',
  muzzle: const Offset(99, 58),
);

/// The Ink Pump: the pump on its bench throws an ink wave (Art's jet); the
/// crescent is the impact.
final GoblinBlowClip inkPumpJet = GoblinBlowClip(
  frames: [for (var i = 0; i < 9; i++) '$_blow/ink_pump_$i.png'],
  durations: const [150, 90, 70, 250, 90, 90, 90, 120, 120],
  size: const Size(160, 128),
  // The pump itself stands a little left of the frame's middle.
  impact: const Offset(51, 116),
  impactFrame: 3,
  onBench: true,
);

/// The Healing Machine: it steams on its bench, the heal on the hero at the
/// steam's full frame (Art's).
final GoblinBlowClip healingMachineSteam = GoblinBlowClip(
  // Frames 0 to 2: the machine and the puff at its chimney, on the bench;
  // 3 to 8: the steam's big masses alone, centred on the hero.
  frames: [for (var i = 0; i < 9; i++) '$_blow/healing_machine_$i.png'],
  durations: const [150, 90, 90, 90, 250, 90, 90, 90, 120],
  size: const Size(160, 128),
  impact: const Offset(80, 116),
  impactFrame: 4,
  onBench: true,
  wrapFrom: 3,
  wrapCentre: const Offset(69, 40),
);

GoblinBlowClip _backfire(String name, int n, List<int> ms) => GoblinBlowClip(
    frames: [for (var i = 0; i < n; i++) '$_blow/${name}_$i.png'],
    durations: ms,
    size: const Size(160, 128),
    impact: const Offset(80, 116),
    impactFrame: 3,
    onBench: true);

/// The backfire, by the parts that broke: 1 to 3 small, 4 and 5 medium,
/// 6 and 7 large (Art's three; the weapon bursts on its bench).
final GoblinBlowClip backfireSmall =
    _backfire('backfire_small', 7, const [150, 70, 70, 90, 90, 90, 100]);
final GoblinBlowClip backfireMedium = _backfire(
    'backfire_medium', 9, const [150, 70, 60, 50, 90, 110, 90, 90, 100]);
final GoblinBlowClip backfireLarge = _backfire(
    'backfire_large', 9, const [150, 60, 60, 50, 90, 120, 90, 110, 110]);

GoblinBlowClip goblinBackfireClipOf(int parts) => parts >= 6
    ? backfireLarge
    : parts >= 4
        ? backfireMedium
        : backfireSmall;

/// The clip of [weaponId]'s blow, or null (the weapon's own picture comes
/// down on the foe instead until Art draws its clip).
GoblinBlowClip? goblinBlowClipOf(String weaponId) => switch (weaponId) {
      'boom_hammer' => boomHammerBlow,
      'stink_bomb' => stinkBombCloud,
      'auto_crossbow' => autoCrossbowVolley,
      'healing_machine' => healingMachineSteam,
      'ink_pump' => inkPumpJet,
      _ => null,
    };

/// When [weaponId]'s blow lands, in ms after the shot: its clip's impact
/// frame (the crossbow: when its last bolt arrives), or the fall of the plain
/// picture (0.3 of its 900 ms). A backfire has no blow on the foe.
int goblinImpactMs(String weaponId, {int parts = 1}) {
  final clip = goblinBlowClipOf(weaponId);
  if (clip == null) return 270;
  if (clip.bolt != null) {
    return GoblinBlowClip.boltsFromMs +
        GoblinBlowClip.boltStaggerMs * (max(parts, 1) - 1) +
        GoblinBlowClip.boltFlightMs;
  }
  return clip.impactMs;
}
