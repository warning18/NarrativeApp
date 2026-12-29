// A foe's breath (UX-2): the foe's fighter strip is one standing frame, so the
// idle is made in code, the way the heroes' is (bob_hero_heads.py): the upper
// body (head and shoulders) rises one art pixel for half a breath while the feet
// stay planted, the pixel the rise opens filled with the row below it. Each foe
// breathes out of phase with its neighbours. Nothing moves with the setting
// "hero idle" off, under Reduce Motion, or while the strips are switched off
// for tests (heroAnimOn).
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;

import 'package:flutter/foundation.dart' show ValueListenable;
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/combat_settings_provider.dart' show heroIdleAnimProvider;
import 'hero_anim.dart' show heroAnimOn;

/// The foes with a painted idle (v2.10.290, the user: the plague hound only, to
/// judge it in the game before any other): the live idle sprite -> Art's sheet
/// of 9 frames (frame 0 is the live sprite), played ping-pong 0..8..1 over one
/// breath.
const Map<String, String> paintedIdleSheets = {
  'assets/visuals/fighters/plague_hound_idle_west.png':
      'assets/visuals/fighters/plague_hound_idle_painted_west.png',
};

/// The painted sheet of [idleAsset], or null.
String? paintedIdleSheetOf(String idleAsset) => paintedIdleSheets[idleAsset];

final Map<String, Future<ui.Image?>> _paintedCache = {};

/// Decodes the painted sheet at [asset] (null when it will not load).
Future<ui.Image?> loadPaintedIdle(String asset) =>
    _paintedCache.putIfAbsent(asset, () async {
      try {
        final data = await rootBundle.load(asset);
        final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
        return (await codec.getNextFrame()).image;
      } catch (_) {
        return null;
      }
    });

/// How long one breath takes (twice the first 1.7 s: the user on 2.10.548,
/// "idle animation is too quick").
const Duration foeBreathPeriod = Duration(milliseconds: 3400);

/// The upper body rises on this share of the breath.
const double foeBreathUp = 0.5;

/// The art row (of [image]) where the upper body ends: the middle of the rows
/// that hold any ink, cached per picture.
final Map<ui.Image, int> _splits = {};
Future<int> foeBreathSplitOf(ui.Image image) async {
  final known = _splits[image];
  if (known != null) return known;
  final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
  var top = image.height, bottom = 0;
  if (data != null) {
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        if (data.getUint8((y * image.width + x) * 4 + 3) > 16) {
          if (y < top) top = y;
          bottom = y;
          break;
        }
      }
    }
  }
  final split =
      bottom <= top ? image.height ~/ 2 : top + ((bottom - top) * 0.45).round();
  return _splits[image] = split;
}

/// [image] (cut by [src], drawn into [dst] of the paint's size) breathing.
class FoeBreath extends StatefulWidget {
  const FoeBreath({
    super.key,
    required this.image,
    required this.src,
    required this.dst,
    required this.phase,
    this.painted,
  });

  /// Art's painted idle sheet (9 frames, as tall as one), when the foe has one.
  final Future<ui.Image?>? painted;

  final ui.Image image;
  final Rect src;

  /// Where the picture lands for a paint of this size.
  final Rect Function(Size size) dst;

  /// Which of the foes this is: 0, 1, 2... each breathes later than the last.
  final int phase;

  @override
  State<FoeBreath> createState() => _FoeBreathState();
}

class _FoeBreathState extends State<FoeBreath>
    with SingleTickerProviderStateMixin {
  Ticker? _ticker;
  final ValueNotifier<double> _t = ValueNotifier(0);
  int _split = 0;
  bool _ready = false;
  ui.Image? _sheet;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  @override
  void didUpdateWidget(FoeBreath old) {
    super.didUpdateWidget(old);
    if (old.image != widget.image) _prepare();
  }

  Future<void> _prepare() async {
    final image = widget.image;
    final split = await foeBreathSplitOf(image);
    final sheet = await widget.painted;
    if (!mounted || widget.image != image) return;
    setState(() {
      _split = split;
      _sheet = sheet;
      _ready = true;
    });
    _sync();
  }

  bool get _plays =>
      heroAnimOn && _setting() && !MediaQuery.disableAnimationsOf(context);

  /// The "hero idle" setting (on when there is no store to ask).
  bool _setting() {
    try {
      return ProviderScope.containerOf(
        context,
        listen: false,
      ).read(heroIdleAnimProvider);
    } catch (_) {
      return true;
    }
  }

  void _sync() {
    final plays = _ready && _plays;
    if (plays && _ticker == null) {
      _ticker = createTicker(
        (d) => _t.value = d.inMicroseconds / foeBreathPeriod.inMicroseconds,
      )..start();
    } else if (!plays && _ticker != null) {
      _ticker!.dispose();
      _ticker = null;
      _t.value = 0;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _BreathPainter(
        widget.image,
        widget.src,
        widget.dst,
        _ready ? _split : -1,
        widget.phase,
        _t,
        _sheet,
      ),
    );
  }
}

class _BreathPainter extends CustomPainter {
  _BreathPainter(
    this.image,
    this.src,
    this.dst,
    this.split,
    this.phase,
    this.t,
    this.sheet,
  ) : super(repaint: t);

  /// Art's painted idle sheet, drawn instead of the code breath while it runs.
  final ui.Image? sheet;

  final ui.Image image;
  final Rect src;
  final Rect Function(Size) dst;
  final int split;
  final int phase;
  final ValueListenable<double> t;
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..filterQuality = FilterQuality.none
      ..isAntiAlias = false;
    final to = dst(size);
    final sh = sheet;
    if (sh != null && t.value > 0) {
      // 0..8 and back to 1 over a breath (16 steps of about 106 ms).
      final side = sh.height.toDouble();
      final step = (((t.value + phase * 0.37) % 1.0) * 16).floor();
      final f = step <= 8 ? step : 16 - step;
      canvas.drawImageRect(
        sh,
        Rect.fromLTWH(f * side, 0, src.width.clamp(0, side), src.height),
        to,
        p,
      );
      return;
    }
    final up = split > 0 && ((t.value + phase * 0.37) % 1.0) < foeBreathUp;
    if (!up) {
      canvas.drawImageRect(image, src, to, p);
      return;
    }
    final art = to.height / src.height;
    final s = src.top + split;
    // The feet and the lower body, as they stand.
    canvas.drawImageRect(
      image,
      Rect.fromLTRB(src.left, s, src.right, src.bottom),
      Rect.fromLTRB(to.left, to.top + split * art, to.right, to.bottom),
      p,
    );
    // The row the rise opens, filled with the upper body's last row.
    canvas.drawImageRect(
      image,
      Rect.fromLTRB(src.left, s - 1, src.right, s),
      Rect.fromLTWH(to.left, to.top + split * art - art, to.width, art),
      p,
    );
    // The head and shoulders, one art pixel higher.
    canvas.drawImageRect(
      image,
      Rect.fromLTRB(src.left, src.top, src.right, s),
      Rect.fromLTRB(
        to.left,
        to.top - art,
        to.right,
        to.top + split * art - art,
      ),
      p,
    );
  }

  @override
  bool shouldRepaint(_BreathPainter old) =>
      old.image != image ||
      old.split != split ||
      old.phase != phase ||
      old.sheet != sheet;
}
