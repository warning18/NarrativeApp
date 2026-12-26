// v2.10.441: in the Tower a foe's wind-up shows on its tile whatever the
// party's read (foeWindupShown), a Dark ground included; an Ambush's opening
// round stays blind, and the story reads wind-ups by Perception as before.
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/enemy_intent.dart';

void main() {
  bool shown({
    bool tower = true,
    bool alive = true,
    bool ambushOpening = false,
    bool holdsCharge = false,
    bool releasing = false,
    EnemyIntent? intent,
  }) =>
      foeWindupShown(
          tower: tower,
          alive: alive,
          ambushOpening: ambushOpening,
          holdsCharge: holdsCharge,
          releasing: releasing,
          pendingIntent: intent);

  test('a wind-up coming shows: winding up, holding, releasing', () {
    expect(shown(intent: EnemyIntent.charge), isTrue);
    expect(shown(holdsCharge: true), isTrue);
    expect(shown(releasing: true, intent: EnemyIntent.attack), isTrue);
  });

  test('any other move shows nothing here', () {
    for (final intent in EnemyIntent.values) {
      if (intent == EnemyIntent.charge) continue;
      expect(shown(intent: intent), isFalse, reason: '$intent');
    }
    expect(shown(), isFalse);
  });

  test("an ambush's opening round, a foe down, the story: hidden", () {
    expect(shown(intent: EnemyIntent.charge, ambushOpening: true), isFalse);
    expect(shown(intent: EnemyIntent.charge, alive: false), isFalse);
    expect(shown(intent: EnemyIntent.charge, tower: false), isFalse);
  });
}
