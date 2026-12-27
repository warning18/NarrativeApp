// The Story board's figures are keyed too (v2.10.184, the user's "build as
// drawn"): an effect lands on the fighter's figure, as in the Tower, with the
// card as its fallback.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/fight_figures.dart';

import 'skill_fight_harness.dart';

void main() {
  testWidgets('the figures along the stage have keys the effects can find', (
    tester,
  ) async {
    await playSkillRound(tester, 'rogue_gale_cut', enemies: 2);
    final figures = tester
        .widgetList<FightFigures>(find.byType(FightFigures))
        .toList();
    expect(figures, isNotEmpty);
    final keys = [
      for (final f in figures) ...[...?f.allyKeys, ...?f.foeKeys],
    ];
    expect(
      keys.length,
      greaterThanOrEqualTo(3),
      reason: 'the hero and the two foes',
    );
    for (final k in keys) {
      expect(k.currentContext, isNotNull);
    }
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 3));
  });
}
