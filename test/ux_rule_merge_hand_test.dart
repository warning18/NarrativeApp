// A rule card and a merge card dealt together (#1779, the user's pick B): the
// merge comes in front, and the rule under it keeps a strip wide enough to
// tap, on a 360 px phone and a 412 px one.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerHandFrontOf, towerHandRoomyOf;
import 'package:narrative_data_app/widgets/clan_offer_gifts.dart';

import 'support/pump.dart';

void main() {
  const offer = [
    TowerReward(TowerRewardKind.skill, id: 'a'),
    TowerReward(TowerRewardKind.skill, id: 'b'),
    TowerReward(TowerRewardKind.skill, id: 'c'),
    TowerReward(TowerRewardKind.rare, id: 'rule'),
    TowerReward(TowerRewardKind.fuse, id: 'merge'),
  ];

  test('the merge is in front, the rule keeps the wider strip', () {
    expect(towerHandFrontOf(offer), 4);
    expect(towerHandRoomyOf(offer), 4);
    // One rare card: no widened strip.
    expect(towerHandRoomyOf(offer.take(4).toList()), -1);
  });

  for (final width in [360.0, 412.0]) {
    testWidgets('both can be tapped at $width px', (tester) async {
      usePhone(tester, Size(width, 780));
      final tapped = <int>[];
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.bottomCenter,
              child: ClanHandFan(
                cards: [
                  for (var i = 0; i < offer.length; i++)
                    Container(
                      width: 208,
                      height: 344,
                      color: Colors.primaries[i],
                    ),
                ],
                keys: [for (var i = 0; i < offer.length; i++) Key('card_$i')],
                lit: -1,
                front: towerHandFrontOf(offer),
                roomy: towerHandRoomyOf(offer),
                onTap: tapped.add,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final rule = tester.getRect(find.byKey(const Key('card_3')));
      final merge = tester.getRect(find.byKey(const Key('card_4')));
      // The rule's strip, left of the merge in front of it.
      final strip = merge.left - rule.left;
      expect(
        strip,
        greaterThanOrEqualTo(30),
        reason: 'the rule shows a tappable strip at $width px',
      );
      await tester.tapAt(Offset(rule.left + strip / 2, rule.center.dy));
      await tester.tapAt(merge.center);
      expect(tapped, [3, 4]);
    });
  }
}
