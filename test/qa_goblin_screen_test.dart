// QA: the goblin's weapon on its page (rules 40), in French with large text
// on a small phone: everything to press stands inside the page and off the
// hero's health, the card says what the weapon really gives and costs, and a
// workshop card promises no clan favour (it gives none).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/people_core.dart';
import 'package:narrative_data_app/data/tower/tower_bot.dart';
import 'package:narrative_data_app/data/tower/tower_progress.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/goblin_machine_bench.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/tower_screens_152.dart';
import 'support/tower_sweep.dart' show sweepPouchChoice;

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
  Future<Scene> bench(WidgetTester tester, String calling, int parts,
      {Size size = const Size(360, 640),
      List<String> foes = const ['street_bandit', 'demon_imp']}) async {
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
              for (final id in foes) (id, foe(id, health: 90)),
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

  for (final scale in [1.0, 1.3]) {
    testWidgets(
        'everything to press is inside the page, off the health, x$scale',
        (tester) async {
      plain(tester);
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final wrong = <String>[];
      for (final calling in _faces.keys) {
        for (final parts in [1, 4, 6]) {
          await bench(tester, calling, parts);
          final numbers = [
            for (final e in find
                .descendant(
                    of: keyed((k) => k.startsWith('party_slot_')).first,
                    matching: find.byType(Text))
                .evaluate())
              if (RegExp(r'\d').hasMatch((e.widget as Text).data ?? ''))
                MatrixUtils.transformRect(e.renderObject!.getTransformTo(null),
                        e.renderObject!.paintBounds)
                    .deflate(1),
          ];
          expect(numbers, isNotEmpty);
          for (final key in ['goblin_trigger', 'goblin_risk', 'goblin_buy']) {
            final at = find.byKey(Key(key));
            if (at.evaluate().isEmpty) {
              wrong.add('$calling, $parts part(s): no $key');
              continue;
            }
            // What is drawn of the buy button, not the room to press it.
            final drawn = key == 'goblin_buy'
                ? tester.getRect(
                    find.descendant(of: at, matching: find.byType(Container)))
                : tester.getRect(at);
            if (drawn.left < 0 || drawn.right > 360) {
              wrong.add('$calling, $parts part(s): $key leaves the page '
                  '(${drawn.left.round()} to ${drawn.right.round()} of 360)');
            }
            if (numbers.any(drawn.overlaps)) {
              wrong.add('$calling, $parts part(s): $key lies on the health');
            }
          }
        }
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      expect(wrong, isEmpty, reason: wrong.join('\n'));
    }, timeout: const Timeout(Duration(minutes: 3)));
  }

  testWidgets('Trigger leaves the foes their feet', (tester) async {
    plain(tester);
    final wrong = <String>[];
    for (final size in const [Size(360, 640), Size(384, 832)]) {
      for (final foes in [
        ['harbor_rat'],
        ['street_bandit', 'demon_imp'],
      ]) {
        await bench(tester, 'warrior', 4, size: size, foes: foes);
        final trigger = tester.getRect(find.byKey(const Key('goblin_trigger')));
        final figures = keyed((k) => k.startsWith('simple_foe_enemy_'));
        expect(figures, findsNWidgets(foes.length));
        for (var i = 0; i < foes.length; i++) {
          final over = trigger.intersect(tester.getRect(figures.at(i)));
          // The last two dp are the figure's own outline.
          if (over.width > 1 && over.height > 2) {
            wrong.add('${size.width.round()}x${size.height.round()}: Trigger '
                'hides ${over.height.round()} dp of a foe of $foes');
          }
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  });

  testWidgets('Spare Parts has room for a finger; the risk never fires',
      (tester) async {
    plain(tester);
    final wrong = <String>[];
    for (final size in const [Size(360, 640), Size(384, 832)]) {
      await bench(tester, 'warrior', 4, size: size);
      final buy = tester.getRect(find.byKey(const Key('goblin_buy')));
      final trigger = tester.getRect(find.byKey(const Key('goblin_trigger')));
      final at = '${size.width.round()}x${size.height.round()}';
      // Firing by mistake cannot be taken back.
      if (buy.height < 32) {
        wrong.add('$at: ${buy.height.round()} dp tall to press');
      }
      if (buy.overlaps(trigger)) wrong.add('$at: it lies on Trigger');
      final machine = peopleFightApi!.state.machine!;
      // The risk is read before it is run: pressed, it may explain itself,
      // never fire.
      await tester.tap(find.byKey(const Key('goblin_risk')),
          warnIfMissed: false);
      await tester.pump(const Duration(milliseconds: 400));
      if (machine.lastShot != null) {
        wrong.add('$at: the risk, pressed, fired the weapon');
        continue;
      }
      if (find.byType(GoblinBenchCard).evaluate().isNotEmpty) {
        await tester.tapAt(const Offset(4, 4));
        await tester.pump(const Duration(milliseconds: 400));
      }
      await tester.tapAt(buy.bottomCenter - const Offset(0, 1));
      await tester.pump(const Duration(milliseconds: 100));
      if (machine.parts != 5 || machine.lastShot != null) {
        wrong.add('$at: pressed at its foot, it did not buy');
      }
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(wrong, isEmpty, reason: wrong.join('\n'));
  });

  testWidgets('the Ink Pump\'s two parts: the spell bonus, said once',
      (tester) async {
    plain(tester);
    final bonus = GoblinMachine(calling: 'mage', parts: 2)
        .shotOf(backfired: false)
        .spellBonus;
    expect(bonus, greaterThan(0));
    final scene = await bench(tester, 'mage', 2);
    List<String> words() => [
          for (final w in tester.widgetList<Text>(find.descendant(
              of: find.byType(GoblinBenchCard), matching: find.byType(Text))))
            w.data ?? w.textSpan?.toPlainText() ?? '',
        ];
    final machine = find.byKey(const Key('goblin_machine'));
    await tester.tap(machine, warnIfMissed: false);
    await scene.tick(8);
    final card = words();
    await tester.tapAt(const Offset(4, 4));
    await scene.tick(8);
    await tester.longPress(machine, warnIfMissed: false);
    await scene.tick(8);
    final table = words();
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(card.where((w) => w.contains('+$bonus')), hasLength(1),
        reason: 'the card: $card');
    final from = table.indexOf('2 composants');
    final row = table.sublist(from, table.indexOf('3 composants'));
    expect(row.join(' '), contains('+$bonus'),
        reason: 'two parts give +$bonus on the next spell; the table: $row');
  });

  testWidgets('the card and the table say what the weapon gives and costs',
      (tester) async {
    plain(tester);
    String words() => tester
        .widgetList<Text>(find.descendant(
            of: find.byType(GoblinBenchCard), matching: find.byType(Text)))
        .map((w) => w.data ?? w.textSpan?.toPlainText() ?? '')
        .join(' | ');
    final machine = find.byKey(const Key('goblin_machine'));

    var scene = await bench(tester, 'cleric', 1);
    await tester.tap(machine, warnIfMissed: false);
    await scene.tick(8);
    final healer = words();
    await tester.tapAt(const Offset(4, 4));
    await scene.tick(8);
    await tester.longPress(machine, warnIfMissed: false);
    await scene.tick(8);
    final healerTable = words();

    // Six parts and a backfire: all the ink is lost.
    scene = await bench(tester, 'mage', 6);
    await tester.tap(machine, warnIfMissed: false);
    await scene.tick(8);
    final pump = words();
    final cost = GoblinMachine(calling: 'mage', parts: 6, maxParts: 7)
        .shotOf(backfired: true)
        .inkLost;
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));

    expect(healer, contains('Machine à soigner'));
    expect(healer.toLowerCase(), isNot(contains('encre')),
        reason: 'the Healing Machine gives no ink: $healer');
    expect(healerTable.toLowerCase(), isNot(contains('encre')),
        reason: 'the Healing Machine\'s table counts no ink: $healerTable');
    expect(cost, greaterThan(0));
    expect(pump.split('Contrecoup').last, contains('encre'),
        reason: 'a backfire takes the mage\'s ink, and the card is silent: '
            '$pump');
  });

  testWidgets('a workshop card promises no clan favour', (tester) async {
    plain(tester);
    TowerRun? table;
    for (var seed = 1; seed < 40 && table == null; seed++) {
      playTowerRun(
          seed: seed,
          data: data152,
          professionId: 'warrior',
          raceId: 'dwarf',
          progress: towerAllUnlocked,
          pouchChoice: sweepPouchChoice,
          onTable: (run, _) {
            if (run.offer.any((c) => c.kind == TowerRewardKind.goblin)) {
              table ??= run;
            }
          });
    }
    final run = table!;
    final i = run.offer.indexWhere((c) => c.kind == TowerRewardKind.goblin);
    // Taken, it moves no clan: the page may not say it does.
    final moves = '${towerStandingOf(towerPick(run, data152, i), data152)}' !=
        '${towerStandingOf(run, data152)}';
    final rig = Rig152(tester, '', AppLanguage.fr);
    await rig.boot(runPrefs152(run), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(20);
    await tester.tap(find.byKey(Key('tower_card_$i')), warnIfMissed: false);
    await rig.settle(12);
    final says = [
      for (final w in tester.widgetList<Text>(find.byType(Text)))
        if (RegExp('^(Aussi|Estime|Serment)').hasMatch(w.data ?? '')) w.data,
    ];
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
    expect(says.isNotEmpty, moves,
        reason: 'the card says $says, and '
            '${moves ? 'moves' : 'moves no'} clan');
  });
}
