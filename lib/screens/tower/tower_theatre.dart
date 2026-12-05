// The Tower's doll theatre (the user: "put some environment elements on the
// foreground and the mid ground like a doll theatre", then version B,
// "dressed"): flat cut-out props in front of the scenes, each with a soft drop
// shadow, a slight sway for the plants and the chains (still under Reduce
// Motion). The fight and the floor scenes have a layout each. The layer takes
// no tap and sits clear of the buttons, the chips and the dice.
//
// The flats are files (assets/visuals/tower_theatre/, [towerTheatreFlats]):
// placeholders drawn by tool/gen_theatre_flats.py until Art's replace them
// under the same names and sizes (docs/ux/tower-theatre.md); one art pixel is
// [towerTheatrePixel] logical px. Looks only.
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

/// The scenes that wear the theatre.
enum TowerTheatreScene { fight, floor }

/// The scene on the screen now (the anchors below set it): the layer in the
/// tower look reads it.
final ValueNotifier<TowerTheatreScene?> towerTheatreScene = ValueNotifier(null);

/// Tests' and pictures' switch: the theatre off.
@visibleForTesting
bool towerTheatreOn = true;

/// Logical px of one art pixel in a flat.
const double towerTheatrePixel = 2;

/// The flats' file names (Art's files are a drop-in).
const List<String> towerTheatreFlats = [
  'column',
  'column_broken',
  'brazier',
  'plant_a',
  'plant_b',
  'chain',
  'rubble',
];

String _path(String flat) => 'assets/visuals/tower_theatre/$flat.png';

/// How a flat moves: not at all, a plant's sway, a hanging chain's.
enum _Move { none, sway, hang }

/// One flat in a layout: its file, where its anchor sits (fractions of the
/// screen's width and height; [bottom] anchors the foot, else the top), how
/// it is mirrored and moves.
class _Flat {
  const _Flat(this.name, this.x, this.y,
      {this.bottom = true,
      this.flip = false,
      this.move = _Move.none,
      this.left = true});

  final String name;
  final double x, y;
  final bool bottom, flip, left;
  final _Move move;
}

// The fight scene: the party's panel sits between 0.34 and 0.47 of the height,
// the foe's above it; the dice and the controls below. The flats keep to the
// edges and the gap between the panels and the dice.
const List<_Flat> _fight = [
  _Flat('column_broken', 0.0, 0.50),
  _Flat('column', 0.96, 0.50, left: false),
  _Flat('rubble', 0.0, 0.50),
  _Flat('rubble', 0.9, 0.50, flip: true),
  _Flat('brazier', 0.01, 0.58),
  _Flat('plant_a', 0.14, 0.50, move: _Move.sway),
  _Flat('plant_b', 0.34, 0.50, move: _Move.sway, flip: true),
  _Flat('plant_a', 0.62, 0.50, move: _Move.sway, flip: true),
  _Flat('plant_b', 0.82, 0.50, move: _Move.sway),
  _Flat('plant_b', 0.2, 0.30, move: _Move.sway),
  _Flat('plant_a', 0.7, 0.30, move: _Move.sway, flip: true),
  _Flat('chain', -0.01, 0.13, bottom: false, move: _Move.hang),
  _Flat('chain', 0.975, 0.13, bottom: false, move: _Move.hang),
];

// The floor scene: the headline and the tabs on top, the cards and the Fight
// button below; the flats lean on the left and right margins and the foot.
const List<_Flat> _floor = [
  _Flat('column_broken', 0.22, 0.97),
  _Flat('column', 0.97, 0.80, left: false),
  _Flat('rubble', 0.29, 0.975),
  _Flat('rubble', 0.9, 0.80, flip: true),
  _Flat('brazier', 0.80, 0.95),
  _Flat('plant_a', 0.02, 0.985, move: _Move.sway),
  _Flat('plant_b', 0.4, 0.99, move: _Move.sway, flip: true),
  _Flat('plant_a', 0.6, 0.985, move: _Move.sway, flip: true),
  _Flat('plant_b', 0.9, 0.99, move: _Move.sway),
  _Flat('chain', 0.575, 0.075, bottom: false, move: _Move.hang),
];

