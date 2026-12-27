// QA guard (the new fight page's release, 24 December 2026): what the panels of
// the old page told and its tests held (qa_tower_fight_read, ux_tower_targeting,
// ux_feedback_header, dec_review_words) holds on the page of the Tower and the
// Descent: the die goes where it is aimed, a foe's blow is said only as far as
// it is read, a status shows while it lasts, the notes button is within reach,
// a potion at full health stays in the bag, the last reroll waits for Confirm.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/climate.dart' show WeatherKind;
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/fight_effect_icons.dart';

import 'support/any_sheet.dart';
import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _sturdy = {'maxHealth': 400, 'currentHealth': 400};

/// A foe with nothing that changes a blow: no weakness, no resistance.
Map<String, dynamic> _plain(
  String id, {
  String? move,
  Map<String, dynamic> also = const {},
}) =>
    foe(
      id,
      health: 300,
      move: move,
      also: {'weakTo': <String>[], 'resists': <String>[], ...also},
    );

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  FightFoePlate plate(WidgetTester tester, int i) => tester
      .widget<FightFoePlate>(keyed((k) => k == 'enemy_slot_enemy_$i').first);
  FightHeroPlate hero(WidgetTester tester) =>
      tester.widget<FightHeroPlate>(find.byType(FightHeroPlate));

  testWidgets('the die goes to the foe tapped, by its figure or its plate', (
    tester,
  ) async {
    final scene = await openStill(
      tester,
      Still(
        'aim',
        (_) async {},
        faces: [attack()],
        foes: [
          ('street_bandit', _plain('street_bandit')),
          ('white_soldier', _plain('white_soldier')),
        ],
        session: _sturdy,
      ),
      AppLanguage.en,
      '',
    );
    await scene.roll();
    void aimedAt(int i, String how) {
      final other = 1 - i;
      expect(plate(tester, i).aimed, isTrue, reason: '$how: the gold rim');
      expect(
        plate(tester, i).preview,
        greaterThan(0),
        reason: '$how: the blow is said on it',
      );
      expect(plate(tester, other).aimed, isFalse, reason: how);
      expect(plate(tester, other).preview, 0, reason: how);
    }

    Future<void> tap(String key) async {
      await tester.tap(keyed((k) => k == key).hitTestable().first);
      await scene.tick(6);
      expect(anySheet, findsNothing);
    }

    await tap('simple_foe_enemy_1');
    aimedAt(1, 'its figure');
    await tap('simple_foe_enemy_0');
    aimedAt(0, 'back to the first');
    await tester.tapAt(
      tester.getTopLeft(keyed((k) => k == 'enemy_slot_enemy_1')) +
          const Offset(12, 12),
    );
    await scene.tick(6);
    aimedAt(1, 'its plate');
    final said = plate(tester, 1).preview;
    final before = [plate(tester, 0).hp, plate(tester, 1).hp];
    await scene.confirm();
    await scene.until(() => scene.page.canRoll);
    expect(before[0] - plate(tester, 0).hp, 0, reason: 'the foe left alone');
    expect(before[1] - plate(tester, 1).hp, said, reason: 'the foe aimed at');
    await close(tester);
  });

  for (final read in [true, false]) {
    testWidgets(
      read
          ? 'a blow that is read: its number on the foe, and on the hero'
          : 'a blow that is not read: no number on the foe nor on the hero',
      (tester) async {
        final scene = await openStill(
          tester,
          Still(
            'read',
            (_) async {},
            faces: [attack()],
            foes: [
              (
                'street_bandit',
                _plain(
                  'street_bandit',
                  // Guile alone hides nothing in the Tower (2.10.518):
                  // the blow is unread in fog, under an eye too weak.
                  also: {'guile': 60, 'damage': 7},
                ),
              ),
            ],
            read: 0,
            sky: read ? null : WeatherKind.fog,
            skyPairs: !read,
            session: _sturdy,
          ),
          AppLanguage.en,
          '',
        );
        await scene.until(() => scene.page.canRoll);
        for (var step = 0; step < 2; step++) {
          final next = plate(tester, 0).next;
          final when = step == 0 ? 'before the roll' : 'the die on the table';
          if (read) {
            expect(
              int.tryParse(next!.text ?? ''),
              greaterThan(0),
              reason: when,
            );
            expect(hero(tester).incoming, greaterThan(0), reason: when);
          } else {
            expect(next!.icon, Icons.help_outline, reason: when);
            expect(next.text, isNull, reason: when);
            expect(
              hero(tester).incoming,
              0,
              reason: '$when: the plate gives the blow away',
            );
          }
          if (step == 0) await scene.roll();
        }
        await close(tester);
      },
    );
  }

  // The witness is the fighter's sheet, read at each of the hero's turns.
  testWidgets('a status shows on a plate while it lasts, and no longer', (
    tester,
  ) async {
    final scene = await openStill(
      tester,
      Still(
        'status',
        (_) async {},
        faces: [
          skillFace('plague_bite'),
          skillFace('void_drain'),
          guard,
          guard,
        ],
        foes: [
          (
            'street_bandit',
            {
              ..._plain('street_bandit', also: {'damage': 1}),
              'skillMoves': [
                for (final m in ['plague_bite', 'void_drain', 'brace', 'brace'])
                  {
                    'skillID': m,
                    'condition': 'Chance',
                    'requiredElement': 'None',
                    'chance': 25,
                    'healthThreshold': 0,
                    'priority': 1,
                  },
              ],
            },
          ),
        ],
        session: _sturdy,
      ),
      AppLanguage.en,
      '',
    );
    final onHero = <Set<String>>[], onFoe = <Set<String>>[];
    // A tap above the sheet.
    Future<void> away() async {
      await tester.tapAt(const Offset(180, 12));
      await scene.tick(14);
      expect(anySheet, findsNothing);
    }

    Set<String> marks(List<FightPlateStatus> of) => {
          for (final s in of)
            if (s.icon == Icons.science_outlined) 'poison',
          for (final s in of)
            if (s.icon == Icons.trending_down) 'weaken',
        };
    for (var round = 0; round < 7; round++) {
      await scene.until(() => scene.page.canRoll);
      await scene.tick(10);
      final heroPlate = marks(hero(tester).statuses);
      final foePlate = marks(plate(tester, 0).statuses);
      hero(tester).onLongPress!();
      await scene.tick(12);
      final sheet = {
        for (final c in tester.widgetList<FightEffectChip>(
          find.descendant(of: anySheet, matching: find.byType(FightEffectChip)),
        ))
          c.effect.name,
      }.intersection({'poison', 'weaken'});
      expect(anySheet, findsOneWidget);
      await away();
      expect(heroPlate, sheet, reason: 'round $round: the hero');
      plate(tester, 0).onLongPress!();
      await scene.tick(12);
      bool has(IconData icon) => find
          .descendant(of: anySheet, matching: find.byIcon(icon))
          .evaluate()
          .isNotEmpty;
      expect(anySheet, findsOneWidget);
      final foeSheet = {
        if (has(Icons.coronavirus)) 'poison',
        if (has(Icons.trending_down)) 'weaken',
      };
      await away();
      expect(foePlate, foeSheet, reason: 'round $round: the foe');
      onHero.add(heroPlate);
      onFoe.add(foePlate);
      await scene.round();
    }
    for (final (who, seen) in [('hero', onHero), ('foe', onFoe)]) {
      for (final s in ['poison', 'weaken']) {
        final on = seen.indexWhere((r) => r.contains(s));
        expect(on, greaterThanOrEqualTo(0), reason: '$who: no $s in $seen');
      }
      expect(seen.any((r) => r.length < 2), isTrue, reason: '$who: $seen');
    }
    await close(tester);
  });

  testWidgets('the notes button is there, over nothing, and opens the note', (
    tester,
  ) async {
    final scene = await openStill(
      tester,
      Still(
        'notes',
        (_) async {},
        faces: [attack()],
        foes: [
          for (final id in ['street_bandit', 'white_soldier', 'demon_imp'])
            (id, _plain(id)),
        ],
        session: _sturdy,
      ),
      AppLanguage.en,
      '',
      size: const Size(360, 640),
    );
    await scene.roll();
    final button = keyed((k) => k == 'feedback_button');
    expect(button, findsOneWidget);
    final at = tester.getRect(button);
    expect(
      (Offset.zero & const Size(360, 640)).contains(at.bottomRight),
      isTrue,
    );
    for (final e in keyed(
      (k) =>
          k.startsWith('enemy_slot_') ||
          k.startsWith('party_slot_') ||
          k.startsWith('simple_foe_enemy') ||
          k == 'simple_floor_tag' ||
          k == 'simple_sky_tag',
    ).evaluate()) {
      expect(
        tester.getRect(find.byWidget(e.widget)).overlaps(at),
        isFalse,
        reason: 'it lies over ${e.widget.key}',
      );
    }
    await tester.tap(button);
    await scene.tick(12);
    expect(find.byType(TextField), findsOneWidget, reason: 'the note to write');
    await close(tester);
  });

  testWidgets('a potion at full health stays in the bag, and says so', (
    tester,
  ) async {
    for (final health in [400, 300]) {
      final scene = await openStill(
        tester,
        Still(
          'potion',
          (_) async {},
          faces: [guard],
          foes: [('street_bandit', _plain('street_bandit'))],
          session: {'maxHealth': 400, 'currentHealth': health},
        ),
        AppLanguage.en,
        '',
      );
      int potions() => scene.container.read(playerSessionProvider).potionCount;
      expect(potions(), 2);
      // The first tap says what it gives, the second drinks.
      await tester.tap(keyed((k) => k == 'simple_potion'));
      await scene.tick(4);
      expect(potions(), 2, reason: 'one tap drinks nothing');
      await tester.tap(keyed((k) => k == 'simple_potion'));
      await scene.tick(4);
      expect(potions(), health == 400 ? 2 : 1, reason: 'at $health');
      expect(
        find.text('You are at full health: the potion stays in the bag.'),
        health == 400 ? findsOneWidget : findsNothing,
      );
      await close(tester);
    }
  });

  testWidgets('with no reroll left the throw waits for Confirm', (
    tester,
  ) async {
    final scene = await openStill(
      tester,
      Still(
        'last',
        (_) async {},
        faces: [guard],
        foes: [('street_bandit', _plain('street_bandit'))],
        session: _sturdy,
      ),
      AppLanguage.en,
      '',
    );
    await scene.roll();
    var rerolls = 0;
    while (scene.page.canReroll && rerolls < 9) {
      await scene.page.reroll();
      rerolls++;
      await scene.tick(6);
      await scene.until(() => scene.page.canConfirm);
      await scene.tick(6);
    }
    expect(rerolls, greaterThan(0));
    await scene.tick(120);
    expect(scene.now['round'], '1', reason: 'nothing played by itself');
    expect(scene.page.canConfirm, isTrue);
    await close(tester);
  });
}
