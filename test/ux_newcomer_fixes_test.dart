// QA's newcomer review of 28 December, the fixes the user kept: what a new
// player must see without a tutorial. The spells button lit gold while a
// spell can be cast; the potion's glass named, and lit under half health;
// a foe's "×3" only for an element the hero can strike; the tick a blow
// brings told beside the hero's health; the dangerous stair in the white
// outline, the door in red.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_events.dart';
import 'package:narrative_data_app/data/tower/tower_hero.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/widgets/spells_panel.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';
import 'support/pump.dart';
import 'support/tower_screens_152.dart';

void main() {
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('a caster: the spells button lit gold, the glass named',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    // A Drawer's first floor of a climb, under half health, a potion held.
    final base = climb152(1, calling: 'mage');
    final max = towerHeroOf(base, data152).maxHealth;
    await openStillRun(
        tester,
        'lit',
        base.copyWith(health: (max * 0.4).round(), potions: 1),
        AppLanguage.en,
        '');
    await settleRounds(tester, rounds: 20, realMs: 60);
    final button = tester.widget<SpellsButton>(find.byType(SpellsButton));
    expect(button.castable, greaterThan(0));
    final frame = tester.widget<Container>(find
        .descendant(
            of: find.byKey(const Key('spells_button')),
            matching: find.byType(Container))
        .first);
    final deco = frame.decoration! as BoxDecoration;
    expect((deco.border! as Border).top.color, spellsLitGold,
        reason: 'gold while a spell can be cast');
    expect(deco.boxShadow, isNotEmpty);
    // The glass says what it is, and under half health it is lit.
    expect(find.byKey(const Key('simple_potion_word')), findsOneWidget);
    expect(find.byKey(const Key('simple_potion_lit')), findsOneWidget);
    await close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  for (final (element, shown) in [('None', false), ('Light', true)]) {
    testWidgets(
        'the imp\'s ×3 with a ${element == 'None' ? 'plain' : 'Light'} '
        'die: ${shown ? 'shown' : 'hidden'}', (tester) async {
      await tester.runAsync(loadAppFonts);
      await openStill(
          tester,
          Still('weak', (_) async {},
              floor: 1,
              faces: [attack(element, 2)],
              foes: [('demon_imp', foe('demon_imp', health: 11))]),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
          bars: (24.0, 48.0));
      expect(find.textContaining('×3'), shown ? findsWidgets : findsNothing);
      await close(tester);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }

  // A spell's element meets a weakness too: a Drawer with a plain die and
  // Sharp Stroke (Electricity) sees the soldier's ×3; a Carver with the same
  // die, no spell of it, does not.
  for (final (calling, shown) in [('mage', true), ('warrior', false)]) {
    testWidgets(
        'the soldier\'s Electricity ×3 for a $calling: '
        '${shown ? 'shown, by a spell' : 'hidden'}', (tester) async {
      await tester.runAsync(loadAppFonts);
      await openStill(
          tester,
          Still('spell-weak', (_) async {},
              calling: calling,
              session: {
                if (calling == 'mage') 'knownSpellIds': ['spell_arcane_bolt'],
              },
              floor: 1,
              faces: [attack('None', 2)],
              foes: [
                ('inquisition_soldier', foe('inquisition_soldier', health: 26))
              ]),
          AppLanguage.en,
          '',
          size: const Size(384, 832),
          bars: (24.0, 48.0));
      expect(find.textContaining('×3'), shown ? findsWidgets : findsNothing);
      await close(tester);
    }, timeout: const Timeout(Duration(minutes: 2)));
  }

  testWidgets('the hero\'s plate tells the tick beside a coming loss',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    const burn = FightPlateStatus(
        icon: Icons.local_fire_department,
        count: 1,
        color: Colors.deepOrangeAccent,
        tip: 'Burn');
    for (final (incoming, told) in [(3, true), (0, false)]) {
      await tester.pumpWidget(MaterialApp(
          home: Scaffold(
              body: Center(
                  child: FightHeroPlate(
                      hp: 19, maxHp: 19, incoming: incoming, tick: burn)))));
      expect(find.byKey(const Key('hero_plate_tick')),
          told ? findsOneWidget : findsNothing);
    }
  });

  testWidgets('the tick and the numbers fit the plate at their widest',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    // #1980's shard 0: the tick beside "19 \u2192 16" overflowed the plate
    // by 14 dp. The worst case: 360 dp, text x1.3, three-digit health, a
    // two-digit burn, a heal told beside the loss.
    usePhone(tester, const Size(360, 800));
    const burn = FightPlateStatus(
        icon: Icons.local_fire_department,
        count: 12,
        color: Colors.deepOrangeAccent,
        tip: 'Burn');
    // With the tick and without it: the plate keeps its height, so nothing
    // on the page moves when a tick comes.
    final heights = <double>[];
    for (final tick in [burn, null]) {
      await tester.pumpWidget(MaterialApp(
          home: MediaQuery(
              data: const MediaQueryData(
                  size: Size(360, 800), textScaler: TextScaler.linear(1.3)),
              child: Scaffold(
                  body: Center(
                      child: FightHeroPlate(
                          hp: 400,
                          maxHp: 400,
                          incoming: 151,
                          gain: 12,
                          tick: tick))))));
      expect(tester.takeException(), isNull);
      final plate = tester.getRect(find.byType(FightHeroPlate));
      heights.add(plate.height);
      for (final key in [
        if (tick != null) 'hero_plate_tick',
        'fight_plate_hp',
        'fight_plate_loss',
        'fight_plate_gain',
      ]) {
        final r = tester.getRect(find.byKey(Key(key)));
        expect(
            plate.contains(r.topLeft) && plate.contains(r.bottomRight), isTrue,
            reason: '$key inside the plate');
      }
    }
    expect(heights.first, heights.last);
  });

  testWidgets('the stair is the white outline, the door the red slab',
      (tester) async {
    await tester.runAsync(loadAppFonts);
    final run = findEvent152(TowerEventKind.shortcut, [2, 3, 4, 5, 6, 7, 8, 9],
        seeds: 600)!;
    final rig = Rig152(tester, '/tmp/ux_newcomer_fixes', AppLanguage.en);
    await rig.boot(runPrefs152(run), size: const Size(384, 832));
    await rig.openTower();
    await rig.settle(30);
    expect(tester.widget(find.byKey(const Key('tower_shortcut_take'))),
        isA<OutlinedButton>());
    expect(tester.widget(find.byKey(const Key('tower_shortcut_decline'))),
        isA<FilledButton>());
  });
}
