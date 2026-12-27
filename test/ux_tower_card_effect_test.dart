// What a card does, first (Narrative's card-effect-lines note, QA's finding 5
// of #1744): a skill card leads with its effect for this hero ("Dégâts 11 ·
// Feu", the fight's own number with its element), a fusion with its merged
// skill's, an oath with what it gives ("le dé du clan") and then its cost.
// The placing step says the same line under the skill's name. On a short
// phone (360 x 640 with the phone's bars) the card in hand stands whole above
// Take, and under the hand the words end whole.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/screens/tower/tower_styled_card.dart'
    show towerPowerCutOnFace;

import 'package:narrative_data_app/data/tower/tower_rewards.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fit_words_text.dart';

import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  TowerRun table(List<TowerReward> offer) =>
      towerStart(
        seed: 1,
        raceId: 'human',
        professionId: 'rogue',
        data: data152,
      ).copyWith(
        floor: 4,
        status: TowerStatus.choosing,
        table: TowerTableKind.levelUp,
        offer: offer,
      );

  Future<Rig152> open(WidgetTester tester, TowerRun run, Size size) async {
    await tester.runAsync(loadAppFonts);
    final rig = Rig152(tester, '/tmp/card_effect', AppLanguage.fr);
    await rig.boot(runPrefs152(run), size: size);
    usePhone(tester, size, bars: (24, 48));
    await rig.settle(6);
    await rig.openTower();
    await rig.settle(16);
    return rig;
  }

  String textOf(WidgetTester tester, Finder f) =>
      tester.widget<Text>(f.first).data ?? '';

  for (final size in const [Size(360, 640), Size(384, 832)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets(
      '$tag: the skill card leads with its effect, whole above Take',
      (tester) async {
        final rig = await open(
          tester,
          table(const [
            TowerReward(TowerRewardKind.skill, id: 'infernal_pact'),
            TowerReward(TowerRewardKind.skill, id: 'rogue_poison_blade'),
            TowerReward(TowerRewardKind.fuse, id: 'venomous_ambush'),
          ]),
          size,
        );
        for (final i in [0, 1, 2]) {
          // On its own strip beside the card in hand (its outer edge).
          final r = tester.getRect(find.byKey(Key('tower_card_$i')));
          await tester.tapAt(
            Offset(i == 0 ? r.left + 20 : r.right - 20, r.center.dy),
          );
          await rig.settle(10);
          final card = tester.getRect(find.byKey(Key('tower_card_$i')));
          final take = tester.getRect(find.byKey(const Key('tower_take')));
          expect(
            card.bottom,
            lessThanOrEqualTo(take.top + 0.5),
            reason: 'card $i $card under Take $take',
          );
        }
        // The fusion in hand: its effect with its element and its status.
        final power = find.descendant(
          of: find.byKey(const Key('tower_card_2')),
          matching: find.byKey(const Key('tower_card_power')),
        );
        expect(textOf(tester, power), contains('Dégâts'));
        expect(textOf(tester, power), contains('Poison pendant 3 tours'));
        // Under the hand the effect again only when the card's face cuts it
        // (2.10.520), then whole above Take (a tall phone: a short one keeps
        // the hand alone above Take).
        final detail = find.byKey(const Key('tower_card_detail_power'));
        final cut = towerPowerCutOnFace(
          tester.element(power.first),
          textOf(tester, power),
          paneled: false,
          small: true,
        );
        if (!cut) {
          expect(detail, findsNothing, reason: 'said whole on the card');
        } else if (size.height >= 700) {
          expect(textOf(tester, detail), textOf(tester, power));
          expect(
            tester.getRect(detail).bottom,
            lessThanOrEqualTo(
              tester.getRect(find.byKey(const Key('tower_take'))).top,
            ),
          );
        }
      },
    );
  }

  testWidgets('the placing step says the card\'s effect line', (tester) async {
    final rig = await open(
      tester,
      table(const [TowerReward(TowerRewardKind.skill, id: 'infernal_pact')]),
      const Size(384, 832),
    );
    await tester.tap(
      find.byKey(const Key('tower_card_0')),
      warnIfMissed: false,
    );
    await rig.settle(10);
    final onCard = textOf(
      tester,
      find.descendant(
        of: find.byKey(const Key('tower_card_0')),
        matching: find.byKey(const Key('tower_card_power')),
      ),
    );
    expect(onCard, 'Dégâts 11 · Feu');
    await tester.tap(find.byKey(const Key('tower_take')));
    await rig.settle(14);
    if (find.byKey(const Key('tower_confirm')).evaluate().isNotEmpty) {
      await tester.tap(find.byKey(const Key('tower_confirm')));
      await rig.settle(16);
    }
    expect(textOf(tester, find.byKey(const Key('tower_place_power'))), onCard);
  });

  for (final size in const [Size(360, 640), Size(384, 832)]) {
    final tag = '${size.width.toInt()}x${size.height.toInt()}';
    testWidgets('$tag: every face of the placing step is in reach at rest', (
      tester,
    ) async {
      final rig = await open(
        tester,
        table(const [TowerReward(TowerRewardKind.skill, id: 'infernal_pact')]),
        size,
      );
      await tester.tap(
        find.byKey(const Key('tower_card_0')),
        warnIfMissed: false,
      );
      await rig.settle(10);
      await tester.tap(find.byKey(const Key('tower_take')));
      await rig.settle(14);
      if (find.byKey(const Key('tower_confirm')).evaluate().isNotEmpty) {
        await tester.tap(find.byKey(const Key('tower_confirm')));
        await rig.settle(16);
      }
      final pin = tester.getRect(
        find.byKey(const Key('tower_pinned_actions')).last,
      );
      // Place it here, pinned, inside the page.
      final place = tester.getRect(
        find.byKey(const Key('tower_place_confirm')),
      );
      expect(place.bottom, lessThanOrEqualTo(size.height - 48 - 12 + 0.5));
      for (var i = 0; i < 6; i++) {
        // The face and its name above the pinned foot, a finger wide.
        final slot = tester.getRect(find.byKey(Key('tower_place_slot_$i')));
        expect(
          slot.bottom,
          lessThanOrEqualTo(pin.top + 0.5),
          reason: 'face $i $slot under the foot $pin',
        );
        final face = tester.getRect(find.byKey(Key('tower_place_face_$i')));
        expect(
          face.width,
          greaterThanOrEqualTo(44 - 0.5),
          reason: 'face $i $face',
        );
      }
      // The new skill's face wears its ribbon at every size, in French.
      expect(find.byKey(const Key('tower_place_new_tag')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('tower_place_new_tag')),
          matching: find.text('NOUVELLE'),
        ),
        findsOneWidget,
      );
      // A face under 50 dp (the short phone's) leaves its kind (ATQ, DÉF)
      // to its name.
      final small = size.height < 700;
      for (final kind in ['ATQ', 'DÉF']) {
        expect(
          find.descendant(
            of: find.byKey(const Key('tower_place_ring')),
            matching: find.text(kind),
          ),
          small ? findsNothing : findsWidgets,
          reason: '$kind on a ${small ? 'small' : 'full'} face',
        );
      }
      // What the choice keeps or loses, read at rest: in the foot on a tall
      // phone, just above it on a short one.
      final line = tester.getRect(find.byKey(const Key('tower_place_line')));
      expect(line.bottom, lessThanOrEqualTo(size.height - 48 - 12 + 0.5));
      if (size.height < 700) {
        expect(line.bottom, lessThanOrEqualTo(pin.top + 0.5));
      }
    });
  }

  testWidgets('the oath card says the clan\'s die, then its cost', (
    tester,
  ) async {
    final rig = await open(
      tester,
      table(const [
        TowerReward(
          TowerRewardKind.skill,
          id: 'rogue_backstab',
          clan: 'dominion',
        ),
        TowerReward(TowerRewardKind.clanOath, id: 'vigil'),
      ]),
      const Size(384, 832),
    );
    await tester.tap(
      find.byKey(const Key('tower_card_1')),
      warnIfMissed: false,
    );
    await rig.settle(10);
    final card = find.byKey(const Key('tower_card_1'));
    expect(
      textOf(
        tester,
        find.descendant(
          of: card,
          matching: find.byKey(const Key('tower_card_power')),
        ),
      ),
      contains('le dé du clan'),
    );
    expect(
      find.descendant(
        of: card,
        matching: find.byWidgetPredicate(
          (w) => w is FitWordsText && w.text.startsWith('Coût'),
        ),
      ),
      findsOneWidget,
    );
  });
}
