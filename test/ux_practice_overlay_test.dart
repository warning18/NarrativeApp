// The practice hints' look (widgets/practice_overlay.dart): a dim, a gold
// frame on the target, a parchment bubble with "n of N", Skip and Next; the
// dim and the frame take no touch (the fight stays playable under them), the
// bubble's buttons do; and the offer sheet answers yes, no and "don't ask
// again".
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/practice_offer_sheet.dart';
import 'package:narrative_data_app/widgets/practice_overlay.dart';

import 'support/pump.dart';

void main() {
  testWidgets('the guide speaks with her portrait; no speaker, no title', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 780));
    Widget hint({String title = 'Vica', String? portrait}) => MaterialApp(
          home: Scaffold(
            body: LayoutBuilder(
              builder: (context, box) => PracticeHint(
                size: box.biggest,
                target: null,
                title: title,
                portrait: portrait,
                text: 'Roll your die.',
                counter: '1 of 6',
                nextLabel: 'Next',
                skipLabel: 'Skip',
                onNext: () {},
                onSkip: () {},
              ),
            ),
          ),
        );
    await tester.pumpWidget(
      hint(
        portrait:
            'assets/visuals/companion/dog_companion_animations/Sitting_down/rotations/south.png',
      ),
    );
    // She walks in first (v2.10.404), then speaks beside the lit part.
    expect(find.byKey(const Key('practice_coach_dog')), findsOneWidget);
    expect(find.text('Vica'), findsNothing);
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('practice_coach_dog')), findsOneWidget);
    expect(find.text('Vica'), findsOneWidget);
    await tester.pumpWidget(hint(title: ''));
    expect(find.byKey(const Key('practice_coach_dog')), findsNothing);
    expect(find.byKey(const Key('practice_speaker')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the hint dims, frames the target and answers Next and Skip', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 780));
    var below = 0, next = 0, skip = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LayoutBuilder(
            builder: (context, box) => Stack(
              children: [
                Positioned(
                  left: 20,
                  top: 600,
                  child: ElevatedButton(
                    key: const Key('under'),
                    onPressed: () => below++,
                    child: const Text('Roll'),
                  ),
                ),
                Positioned.fill(
                  child: PracticeHint(
                    size: box.biggest,
                    target: const Rect.fromLTWH(10, 560, 340, 60),
                    title: 'Trainer',
                    text: 'Your Edge fills as striking faces land.',
                    counter: '2 of 6',
                    nextLabel: 'Next',
                    skipLabel: 'Skip',
                    onNext: () => next++,
                    onSkip: () => skip++,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('practice_dim')), findsOneWidget);
    expect(find.byKey(const Key('practice_light')), findsOneWidget);
    expect(find.text('2 of 6'), findsOneWidget);
    // The dim and the frame let a tap through to the fight under them.
    await tester.tap(find.byKey(const Key('under')));
    expect(below, 1);
    await tester.tap(find.byKey(const Key('practice_next')));
    await tester.tap(find.byKey(const Key('practice_end')));
    expect((next, skip), (1, 1));
    final bubble = tester.getRect(find.text('Trainer'));
    expect(bubble.right, lessThanOrEqualTo(360));
    expect(tester.takeException(), isNull);
  });

  testWidgets('the offer sheet answers, with a "don\'t ask again" box', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 780));
    ({bool yes, bool mute})? answer;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open'),
                onPressed: () async => answer = await showPracticeOfferSheet(
                  context,
                  title: 'Play the tutorial again?',
                  body: 'A practice fight.',
                  play: 'Practice',
                  skip: 'Skip',
                  muteLabel: 'Don\u2019t ask again',
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('practice_offer')), findsOneWidget);
    await tester.tap(find.byKey(const Key('practice_mute')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('practice_offer_no')));
    await tester.pumpAndSettle();
    expect(answer, (yes: false, mute: true));
  });

  testWidgets('Vica walks to the next lit part and speaks beside it', (
    tester,
  ) async {
    usePhone(tester, const Size(360, 780));
    const sit =
        'assets/visuals/companion/dog_companion_animations/Sitting_down/rotations/south.png';
    Widget hint(Rect? target, String text) => MaterialApp(
          home: Scaffold(
            body: LayoutBuilder(
              builder: (context, box) => PracticeHint(
                size: box.biggest,
                target: target,
                title: 'Vica',
                portrait: sit,
                text: text,
                counter: '1 of 6',
                nextLabel: 'Next',
                skipLabel: 'Skip',
                onNext: () {},
                onSkip: () {},
              ),
            ),
          ),
        );
    await tester.pumpWidget(hint(const Rect.fromLTWH(40, 120, 280, 60), 'Hi.'));
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    final first = tester.getTopLeft(
      find.byKey(const Key('practice_coach_dog')),
    );
    expect(find.byKey(const Key('practice_next')), findsOneWidget);
    await tester.pumpWidget(
      hint(const Rect.fromLTWH(40, 600, 280, 60), 'Now this.'),
    );
    await tester.pump();
    // Mid-walk: the words wait, she is on her way.
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('practice_next')), findsNothing);
    await tester.pump(const Duration(seconds: 2));
    final second = tester.getTopLeft(
      find.byKey(const Key('practice_coach_dog')),
    );
    expect(second.dy, greaterThan(first.dy + 200));
    expect(find.byKey(const Key('practice_next')), findsOneWidget);
    // Her bubble stays on the screen and out of the lit part.
    final bubble = tester.getRect(find.text('Now this.'));
    expect(bubble.top, greaterThanOrEqualTo(0));
    expect(bubble.bottom, lessThanOrEqualTo(780));
    expect(bubble.overlaps(const Rect.fromLTWH(40, 600, 280, 60)), isFalse);
    expect(tester.takeException(), isNull);
  });
}
