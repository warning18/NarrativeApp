// The leaves of a reward (UX-2): the rarer what is on the table, the more and
// the redder the leaves that fall over the offer. Uncommon: dark spring
// leaves; rare: autumn yellow; epic: red; legendary: red, thick. Common: none.
// Two layers: a back one (small, slow, dim) and a front one (large, quick),
// both passing BEHIND the cards, buttons and texts (the boxes the weather
// scope knows, InkSeasonBehind) and never over them. Still under Reduce
// Motion. A look only, from Art's season sprites; no rule and no number.
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'ink_frame_time.dart';
import 'ink_seasons.dart';
import 'ink_weather.dart' show inkWeatherClockOf;

/// The sprites of a rarity's leaves (Art's, assets/visuals/tower_seasons/):
/// 1 uncommon, 2 rare, 3 epic, 4 legendary; none for the common.
const Map<int, List<String>> rewardLeafSprites = {
  1: ['s_fresh', 's_pair', 's_fresh'],
  2: ['a_ginkgo', 'a_aspen', 'a_elm', 'leaf2'],
  3: ['leaf1', 'leaf3', 'leaf1', 'leaf2'],
  4: ['leaf1', 'leaf1', 'leaf3', 'leaf1'],
};

/// How many leaves a rarity drops: (back layer, front layer).
const Map<int, (int, int)> rewardLeafCounts = {
  1: (12, 4),
  2: (16, 5),
  3: (22, 8),
  4: (32, 12),
};

/// A dark spring leaf: the green of the sprites, one step down.
const ColorFilter _darkSpring = ColorFilter.mode(
  Color(0xFFA9BDA9),
  BlendMode.modulate,
);

/// How far in from the left the leaves keep (the floor ladder's column).
const double _clear = 64;

class InkRewardLeaves extends StatefulWidget {
  const InkRewardLeaves({
    super.key,
    required this.rarity,
    this.startAt = 0,
    this.quiet = false,
  });

  /// 0 (common, nothing) to 4 (legendary).
  final int rarity;

  /// A page the player reads (the card tables, 2.10.519): the back layer
  /// alone, without the large quick leaves.
  final bool quiet;

  /// Seconds into the fall to start at (pictures).
  final double startAt;

  @override
  State<InkRewardLeaves> createState() => _InkRewardLeavesState();
}

class _InkRewardLeavesState extends State<InkRewardLeaves>
    with InkFrameTime<InkRewardLeaves> {
  Map<String, ui.Image> _images = const {};
  final GlobalKey _layerKey = GlobalKey(debugLabel: 'reward_leaves');

  @override
  double get frameStartAt => widget.startAt;

  @override
  double get frameMinStep => 0.03;

  int get _rarity => widget.rarity.clamp(0, 4);

  List<Rect> _behind() {
    final clock = inkWeatherClockOf(context);
    final layer = _layerKey.currentContext?.findRenderObject();
    if (clock == null || layer is! RenderBox || !layer.hasSize) {
      return const [];
    }
    return [
      for (final o in clock.occluders)
        if (o.occluderRect() case final r?)
          Rect.fromPoints(
            layer.globalToLocal(r.topLeft),
            layer.globalToLocal(r.bottomRight),
          ),
    ];
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rarity = _rarity;
    final names = (rewardLeafSprites[rarity] ?? const <String>[]).toSet();
    final out = <String, ui.Image>{};
    await Future.wait([
      for (final n in names) InkSeasonSprites.load(n).then((i) => out[n] = i),
    ]);
    if (mounted && _rarity == rarity) setState(() => _images = out);
  }

  @override
  void didUpdateWidget(InkRewardLeaves old) {
    super.didUpdateWidget(old);
    if (old.rarity != widget.rarity) {
      _images = const {};
      _load();
    }
  }

  @override
  Widget build(BuildContext context) => _rarity == 0 || (frameReduce ?? false)
      ? const SizedBox.shrink()
      : IgnorePointer(
          child: RepaintBoundary(
            child: KeyedSubtree(
              key: _layerKey,
              child: CustomPaint(
                key: Key('tower_reward_leaves_$_rarity'),
                size: Size.infinite,
                painter: RewardLeavesPainter(
                  _rarity,
                  time,
                  _images,
                  quiet: widget.quiet,
                  behind: _behind,
                ),
              ),
            ),
          ),
        );
}

/// The painter; public so pictures can drive its time by hand.
class RewardLeavesPainter extends CustomPainter {
  RewardLeavesPainter(
    this.rarity,
    this.time,
    this.images, {
    this.behind,
    this.quiet = false,
  }) : super(repaint: time);

  /// The back layer alone (InkRewardLeaves.quiet).
  final bool quiet;

  final int rarity;
  final ValueNotifier<double> time;
  final Map<String, ui.Image> images;
  final List<Rect> Function()? behind;

  static final Map<String, Float64List> _tables = {};

  /// Seven numbers a leaf: sprite index, x, speed, phase, sway, spin, scale.
  static Float64List _table(int rarity, bool front, int n, int sprites) =>
      _tables.putIfAbsent('$rarity$front', () {
        final r = math.Random(rarity * 17 + (front ? 3 : 5));
        final t = Float64List(n * 7);
        for (var i = 0; i < n; i++) {
          t[i * 7] = r.nextInt(sprites).toDouble();
          t[i * 7 + 1] = r.nextDouble();
          // The front layer is quicker and bigger than the back one.
          t[i * 7 + 2] = (front ? 46.0 : 24.0) * (0.75 + r.nextDouble() * 0.5);
          t[i * 7 + 3] = r.nextDouble();
          t[i * 7 + 4] = (front ? 26 : 14) + r.nextDouble() * 20;
          t[i * 7 + 5] = (r.nextDouble() - 0.5) * (front ? 3.0 : 2.0);
          t[i * 7 + 6] = front ? 2.5 : 1.5;
        }
        return t;
      });

  @override
  void paint(Canvas canvas, Size size) {
    final names = rewardLeafSprites[rarity];
    final counts = rewardLeafCounts[rarity];
    if (names == null || counts == null) return;
    if (names.any((n) => !images.containsKey(n))) return;
    final t = time.value;
    final span = size.height + 60;
    final hidden = behind?.call() ?? const <Rect>[];
    canvas.save();
    if (hidden.isNotEmpty) canvas.clipPath(inkSeasonOpenArea(size, hidden));
    for (final front in [false, if (!quiet) true]) {
      final n = front ? counts.$2 : counts.$1;
      final tb = _table(rarity, front, n, names.length);
      final paint = Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false
        ..color = front ? Colors.white : Colors.white.withValues(alpha: 0.7);
      if (rarity == 1) paint.colorFilter = _darkSpring;
      for (var i = 0; i < n; i++) {
        final img = images[names[tb[i * 7].toInt()]];
        if (img == null) continue;
        final phase = tb[i * 7 + 3];
        final y = (t * tb[i * 7 + 2] + phase * span) % span - 30;
        final x =
            tb[i * 7 + 1] * (size.width - _clear) +
            math.sin(t * 0.9 + phase * 6.2832) * tb[i * 7 + 4];
        final px = inkSeasonFallX(x, size.width);
        canvas.save();
        canvas.translate(px, y);
        canvas.rotate(t * tb[i * 7 + 5] + phase * 6.2832);
        canvas.scale(tb[i * 7 + 6]);
        canvas.drawImage(img, Offset(-img.width / 2, -img.height / 2), paint);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(RewardLeavesPainter old) =>
      old.rarity != rarity || old.images != images || old.quiet != quiet;
}
