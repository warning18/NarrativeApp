// The effect of a Tower skill card is read whole on its face, the held card as
// the resting one: every skill a hero can be offered, new and at each rank, French and English, on a
// 360 x 640 phone (2.10.524: "Étourdit pendant 1 t…" on the card in hand). And
// it tells what a rank gives: a ward's block.
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_offer_view.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart'
    show towerPrintCardsOn;
import 'package:narrative_data_app/widgets/clan_offer_gifts.dart'
    show HandCardCover;

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_data.dart';

/// A FitWordsText's words and the box they are painted in.
(String, Rect) fitWords(RenderBox r) {
  final props = {
    for (final p in r.toDiagnosticsNode().getProperties()) p.name: p.value
  };
  return (
    props['text']! as String,
    r.localToGlobal(Offset.zero) &
        Size(r.size.width, props['textHeight']! as double)
  );
}

void main() {
  // The effect line whole on the card's face is the old styled card's (a
  // clan's gift keeps it, and it is the fallback behind the print switch). The
  // print cards say one number and say the whole line under the hand
  // (ux_tower_print_card_test.dart, ux_tower_card_effect_test.dart).
  setUp(() => towerPrintCardsOn = false);
  tearDown(() => towerPrintCardsOn = true);

  final data = towerDataFromAssets();
  final start =
      towerStart(seed: 5, raceId: 'human', professionId: 'warrior', data: data)
          .copyWith(wardRanks: true);

  /// A climb whose hero holds [id] at rank [tier].
  TowerRun ranked(String id, int tier) => start.copyWith(floor: 3, levelUps: {
        1: [
          TowerReward(TowerRewardKind.skill, id: id),
          for (var i = 0; i < tier; i++)
            TowerReward(TowerRewardKind.rankUp, id: id),
        ]
      });

  for (final lang in AppLanguage.values) {
    testWidgets('every effect is whole on the card (${lang.name})',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      SharedPreferences.setMockInitialValues({'app_language': lang.name});
      usePhone(tester, const Size(360, 640));
      final container = ProviderContainer();
      addTearDown(container.dispose);
      await container.read(appLanguageProvider.notifier).setLanguage(lang);
      final cut = <String>[];
      final told = <String, String>{};
      var wordsSeen = 0;
      final rankWord = lang == AppLanguage.fr ? 'Rang ' : 'Rank ';
      for (final id in data.skills.keys) {
        // A foe's skill is never on a card.
        if (!towerSkillRaisable(data.skills[id] as Map)) continue;
        for (var tier = -1; tier < 3; tier++) {
          final up = tier >= 0;
          final run = up ? ranked(id, tier) : start;
          for (final (clan, rest) in [
            ('', false),
            ('', true),
            ('dominion', false),
            ('dominion', true),
          ]) {
            final reward = TowerReward(
                up ? TowerRewardKind.rankUp : TowerRewardKind.skill,
                id: id,
                clan: clan);
            await tester.pumpWidget(UncontrolledProviderScope(
                container: container,
                child: MaterialApp(
                    // A page's own text style, as in the app: its letter
                    // spacing is part of what fits.
                    home: Scaffold(
                        body: Center(
                            child: HandCardCover(
                                left: 0,
                                right: 0,
                                rest: rest,
                                child: Consumer(
                                    builder: (_, ref, __) => towerStyledCardFor(
                                        ref, run, data, reward,
                                        nudge: 'strength',
                                        nudgeFrom: rest ? null : 6))))))));
            final power = find.byKey(const Key('tower_card_power'));
            if (power.evaluate().isEmpty) continue;
            final p = tester.renderObject<RenderParagraph>(
                find.descendant(of: power, matching: find.byType(RichText)));
            final text = p.text.toPlainText();
            told['$id$tier'] = text;
            // No two texts of the card over each other (the small words ran
            // under the stat's chip).
            final texts = [
              for (final e in find.byType(RichText).evaluate())
                if (e.renderObject case final RenderParagraph r
                    when r.text.toPlainText().trim().isNotEmpty)
                  (
                    r.text.toPlainText(),
                    r.localToGlobal(Offset.zero) & r.textSize
                  ),
              // The small words are no RichText: their painted height.
              for (final e in find
                  .byWidgetPredicate(
                      (w) => w.runtimeType.toString() == '_FitWords')
                  .evaluate())
                fitWords(e.renderObject! as RenderBox),
            ];
            wordsSeen += texts.any((t) => t.$1.startsWith(rankWord)) ? 1 : 0;
            for (var i = 0; i < texts.length; i++) {
              for (var j = i + 1; j < texts.length; j++) {
                final over = texts[i].$2.intersect(texts[j].$2);
                if (over.width > 1 && over.height > 1) {
                  cut.add('$id rank $tier rest $rest $clan: '
                      '"${texts[i].$1}" over "${texts[j].$1}"');
                }
              }
            }
            if (p.didExceedMaxLines) {
              cut.add('$id rank $tier rest $rest $clan: $text');
            }
          }
        }
      }
      expect(told.length, greaterThan(300));
      // The check sees the small words where they are drawn.
      expect(wordsSeen, greaterThan(20));
      expect(cut, isEmpty, reason: cut.join('\n'));
      expect(tester.takeException(), isNull);
      if (lang == AppLanguage.en) {
        expect(told['mage_glacial_ward0'], contains('Block 2 → 3'));
        expect(told['cleric_lantern_ward0'], contains('Block 2 → 3'));
        expect(told.values.where((t) => t.startsWith('Damage 0')), isEmpty);
        expect(told['warrior_shield_bash0'], endsWith(' · Stun for 1 turn'));
      }
    });
  }
}
