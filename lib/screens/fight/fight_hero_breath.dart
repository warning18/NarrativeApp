// The hero's slow breath seen from behind (v2.10.558, Art's hand-off
// hero-north-breath): the figure of the fight pages breathes in a 6.8 s loop,
// one strip of six 48 px frames per people and calling
// (`assets/visuals/heroes/doll_breath/<people>_<calling>_north_breath_6f.png`).
// Frame 0 is the still pixel for pixel; the feet never move, the shoulders
// sink one pixel, the cloak and the head follow a little later. Only the
// figure changes: the ground, the plates and the layout stay where they are.
// The still shows whenever the strip is missing, Reduce Motion is on or the
// hero's idle animation is off in the settings.
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/combat_settings_provider.dart'
    show heroIdleAnimProvider;
import '../../theme/palette.dart' show Palette;
import '../../widgets/hero_anim.dart' show heroAnimOn;
import 'fight_boss_scene.dart' show BossFrame;

/// Frames per strip, and how long each stays (Art's timing.json, the same for
/// the 25 heroes): 2448, 544, 408 ms, twice, a 6.8 s loop.
const int heroBreathFrames = 6;
const List<int> heroBreathMs = [2448, 544, 408, 2448, 544, 408];

/// The loop's length in ms.
int get heroBreathLoopMs => heroBreathMs.fold(0, (a, b) => a + b);

/// The frame shown [elapsed] after the loop began.
int heroBreathFrameAt(Duration elapsed) {
  var t = elapsed.inMilliseconds % heroBreathLoopMs;
  for (var i = 0; i < heroBreathMs.length; i++) {
    if (t < heroBreathMs[i]) return i;
    t -= heroBreathMs[i];
  }
  return 0;
}

/// The breath strip of the hero's back view [northAsset] (the turning
/// figure's `<people>_<calling>_north.png`), or null for any other picture.
String? heroBreathAssetOf(String northAsset) {
  const folder = 'assets/visuals/heroes/doll/';
  if (!northAsset.startsWith(folder) || !northAsset.endsWith('_north.png')) {
    return null;
  }
  final name = northAsset.substring(folder.length, northAsset.length - 4);
  return 'assets/visuals/heroes/doll_breath/${name}_breath_6f.png';
}

final Map<String, Future<ui.Image>> _strips = {};

/// The strip as drawn, plain (the still of the fight page is plain too, so
/// their pixels line up).
Future<ui.Image> _plainStrip(String asset) =>
    _strips.putIfAbsent(asset, () async {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      return (await codec.getNextFrame()).image;
    });

/// [still]'s figure drawn breathing: the layer of the fight page's hero. The
/// parent gives it the figure's box; it paints the strip's frame in the
/// still's rectangle, and the still itself until the strip is in.
class HeroBreathLayer extends ConsumerStatefulWidget {
  const HeroBreathLayer({super.key, required this.asset, required this.still});

  /// The hero's back view (the still) and its decoded frame.
  final String asset;
  final BossFrame still;

  @override
  ConsumerState<HeroBreathLayer> createState() => _HeroBreathLayerState();
}

class _HeroBreathLayerState extends ConsumerState<HeroBreathLayer>
    with SingleTickerProviderStateMixin {
  ui.Image? _strip;
  late final Ticker _ticker = createTicker(_tick);
  final ValueNotifier<int> _frame = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final path = heroBreathAssetOf(widget.asset);
    if (path == null || !heroAnimOn) return;
    try {
      final strip = await _plainStrip(path);
      if (!mounted) return;
      setState(() => _strip = strip);
      _sync();
    } catch (_) {
      // No strip: the still stays.
    }
  }

  bool get _allowed =>
      heroAnimOn &&
      ref.read(heroIdleAnimProvider) &&
      !(MediaQuery.maybeOf(context)?.disableAnimations ?? false);

  void _sync() {
    if (_strip != null && _allowed) {
      if (!_ticker.isActive) _ticker.start();
    } else {
      if (_ticker.isActive) _ticker.stop();
      _frame.value = 0;
    }
  }

  void _tick(Duration elapsed) => _frame.value = heroBreathFrameAt(elapsed);

  @override
  void dispose() {
    _ticker.dispose();
    _frame.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // The settings and Reduce Motion may change while it plays.
    ref.watch(heroIdleAnimProvider);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sync();
    });
    return CustomPaint(
      key: const Key('hero_breath'),
      painter: _BreathPainter(widget.still, _strip, _frame),
    );
  }
}

class _BreathPainter extends CustomPainter {
  _BreathPainter(this.still, this.strip, this.frame) : super(repaint: frame);

  final BossFrame still;
  final ui.Image? strip;
  final ValueNotifier<int> frame;

  @override
  void paint(Canvas canvas, Size size) {
    final s = strip;
    final i = frame.value;
    // Frame 0 is the still itself.
    final image = s ?? still.image;
    final src = s == null || i == 0
        ? still.box
        : Rect.fromLTRB(
            still.box.left + i * (s.width / heroBreathFrames),
            still.box.top,
            still.box.right + i * (s.width / heroBreathFrames),
            still.box.bottom);
    final from = s == null || i == 0 ? still.image : image;
    if (still.dark) {
      final px = size.width / still.box.width;
      final rim = Paint()
        ..filterQuality = FilterQuality.none
        ..isAntiAlias = false
        ..colorFilter =
            const ColorFilter.mode(Palette.apolloSand, BlendMode.srcIn);
      for (final d in [
        Offset(px, 0),
        Offset(-px, 0),
        Offset(0, px),
        Offset(0, -px),
      ]) {
        canvas.drawImageRect(from, src, (Offset.zero & size).shift(d), rim);
      }
    }
    canvas.drawImageRect(
        from,
        src,
        Offset.zero & size,
        Paint()
          ..filterQuality = FilterQuality.none
          ..isAntiAlias = false);
  }

  @override
  bool shouldRepaint(_BreathPainter old) =>
      old.still != still || old.strip != strip;
}
