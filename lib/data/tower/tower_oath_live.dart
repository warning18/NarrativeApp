// What a sworn oath has done so far in one fight (rules 38), for the
// screens to show (UX): the Compact's riposte waiting and spent, the Vigil's
// heal, the Mire's poison on the foe last hit, the Crows' Momentum and the
// hits it still survives, and the oath's step. Read-only for the screens:
// the fight (fight_screen.dart's _oathTally and _oathStore) is the only
// writer.

import 'tower_oath_terms.dart' show TowerOath, TowerOathTerms, oathMireStackCap;

/// The fight's running count of what the oath did (written by the fight).
class TowerOathTally {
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
    this.riposteReady = 0,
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

  /// From the fight's [terms], [tally], Momentum, holds left and store.
  factory TowerOathLive.of(TowerOathTerms terms, TowerOathTally tally,
          {required int momentum, required int holdsLeft, double store = 0}) =>
      TowerOathLive(
        oath: terms.oath,
        step: terms.level,
        riposteReady: terms.riposteFrom(store),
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

  /// The Compact's riposte: what waits for the hero's next hit that lands
  /// (the plate's word already counts it), what it last added, and the
  /// fight's total.
  final int riposteReady;
  final int riposteLast;
  final int riposteTotal;

  /// The Vigil: the last round's heal, and the fight's total.
  final int vigilLast;
  final int vigilTotal;

  /// The Mire: the poison on the foe last hit, and how high it stacks.
  final int mireLast;
  final int? mireCap;

  /// The Crows: the hero's Momentum, and the hits it still survives this
  /// fight of [holds].
  final int momentum;
  final int holdsLeft;
  final int holds;
}
