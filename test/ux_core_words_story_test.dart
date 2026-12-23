// The calling bars' words keep their own colours in the story's fights, even
// under a dark theme: only the Tower's dark ink fight (onDark) lightens them
// (2.10.432, the manager's review of #1753).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/widgets/core_bars.dart';
import 'package:narrative_data_app/widgets/fury_meter.dart';

void main() {
  const edge = Color(0xFF7A3B8C);

  Future<void> pump(WidgetTester tester, Widget child) =>
      tester.pumpWidget(MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: Scaffold(body: Column(children: [child]))));

  Color? colorOf(WidgetTester tester, String text) {
    final rich = tester
        .widgetList<RichText>(find.byType(RichText))
        .map((r) => r.text)
        .toList();
    Color? found;
    for (final span in rich) {
      span.visitChildren((s) {
        if (s is TextSpan && s.text == text) {
          found = s.style?.color;
          return false;
        }
        return true;
      });
      if (found != null) break;
    }
    return found;
  }

  testWidgets('story: a calling bar keeps its colours under a dark theme',
      (tester) async {
    await pump(
        tester,
        const CoreBar(
            title: 'Edge',
            pip: CorePip.dagger,
            count: 1,
            top: 3,
            color: edge,
            showCount: true,
            captions: ['ready soon']));
    expect(colorOf(tester, 'EDGE'), edge);
    expect(colorOf(tester, '/3'), edge.withValues(alpha: 0.6));
    expect(colorOf(tester, 'ready soon'), edge.withValues(alpha: 0.85));
  });

  testWidgets('story: the Fury title keeps its colour under a dark theme',
      (tester) async {
    await pump(tester, const FuryMeter(fury: 1));
    expect(colorOf(tester, 'FURY'), FuryMeter.ink);
  });

  testWidgets('Tower: the same words are lightened on the dark ground',
      (tester) async {
    await pump(
        tester,
        const CoreBar(
            title: 'Edge',
            pip: CorePip.dagger,
            count: 1,
            top: 3,
            color: edge,
            onDark: true));
    expect(colorOf(tester, 'EDGE'), isNot(edge));
  });
}
