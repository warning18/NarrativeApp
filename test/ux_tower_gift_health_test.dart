// Rules 11's gift cards of the four weak branches say they add max health
// (tower_gift_health, Narrative's line), and no other gift does. Pictures
// with UX_SHOTS=<folder>: the four cards at 412 EN and 360 FR.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/screens/tower/tower_styled_card.dart'
    as print_flag;
import 'package:narrative_data_app/data/skill_tree.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/providers/palette_provider.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart'
    show TowerStyledCard;
import 'package:narrative_data_app/screens/tower/ink/ink_palette.dart'
    show inkDark;
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart'
    show towerStyledCardFor;
import 'package:narrative_data_app/theme/stitched_ink.dart';

import 'support/fonts.dart';
import 'support/mocks.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

void main() {
  // These read the clan gift's old face (pips and health line on it).
  setUp(() => print_flag.towerPrintCardsOn = false);
  tearDown(() => print_flag.towerPrintCardsOn = true);
  final shots = Platform.environment['UX_SHOTS'];
  final data = towerDataFromAssets();

  testWidgets('a weak branch gift card says it adds max health',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    mockTts();
    // One gift of each weak branch (its sponsoring clan), and one of a
    // branch that adds nothing.
    TowerReward giftOf(String branch) {
      final clan = [
        for (final e in data.clans.sponsors.entries)
          if (e.value.contains(branch)) e.key,
      ].first;
      final record = data.clans.skillTrees[branch] as Map<String, dynamic>;
      final id = SkillBranch.fromRecord(branch, record).skillIds.first;
      return TowerReward(TowerRewardKind.skill, id: id, clan: clan);
    }

    final cards = [
      for (final b in towerR11GiftHealth.keys) giftOf(b),
    ];
    final other = [
      for (final e in data.clans.skillTrees.keys)
        if (!towerR11GiftHealth.containsKey(e) &&
            data.clans.sponsors.values.any((v) => v.contains(e)))
          e,
    ].first;
    final plain = giftOf(other);
    for (final (lang, width) in <(String, double)>[('en', 412), ('fr', 360)]) {
      SharedPreferences.setMockInitialValues({'app_language': lang});
      usePhone(tester, Size(width, 700));
      final run = towerStart(
          seed: 5,
          raceId: 'human',
          professionId: 'warrior',
          rules: 11,
          data: data);
      final key = GlobalKey();
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: container,
        child: RepaintBoundary(
          key: key,
          child: MaterialApp(
            theme: buildAppTheme(
                container.read(appPaletteProvider).schemeFor(Brightness.light)),
            home: Scaffold(
              backgroundColor: inkDark,
              body: Center(
                child: Consumer(
                  builder: (context, ref, _) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final c in [...cards, plain])
                        towerStyledCardFor(ref, run, data, c),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ));
      await settleRounds(tester, rounds: 12, realMs: 30);
      expect(tester.takeException(), isNull, reason: lang);
      final health = lang == 'en'
          ? 'More health for the rest of the climb.'
          : 'Plus de santé pour le reste de l’ascension.';
      expect(find.textContaining(health, findRichText: true),
          findsNWidgets(cards.length),
          reason: '$lang: four weak branches, no other card');
      // Nothing is cut: no text of a card ends in an ellipsis, and every
      // paragraph's last line lies inside its box.
      for (final box in tester.renderObjectList<RenderParagraph>(
          find.descendant(
              of: find.byType(TowerStyledCard),
              matching: find.byType(RichText)))) {
        final text = box.text.toPlainText();
        expect(box.didExceedMaxLines, isFalse, reason: '$lang: "$text" is cut');
        final lines = box.getBoxesForSelection(
            TextSelection(baseOffset: 0, extentOffset: text.length));
        if (lines.isNotEmpty) {
          expect(lines.last.bottom, lessThanOrEqualTo(box.size.height + 4),
              reason: '$lang: "$text" overflows its box');
        }
      }
      if (shots != null) {
        Directory(shots).createSync(recursive: true);
        await tester.runAsync(() async {
          final b =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final image = await b.toImage(pixelRatio: 2);
          final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
          File('$shots/gift-health-$lang-${width.toInt()}.png')
              .writeAsBytesSync(bytes!.buffer.asUint8List());
        });
      }
      await tester.pumpWidget(const SizedBox());
    }
  });
}
