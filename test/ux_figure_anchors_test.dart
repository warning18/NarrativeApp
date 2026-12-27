// The anchors on a fighter's figure (v2.10.303, the user: "set a target tag
// associated to the sprite"): every figure the fight draws registers its
// sprite box, and an effect asks for the centre, head, feet or weapon hand
// instead of working a position out of the layout.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/widgets/combat_vfx.dart';
import 'package:narrative_data_app/widgets/figure_anchors.dart';
import 'package:narrative_data_app/widgets/fight_figures.dart';

void main() {
  final hero = GlobalKey(), foeA = GlobalKey(), foeB = GlobalKey();

  Widget row({bool mirror = false, double w = 400}) {
    Widget figures = FightFigures(
      allies: const ['hero'],
      foes: const ['rat_matriarch', 'harbor_rat'],
      height: fightFigureHeight(w),
      allyKeys: [hero],
      foeKeys: [foeA, foeB],
    );
    if (mirror) figures = Transform.flip(flipX: true, child: figures);
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Center(
        child: SizedBox(width: w, child: figures),
      ),
    );
  }

  // The sprites load off the main loop: give them real time, then draw.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 150)),
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  testWidgets('every figure has its anchors, head over centre over feet', (
    tester,
  ) async {
    await tester.pumpWidget(row());
    await settle(tester);
    for (final k in [hero, foeA, foeB]) {
      expect(FigureAnchors.has(k), isTrue);
      final box = FigureAnchors.boxOf(k)!;
      final head = FigureAnchors.pointOf(k, FigureAnchor.head)!;
      final centre = FigureAnchors.pointOf(k, FigureAnchor.centre)!;
      final feet = FigureAnchors.pointOf(k, FigureAnchor.feet)!;
      expect(head.dy, lessThan(centre.dy));
      expect(centre.dy, lessThan(feet.dy));
      for (final p in [head, centre, feet]) {
        expect(box.inflate(0.5).contains(p), isTrue);
      }
      // Effects ask globalRectOf, which now answers with the body.
      expect(globalRectOf(k)!.center, centre);
    }
  });

  testWidgets('the weapon hand is on the side the figure faces', (
    tester,
  ) async {
    await tester.pumpWidget(row());
    await settle(tester);
    // The party faces right, the foes left.
    expect(
      FigureAnchors.pointOf(hero, FigureAnchor.hand)!.dx,
      greaterThan(FigureAnchors.pointOf(hero, FigureAnchor.centre)!.dx),
    );
    expect(
      FigureAnchors.pointOf(foeA, FigureAnchor.hand)!.dx,
      lessThan(FigureAnchors.pointOf(foeA, FigureAnchor.centre)!.dx),
    );
    // A mirrored panel swaps them.
    await tester.pumpWidget(row(mirror: true));
    await settle(tester);
    expect(
      FigureAnchors.pointOf(hero, FigureAnchor.hand)!.dx,
      lessThan(FigureAnchors.pointOf(hero, FigureAnchor.centre)!.dx),
    );
  });

  testWidgets('a figure that leaves the screen loses its anchors', (
    tester,
  ) async {
    await tester.pumpWidget(row());
    await settle(tester);
    await tester.pumpWidget(const SizedBox());
    expect(FigureAnchors.has(foeA), isFalse);
    expect(FigureAnchors.pointOf(foeA, FigureAnchor.centre), isNull);
  });

  testWidgets('a fighter with no sprite is anchored on its card', (
    tester,
  ) async {
    final figure = GlobalKey(), card = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SizedBox(key: card, width: 100, height: 60),
          ),
        ),
      ),
    );
    expect(FigureAnchors.has(figure), isFalse);
    FigureAnchors.setCard(figure, card);
    expect(FigureAnchors.has(figure), isTrue);
    expect(FigureAnchors.hasSprite(figure), isFalse);
    final head = FigureAnchors.pointOf(figure, FigureAnchor.head)!;
    final feet = FigureAnchors.pointOf(figure, FigureAnchor.feet)!;
    expect(head.dy, lessThan(feet.dy));
    expect(FigureAnchors.boxOf(figure), const Rect.fromLTWH(20, 20, 100, 60));
    expect(globalRectOf(figure), const Rect.fromLTWH(20, 20, 100, 60));
    expect(FigureAnchors.figures, contains(figure));
  });
}
