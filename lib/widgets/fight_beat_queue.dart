// The fight's presentation line (the user's rule: "everything is one after the
// other, no asynchronous element"). The effect words already play in one strict
// line of their own (effect_word.dart); the damage numbers and effects play in
// the combat VFX layer (combat_vfx.dart). This watches both and says when
// everything has finished, so the fight can hold its next action until then:
//
//     await events.idle();   // Core's hook: events.beatsIdle = beats.idleNow
//
// It waits for nothing that cannot finish: it answers at once with nothing
// queued, and [release] frees every waiter (the fight was skipped, fast-
// forwarded, or the screen left), so no step waits forever.
import 'dart:async';

import 'combat_vfx.dart';
import 'effect_word.dart';

class FightBeatQueue {
  FightBeatQueue({required this.words, required this.vfx, this.skip});

  final EffectWordsController words;
  final CombatVfxController vfx;

  /// True when nothing should be waited for (a quick resolve, the effects off).
  final bool Function()? skip;

  final List<Completer<void>> _waiting = [];

  /// Whether a word, a number or an effect is queued or playing.
  bool get busy => words.busy || vfx.busy;

  /// Completes when every queued word, number and effect has played; at once
  /// with nothing queued, or while [skip] says so.
  Future<void> idleNow() {
    if (!busy || (skip?.call() ?? false)) return Future<void>.value();
    final done = Completer<void>();
    _waiting.add(done);
    void check() {
      if (busy && !(skip?.call() ?? false)) return;
      words.removeListener(check);
      vfx.removeListener(check);
      _waiting.remove(done);
      if (!done.isCompleted) done.complete();
    }

    words.addListener(check);
    vfx.addListener(check);
    unawaited(
      done.future.then((_) {
        words.removeListener(check);
        vfx.removeListener(check);
      }),
    );
    return done.future;
  }

  /// Frees every waiter now (the fight was skipped, or the screen left).
  void release() {
    for (final w in List.of(_waiting)) {
      if (!w.isCompleted) w.complete();
    }
    _waiting.clear();
  }
}
