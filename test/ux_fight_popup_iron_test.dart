// Consistency PR 6: the fight's pop-ins wear the iron frame on the Tower's
// pages (the theme carries InkPopupLook), and keep today's rounded card
// elsewhere; the plates' long-press tips wear the thin iron frame.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/combat/spells.dart' show SpellEffectKind;
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/theme/stitched_ink.dart';
import 'package:narrative_data_app/utils/game_icons.dart'
    show manaColor, spellEffectColorOnIron;
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';
import 'package:narrative_data_app/widgets/ink_popup.dart';

void main() {
  ThemeData theme({required bool tower}) {
    final base = buildAppTheme(
      AppPalette.stitchedInk.schemeFor(Brightness.dark),
    );
    return tower ? inkPopupNotices(base, pixel: 2) : base;
  }

  Future<ShapeBorder?> popinShape(
    WidgetTester tester, {
    required bool tower,
    required bool many,
  }) async {
    late BuildContext ctx;
    await tester.pumpWidget(
      MaterialApp(
        theme: theme(tower: tower),
        home: Scaffold(
          body: Builder(
            builder: (c) {
              ctx = c;
              return const SizedBox.expand();
            },
          ),
        ),
      ),
    );
    const anchor = Rect.fromLTWH(40, 160, 34, 34);
    if (many) {
      unawaited(
        showFightEffectsPopin(
          ctx,
          anchor: anchor,
          title: 'Thug · 2 effects',
          entries: const [
            FightEffectEntry(
              effect: FightEffect.fury,
              title: 'Fury',
              body: 'Adds up.',
            ),
            FightEffectEntry(
              effect: FightEffect.block,
              title: 'Armour',
              body: 'Blocks.',
            ),
          ],
          closeHint: 'Tap to close',
        ),
      );
    } else {
      unawaited(
        showFightEffectPopin(
          ctx,
          anchor: anchor,
          effect: FightEffect.watchfire,
          title: 'Watchfire',
          subtitle: 'You',
          body: 'Each heal adds 1 fire.',
          closeHint: 'Tap to close',
        ),
      );
    }
    await tester.pumpAndSettle();
    final card = tester.widget<Material>(
      find.byKey(const Key('fight_effect_popin')),
    );
    return card.shape;
  }

  for (final many in [false, true]) {
    for (final tower in [true, false]) {
      testWidgets(
        'effect pop-in (several: $many) on ${tower ? 'a Tower page: iron' : 'a story page: today\'s card'}',
        (tester) async {
          expect(
            await popinShape(tester, tower: tower, many: many),
            tower ? isA<InkPopupBorder>() : isA<RoundedRectangleBorder>(),
          );
        },
      );
    }
  }

  testWidgets('a plate\'s long-press tip wears the thin iron frame', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme(tower: true),
        home: const Scaffold(
          body: Center(child: FightArmourChip(armour: 12, tip: 'Armour')),
        ),
      ),
    );
    final tip = tester.widget<Tooltip>(find.byType(Tooltip));
    final decoration = tip.decoration as ShapeDecoration;
    expect(decoration.shape, isA<InkPopupBorder>());
    expect(decoration.color, inkPopupFill);
  });

  // WCAG contrast of [a] on [b].
  double contrast(Color a, Color b) {
    final la = a.computeLuminance(), lb = b.computeLuminance();
    final hi = la > lb ? la : lb, lo = la > lb ? lb : la;
    return (hi + 0.05) / (lo + 0.05);
  }

  test('every spell school reads on the iron centre (4.5:1 or more)', () {
    for (final kind in SpellEffectKind.values) {
      expect(
        contrast(spellEffectColorOnIron(kind), inkPopupFill),
        greaterThanOrEqualTo(4.5),
        reason: '$kind: its name and (i)',
      );
    }
    expect(
      contrast(manaColor, inkPopupFill),
      greaterThanOrEqualTo(4.5),
      reason: 'the cost dots',
    );
  });

  testWidgets('a plate\'s tip keeps 12 from the screen\'s edges', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: theme(tower: true),
        home: const Scaffold(
          body: Center(child: FightArmourChip(armour: 12, tip: 'Armour')),
        ),
      ),
    );
    final tip = tester.widget<Tooltip>(find.byType(Tooltip));
    expect(tip.margin, const EdgeInsets.symmetric(horizontal: 12));
  });
}
