// The "New" stamp (30 December 2026, the user's idea; Core's cardIsNew): a
// small ox-blood label on the corner of a card never shown, no animation,
// read out by screen readers; a name on a print card is never cut.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/tower_print_card.dart';
import 'package:narrative_data_app/widgets/clan_offer_gifts.dart';
import 'package:narrative_data_app/widgets/new_stamp.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  test('the stamp: 27 and 44 dp wide, 13 tall; letters for NEW and NOUVEAU',
      () {
    expect(newStampSize('NEW'), const Size(27, 13));
    expect(newStampSize('NOUVEAU'), const Size(44, 13));
  });

  testWidgets('a hand: the stamp on the outer corner of the cards it is for',
      (t) async {
    await t.pumpWidget(MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
                    width: 360,
                    child: ClanHandFan(
                      spread: true,
                      cards: [
                        for (var i = 0; i < 3; i++)
                          const SizedBox(width: 216, height: 400)
                      ],
                      keys: [for (var i = 0; i < 3; i++) Key('card_$i')],
                      lit: -1,
                      onTap: (_) {},
                      stamp: const NewStamp(word: 'NEW', label: 'New'),
                      stamps: const [true, false, true],
                    ))))));
    await t.pump();
    final stamps = find.byKey(const Key('new_stamp'));
    expect(stamps, findsNWidgets(2));
    final c0 = t.getRect(find.byKey(const Key('card_0')));
    final c2 = t.getRect(find.byKey(const Key('card_2')));
    // The left card: its top-left corner; the right card: its top-right,
    // half of the label above the card's edge.
    final s0 = t.getRect(stamps.first);
    final s2 = t.getRect(stamps.last);
    expect(s0.left, lessThan(c0.left + 12));
    expect(s0.top, lessThan(c0.top));
    expect(s2.right, greaterThan(c2.right - 6));
    expect(s2.top, lessThan(c2.top));
    expect(find.bySemanticsLabel('New'), findsWidgets);
  });

  testWidgets('the real hand: stamps on the new cards, none on a purse',
      (t) async {
    await t.runAsync(loadAppFonts);
    final run = climb152(5).copyWith(
        status: TowerStatus.choosing,
        offer: [
          const TowerReward(TowerRewardKind.skill, id: 'fireball'),
          const TowerReward(TowerRewardKind.die, id: 'iron_die'),
          const TowerReward(TowerRewardKind.purse, amount: 12),
        ],
        table: TowerTableKind.loot);
    final seen = jsonEncode(const TowerProgress().toJson());
    expect(seen, isNotEmpty);
    final rig = Rig152(t, '/tmp/ux_new_stamp', AppLanguage.en);
    rig.listen();
    await rig.boot(runPrefs152(run), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(30);
    // Fireball and the die were never shown; a purse never wears it.
    expect(find.byKey(const Key('new_stamp')), findsNWidgets(2));
    expect(find.byKey(const Key('tower_card_2')), findsOneWidget);
  });

  testWidgets('a long name shows whole on a print card, a step smaller',
      (t) async {
    await t.runAsync(loadAppFonts);
    const name = 'Lanterne de la Garde du Port';
    t.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(t.platformDispatcher.clearAllTestValues);
    await t.pumpWidget(const MaterialApp(
        home: Scaffold(
            body: Center(
                child: SizedBox(
                    width: 137,
                    height: 254,
                    child: TowerPrintCard(
                      slot: 'TÊTE',
                      item: SizedBox(),
                      name: name,
                      coverLeft: .3,
                      numbers: const [(value: '1', word: 'ARM')],
                    ))))));
    await t.pump();
    final text = t.widget<Text>(find.text(name));
    expect(text.maxLines, isNull, reason: 'no line limit, no ellipsis');
    expect(t.getSize(find.text(name)).height, lessThanOrEqualTo(54.5));
  });
}
