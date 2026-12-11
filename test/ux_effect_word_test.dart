// The fight's effect words (v2.10.317): the layer shows a word on a figure's
// head, one at a time per figure, and the Settings row switches its lettering.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/settings_screen.dart';
import 'package:narrative_data_app/widgets/effect_word.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/pump.dart';

void main() {
  Widget stage(EffectWordsController c, GlobalKey figure,
          {bool still = false}) =>
      MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: still),
          child: Stack(children: [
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
                child: EffectWordLayer(controller: c, reducedMotion: still)),
          ]),
        ),
      );

  testWidgets('a word shows on the figure, then is gone', (tester) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    final figure = GlobalKey();
    await tester.pumpWidget(stage(c, figure));
    c.show('Critical!', EffectWordKind.crit, figure, graffiti: false);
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
    c.show('Critical!', EffectWordKind.crit, a, graffiti: false);
    c.show('Burning!', EffectWordKind.burn, b, graffiti: false);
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

  testWidgets('reduce motion: a still word, gone 600 ms after it starts',
      (tester) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    final figure = GlobalKey();
    await tester.pumpWidget(stage(c, figure, still: true));
    c.show('Stunned!', EffectWordKind.stun, figure, graffiti: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));
    expect(c.active, 1);
    await tester.pump(const Duration(milliseconds: 300));
    expect(c.active, 0);
  });

  testWidgets('a word waits while the fight\'s numbers play, then follows',
      (tester) async {
    usePhone(tester, const Size(412, 860));
    final c = EffectWordsController();
    var numbersPlaying = true;
    c.holdWhile = () => numbersPlaying;
    final figure = GlobalKey();
    await tester.pumpWidget(stage(c, figure));
    c.show('Critical!', EffectWordKind.crit, figure, graffiti: false);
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
    c.show('Dodge!', EffectWordKind.dodge, figure, graffiti: false);
    await tester.pump();
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(c.active, 0, reason: 'after 2.5 s it plays anyway, and is gone');
  });

  test('the two lettering styles draw different pictures, cached', () {
    final brush = effectWordArt('Burning!', EffectWordKind.burn, false);
    final graffiti = effectWordArt('Burning!', EffectWordKind.burn, true);
    expect(identical(brush, graffiti), isFalse);
    expect(
        identical(brush, effectWordArt('Burning!', EffectWordKind.burn, false)),
        isTrue);
    expect(brush.textWidth, greaterThan(100));
  });

  testWidgets('the Settings row switches Brush and Graffiti', (tester) async {
    SharedPreferences.setMockInitialValues({});
    usePhone(tester, const Size(412, 860));
    final container = ProviderContainer();
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: const MaterialApp(home: SettingsScreen())));
    await tester.pump();
    final row = find.byKey(const Key('effect_word_setting'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).first);
    expect(container.read(effectWordGraffitiProvider), isFalse);
    await tester.tap(find.descendant(of: row, matching: find.text('Graffiti')));
    await tester.pump();
    expect(container.read(effectWordGraffitiProvider), isTrue);
    await tester.tap(find.descendant(of: row, matching: find.text('Brush')));
    await tester.pump();
    expect(container.read(effectWordGraffitiProvider), isFalse);
  });
}
