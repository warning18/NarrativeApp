// QA: the short settle most widget tests use after pumping the app or a
// screen: three rounds of a real 100 ms (the game data loads from the bundle
// in a real future, which `pump` alone never waits for) and a 100 ms frame.
// It was written out in 39 files.
import 'dart:ui' show Size;

import 'package:flutter/widgets.dart' show Key;
import 'package:flutter_test/flutter_test.dart';

final _settled = Expando<bool>();

Future<void> settleApp(WidgetTester tester) async {
  // The first settle of a test waits as long as the game data takes to load
  // from the bundle; the later ones only let the screen catch up (a real
  // pause of 30 ms a round was enough in every test: QA's speed pass).
  final first = _settled[tester] == null;
  _settled[tester] = true;
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
        () => Future<void>.delayed(Duration(milliseconds: first ? 100 : 30)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// [rounds] rounds of a real pause of [realMs] (the game's async work and its
/// bundle loads run in real futures, which `pump` alone never waits for) and a
/// frame of [frameMs]. The loop that 98 test files wrote out as their own
/// `settle`.
Future<void> settleRounds(WidgetTester tester,
    {int rounds = 8, int realMs = 40, int frameMs = 100}) async {
  for (var i = 0; i < rounds; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(Duration(milliseconds: realMs)));
    await tester.pump(Duration(milliseconds: frameMs));
  }
}

/// Taps the Tower's pop-ins away when they are up (the floor's arrival, which
/// waits for a tap since 2.10.551, the ambush banner, the sudden-event card): the floor's choice or fight waits behind them.
Future<void> dismissPopins(WidgetTester tester) async {
  for (final k in [
    'tower_arrival',
    'tower_ambush_banner',
    'tower_event_intro'
  ]) {
    final f = find.byKey(Key(k));
    if (f.evaluate().isEmpty) continue;
    await tester.tap(f.first);
    await settleRounds(tester, rounds: 12, realMs: 20);
  }
}

/// The pantheon's second step (the clan choice of a Level Up): a tap on a
/// banner only zooms and shows the clan's info; Open opens its pouch. Taps
/// Open when the info is up, and does nothing on a plain pouch step.
Future<void> openClan(WidgetTester tester) async {
  final open = find.byKey(const Key('tower_pantheon_open'));
  if (open.evaluate().isEmpty) return;
  await tester.tap(open);
  await settleRounds(tester, rounds: 12, realMs: 20);
}

/// A phone-sized window for the test at [pixelRatio] (1 unless a picture is
/// wanted sharper), put back after it (the three lines every layout test
/// began with).
///
/// [bars]: the status bar's height and the navigation bar's, which every real
/// phone takes from the page (the app is drawn between them, main.dart).
void usePhone(WidgetTester tester, Size size,
    {double pixelRatio = 1, (double, double) bars = (0, 0)}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = pixelRatio;
  final inset =
      FakeViewPadding(top: bars.$1 * pixelRatio, bottom: bars.$2 * pixelRatio);
  tester.view.padding = inset;
  tester.view.viewPadding = inset;
  addTearDown(tester.view.reset);
}

/// Lets [steps] frames of 100 ms go by, with a short real pause each for the
/// game's async work. For a moment that has no screen sign to wait for (the
/// enemy's turn after a Confirm): it replaces a poll for text that no longer
/// existed, which always ran to its limit at 300 ms of real time a step.
Future<void> pumpFor(WidgetTester tester, int steps) async {
  for (var i = 0; i < steps; i++) {
    await tester
        .runAsync(() => Future<void>.delayed(const Duration(milliseconds: 10)));
    await tester.pump(const Duration(milliseconds: 100));
  }
}
