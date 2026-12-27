// QA guard (rules 28's dice, December 2026): the Empty Face does nothing. Each
// calling throws a die of Empty Faces only, against an ordinary foe and, for
// one, a giant: no blow, no heal, no guard, no meter moves, and the page says
// it is empty. The Carver's Slam, once cast
// from a face shown as Empty, takes Heavy Blow's face, else the last plain
// Attack, else none (bastionSlamFace).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/combat/carver_core.dart';
import 'package:narrative_data_app/combat/encounter.dart';
import 'package:narrative_data_app/combat/fight_goal.dart';
import 'package:narrative_data_app/combat/inker_core.dart';
import 'package:narrative_data_app/combat/kindler_core.dart';
import 'package:narrative_data_app/combat/tracker_core.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'dec_fight_harness.dart';
import 'support/fight_bars.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

void main() {
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
  });

  final meters = <String, int Function()>{
    'warrior': () => carverFuryApi!.fury(),
    'rogue': () => inkerEdgeApi!.edge(),
    'cleric': () => kindlerFireApi!.fire(),
    'ranger': () => trackerAimApi!.aim(),
  };

  for (final (calling, id, floor) in [
    ('warrior', 'street_bandit', 2),
    ('mage', 'street_bandit', 3),
    ('rogue', 'street_bandit', 3),
    ('cleric', 'street_bandit', 3),
    ('ranger', 'street_bandit', 3),
    ('ranger', 'claimant_morrow', 20),
  ]) {
    testWidgets('$calling against $id: the Empty Face does nothing', (
      tester,
    ) async {
      final scene = await openStill(
        tester,
        Still(
          'empty',
          (_) async {},
          calling: calling,
          floor: floor,
          faces: [towerEmptyFace, towerEmptyFace],
          foes: [
            (
              id,
              foe(id, health: 300, also: {'damage': 0, 'phases': <dynamic>[]}),
            ),
          ],
          session: const {
            'maxHealth': 200,
            'currentHealth': 100,
            // Strong and armed: a flat bonus is not cast through it.
            'strength': 20,
            'intelligence': 20,
            'baseDamage': 14,
            'ownedItemIds': ['sword_t10'],
            'equippedItemIds': ['sword_t10'],
          },
        ),
        AppLanguage.en,
        '',
      );
      int foes() =>
          int.parse(scene.now['foes']!.split(' ').last.split('/').first);
      int health() => int.parse(scene.now['hero']!.split('/').first);
      final meter = meters[calling];
      final (foeWas, wasMeter) = (foes(), meter?.call());
      final word = trFor(AppLanguage.en, 'fight_face_empty');
      for (var round = 0; round < 3; round++) {
        final before = health();
        await scene.roll();
        expect(scene.page.said(), contains(word), reason: 'the page says it');
        expect(
          [
            for (final b in fightBars(tester))
              if (b.max != 200) b.pending,
          ],
          everyElement(0),
          reason: 'round $round: no loss is foretold on a foe',
        );
        await scene.confirm();
        await scene.until(() => scene.page.canRoll);
        expect(health(), lessThanOrEqualTo(before), reason: 'no heal');
      }
      expect(foes(), foeWas, reason: 'no blow');
      expect(
        [
          for (final h in scene.hits)
            if (h.target.isFoe && h.amount != 0) '${h.amount}',
        ],
        isEmpty,
        reason: 'no hit on a foe',
      );
      // The Tracker's Steady Breath takes any face that does not strike, once
      // a round, as its text says: nothing else moves a meter.
      expect(
        meter?.call(),
        calling == 'ranger' ? wasMeter! + 3 : wasMeter,
        reason: 'no meter moves',
      );
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
    });
  }

  // The Carver from floor 3: where the Slam goes when skills sit on the die.
  // Every face is thrown once, in order; the second is the Empty Face.
  for (final (set, slam) in [
    (<String, String>{}, 2),
    ({'2': 'plague_bite'}, 0),
    ({'0': 'void_drain', '2': 'plague_bite'}, -1),
  ]) {
    testWidgets(
        'the Carver, skills set on ${set.keys}: the Slam is '
        '${slam < 0 ? 'nowhere' : 'on face ${slam + 1}'}, never on the empty '
        'one', (tester) async {
      carverCoreOverride = true;
      addTearDown(() => carverCoreOverride = null);
      final fight = await enterDecFight(
        tester,
        professionId: 'warrior',
        faces: [
          slashFace,
          towerEmptyFace,
          {
            'faceName': 'Heavy Blow',
            'type': 'Skill',
            'value': 0,
            'linkedSkillID': 'heavy_attack',
          },
          guardFace,
        ],
        foes: [
          sturdyFoe({'damage': 0}),
        ],
        session: {
          'diceSkillAssignments': {'dec_die': set},
          'unlockedSkillIds': set.values.toList(),
        },
        modifiers: const EncounterModifiers(
          tower: true,
          calmOpening: true,
          towerFloor: 20,
          forcedGoal: FightGoal.slay,
          practiceFaces: [0, 1, 2, 3],
        ),
      );
      final thrown = <String>[];
      for (var i = 0; i < 4; i++) {
        await fight.roll();
        thrown.add(fight.dice);
        await fight.confirm();
      }
      await fight.end();
      for (var i = 0; i < 4; i++) {
        expect(thrown[i].contains('Slam'), i == slam, reason: '$thrown');
      }
    });
  }
}