/// Tells the tower look which scene is on the screen: put it in the scene's
/// widgets. Takes no room.
class TowerTheatreAnchor extends StatefulWidget {
  const TowerTheatreAnchor(this.scene, {super.key});

  final TowerTheatreScene scene;

  @override
  State<TowerTheatreAnchor> createState() => _TowerTheatreAnchorState();
}

class _TowerTheatreAnchorState extends State<TowerTheatreAnchor> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => towerTheatreScene.value = widget.scene);
  }

  @override
  void didUpdateWidget(TowerTheatreAnchor old) {
    super.didUpdateWidget(old);
    if (old.scene == widget.scene) return;
    final scene = widget.scene;
    WidgetsBinding.instance
        .addPostFrameCallback((_) => towerTheatreScene.value = scene);
  }

  @override
  void dispose() {
    final scene = widget.scene;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (towerTheatreScene.value == scene) towerTheatreScene.value = null;
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// The layer: nothing without a scene, else the scene's flats.
class TowerTheatre extends StatefulWidget {
  const TowerTheatre({super.key});

  @override
  State<TowerTheatre> createState() => _TowerTheatreState();
}

class _TowerTheatreState extends State<TowerTheatre>
    with SingleTickerProviderStateMixin {
  late final Ticker _ticker;
  final ValueNotifier<double> _t = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _ticker = createTicker((d) => _t.value = d.inMicroseconds / 1e6);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _t.dispose();
    super.dispose();
  }

  void _run(bool on) {
    if (on && !_ticker.isActive) {
      _ticker.start();
    } else if (!on && _ticker.isActive) {
      _ticker.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.of(context).disableAnimations;
    return ValueListenableBuilder<TowerTheatreScene?>(
      valueListenable: towerTheatreScene,
      builder: (context, scene, _) {
        _run(scene != null && !still);
        if (scene == null || !towerTheatreOn) return const SizedBox.shrink();
        final flats = scene == TowerTheatreScene.fight ? _fight : _floor;
        return IgnorePointer(
          key: const Key('tower_theatre'),
          child: LayoutBuilder(builder: (context, box) {
            final w = box.maxWidth, h = box.maxHeight;
            return AnimatedBuilder(
              animation: _t,
              builder: (context, _) =>
                  Stack(clipBehavior: Clip.none, children: [
                for (final (i, f) in flats.indexed) _place(f, i, w, h),
              ]),
            );
          }),
        );
      },
    );
  }

  Widget _place(_Flat f, int i, double w, double h) {
    final t = _t.value;
    final phase = i * 1.7;
    var turn = 0.0, dx = 0.0;
    switch (f.move) {
      case _Move.sway:
        turn = math.sin(t * 0.9 + phase) * 0.035;
      case _Move.hang:
        dx = (math.sin(t * 0.7 + phase) * 1.5).roundToDouble();
      case _Move.none:
        break;
    }
    final img = _Prop(f.name, flip: f.flip);
    final px = f.x * w;
    final py = f.y * h;
    return Positioned(
      left: f.left ? px + dx : null,
      right: f.left ? null : w - px - 24 + dx,
      top: f.bottom ? null : py,
      bottom: f.bottom ? h - py : null,
      child: Transform.rotate(
        angle: turn,
        alignment: f.bottom ? Alignment.bottomCenter : Alignment.topCenter,
        child: img,
      ),
    );
  }
}

/// A flat: the picture, a soft drop shadow offset behind it.
class _Prop extends StatelessWidget {
  const _Prop(this.name, {this.flip = false});

  final String name;
  final bool flip;

  @override
  Widget build(BuildContext context) {
    Widget image() => Image.asset(_path(name),
        scale: 1 / towerTheatrePixel,
        filterQuality: FilterQuality.none,
        isAntiAlias: false,
        errorBuilder: (_, __, ___) => const SizedBox.shrink());
    Widget flipped(Widget c) =>
        flip ? Transform.flip(flipX: true, child: c) : c;
    return Stack(clipBehavior: Clip.none, children: [
      Transform.translate(
        offset: const Offset(2, 3),
        child: ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 1.6, sigmaY: 1.6),
          child: ColorFiltered(
            colorFilter:
                const ColorFilter.mode(Color(0x8F000000), BlendMode.srcIn),
            child: flipped(image()),
          ),
        ),
      ),
      flipped(image()),
    ]);
  }
}
