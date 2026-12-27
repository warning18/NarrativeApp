// Shared by the caps sweeps (ux_tower_caps_screens_test, ux_tower_caps_fight_test):
// what a piece paints, to hold the snow on its top edge.
import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/ink/ink_snowfall.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_weather.dart';

/// The paper frame's ragged edge: the columns (in the sheet's pixels, median
/// over the middle half of its height) before its first and after its last
/// opaque pixel. The frame's box is wider than what it shows by this much (at
/// the painter's scale), and a drift on the box's edge hangs off the paper.
(double, double) frameMargins = (0, 0);

Future<void> loadFrameMargins() async {
  final bytes = File('assets/visuals/ink/ink_wideframe.png').readAsBytesSync();
  final codec = await ui.instantiateImageCodec(bytes);
  final img = (await codec.getNextFrame()).image;
  final data = (await img.toByteData())!;
  final w = img.width, h = img.height;
  final left = <int>[], right = <int>[];
  for (var y = h ~/ 4; y < 3 * h ~/ 4; y++) {
    int a(int x) => data.getUint8((y * w + x) * 4 + 3);
    var l = 0;
    while (l < w && a(l) <= 40) {
      l++;
    }
    var r = 0;
    while (r < w && a(w - 1 - r) <= 40) {
      r++;
    }
    left.add(l);
    right.add(r);
  }
  left.sort();
  right.sort();
  frameMargins = (
    left[left.length ~/ 2].toDouble(),
    right[right.length ~/ 2].toDouble(),
  );
}

/// What a piece paints: the box of every descendant that draws a fill, a
/// border, a picture or a custom paint of its own (the worn-paper marks and
/// the snow itself do not count), as one rect in screen coordinates.
Rect? paintedRect(RenderObject root) {
  Rect? union;
  void visit(RenderObject o) {
    if (o is RenderBox && o.hasSize) {
      final name = o is RenderCustomPaint
          ? '${o.painter.runtimeType} ${o.foregroundPainter.runtimeType}'
          : '';
      final draws =
          '${o.runtimeType}' == '_RenderColoredBox' ||
          o is RenderPhysicalShape ||
          o is RenderPhysicalModel ||
          o is RenderImage ||
          (o is RenderDecoratedBox &&
              (o.decoration is! BoxDecoration ||
                  (o.decoration as BoxDecoration).color != null ||
                  (o.decoration as BoxDecoration).border != null)) ||
          (o is RenderCustomPaint &&
              (o.painter != null || o.foregroundPainter != null) &&
              !name.contains('InkMarks') &&
              !name.contains('Snow'));
      if (draws) {
        final m = o.getTransformTo(null);
        var r = MatrixUtils.transformRect(m, Offset.zero & o.size);
        if (o is RenderCustomPaint && name.contains('_WideFramePainter')) {
          // What the paper shows, not the box its ragged edge sits in.
          final scale = (o.painter as dynamic).scale as double;
          r = Rect.fromLTRB(
            r.left + frameMargins.$1 * scale,
            r.top,
            r.right - frameMargins.$2 * scale,
            r.bottom,
          );
        }
        union = union == null ? r : union!.expandToInclude(r);
      }
    }
    o.visitChildren(visit);
  }

  root.visitChildren(visit);
  return union;
}

/// The first key found inside [e] (what a message names a piece by).
String pieceLabel(Element e) {
  String? found;
  void visit(Element x) {
    if (found == null && x.widget.key is ValueKey) found = '${x.widget.key}';
    if (found == null) x.visitChildren(visit);
  }

  e.visitChildren(visit);
  return found ?? '${(e.widget as InkWeatherPiece).child.runtimeType}';
}

/// Sweeps every snow piece of [field]: those that can be seen (not hidden,
/// not clipped away) have their snow edge on their element's painted top.
/// Returns the problems found and counts the pieces seen in [seen].
List<String> sweepSnow(SnowField field, String where, void Function() seen) {
  final problems = <String>[];
  for (final piece in field.pieces) {
    final edge = piece.snowEdge();
    if (edge == null) continue;
    final sight = piece.snowSight();
    if (sight.alpha < 0.03) continue;
    final top = math.min(edge.$1.dy, edge.$2.dy);
    final bottom = math.max(edge.$1.dy, edge.$2.dy);
    final clip = sight.clip;
    if (clip != null &&
        !clip.overlaps(
          Rect.fromLTRB(
            math.min(edge.$1.dx, edge.$2.dx),
            top - 12,
            math.max(edge.$1.dx, edge.$2.dx),
            bottom,
          ),
        )) {
      continue;
    }
    seen();
    final state = piece as InkWeatherPieceState;
    final painted = paintedRect(state.context.findRenderObject()!);
    if (painted == null) continue;
    if ((top - painted.top).abs() > 10 || (bottom - painted.top).abs() > 14) {
      problems.add(
        '$where: piece ${pieceLabel(state.context as Element)}: '
        'the cap is at y ${top.round()}, its element starts at '
        '${painted.top.round()}',
      );
    }
  }
  return problems;
}
