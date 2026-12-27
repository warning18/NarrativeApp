import 'dart:async';

// The fight's presentation line (v2.10.318, fight_beat_queue.dart): idleNow
// completes when every word and every number or effect has played, at once
// with nothing queued or when skipped, and release frees every waiter.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/combat/skill_vfx.dart';
import 'package:narrative_data_app/widgets/effect_word.dart';
import 'package:narrative_data_app/widgets/fight_beat_queue.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';

import 'support/pump.dart';
import 'support/old_pace.dart';

void main() {
  useOldPace();
  late EffectWordsController words;
  late CombatVfxController vfx;
  final figure = GlobalKey();
  final box = GlobalKey();

  setUp(() {
    words = EffectWordsController();
    vfx = CombatVfxController();
  });

  Widget stage() => MaterialApp(
        home: Stack(
          children: [
            Positioned(
              left: 150,
              top: 300,
              child: FigureAnchorMark(
                figure: figure,
                ally: false,
                child: SizedBox(key: box, width: 48, height: 48),
              ),
            ),
            Positioned.fill(child: CombatVfxLayer(controller: vfx)),
            Positioned.fill(child: EffectWordLayer(controller: words)),
          ],
        ),
      );

  testWidgets('with nothing queued it answers at once', (tester) async {
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(stage());
    final beats = FightBeatQueue(words: words, vfx: vfx);
    var done = false;
    unawaited(beats.idleNow().then((_) => done = true));
    await tester.pump();
    expect(done, isTrue);
  });

  testWidgets('it waits for a word, then answers', (tester) async {
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(stage());
    final beats = FightBeatQueue(words: words, vfx: vfx);
    words.show('Dodge!', EffectWordKind.dodge, figure);
    var done = false;
    unawaited(beats.idleNow().then((_) => done = true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(done, isFalse, reason: 'the word is still playing');
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 50));
    expect(done, isTrue);
  });

  testWidgets('it waits for a number or an effect, then answers', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(stage());
    final beats = FightBeatQueue(words: words, vfx: vfx);
    vfx.play(style: VfxStyle.slash, target: box, text: '-5');
    expect(vfx.busy, isTrue);
    var done = false;
    unawaited(beats.idleNow().then((_) => done = true));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(done, isFalse);
    for (var i = 0; i < 60 && !done; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(done, isTrue);
    expect(vfx.busy, isFalse);
  });

  testWidgets('a skipped fight waits for nothing; release frees waiters', (
    tester,
  ) async {
    usePhone(tester, const Size(412, 860));
    await tester.pumpWidget(stage());
    var skip = false;
    final beats = FightBeatQueue(words: words, vfx: vfx, skip: () => skip);
    words.show('Parry!', EffectWordKind.parry, figure);
    var waited = false;
    unawaited(beats.idleNow().then((_) => waited = true));
    await tester.pump();
    expect(waited, isFalse);
    beats.release();
    await tester.pump();
    expect(waited, isTrue, reason: 'release frees the waiter');
    skip = true;
    var instant = false;
    unawaited(beats.idleNow().then((_) => instant = true));
    await tester.pump();
    expect(instant, isTrue, reason: 'a skipped fight does not wait');
  });
}
