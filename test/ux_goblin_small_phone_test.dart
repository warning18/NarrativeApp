// UX: the goblin's weapon on its page, in French, at the normal and the large
// text size, on a small (360 x 640) and a tall (384 x 832) phone, with one and
// three foes: the weapon, Trigger and the risk stand below the foes' feet (their
// contact shadows too) and off the hero's predicted health, and the squares
// stand above the health bar.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _faces = {
  'warrior': 'warrior_goblin_hammer_hit',
  'ranger': 'ranger_goblin_arrows_hit',
  'rogue': 'rogue_goblin_stink_hit',
  'cleric': 'cleric_goblin_machine_hit',
  'mage': 'mage_goblin_spark_hit',
};

void main() {
  setUpAll(loadAppFonts);

  /// A goblin's fight with [parts] on the bench.
  Future<Scene> bench(WidgetTester tester, String calling, int parts, int foes,
      Size size) async {
    final face = _faces[calling]!;
    final scene = await openStill(
        tester,
        Still('$calling-$parts', (_) async {},
            calling: calling,
            floor: 12,
            runRules: 40,
            session: {
              'raceId': 'dwarf',
              'diceSkillAssignments': {
                'qa_die': {'1': face}
              }
            },
            faces: [
              attack(),
              skillFace(face)
            ],
            foes: [
              for (final id in foes == 1
                  ? ['harbor_rat']
                  : ['street_bandit', 'demon_imp', 'harbor_rat'])
                (id, foe(id, health: 90)),
            ]),
        AppLanguage.fr,
        '',
        size: size);
    final api = peopleFightApi!;
    api.state.machine = GoblinMachine(
        calling: calling,
        parts: parts,
        kit: const GoblinKit(maxParts: goblinTopParts, spareParts: true),
        coins: 9);
    (api.changes as ValueNotifier<int>).value++;
    await scene.tick(10);
    return scene;
  }

  void plain(WidgetTester tester) {
    rootBundle.clear();
    InkSprites.reset();
    final was = simpleFightPage;
    simpleFightPage = true;
    addTearDown(() => simpleFightPage = was);
  }

  for (final (size, scale) in [
    (const Size(360, 640), 1.0),
    (const Size(360, 640), 1.3),
    (const Size(384, 832), 1.0),
    (const Size(384, 832), 1.3),
  ]) {
    testWidgets(
        'weapon and Trigger clear of the foes and the health, '
        '${size.width.round()}x${size.height.round()} x$scale', (tester) async {
      plain(tester);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final wrong = <String>[];
      for (final foes in [1, 3]) {
        for (final calling in _faces.keys) {
          for (final parts in [1, 7]) {
            final tag = '$calling, $parts part(s), $foes foe(s)';
            await bench(tester, calling, parts, foes, size);
            final hero = tester.getRect(find.byKey(const Key('simple_hero')));
            // The foes' feet and their contact shadows: the lowest point.
            var ground = 0.0;
            for (final e in find
                .byWidgetPredicate((w) =>
                    w.key is ValueKey<String> &&
                    (w.key! as ValueKey<String>)
                        .value
                        .startsWith('simple_foe_'))
                .evaluate()) {
              ground =
                  max(ground, tester.getRect(find.byWidget(e.widget)).bottom);
            }
            for (final e
                in find.byKey(const Key('fight_contact_shadow')).evaluate()) {
              final r = MatrixUtils.transformRect(
                  e.renderObject!.getTransformTo(null),
                  e.renderObject!.paintBounds);
              if (r.top < hero.top) ground = max(ground, r.bottom);
            }
            final numbers = [
              for (final e in find
                  .descendant(
                      of: keyed((k) => k.startsWith('party_slot_')).first,
                      matching: find.byType(Text))
                  .evaluate())
                if (RegExp(r'\d').hasMatch((e.widget as Text).data ?? ''))
                  MatrixUtils.transformRect(
                          e.renderObject!.getTransformTo(null),
                          e.renderObject!.paintBounds)
                      .deflate(1),
            ];
            expect(numbers, isNotEmpty);
            for (final key in [
              'goblin_machine',
              'goblin_pips',
              'goblin_trigger',
              'goblin_risk',
              'goblin_buy'
            ]) {
              final at = find.byKey(Key(key));
              if (at.evaluate().isEmpty) {
                if (key != 'goblin_buy') wrong.add('$tag: no $key');
                continue;
              }
              var r = tester.getRect(at);
              // Trigger's tap area reaches 2 dp above its drawing and down
              // over the risk chip: measure what is drawn.
              if (key == 'goblin_trigger') {
                r = tester.getRect(
                    find.descendant(of: at, matching: find.byType(Container)));
              }
              if (key == 'goblin_buy') {
                r = tester.getRect(
                    find.descendant(of: at, matching: find.byType(Container)));
              }
              // The picture's own top rows are clear; the boxes must be
              // below the ground line (a few dp for that margin).
              final margin = key == 'goblin_machine' ? 6.0 : 0.0;
              if (r.top < ground - margin) {
                wrong.add('$tag: $key top ${r.top.round()} over the foes\' '
                    'feet (${ground.round()})');
              }
              // The squares stand above the health bar: the bar starts a few dp under
              // the numbers' lines.
              if (key == 'goblin_pips' &&
                  r.bottom > numbers.map((n) => n.bottom).reduce(max) + 4) {
                wrong.add('$tag: the squares lie on the health bar');
              }
              if (key != 'goblin_machine' &&
                  numbers.any((n) =>
                      n.overlaps(r.inflate(key == 'goblin_pips' ? 1 : 0)))) {
                wrong.add('$tag: $key on the health');
              }
            }
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 6)));
  }
}
