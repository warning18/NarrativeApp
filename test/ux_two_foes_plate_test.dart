// Two foes on a small phone (#1766): a plate under 180 px wide shows the foe's
// plain name on a line of its own, readable (9 px at the least), its marks
// under it; a wider plate keeps the full title.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_look.dart'
    show TowerPanelStyle;
import 'package:narrative_data_app/utils/game_icons.dart';
import 'package:narrative_data_app/widgets/enemy_groups.dart';
import 'package:narrative_data_app/widgets/fight_block.dart';

void main() {
  Future<void> plate(WidgetTester tester, double width) =>
      tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: TowerPanelStyle(
                  child: Align(
                      alignment: Alignment.topLeft,
                      child: SizedBox(
                        width: width,
                        child: FightBlock(
                          name: 'Venomous Inquisition Auxiliary',
                          plainName: 'Inquisition Auxiliary',
                          plateColor: enemyGroups['dominion']!.color,
                          group: enemyGroups['dominion'],
                          marks: [
                            FightMark(
                                icon: elementIcon('Light'),
                                text: '×3',
                                weak: true),
                            FightMark(
                                icon: elementIcon('Fire'),
                                text: '×3',
                                weak: true),
                          ],
                          head: const SizedBox(),
                          bar: const SizedBox(height: 10),
                        ),
                      ))))));

  testWidgets('a narrow plate: the plain name, readable', (tester) async {
    await plate(tester, 160);
    final name = find.textContaining('Inquisition Auxiliary');
    expect(name, findsOneWidget);
    expect(find.textContaining('Venomous'), findsNothing);
    expect(tester.getSize(name).height, greaterThanOrEqualTo(9));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a wider plate keeps the full title', (tester) async {
    await plate(tester, 240);
    expect(
        find.textContaining('Venomous Inquisition Auxiliary'), findsOneWidget);
  });
}
