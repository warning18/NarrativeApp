// #1941: on a skill card whose effect takes two lines, the italic words gave
// no way and were printed over the oath's row ("Serment"). Now the words
// give way when less than one whole line of them is left under the effect;
// with a one-line effect they stay.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:narrative_data_app/widgets/fit_words_text.dart';

import 'support/fonts.dart';

Widget _card(String power) => MaterialApp(
      home: Scaffold(
        body: Center(
          child: TowerStyledCard(
            style: TowerCardStyle.skill,
            kind: 'Compétence',
            name: 'Étreinte glaciale',
            text: 'L’eau du port au cœur de l’hiver, qui fige et retient.',
            vignette: 'assets/visuals/tower_cards/stat_point.png',
            badge: const SizedBox(width: 16, height: 16),
            power: power,
            note: 'Corneilles +1',
            notePips: (word: 'Serment', now: 2, gain: 1, max: 4),
            nudge: '+1 INT',
          ),
        ),
      ),
    );

/// The card's italic words (its name is fitted too).
final _words = find.byWidgetPredicate(
  (w) => w is FitWordsText && w.text.startsWith('L’eau du port'),
);

void main() {
  testWidgets('a two-line effect: the words give way to the oath row', (
    tester,
  ) async {
    await tester.runAsync(loadAppFonts);
    await tester.pumpWidget(
      _card('Dégâts 11 · Glace · Étourdit pendant 1 tour'),
    );
    await tester.pump();
    expect(find.byKey(const Key('tower_card_power')), findsOneWidget);
    expect(
      _words,
      findsNothing,
      reason: 'no italic words left to lie over the oath row',
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a one-line effect keeps its words', (tester) async {
    await tester.runAsync(loadAppFonts);
    await tester.pumpWidget(_card('Dégâts 8 · Feu'));
    await tester.pump();
    expect(_words, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
