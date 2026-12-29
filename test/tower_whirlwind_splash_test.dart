// #1879: Whirlwind reads "every foe in reach" and hit one. It now deals half its
// blow to the others, and the three places that describe it say so with the
// same number: the offer card, the placing page and the double tap's page.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  /// The others' number in "Damage 13, others 7", checked against the first.
  String halfToTheOthers(String line) {
    final numbers = RegExp(r'^Damage (\d+), others (\d+)').firstMatch(line);
    expect(numbers, isNotNull, reason: line);
    expect(int.parse(numbers!.group(2)!),
        (int.parse(numbers.group(1)!) * 0.5).round());
    return numbers.group(2)!;
  }

  for (final (id, size) in const [
    ('warrior_whirlwind', Size(360, 640)),
    ('warrior_reaping_whirl', Size(384, 832)),
  ]) {
    testWidgets('$id: the card and its pages say the others\' share',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      final run = towerStart(
              seed: 1, raceId: 'human', professionId: 'warrior', data: data152)
          .copyWith(
              floor: 4,
              status: TowerStatus.choosing,
              table: TowerTableKind.levelUp,
              offer: [TowerReward(TowerRewardKind.skill, id: id)]);
      final rig = Rig152(tester, '/tmp/whirl', AppLanguage.en);
      await rig.boot(runPrefs152(run), size: size);
      usePhone(tester, size, bars: (24, 48));
      await rig.settle(6);
      await rig.openTower();
      await rig.settle(16);
      String textOf(Finder f) => tester.widget<Text>(f.first).data ?? '';

      await tester.tap(find.byKey(const Key('tower_card_0')),
          warnIfMissed: false);
      await rig.settle(10);
      final onCard = textOf(find.descendant(
          of: find.byKey(const Key('tower_card_0')),
          matching: find.byKey(const Key('tower_card_power'))));
      // The card says one number (the blow); the others' share is said on
      // the pages (the user: one number and one word on a card).
      expect(int.tryParse(onCard), isNotNull, reason: onCard);
      // ...and the lifted card says the others' share under the hand, half
      // of that number.
      final said = textOf(find.byKey(const Key('tower_card_detail_power')));
      final share = RegExp(r'others (\d+)').firstMatch(said);
      expect(share, isNotNull, reason: said);
      expect(int.parse(share!.group(1)!), (int.parse(onCard) * 0.5).round(),
          reason: '$said under a card saying $onCard');

      await tester.tap(find.byKey(const Key('tower_take')));
      await rig.settle(14);
      final power = find.byKey(const Key('tower_place_power'));
      // The card taken may add its point of Strength (towerNudgeOn), so the
      // numbers are the hero's now, not always the card's.
      final others = halfToTheOthers(textOf(power));

      await tester.tap(power, warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 60));
      await tester.tap(power, warnIfMissed: false);
      await rig.settle(10);
      expect(find.text('To other foes'), findsOneWidget);
      expect(find.text(others), findsWidgets);
      expect(tester.takeException(), isNull);
    });
  }
}
