// A mage's mana is Ink (the game's word for it): the print cards say Ink /
// Encre for a mage and Mana for a cleric (the spell's cost word, and a mana
// effect line).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  for (final (calling, word, other) in const [
    ('mage', 'ink', 'mana'),
    ('cleric', 'mana', 'ink'),
  ]) {
    testWidgets('$calling: a spell card says $word, not $other',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      final run = towerStart(
              seed: 1, raceId: 'human', professionId: calling, data: data152)
          .copyWith(
              floor: 4,
              status: TowerStatus.choosing,
              table: TowerTableKind.levelUp,
              offer: [
            const TowerReward(TowerRewardKind.spell, id: 'spell_arcane_bolt')
          ]);
      final rig = Rig152(tester, '/tmp/ink', AppLanguage.en);
      await rig.boot(runPrefs152(run), size: const Size(384, 832));
      await rig.settle(6);
      await rig.openTower();
      await rig.settle(16);
      final onCard = find
          .descendant(
              of: find.byKey(const Key('tower_card_0')),
              matching: find.byType(Text))
          .evaluate()
          .map((e) => ((e.widget as Text).data ?? '').toLowerCase())
          .join(' | ');
      expect(onCard, contains(word), reason: onCard);
      expect(onCard, isNot(contains(other)), reason: onCard);
    });
  }
}
