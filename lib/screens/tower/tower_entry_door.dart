// The Tower's entry scene (the user's note 24): Art's still of the door, the
// door opening in nine frames (9 fps), then a camera zoom, in code, onto the
// doorway's black until it fills the screen, whole source pixels at a time.
// The words and buttons lie over the calm wall above the door and the snow
// below it, never over the door. Looks only: what Enter does is the screen's.
import 'dart:math' as math;

import 'package:flutter/material.dart';

const String towerEntryStill =
    'assets/visuals/tower_entry/entry_still_180x320.png';

/// The nine frames of the door opening.
String towerEntryDoorFrame(int i) =>
    'assets/visuals/tower_entry/entry_door_${i.toString().padLeft(2, '0')}.png';

/// The picture is 180 x 320 source pixels; the doorway's black centre.
const Size towerEntrySize = Size(180, 320);
const Offset towerEntryDoorway = Offset(90, 196);

/// How long the door takes to open (nine frames at 9 fps), and the zoom.
const Duration towerEntryOpening = Duration(milliseconds: 1000);
const Duration towerEntryZoom = Duration(milliseconds: 1600);

/// Whether Enter plays the door and the zoom (on Full motion): the tests turn
/// it off so a tap on Enter goes straight on, as before (test/ux_tower_entry_test.dart
/// plays it).
bool towerEntryPlays = true;

/// The camera's scale (1 = the picture as it fills the room) at [t] (0..1)
/// of the zoom: eased, then held to quarter steps so the pixels grow whole.
double towerEntryZoomScale(double t) {
  // Even to the eye (each step multiplies the size by the same): the arch
  // grows past the screen's edges, then only the dark doorway and its inner
  // jambs, then the black.
  final raw = math.pow(10, t.clamp(0.0, 1.0)).toDouble();
  return (raw * 4).round() / 4;
}

class TowerEntryScene extends StatelessWidget {
  const TowerEntryScene({
    super.key,
    required this.opening,
    required this.zoom,
    required this.fade,
    required this.overlay,
  });

  /// 0..1 through the door's nine frames (0: closed, the still).
  final double opening;

  /// 0..1 through the camera zoom.
  final double zoom;

  /// 0..1 the fade to black at the end of the zoom.
  final double fade;

  /// The words and buttons, given where the free areas are, in the scene's
  /// own pixels (a source pixel's size [s], the picture's top left [origin]).
  final Widget Function(double s, Offset origin, Size room) overlay;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, box) {
          final room = Size(box.maxWidth, box.maxHeight);
          final s = math.max(
            room.width / towerEntrySize.width,
            room.height / towerEntrySize.height,
          );
          final origin = Offset(
            (room.width - towerEntrySize.width * s) / 2,
            (room.height - towerEntrySize.height * s) / 2,
          );
          final z = towerEntryZoomScale(zoom);
          final frame = (opening * 8).round().clamp(0, 8);
          final shown =
              opening <= 0 ? towerEntryStill : towerEntryDoorFrame(frame);
          // The camera: the doorway stays put under the zoom's centre.
          final door = origin + towerEntryDoorway * s;
          final scene = Transform(
            alignment: Alignment.topLeft,
            transform: Matrix4.translationValues(door.dx, door.dy, 0)
                .multiplied(Matrix4.diagonal3Values(z, z, 1))
                .multiplied(Matrix4.translationValues(-door.dx, -door.dy, 0)),
            child: SizedBox(
              width: room.width,
              height: room.height,
              child: Stack(
                children: [
                  Positioned(
                    left: origin.dx,
                    top: origin.dy,
                    width: towerEntrySize.width * s,
                    height: towerEntrySize.height * s,
                    child: Image.asset(
                      shown,
                      key: const Key('tower_entry_scene'),
                      fit: BoxFit.fill,
                      filterQuality: FilterQuality.none,
                      gaplessPlayback: true,
                    ),
                  ),
                ],
              ),
            ),
          );
          return ClipRect(
            child: ColoredBox(
              color: Colors.black,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  scene,
                  overlay(s, origin, room),
                  if (fade > 0)
                    IgnorePointer(
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: fade.clamp(0, 1)),
                        child: const SizedBox.expand(),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      );
}
