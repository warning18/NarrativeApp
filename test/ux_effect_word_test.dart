// The fight's effect words (v2.10.317): the layer shows a word on a figure's
// head, all the words in one strict line.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/effect_word.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/pump.dart';
import 'support/old_pace.dart';

void main() {
  useOldPace();
  Widget stage(
    EffectWordsController c,
    GlobalKey figure, {
    bool still = false,
  }) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Stack(
            children: [
              Positioned(
                left: 150,
                top: 300,
                child: FigureAnchorMark(
                  figure: figure,
                  ally: false,
                  child: const SizedBox(width: 48, height: 48),
                ),
              ),
              Positioned.fill(
                child: EffectWordLayer(controller: c, reducedMotion: still),
              ),
            ],
          ),
        ),
      );

  testWidgets('a word shows on the figure, then is gone', (tester) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    final figure = GlobalKey();
    await tester.pumpWidget(stage(c, figure));
    c.show('Critical!', EffectWordKind.crit, figure);
    expect(c.active, 1);
    await tester.pump();
    // With nothing holding it, a word starts 150 ms after and lasts 700 ms.
    await tester.pump(const Duration(milliseconds: 400));
    expect(c.active, 1);
    await tester.pump(const Duration(milliseconds: 700));
    expect(c.active, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'one strict line: a word starts after the one before it ends,'
      ' even on another fighter', (tester) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    final a = GlobalKey(), b = GlobalKey();
    await tester.pumpWidget(stage(c, a));
    FigureAnchors.setCard(b, a);
    c.show('Critical!', EffectWordKind.crit, a);
    c.show('Burning!', EffectWordKind.burn, b);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    // The first plays (150 to 850), the second waits behind it.
    expect(c.active, 2);
    await tester.pump(const Duration(milliseconds: 400));
    // The first has ended; the second plays (950 to 1650): not in parallel.
    expect(c.active, 1);
    await tester.pump(const Duration(milliseconds: 900));
    expect(c.active, 0);
  });

  testWidgets('reduce motion: a still word, gone 600 ms after it starts', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    final figure = GlobalKey();
    await tester.pumpWidget(stage(c, figure, still: true));
    c.show('Stunned!', EffectWordKind.stun, figure);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(c.active, 1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.active, 0);
  });

  testWidgets('a word waits while the fight\'s numbers play, then follows', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    var numbersPlaying = true;
    c.holdWhile = () => numbersPlaying;
    final figure = GlobalKey();
    await tester.pumpWidget(stage(c, figure));
    c.show('Critical!', EffectWordKind.crit, figure);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1500));
    // Far past its lead, still not started: the number is on screen.
    expect(c.active, 1);
    numbersPlaying = false;
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 500));
    expect(c.active, 1, reason: 'it plays now, 150 ms after the number');
    await tester.pump(const Duration(milliseconds: 700));
    expect(c.active, 0);
  });

  testWidgets('a stuck effect cannot hold a word for ever', (tester) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    c.holdWhile = () => true;
    final figure = GlobalKey();
    await tester.pumpWidget(stage(c, figure));
    c.show('Dodge!', EffectWordKind.dodge, figure);
    await tester.pump();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(c.active, 0, reason: 'after 2.5 s it plays anyway, and is gone');
  });

  test('every kind draws its own word, once (cached)', () {
    for (final k in EffectWordKind.values) {
      final a = effectWordArt('Word!', k);
      expect(
        identical(a, effectWordArt('Word!', k)),
        isTrue,
        reason: '${k.name} is cached',
      );
      expect(a.textWidth, greaterThan(100), reason: k.name);
    }
    expect(
      identical(
        effectWordArt('Word!', EffectWordKind.frozen),
        effectWordArt('Word!', EffectWordKind.shocked),
      ),
      isFalse,
    );
  });
}
