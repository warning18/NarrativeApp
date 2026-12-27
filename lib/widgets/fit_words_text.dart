// A text that never breaks a word. A word wider than its column (French at
// 320 dp with the text setting at 1.3: "équipement", "Confirmer", "Emplacement")
// is cut in two by the engine, a letter alone on the next line. This text
// tries the style's size, then smaller ones (down to [minScale] of it), and
// keeps the first at which every word fits on a line and the lines fit
// [maxLines]; when none does, the smallest size with an ellipsis. Pure
// layout: the words are the same, only the size changes. It is a render
// object of its own (a LayoutBuilder would not answer an IntrinsicHeight).
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

class FitWordsText extends StatelessWidget {
  const FitWordsText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.textAlign,
    this.minScale = 0.62,
    this.scale,
    this.fitHeight = false,
    this.intrinsicSafe = false,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextAlign? textAlign;

  /// The smallest share of the style's size the text is shrunk to.
  final double minScale;

  /// A fixed share of the style's size (several texts that must read the same
  /// size take the smallest [bestScale] of them); null: the best one.
  final double? scale;

  /// In a box of a fixed height (an Expanded one): also shrink until the lines
  /// fit it, and when the smallest size still does not, keep the lines that
  /// fit with an ellipsis (a text never paints over what is under its box).
  final bool fitHeight;

  /// Answer an IntrinsicHeight/IntrinsicWidth above it (a tile of an
  /// IntrinsicHeight row): drawn by a render object of its own. The default is
  /// a plain Text under a LayoutBuilder, which tests and tools find as text.
  final bool intrinsicSafe;

  /// The sizes tried, as shares of the style's.
  static const List<double> steps = [1, 0.92, 0.85, 0.78, 0.72, 0.66, 0.62];

  /// The largest share of [style]'s size at which [text] fits [width] without
  /// breaking a word, in [maxLines] lines (1 when it already does).
  static double bestScale(
    BuildContext context,
    String text,
    TextStyle style,
    double width,
    int? maxLines, {
    double minScale = 0.62,
    TextAlign align = TextAlign.start,
  }) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    return _bestScale(
      text,
      base,
      MediaQuery.textScalerOf(context),
      Directionality.of(context),
      width,
      maxLines,
      minScale,
      align,
    );
  }

  @override
  Widget build(BuildContext context) {
    final base = DefaultTextStyle.of(context).style.merge(style);
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    final align = textAlign ?? TextAlign.start;
    if (intrinsicSafe) {
      return _FitWords(
        text: text,
        style: base,
        scaler: scaler,
        direction: direction,
        maxLines: maxLines,
        align: align,
        minScale: minScale,
        fixedScale: scale,
        fitHeight: fitHeight,
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final fit = _chooseFit(
          text,
          base,
          scaler,
          direction,
          box.maxWidth,
          fitHeight ? box.maxHeight : double.infinity,
          maxLines,
          minScale,
          align,
          scale,
        );
        return Text(
          text,
          style: base.copyWith(fontSize: (base.fontSize ?? 14) * fit.scale),
          maxLines: fit.lines,
          textAlign: textAlign,
          overflow: TextOverflow.ellipsis,
        );
      },
    );
  }
}

