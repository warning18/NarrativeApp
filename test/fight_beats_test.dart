import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/fight_events.dart';

void main() {
  test('with no presentation queue the fight never waits', () async {
    final events = FightEvents();
    var done = false;
    unawaited(events.idle().then((_) => done = true));
    await Future<void>.delayed(Duration.zero);
    expect(done, isTrue);
    events.dispose();
  });

  test('the fight waits until the queue is idle', () async {
    final events = FightEvents();
    final queue = Completer<void>();
    events.beatsIdle = () => queue.future;
    var done = false;
    unawaited(events.idle().then((_) => done = true));
    await Future<void>.delayed(Duration.zero);
    expect(done, isFalse);
    queue.complete();
    await Future<void>.delayed(Duration.zero);
    expect(done, isTrue);
    events.dispose();
  });

  test('a stuck queue holds the fight 4 s at most', () {
    expect(fightBeatsTimeout, const Duration(seconds: 4));
  });
}
