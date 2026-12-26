// Scratch tool of the UX count (docs/qa/ux-less-is-more.md): what the screen
// shows at rest.
import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

bool _route(Element e) {
  final r = ModalRoute.of(e);
  return r == null || r.isCurrent;
}

/// The part of [e] the player sees, or null.
Rect? seen(Element e, Rect page) {
  final box = e.renderObject;
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  Rect r;
  try { r = MatrixUtils.transformRect(box.getTransformTo(null), Offset.zero & box.size); } catch (_) { return null; }
  final whole = r;
  r = r.intersect(page);
  var ok = true;
  e.visitAncestorElements((a) {
    final w = a.widget;
    if ((w is Opacity && w.opacity < .15) || (w is AnimatedOpacity && w.opacity < .15) || (w is FadeTransition && w.opacity.value < .15) || (w is Offstage && w.offstage) || (w is Visibility && !w.visible)) ok = false;
    return ok;
  });
  if (!ok) return null;
  RenderObject? p = box.parent;
  while (p != null) {
    if (p is RenderAbstractViewport || p is RenderClipRect || p is RenderClipRRect || p is RenderClipPath) {
      final b = p as RenderBox;
      if (b.hasSize) r = r.intersect(MatrixUtils.transformRect(b.getTransformTo(null), Offset.zero & b.size));
    }
    p = p.parent;
  }
  if (r.width < 2 || r.height < 2) return null;
  if (r.width * r.height < .4 * whole.width * whole.height) return null;
  return r;
}

/// Whether something painted later and taking the taps lies on [e]'s middle.
bool Function(Element, Rect) covers(WidgetTester tester) {
  final order = <RenderObject, int>{};
  var n = 0;
  void walk(RenderObject o) { order[o] = n++; o.visitChildren(walk); }
  walk(tester.binding.renderViews.first);
  return (e, r) {
    final own = e.renderObject!;
    final res = HitTestResult();
    tester.binding.hitTestInView(res, r.center, tester.view.viewId);
    RenderObject? h;
    for (final x in res.path) { if (x.target is RenderObject) { h = x.target as RenderObject; break; } }
    if (h == null) return false;
    for (RenderObject? p = own; p != null; p = p.parent) { if (identical(p, h)) return false; }
    for (RenderObject? p = h; p != null; p = p.parent) { if (identical(p, own)) return false; }
    return (order[h] ?? 0) > (order[own] ?? 0);
  };
}