/// The size (a share of the style's) and the line limit that keep [text]'s
/// words whole, and, in a box of a fixed [maxHeight], the lines inside it.
({double scale, int? lines}) _chooseFit(
  String text,
  TextStyle base,
  TextScaler scaler,
  TextDirection direction,
  double maxWidth,
  double maxHeight,
  int? maxLines,
  double minScale,
  TextAlign align,
  double? fixed,
) {
  var scale = fixed ??
      _bestScale(
        text,
        base,
        scaler,
        direction,
        maxWidth,
        maxLines,
        minScale,
        align,
      );
  if (!maxWidth.isFinite || text.isEmpty || !maxHeight.isFinite) {
    return (scale: scale, lines: maxLines);
  }
  TextPainter make(double sc, int? lines) => TextPainter(
        text: TextSpan(
          text: text,
          style: base.copyWith(fontSize: (base.fontSize ?? 14) * sc),
        ),
        textDirection: direction,
        textScaler: scaler,
        textAlign: align,
        maxLines: lines,
        ellipsis: '…',
      )..layout(maxWidth: maxWidth);
  var p = make(scale, maxLines);
  if (p.height <= maxHeight + 0.5) {
    p.dispose();
    return (scale: scale, lines: maxLines);
  }
  // Smaller, while the words still fit their lines and the whole text fits.
  for (final step in FitWordsText.steps) {
    if (step >= scale || step < minScale) continue;
    final words = _bestScale(
      text,
      base,
      scaler,
      direction,
      maxWidth,
      maxLines,
      step,
      align,
    );
    if (words > step + 0.001) continue;
    p.dispose();
    p = make(step, null);
    scale = step;
    if (p.height <= maxHeight + 0.5) {
      p.dispose();
      return (scale: step, lines: null);
    }
  }
  // Still too tall at the smallest size: the lines that fit, then an ellipsis.
  final lines = math.max(1, (maxHeight / p.preferredLineHeight).floor());
  p.dispose();
  return (
    scale: scale,
    lines: maxLines == null ? lines : math.min(maxLines, lines),
  );
}

double _bestScale(
  String text,
  TextStyle base,
  TextScaler scaler,
  TextDirection direction,
  double width,
  int? maxLines,
  double minScale,
  TextAlign align,
) {
  if (!width.isFinite || text.isEmpty) return 1;
  final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  final size = base.fontSize ?? 14;
  for (final step in FitWordsText.steps) {
    if (step < minScale) break;
    final s = base.copyWith(fontSize: size * step);
    var ok = true;
    for (final w in words) {
      final p = TextPainter(
        text: TextSpan(text: w, style: s),
        textDirection: direction,
        textScaler: scaler,
        maxLines: 1,
      )..layout();
      final wide = p.width;
      p.dispose();
      if (wide > width + 0.5) {
        ok = false;
        break;
      }
    }
    if (ok && maxLines != null) {
      final p = TextPainter(
        text: TextSpan(text: text, style: s),
        textDirection: direction,
        textScaler: scaler,
        textAlign: align,
        maxLines: maxLines,
      )..layout(maxWidth: width);
      ok = !p.didExceedMaxLines;
      p.dispose();
    }
    if (ok) return step;
  }
  return math.max(minScale, FitWordsText.steps.last);
}

class _FitWords extends LeafRenderObjectWidget {
  const _FitWords({
    required this.text,
    required this.style,
    required this.scaler,
    required this.direction,
    required this.maxLines,
    required this.align,
    required this.minScale,
    required this.fixedScale,
    required this.fitHeight,
  });

  final String text;
  final TextStyle style;
  final TextScaler scaler;
  final TextDirection direction;
  final int? maxLines;
  final TextAlign align;
  final double minScale;
  final double? fixedScale;
  final bool fitHeight;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderFitWords()
    ..update(
      text,
      style,
      scaler,
      direction,
      maxLines,
      align,
      minScale,
      fixedScale,
      fitHeight,
    );

  @override
  void updateRenderObject(BuildContext context, _RenderFitWords r) => r.update(
        text,
        style,
        scaler,
        direction,
        maxLines,
        align,
        minScale,
        fixedScale,
        fitHeight,
      );
}

class _RenderFitWords extends RenderBox {
  String _text = '';
  TextStyle _style = const TextStyle();
  TextScaler _scaler = TextScaler.noScaling;
  TextDirection _direction = TextDirection.ltr;
  int? _maxLines;
  TextAlign _align = TextAlign.start;
  double _minScale = 0.62;
  double? _fixed;
  bool _fitHeight = false;
  TextPainter? _painter;

