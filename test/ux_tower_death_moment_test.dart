// The death moment (v2.10.171): the blood runs down, "You died" is uncovered,
// the line and a Continue button follow; Continue leads on. Reduce Motion: a
// plain fade, everything there at once.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_death_moment.dart';

import 'support/pump.dart';

Widget _host(VoidCallback onContinue, {bool still = false}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(
            size: const Size(360, 780), disableAnimations: still),
        child: Scaffold(
          body: TowerDeathMoment(
            title: 'You died',
            line: 'The stair won. It usually does.',
            continueLabel: 'Continue',
            onContinue: onContinue,
          ),
        ),
      ),
    );

double _opacityOf(WidgetTester tester, Key key) => tester
    .widget<Opacity>(
      find.ancestor(of: find.byKey(key), matching: find.byType(Opacity)).first,
    )
    .opacity;

void main() {
  testWidgets('the blood runs, then the words, then Continue', (tester) async {
    usePhone(tester, const Size(360, 780));
    var continued = 0;
    await tester.pumpWidget(_host(() => continued++));
    await tester.pump();
    // The first moment: nothing written yet, Continue not there to press.
    expect(_opacityOf(tester, const Key('tower_death_title')), 0);
    expect(_opacityOf(tester, const Key('tower_death_continue')), 0);
    await tester.pump(towerDeathRun * 0.55);
    expect(_opacityOf(tester, const Key('tower_death_title')), greaterThan(0));
    expect(_opacityOf(tester, const Key('tower_death_continue')), 0);
    // A tap lets the blood finish at once: all of it is there.
    await tester.tapAt(const Offset(30, 30));
    await tester.pump();
    expect(_opacityOf(tester, const Key('tower_death_title')), 1);
    expect(_opacityOf(tester, const Key('tower_death_line')), 1);
    expect(_opacityOf(tester, const Key('tower_death_continue')), 1);
    expect(find.text('You died'), findsOneWidget);
    expect(find.text('The stair won. It usually does.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tower_death_continue')));
    await tester.pump();
    expect(continued, 1);
    // Room is kept under Continue for a button to come.
    expect(towerDeathSpareRoom, greaterThan(48));
  });

  testWidgets('Reduce Motion: a fade, no run', (tester) async {
    usePhone(tester, const Size(360, 780));
    await tester.pumpWidget(_host(() {}, still: true));
    await tester.pump();
    expect(_opacityOf(tester, const Key('tower_death_title')), 0);
    await tester.pump(const Duration(milliseconds: 400));
    expect(_opacityOf(tester, const Key('tower_death_title')), 1);
    expect(_opacityOf(tester, const Key('tower_death_continue')), 1);
  });
}