Map<String, dynamic> census(WidgetTester tester, String name, Rect page, {bool Function(Element e)? only}) {
  final texts = <Map<String, dynamic>>[], icons = <Rect>[], pics = <Rect>[], buttons = <Map<String, dynamic>>[], below = <String>[];
  bool take(Element e) => _route(e) && (only == null || only(e));
  final num = RegExp(r'\d');
  final under = covers(tester);
  var behind = 0;
  for (final e in find.byType(RichText).evaluate()) {
    if (!take(e)) continue;
    final t = (e.widget as RichText).text.toPlainText(includePlaceholders: false).replaceAll('\n', ' ').trim();
    if (t.isEmpty) continue;
    final r = seen(e, page);
    if (r == null) continue;
    if (under(e, r)) { if (!t.runes.every((c) => c >= 0xE000)) behind += t.split(RegExp(r'\s+')).length; continue; }
    if (t.runes.every((c) => c >= 0xE000)) { icons.add(r); continue; }
    double? size; FontWeight? fw; Color? color; String? family;
    (e.widget as RichText).text.visitChildren((s) { if (s is TextSpan && (s.text ?? '').trim().isNotEmpty) { size ??= s.style?.fontSize; } return true; });
    final st = (e.widget as RichText).text.style; size ??= st?.fontSize ?? 14; fw = st?.fontWeight; color = st?.color; family = st?.fontFamily;
    var scale = 1.0; try { scale = (e.renderObject! as RenderBox).getTransformTo(null).getMaxScaleOnAxis(); } catch (_) {}
    texts.add({'t': t, 'x': r.left.round(), 'y': r.top.round(), 'w': r.width.round(), 'h': r.height.round(), 's': (size! * scale * 2).round() / 2, 'f': family, 'b': fw?.value, 'c': color?.toARGB32().toRadixString(16)});
  }
  void pic(Rect r) { if (r.shortestSide < 7) return; final list = r.longestSide <= 72 ? icons : pics; if (list.any((o) => (o.center - r.center).distance < 5 && (o.width - r.width).abs() < 24)) return; list.add(r); }
  for (final e in find.byWidgetPredicate((w) => w is RawImage || (w is CustomPaint && w.child == null && (w.painter != null || w.foregroundPainter != null))).evaluate()) {
    if (!take(e)) continue; final r = seen(e, page); if (r != null && !under(e, r)) pic(r);
  }
  for (final e in find.byWidgetPredicate((w) => (w is GestureDetector && w.onTap != null) || (w is InkResponse && w.onTap != null) || (w is ButtonStyleButton && w.onPressed != null) || (w is IconButton && w.onPressed != null)).evaluate()) {
    if (!take(e)) continue;
    String label() => [for (final x in find.descendant(of: find.byElementPredicate((y) => y == e), matching: find.byType(RichText)).evaluate()) (x.widget as RichText).text.toPlainText(includePlaceholders: false).trim()].where((x) => x.isNotEmpty && !x.runes.every((c) => c >= 0xE000)).join(' ');
    final r = seen(e, page);
    if (r == null) { final b = e.renderObject; if (b is RenderBox && b.attached && b.hasSize) { final g = b.localToGlobal(Offset.zero) & b.size; if (g.top >= page.top && g.bottom > page.bottom && g.left < page.right) { final l = label(); if (l.isNotEmpty && l.length < 40 && !below.contains(l)) below.add(l); } } continue; }
    if (under(e, r)) continue;
    if (r.width > page.width * .97 && r.height > page.height * .6) continue;
    if (buttons.any((o) { final b = o['r'] as Rect; return (b.center - r.center).distance < 6 && (b.width - r.width).abs() < 30; })) continue;
    buttons.add({'r': r, 'l': label()});
  }
  var words = 0, numbers = 0; final sizes = <double>{}; var area = 0.0;
  for (final t in texts) {
    for (final w in (t['t'] as String).split(RegExp(r'[\s\u00a0\u202f]+'))) { if (w.isEmpty) continue; if (num.hasMatch(w)) { numbers++; } else if (RegExp(r'[A-Za-zÀ-ÿœŒ]').hasMatch(w)) { words++; } }
    sizes.add(t['s'] as double); area += (t['w'] as int) * (t['h'] as int);
  }
  final scroll = <double>[];
  for (final e in find.byType(Scrollable).evaluate()) { if (!take(e) || seen(e, page) == null) continue; final s = (e as StatefulElement).state as ScrollableState; if (s.position.hasContentDimensions && s.position.axis == Axis.vertical && s.position.maxScrollExtent > 4) scroll.add(s.position.maxScrollExtent); }
  texts.sort((a, b) => a['y'] != b['y'] ? (a['y'] as int) - (b['y'] as int) : (a['x'] as int) - (b['x'] as int));
  return {'name': name, 'words': words, 'behind': behind, 'numbers': numbers, 'icons': icons.length, 'pictures': pics.length, 'buttons': buttons.length, 'sizes': (sizes.toList()..sort()), 'area': (100 * area / (page.width * page.height)).round(), 'scroll': scroll.isEmpty ? 0 : scroll.reduce(max).round(), 'below': below, 'labels': [for (final b in buttons) {'l': b['l'], 'x': (b['r'] as Rect).left.round(), 'y': (b['r'] as Rect).top.round(), 'w': (b['r'] as Rect).width.round(), 'h': (b['r'] as Rect).height.round()}], 'texts': texts};
}

void censusTo(String file, Map<String, dynamic> c) => File(file).writeAsStringSync('${jsonEncode(c)}\n', mode: FileMode.append);
