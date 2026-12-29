// The print cards (the user's pick, 29 December 2026): the shape behind the
// item tells the type, its colour the rarity (dots 1 to 5 and the hairline say
// it too), one number and one word on the card, side by side for three.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/tower/tower_card_art.dart';
import 'package:narrative_data_app/screens/tower/tower_print_card.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart';
import 'package:narrative_data_app/widgets/clan_offer_gifts.dart'
    show handSideBySide;

import 'support/fonts.dart';

Widget _app(Widget child) => MaterialApp(
    home: Scaffold(
        body: Center(child: SizedBox(width: 112, height: 207, child: child))));

void main() {
  setUpAll(loadAppFonts);

  test('the print cards and the side by side hand are the default', () {
    expect(towerPrintCardsOn, isTrue);
    expect(handSideBySide, isTrue);
  });

  test('nine types, nine different shapes, each in five colours', () async {
    expect(towerPrintShapes.keys.toSet(), {
      'weapon',
      'armour',
      'shield',
      'charm',
      'skill',
      'spell',
      'supplies',
      'die',
      'purse',
    });
    expect(towerPrintShapes.values.toSet().length, 9,
        reason: 'one shape per type, never two types on one shape');
    for (final shape in TowerPrintShape.values) {
      for (var r = 0; r < 5; r++) {
        final bytes = await rootBundle.load(shape.asset(r));
        expect(bytes.lengthInBytes, greaterThan(100), reason: shape.asset(r));
      }
    }
    // Five rarities, five hairline colours.
    expect({for (var r = 0; r < 5; r++) towerPrintRarityColor(r)}.length, 5);
  });

  testWidgets('the dots count the rarity, one to five', (tester) async {
    for (var r = 0; r < 5; r++) {
      await tester.pumpWidget(_app(TowerPrintCard(
          shape: TowerPrintShape.inkCircle,
          slot: 'Arme',
          name: 'Épée',
          rarity: r,
          item: const SizedBox(),
          numbers: const [(value: '5', word: 'ATQ')])));
      final dots = find.byWidgetPredicate((w) =>
          w is Container &&
          w.decoration is BoxDecoration &&
          (w.decoration as BoxDecoration).shape == BoxShape.circle);
      expect(dots, findsNWidgets(r + 1), reason: 'rarity $r');
    }
  });

  testWidgets('a piece of gear: its two main numbers, never the resistances',
      (tester) async {
    await tester.pumpWidget(_app(TowerStyledCard(
      style: TowerCardStyle.gear,
      printOk: true,
      printType: 'armour',
      kind: 'Corps',
      name: 'Pourpoint',
      text: '',
      vignette: towerCardVignette('gear'),
      badge: const SizedBox(),
      stats: const [
        TowerCardStat('ARM', '1', null),
        TowerCardStat('RÉSIST. FEU', '1', null),
      ],
    )));
    final card = tester.widget<TowerPrintCard>(find.byType(TowerPrintCard));
    expect(card.shape, TowerPrintShape.inkSweep);
    expect(card.numbers, [(value: '1', word: 'ARM')]);
  });

  testWidgets(
      'a purse is its number and PIÈCES; a skill one number and one word',
      (tester) async {
    await tester.pumpWidget(_app(TowerStyledCard(
      style: TowerCardStyle.purse,
      printOk: true,
      kind: 'Bourse',
      name: '12 pièces',
      text: '',
      vignette: towerCardVignette('purse'),
      badge: const SizedBox(),
    )));
    var card = tester.widget<TowerPrintCard>(find.byType(TowerPrintCard));
    expect(card.bigNumber, isTrue);
    expect(card.name, '', reason: 'the number is its name');
    expect(card.numbers, [(value: '12', word: 'pièces')]);
    expect(card.shape, TowerPrintShape.tongaBand);

    await tester.pumpWidget(_app(TowerStyledCard(
      style: TowerCardStyle.skill,
      printOk: true,
      kind: 'Compétence',
      name: 'Tourbillon',
      text:
          'Un long texte qui ne tient pas sur la carte, il va dans la feuille.',
      vignette: towerCardVignette('skill'),
      badge: const SizedBox(),
      power: 'Dégâts 10, autres 5 · Feu',
      nudge: '+1 FOR',
    )));
    card = tester.widget<TowerPrintCard>(find.byType(TowerPrintCard));
    expect(card.numbers, [(value: '10', word: 'Dégâts')]);
    expect(card.lines, isNull, reason: 'a long line is cut by nothing: absent');
    expect(card.chip, '+1 FOR');
    expect(card.shape, TowerPrintShape.waveArc);
  });

  testWidgets('a skill with no number says one short whole line, or nothing',
      (tester) async {
    Widget card({String? line, String text = ''}) => _app(TowerStyledCard(
          style: TowerCardStyle.skill,
          printOk: true,
          kind: 'Compétence',
          name: 'Frappe',
          text: text,
          vignette: towerCardVignette('skill'),
          badge: const SizedBox(),
          printLine: line,
        ));
    await tester.pumpWidget(card(line: 'Un coup simple.'));
    expect(tester.widget<TowerPrintCard>(find.byType(TowerPrintCard)).lines,
        'Un coup simple.');
    // Words too long for the card are never cut: the card says nothing.
    await tester.pumpWidget(card(
        text: 'Une description bien trop longue pour tenir sur la carte.'));
    expect(tester.widget<TowerPrintCard>(find.byType(TowerPrintCard)).lines,
        isNull);
  });

  testWidgets('a card that keeps its own look is not a print card',
      (tester) async {
    await tester.pumpWidget(_app(TowerStyledCard(
      style: TowerCardStyle.gift,
      kind: 'Don',
      name: 'Un don',
      text: 'x',
      vignette: towerCardVignette('skill'),
      badge: const SizedBox(),
    )));
    expect(find.byType(TowerPrintCard), findsNothing);
  });

  testWidgets('a clan gift is a print card: the clan and its gain in the pill',
      (tester) async {
    await tester.pumpWidget(_app(TowerStyledCard(
      style: TowerCardStyle.skill,
      printOk: true,
      kind: 'Compétence',
      name: 'Pâté de cinabre',
      text: '',
      vignette: towerCardVignette('skill'),
      badge: const SizedBox(),
      rarity: 2,
      power: 'Dégâts 8',
      clanChip: 'Corneilles +2',
      clanBannerId: 'crows',
    )));
    await tester.pump();
    expect(find.text('Corneilles +2'), findsOneWidget);
    expect(find.byType(TowerPrintCard), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('the lifted print card says what its face leaves out', () {
    // Every number of a piece (resistances, an element's damage), a caster's
    // die with no Mana face, a gift's stat and rank: said under the hand.
    final src =
        File('lib/screens/tower/tower_offer_view.dart').readAsStringSync();
    for (final key in const [
      'tower_card_gear_numbers',
      'tower_card_no_ink',
      'tower_card_nudge_line',
      'tower_clan_rank',
    ]) {
      expect(src, contains("Key('$key')"), reason: key);
    }
    // The pips under a lifted gift show the gain ("+2") the pill names.
    expect(File('lib/screens/tower/tower_oath_line.dart').readAsStringSync(),
        contains("Key('tower_oath_gain')"));
  });
}
