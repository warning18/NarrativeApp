// The leaves of a reward (ink/ink_reward_leaves.dart): none on a common
// table, a layer of leaves for each rarity above it, the redder and the thicker
// the rarer; nothing under Reduce Motion.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_reward_leaves.dart';

Widget _host(int rarity, {bool reduce = false}) => MediaQuery(
      data: MediaQueryData(disableAnimations: reduce),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: SizedBox(
          width: 360,
          height: 640,
          child: InkRewardLeaves(rarity: rarity),
        ),
      ),
    );

void main() {
  test(
    'the rarer the reward, the more leaves, from the sprites that colour them',
    () {
      expect(rewardLeafSprites.keys, [1, 2, 3, 4]);
      var last = 0;
      for (final r in [1, 2, 3, 4]) {
        final (back, front) = rewardLeafCounts[r]!;
        expect(back + front, greaterThan(last), reason: 'rarity $r');
        last = back + front;
        expect(front, lessThan(back), reason: 'a few big ones in front');
      }
      // Dark spring greens, autumn yellows, then the reds.
      expect(rewardLeafSprites[1], everyElement(startsWith('s_')));
      expect(rewardLeafSprites[2], contains('a_ginkgo'));
      expect(rewardLeafSprites[3], contains('leaf1'));
      expect(rewardLeafSprites[4], everyElement(startsWith('leaf')));
    },
  );

  testWidgets('a common table has no leaves; each rarer one has its layer', (
    t,
  ) async {
    await t.pumpWidget(_host(0));
    expect(
      find.byType(CustomPaint).evaluate().where(
            (e) =>
                e.widget.key is ValueKey &&
                '${e.widget.key}'.contains('reward'),
          ),
      isEmpty,
    );
    for (final (rarity, key) in [
      (1, const Key('tower_reward_leaves_1')),
      (2, const Key('tower_reward_leaves_2')),
      (3, const Key('tower_reward_leaves_3')),
      (4, const Key('tower_reward_leaves_4')),
    ]) {
      await t.pumpWidget(_host(rarity));
      expect(find.byKey(key), findsOneWidget, reason: 'rarity $rarity');
    }
  });

  testWidgets('Reduce Motion: no leaves', (t) async {
    await t.pumpWidget(_host(4, reduce: true));
    expect(find.byKey(const Key('tower_reward_leaves_4')), findsNothing);
  });
}
