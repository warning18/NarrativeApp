// The Inker's Flurry lands its two hits as one blow (coreResult): a
// critical on either hit is the blow's, so the fight says "Critical!" when
// the second hit alone was one (QA, 29 December 2026: 15 said, 19 landed,
// no word).
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/combat_engine.dart'
    show PlayerActionResult;
import 'package:narrative_data_app/combat/profession_cores.dart';

void main() {
  const plain = PlayerActionResult(
      damageDealt: 7, healingDone: 0, blockAmount: 0, message: 'hit');

  test('the blow keeps its own critical unless told', () {
    expect(coreResult(plain, damage: 19).isCritical, isFalse);
    expect(coreResult(plain, damage: 19).damageDealt, 19);
  });

  test("the second hit's critical is the blow's", () {
    final r = coreResult(plain, damage: 19, critical: true);
    expect(r.isCritical, isTrue);
    expect(r.damageDealt, 19);
    expect(r.message, 'hit');
  });
}
