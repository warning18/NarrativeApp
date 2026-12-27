// Maps' check of the floor rail (v2.10.196): on a short screen, with a fork
// open under the hero's head, the red floor-number tag lay over the lower half
// of the head and the top of the middle door's sign; it is left out there (the
// header names the floor). A tall rail, or a rail with no fork open, keeps it.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_doors.dart'
    show TowerDoorKind;
import 'package:narrative_data_app/screens/tower/tower_ladder.dart';

void main() {
  Widget app(double height, {required bool open}) => MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Scaffold(
            body: SizedBox(
              height: height,
              child: TowerLadder(
                floor: 13,
                forks: [
                  TowerForkMark(
                    after: 13,
                    open: open ? TowerDoorKind.values.take(3).toList() : null,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  testWidgets('short rail, fork open: no number tag; otherwise it stays', (
    tester,
  ) async {
    await tester.pumpWidget(app(560, open: true));
    expect(find.byKey(const Key('tower_ladder_head')), findsOneWidget);
    expect(find.byKey(const Key('tower_ladder_number')), findsNothing);
    // The fork closed: the tag is back.
    await tester.pumpWidget(app(560, open: false));
    expect(find.byKey(const Key('tower_ladder_number')), findsOneWidget);
    // A tall rail has room for both.
    await tester.pumpWidget(app(900, open: true));
    expect(find.byKey(const Key('tower_ladder_number')), findsOneWidget);
  });
}
