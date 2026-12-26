// Vica, the guide dog, as she walks and sits on the screen: the story tour's
// walk (tutorial/guide_tour.dart) as a widget of its own, so that the Tower's
// practice fight and its first-time moments can have her walk to a part of
// the screen and talk beside it. Looks only.
import 'package:flutter/material.dart';

import '../data/companion_sprites.dart';
import '../theme/palette.dart';

/// The dog's box: her walking picture fills it, the sitting one is smaller.
const double vicaDogSize = 104;
const double _walkNative = 88;
const double _sitNative = 64;

/// The top of the sitting dog's picture within her box.
const double vicaSitTop = vicaDogSize - vicaDogSize * _sitNative / _walkNative;

final Map<String, List<String>> _neutralWalk = {
  'east': companionFrames('Walking/east', 8),
  'west': companionFrames('Walking/west', 8),
  'north': companionFrames('Walking/north', 8),
  'south': companionFrames('Walking/south', 8),
};
final List<String> _angelWalk = companionFrames('walking_angel/east', 8);
final List<String> _demonWalk = companionFrames('walking_evil/east', 8);
const String _neutralSit =
    '$companionAssetsRoot/Sitting_down/rotations/south.png';
const String _angelSit =
    '$companionAssetsRoot/Make_it_with_angel_w/rotations/south.png';
const String _demonSit =
    '$companionAssetsRoot/Make_it_with_demon_w/rotations/south.png';

/// The hero's alignment ('Good', 'Evil', else neutral) a sitting [asset]
/// belongs to (see guidePortraitAsset).
String vicaAlignmentOfSit(String? asset) => switch (asset) {
      _angelSit => 'Good',
      _demonSit => 'Evil',
      _ => 'Neutral',
    };

/// Vica in her box: walking towards [delta]'s side at [gait] (0 to 1, round
/// and round) while [walking], else sitting. The angel and demon only walk
/// east: west is east mirrored.
class VicaDog extends StatelessWidget {
  const VicaDog({
    super.key,
    required this.alignment,
    required this.walking,
    this.delta = Offset.zero,
    this.gait = 0,
  });

  final String alignment;
  final bool walking;
  final Offset delta;
  final double gait;

  List<String> _frames() {
    switch (alignment) {
      case 'Good':
        return _angelWalk;
      case 'Evil':
        return _demonWalk;
    }
    if (delta.dx.abs() >= delta.dy.abs()) {
      return _neutralWalk[delta.dx >= 0 ? 'east' : 'west']!;
    }
    return _neutralWalk[delta.dy < 0 ? 'north' : 'south']!;
  }

  @override
  Widget build(BuildContext context) {
    final frames = _frames();
    final flip = walking &&
        (alignment == 'Good' || alignment == 'Evil') &&
        delta.dx < 0 &&
        delta.dx.abs() >= delta.dy.abs();
    final sprite = walking
        ? frames[(gait * frames.length).floor() % frames.length]
        : switch (alignment) {
            'Good' => _angelSit,
            'Evil' => _demonSit,
            _ => _neutralSit,
          };
    final size = walking ? vicaDogSize : vicaDogSize * _sitNative / _walkNative;
    return SizedBox(
      width: vicaDogSize,
      height: vicaDogSize,
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Transform.flip(
          flipX: flip,
          child: Image.asset(
            sprite,
            key: const Key('practice_coach_dog'),
            width: size,
            height: size,
            filterQuality: FilterQuality.none,
            gaplessPlayback: true,
            errorBuilder: (_, __, ___) =>
                Icon(Icons.pets, size: size * 0.6, color: Palette.practiceEdge),
          ),
        ),
      ),
    );
  }
}
