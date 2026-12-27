// The effect words cover the whole panel of whoever is hit (their card), and a
// critical throws blood: a word on a figure that has a card draws without
// error over that card's whole box, and the card's box is what the layer
// spans (FigureAnchors.panelOf).
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/effect_word.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/pump.dart';
import 'support/old_pace.dart';

void main() {
  useOldPace();
  testWidgets('a critical covers the whole panel and then is gone', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    final figure = GlobalKey();
    final card = GlobalKey();
    FigureAnchors.setCard(figure, card);
    await tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            Positioned(
              left: 200,
              top: 100,
              child: SizedBox(key: card, width: 180, height: 70),
            ),
            Positioned(
              left: 210,
              top: 120,
              child: FigureAnchorMark(
                figure: figure,
                ally: false,
                child: const SizedBox(width: 30, height: 30),
              ),
            ),
            Positioned.fill(child: EffectWordLayer(controller: c)),
          ],
        ),
      ),
    );
    final panel = FigureAnchors.panelOf(figure)!;
    expect(panel.size, const Size(180, 70));
    c.show('Critical!', EffectWordKind.crit, figure);
    await tester.pump();
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 25));
    }
    expect(c.active, 1);
    await tester.pump(const Duration(milliseconds: 700));
    expect(c.active, 0);
    expect(tester.takeException(), isNull);
  });
}
