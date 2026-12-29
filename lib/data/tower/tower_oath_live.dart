// What a sworn oath has done so far in one fight (rules 38), for the
// screens to show (UX): the blow sent back by the Compact, the Vigil's heal,
// the Mire's poison on the foe last hit, the Crows' Momentum and the hits it
// still holds through, and the oath's step. Read-only for the screens: the
// fight (fight_screen.dart's _oathTally) is the only writer.

import 'tower_oath_terms.dart' show TowerOath, TowerOathTerms, oathMireStackCap;

/// The fight's running count of what the oath did (written by the fight).
class TowerOathTally {
  /// The Compact: what the last blocked blow (its thorns) or the last burst
  /// sent back, and all of it.
  int thornsLast = 0;
  int thornsTotal = 0;

  /// The Vigil: what the last round's opening heal gave, and all of it.
  int vigilLast = 0;
  int vigilTotal = 0;

  /// The Compact's riposte: what the store last added to a hit, and all of
  /// it.
  int riposteLast = 0;
  int riposteTotal = 0;

  /// The Mire: the poison left on the foe the hero last hit.
  int mireLast = 0;

  void riposte(int n) {
    riposteLast = n;
    riposteTotal += n;
  }

  void thorns(int n) {
    thornsLast = n;
    thornsTotal += n;
  }

  void vigil(int n) {
    vigilLast = n;
    vigilTotal += n;
  }
}

/// One look at a sworn oath in the fight now. Every figure is 0 for an oath
/// it doesn't belong to.
class TowerOathLive {
  const TowerOathLive({
    required this.oath,
    required this.step,
    this.thornsLast = 0,
    this.thornsTotal = 0,
    this.store = 0,
    this.burstAt = 0,
    this.riposteLast = 0,
    this.riposteTotal = 0,
    this.vigilLast = 0,
    this.vigilTotal = 0,
    this.mireLast = 0,
    this.mireCap,
    this.momentum = 0,
    this.holdsLeft = 0,
    this.holds = 0,
  });

  /// From the fight's [terms], [tally], Momentum and holds left.
  factory TowerOathLive.of(TowerOathTerms terms, TowerOathTally tally,
          {required int momentum, required int holdsLeft, double store = 0}) =>
      TowerOathLive(
        oath: terms.oath,
        step: terms.level,
        thornsLast: tally.thornsLast,
        thornsTotal: tally.thornsTotal,
        store: terms.storeShare > 0 ? store.floor() : 0,
        burstAt: terms.burstAt,
        riposteLast: tally.riposteLast,
        riposteTotal: tally.riposteTotal,
        vigilLast: tally.vigilLast,
        vigilTotal: tally.vigilTotal,
        mireLast: tally.mireLast,
        mireCap: terms.oath == TowerOath.mire ? oathMireStackCap : null,
        momentum: terms.oath == TowerOath.crows ? momentum : 0,
        holdsLeft: terms.oath == TowerOath.crows ? holdsLeft : 0,
        holds: terms.momentumHolds,
      );

  final TowerOath oath;

  /// The oath's step, 1 to 3.
  final int step;

  /// The Compact: the last blow sent back, and the fight's total.
  final int thornsLast;
  final int thornsTotal;

  /// The Compact's store now: toward [burstAt] (its burst), or, with
  /// [burstAt] 0, what its riposte adds to the hero's next hit.
  final int store;
  final int burstAt;

  /// The Compact's riposte: what it last added to a hit, and the fight's
  /// total.
  final int riposteLast;
  final int riposteTotal;

  /// The Vigil: the last round's heal, and the fight's total.
  final int vigilLast;
  final int vigilTotal;

  /// The Mire: the poison on the foe last hit, and how high it can stack
  /// (null: it doesn't stack).
  final int mireLast;
  final int? mireCap;

  /// The Crows: the hero's Momentum, and the hits it still holds through of
  /// [holds].
  final int momentum;
  final int holdsLeft;
  final int holds;
}
