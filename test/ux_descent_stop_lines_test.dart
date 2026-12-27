// The Green Descent's stops say what a choice does and what it did
// (2.10.451, #1761), with the figures read from descent_stops.dart; the Hex
// lines wait for #1757; a descent reads its own words in place of the
// Tower's (#1760).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/descent_stops.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/descent_stop_lines.dart';
import 'package:narrative_data_app/screens/tower/descent_words.dart';
import 'package:narrative_data_app/screens/tower/tower_descent_stop.dart';

void main() {
  const en = AppLanguage.en;

  test('the effect lines read the stops\' figures', () {
    expect(
      descentEffectLine(en, 'rest', 0),
      'Heals ${(descentRestHeal * 100).round()}% of your health.',
    );
    expect(descentEffectLine(en, 'bridge', 0), contains('15%'));
    expect(descentEffectLine(en, 'den', 1), startsWith('$descentHoardCoins '));
    expect(
      descentEffectLine(en, 'seed', 0),
      '$descentSeedCoins coins, $descentSeedDepths depths below.',
    );
    // No line for a choice with none.
    expect(descentEffectLine(en, 'treasure', 1), isNull);
  });

  test('the outcome lines: a check, the fig, a stat', () {
    expect(
      descentOutcomeLine(en, 'collapse', 0, passed: true),
      'Nothing lost.',
    );
    expect(
      descentOutcomeLine(en, 'collapse', 0, passed: false),
      contains('${(descentCollapseFailCost * 100).round()}%'),
    );
    expect(descentOutcomeLine(en, 'rest', 1, stat: 'strength'), '+1 STR.');
    expect(
      descentOutcomeLine(en, 'fig_fruit', 0),
      'You heal ${(descentFigHeal * 100).round()}%.',
    );
  });

  test('the Hex lines wait for #1757', () {
    expect(descentHexWordsOn, isFalse);
    expect(descentOutcomeLine(en, 'fig_fruit', 0, hexed: true), isNull);
    expect(descentOutcomeLine(en, 'inscription', 0, passed: false), isNull);
    // The lines that promise nothing of a Hex show.
    expect(descentEffectLine(en, 'inscription', 0), 'A test of Intelligence.');
  });

  test('a descent reads its own words', () {
    expect(towerKeyFor('tower_best', descent: true), 'descent_best');
    expect(towerKeyFor('tower_best', descent: false), 'tower_best');
    expect(
      towerKeyFor('tower_merchant_leave', descent: true),
      'tower_merchant_leave_descent',
    );
    // The Courtier's Hex cost keeps the Tower's line until #1757.
    expect(
      towerKeyFor('tower_bargain_courtier_cost_text', descent: true),
      'tower_bargain_courtier_cost_text',
    );
  });

  testWidgets('the stop shows them', (tester) async {
    Future<void> pump(Widget w) => tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(home: Scaffold(body: w)),
          ),
        );
    await pump(
      DescentStopScreen(
        stem: 'rest',
        depth: 5,
        options: 2,
        effects: [
          descentEffectLine(en, 'rest', 0),
          descentEffectLine(en, 'rest', 1),
        ],
      ),
    );
    expect(
      find.byKey(const Key('tower_descent_stop_effect_0')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('tower_descent_stop_effect_1')),
      findsOneWidget,
    );
    await pump(
      DescentStopScreen(
        stem: 'rest',
        depth: 5,
        options: 2,
        resultKey: 'descent_rest_result_0',
        outcome: descentOutcomeLine(en, 'rest', 0),
      ),
    );
    expect(find.byKey(const Key('tower_descent_stop_outcome')), findsOneWidget);
    expect(find.text('You heal 35%.'), findsOneWidget);
  });
}
