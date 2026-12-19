/// How slowly a fight's turns and its animations play (the user's 19 December
/// feedback: "a bit too fast to understand everything"). [fast] is the pace
/// of before v2.10.392; [normal] (the default) is 1.5 times as long and
/// [slow] twice as long. Two settings use it: the action pace (the waits
/// between turns, the foes' moves, a roll's resolve) and the animation speed
/// (the dice throw, the hit words, the effects). The Dice speed's 2x and 4x
/// still play faster than any pace: they override it.
enum FightPace {
  slow(2.0),
  normal(1.5),
  fast(1.0);

  const FightPace(this.factor);

  /// How many times as long as before 2.10.392.
  final double factor;
}

/// What the fight's timings read, wherever they live (code without a Ref
/// too): the pace the player chose for actions and for animations, and
/// whether the Dice speed is above 1x (then both are 1).
class PaceNow {
  PaceNow._();

  static double chosenAction = FightPace.normal.factor;
  static double chosenAnim = FightPace.normal.factor;
  static bool fastForward = false;

  /// The multiplier of a turn's waits and moves.
  static double get action => fastForward ? 1.0 : chosenAction;

  /// The multiplier of the dice throw, the hit words and the effects.
  static double get anim => fastForward ? 1.0 : chosenAnim;

  /// [d] as the player's action pace plays it.
  static Duration actionTime(Duration d) =>
      Duration(microseconds: (d.inMicroseconds * action).round());

  /// [d] as the player's animation speed plays it.
  static Duration animTime(Duration d) =>
      Duration(microseconds: (d.inMicroseconds * anim).round());
}