  void update(
    String text,
    TextStyle style,
    TextScaler scaler,
    TextDirection direction,
    int? maxLines,
    TextAlign align,
    double minScale,
    double? fixed,
    bool fitHeight,
  ) {
    if (_text == text &&
        _style == style &&
        _scaler == scaler &&
        _direction == direction &&
        _maxLines == maxLines &&
        _align == align &&
        _minScale == minScale &&
        _fixed == fixed &&
        _fitHeight == fitHeight) {
      return;
    }
    _text = text;
    _style = style;
    _scaler = scaler;
    _direction = direction;
    _maxLines = maxLines;
    _align = align;
    _minScale = minScale;
    _fixed = fixed;
    _fitHeight = fitHeight;
    markNeedsLayout();
    markNeedsSemanticsUpdate();
  }

  /// The text laid out for [maxWidth] (and, in a box of a fixed [maxHeight]
  /// when asked, inside it), at the size that keeps its words whole.
  TextPainter _layoutFor(
    double maxWidth, {
    double minWidth = 0,
    double maxHeight = double.infinity,
  }) {
    final fit = _chooseFit(
      _text,
      _style,
      _scaler,
      _direction,
      maxWidth,
      _fitHeight ? maxHeight : double.infinity,
      _maxLines,
      _minScale,
      _align,
      _fixed,
    );
    return TextPainter(
      text: TextSpan(
        text: _text,
        style: _style.copyWith(fontSize: (_style.fontSize ?? 14) * fit.scale),
      ),
      textDirection: _direction,
      textScaler: _scaler,
      textAlign: _align,
      maxLines: fit.lines,
      ellipsis: '…',
    )..layout(minWidth: minWidth, maxWidth: maxWidth);
  }

  @override
  double computeMinIntrinsicWidth(double height) {
    var widest = 0.0;
    for (final w in _text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
      final p = TextPainter(
        text: TextSpan(
          text: w,
          style: _style.copyWith(fontSize: (_style.fontSize ?? 14) * _minScale),
        ),
        textDirection: _direction,
        textScaler: _scaler,
        maxLines: 1,
      )..layout();
      widest = math.max(widest, p.width);
      p.dispose();
    }
    return widest;
  }

  @override
  double computeMaxIntrinsicWidth(double height) {
    final p = TextPainter(
      text: TextSpan(text: _text, style: _style),
      textDirection: _direction,
      textScaler: _scaler,
      maxLines: 1,
    )..layout();
    final w = p.width;
    p.dispose();
    return w;
  }

  @override
  double computeMinIntrinsicHeight(double width) => _heightFor(width);

  @override
  double computeMaxIntrinsicHeight(double width) => _heightFor(width);

  double _heightFor(double width) {
    final p = _layoutFor(width);
    final h = p.height;
    p.dispose();
    return h;
  }

  @override
  void performLayout() {
    _painter?.dispose();
    final p = _layoutFor(
      constraints.maxWidth,
      minWidth: constraints.minWidth,
      maxHeight: constraints.maxHeight,
    );
    _painter = p;
    size = constraints.constrain(p.size);
  }

  @override
  double? computeDryBaseline(
    BoxConstraints constraints,
    TextBaseline baseline,
  ) =>
      null;

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final p = _layoutFor(
      constraints.maxWidth,
      minWidth: constraints.minWidth,
      maxHeight: constraints.maxHeight,
    );
    final s = constraints.constrain(p.size);
    p.dispose();
    return s;
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final p = _painter;
    if (p == null) return;
    p.paint(context.canvas, offset);
  }

  @override
  void describeSemanticsConfiguration(SemanticsConfiguration config) {
    super.describeSemanticsConfiguration(config);
    config
      ..label = _text
      ..textDirection = _direction;
  }

  /// The height the text is painted at: past the box's own when it runs out of
  /// it (a test reads it, the words being no RichText).
  @override
  void debugFillProperties(DiagnosticPropertiesBuilder properties) {
    super.debugFillProperties(properties);
    properties
      ..add(StringProperty('text', _text))
      ..add(DoubleProperty('textHeight', _painter?.height));
  }

  @override
  void detach() {
    _painter?.dispose();
    _painter = null;
    super.detach();
  }
}
