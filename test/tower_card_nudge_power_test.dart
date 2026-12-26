// QA on 524: a new skill's card read "Dégâts 11" and the page after it
// "Dégâts 12". The card left out the +1 its skill brings to its stat
// (towerNudgeOn, the "+1 INT" chip on the same card). The card now counts
// it, so the card and the place-a-skill page (the hero as it fights) say the
// same damage.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_rank_die.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  int damageOf(String line) {
    final m = RegExp(r'^Damage (\d+)').firstMatch(line);
    expect(m, isNotNull, reason: line);
    return int.parse(m!.group(1)!);
  }

  for (final (calling, id) in const [
    ('mage', 'mage_arcane_missile'),
    ('warrior', 'warrior_whirlwind'),
  ]) {
    testWidgets('$id: the card says the damage the hero will deal',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      const size = Size(384, 832);
      final run = towerStart(
              seed: 1, raceId: 'human', professionId: calling, data: data152)
          .copyWith(
              floor: 4,
              status: TowerStatus.choosing,
              table: TowerTableKind.levelUp,
              offer: [TowerReward(TowerRewardKind.skill, id: id)]);
      final rig = Rig152(tester, '/tmp/nudge_$calling', AppLanguage.en);
      await rig.boot(runPrefs152(run), size: size);
      usePhone(tester, size, bars: (24, 48));
      await rig.settle(6);
      await rig.openTower();
      await rig.settle(16);
      String textOf(Finder f) => tester.widget<Text>(f.first).data ?? '';

      await tester.tap(find.byKey(const Key('tower_card_0')),
          warnIfMissed: false);
      await rig.settle(10);
      final card = find.descendant(
          of: find.byKey(const Key('tower_card_0')),
          matching: find.byKey(const Key('tower_card_power')));
      final onCard = damageOf(textOf(card));
      // The card's stat chip: the skill raises a stat as it is taken ("+1
      // INT" at rest, "INT 6→7" in hand, 2.10.520).
      expect(
          find.byWidgetPredicate((w) =>
              w is Text &&
              RegExp(r'\+1 [A-Z]|[A-Z]{3} \d+\u2192\d+')
                  .hasMatch(w.data ?? '')),
          findsWidgets);

      await tester.tap(find.byKey(const Key('tower_take')));
      await rig.settle(14);
      if (find.byKey(const Key('tower_confirm')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('tower_confirm')));
        await rig.settle(16);
      }
      final placed =
          damageOf(textOf(find.byKey(const Key('tower_place_power'))));
      expect(onCard, placed);
      expect(tester.takeException(), isNull);
    });
  }

  test('a rank-up\'s step counts the card\'s +1 on its far side', () {
    const skill = {'damageMod': 2, 'damageMultiplier': 1.0};
    final plain = towerRankDieNumbers(skill, 0, baseDamage: 7).single;
    final nudged =
        towerRankDieNumbers(skill, 0, baseDamage: 7, nextBaseDamage: 8).single;
    expect(nudged.from, plain.from);
    expect(int.parse(nudged.to), int.parse(plain.to) + 1);
  });
}
