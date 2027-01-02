// The Tower's way between its fights and its fires (tower_transition.dart,
// the user's yes of 1 January 2027): a fight won leaves by the walk on and
// the dark, the floor page opens from the dark, the climb brings the dark
// down before the next fight; a tap skips a step; Reduce Motion fades.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/tower_transition.dart';

const _plate = 'assets/visuals/tower_plates/gen_t1.png';

Widget _app({bool still = false}) => MaterialApp(
    builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: still),
        child: child!),
    home: const Scaffold(body: Center(child: Text('floor'))));

Future<TowerFightRoute<bool>> _open(WidgetTester t,
    {required bool Function() won,
    bool giant = false,
    VoidCallback? onOpen}) async {
  final route = TowerFightRoute<bool>(
      plate: _plate,
      giant: giant,
      walkOn: won,
      onOpen: onOpen,
      builder: (context) => Scaffold(
          body: Center(
              child: TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('fight')))));
  Navigator.of(t.element(find.text('floor'))).push(route);
  await t.pump();
  await t.pump(const Duration(milliseconds: towerOpenMs + 20));
  expect(find.text('fight'), findsOneWidget);
  return route;
}

void main() {
  setUp(() => towerTransitionsOff = false);
  tearDown(() => towerTransitionsOff = true);

  testWidgets('a fight won: the walk on, the dark, then the fire opens',
      (t) async {
    await t.pumpWidget(_app());
    await _open(t, won: () => true);
    await t.tap(find.text('fight'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 200));
    expect(find.byKey(const Key('tower_walk_on')), findsOneWidget);
    // The floor page's dark waits under the walk on.
    await t.pump(
        const Duration(milliseconds: towerWalkOnMs + towerDarkMs - 200 + 20));
    await t.pump();
    expect(find.text('fight'), findsNothing);
    expect(find.byKey(const Key('tower_reveal')), findsOneWidget);
    await t.pump(const Duration(milliseconds: towerRevealMs + 20));
    await t.pump();
    expect(find.byKey(const Key('tower_reveal')), findsNothing);
    expect(find.text('floor'), findsOneWidget);
  });

  testWidgets('a fight left another way, or a giant\'s: no walk on', (t) async {
    await t.pumpWidget(_app());
    await _open(t, won: () => false);
    await t.tap(find.text('fight'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_walk_on')), findsNothing);
    await t.pumpAndSettle();
    await _open(t, won: () => true, giant: true);
    await t.tap(find.text('fight'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_walk_on')), findsNothing);
    await t.pumpAndSettle();
  });

  testWidgets('a tap skips the walk on', (t) async {
    await t.pumpWidget(_app());
    await _open(t, won: () => true);
    await t.tap(find.text('fight'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 60));
    expect(find.byKey(const Key('tower_walk_on')), findsOneWidget);
    await t.tapAt(const Offset(10, 10));
    await t.pump();
    await t.pump();
    expect(find.text('fight'), findsNothing);
    await t.pumpAndSettle();
  });

  testWidgets('Reduce Motion: fades only, no walk on', (t) async {
    await t.pumpWidget(_app(still: true));
    await _open(t, won: () => true);
    await t.tap(find.text('fight'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_walk_on')), findsNothing);
    await t.pumpAndSettle();
    expect(find.byKey(const Key('tower_reveal')), findsNothing);
  });

  testWidgets('the climb: the dark comes down, then goes once taken away',
      (t) async {
    await t.pumpWidget(_app());
    VoidCallback? lift;
    unawaited(towerClimb(t.element(find.text('floor'))).then((l) => lift = l));
    await t.pump();
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byKey(const Key('tower_climb_dark')), findsOneWidget);
    expect(lift, isNull);
    await t.pump(const Duration(milliseconds: towerClimbMs));
    await t.pump();
    expect(lift, isNotNull);
    lift!();
    await t.pump();
    expect(find.byKey(const Key('tower_climb_dark')), findsNothing);
  });

  testWidgets('the climb\'s dark goes once the fight\'s first frame is drawn',
      (t) async {
    await t.pumpWidget(_app());
    var opened = 0;
    final route = TowerFightRoute<bool>(
        plate: _plate,
        walkOn: () => false,
        onOpen: () => opened++,
        builder: (_) => const Scaffold(body: Text('fight')));
    Navigator.of(t.element(find.text('floor'))).push(route);
    expect(opened, 0);
    // Its first frame lays its own black under the climb's dark.
    await t.pump();
    expect(opened, 1);
    await t.pump(const Duration(milliseconds: towerOpenMs + 20));
    expect(opened, 1);
  });
}
