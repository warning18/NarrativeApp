/// How long a Tower win's packets and coins stay: 800 ms times the player's
/// action pace, divided by the dice speed, never under 0.6 s (2x and 4x
/// included).
Duration towerWinHold(num actionPace, num diceFactor) => Duration(
      milliseconds: (800 * actionPace / diceFactor).round().clamp(600, 100000),
    );
