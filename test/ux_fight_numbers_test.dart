// The fight's numbers, one rule each (UX-2, the user's review of 26 Dec 2026):
// a foe's plate tells its blow, the raw number, which does not move while the
// hero's die changes (a small shield says the armour stops it whole, a hammer
// and a count a heavy blow); an element not tried on a foe tells a range
// ("lowest-surest") and the bar's possible part paler; a face of two parts says
// each by its sign and number; a spell shows its effect beside its cost.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _hero = {
  'maxHealth': 40,
  'currentHealth': 22,
  'ownedItemIds': ['shield_t6'],
  'equippedItemIds': ['shield_t6'],
  'knownSpellIds': ['spell_mending_light', 'spell_purge'],
};

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  Finder inPlate(String foe, String key) => find.descendant(
        of: keyed((k) => k == 'enemy_slot_$foe').first,
        matching: keyed((k) => k == key),
      );

  String tile(String foe) => find
      .descendant(
        of: inPlate(foe, 'fight_plate_next'),
        matching: find.byType(Text),
      )
      .evaluate()
      .map((e) => (e.widget as Text).data ?? '')
      .firstWhere((t) => RegExp(r'^\d+$').hasMatch(t.trim()), orElse: () => '');

  Future<Scene> open(
    WidgetTester tester, {
    required List<Map<String, dynamic>> faces,
    required int ratDamage,
    String element = 'None',
  }) {
    return openStill(
      tester,
      Still(
        'numbers',
        (_) async {},
        calling: 'cleric',
        floor: 6,
        armourMeter: true,
        seed: 239,
        session: _hero,
        faces: faces,
        foes: [
          (
            'street_bandit',
            foe('street_bandit', health: 32, move: 'heavy_windup'),
          ),
          (
            'harbor_rat',
            foe('harbor_rat', health: 25, also: {'damage': ratDamage}),
          ),
        ],
      ),
      AppLanguage.en,
      '',
      size: const Size(384, 832),
      bars: (24, 56),
    );
  }

  testWidgets('a foe\'s plate tells its raw blow, and it does not move', (
    tester,
  ) async {
    final scene = await open(
      tester,
      ratDamage: 5,
      faces: [
        {'faceName': 'Focus', 'type': 'Mana', 'value': 1},
        guard,
      ],
    );
    final before = tile('enemy_1');
    expect(int.tryParse(before), isNotNull, reason: 'a number before the roll');
    await scene.roll();
    final first = tile('enemy_1');
    for (var i = 0; i < 2 && scene.page.canReroll; i++) {
      await scene.page.reroll();
      await scene.until(() => scene.page.canConfirm);
      await scene.tick(6);
      expect(tile('enemy_1'), first, reason: 'whatever the die says');
    }
    expect(first, before);
    // A heavy blow: a hammer, its number and a count of one round.
    expect(inPlate('enemy_0', 'fight_plate_heavy_turns'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a blow the armour stops whole keeps its number and a shield', (
    tester,
  ) async {
    final scene = await open(tester, ratDamage: 2, faces: [guard]);
    await scene.roll();
    expect(tile('enemy_1'), '2');
    expect(
      find.descendant(
        of: inPlate('enemy_1', 'fight_plate_next'),
        matching: find.byIcon(Icons.shield),
      ),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a heavy blow lands: no count, the box is red', (tester) async {
    final scene = await open(tester, ratDamage: 2, faces: [guard]);
    await scene.roll();
    await scene.confirm();
    await scene.until(() => scene.page.canRoll);
    await scene.tick(20);
    await scene.roll();
    expect(inPlate('enemy_0', 'fight_plate_heavy_now'), findsOneWidget);
    expect(inPlate('enemy_0', 'fight_plate_heavy_turns'), findsNothing);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets(
      'an element not tried tells a range, and a face of two parts '
      'says each', (tester) async {
    final scene = await open(tester, ratDamage: 5, faces: [attack('Light', 9)]);
    await scene.roll();
    await tester.tap(find.text('Harbour Rat').first);
    await scene.tick(6);
    final range = find.byKey(const Key('fight_plate_unsure'));
    expect(range, findsOneWidget);
    expect(tester.widget<Text>(range).data ?? '', contains('\u2013'));
    expect(
      find.byKey(const Key('fight_plate_preview_possible')),
      findsOneWidget,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a Mana face says its mana and its armour, each by its number', (
    tester,
  ) async {
    final scene = await open(
      tester,
      ratDamage: 2,
      faces: [
        {'faceName': 'Focus', 'type': 'Mana', 'value': 1},
      ],
    );
    await scene.roll();
    final texts = find
        .descendant(
          of: find.byKey(const Key('simple_strike_word')),
          matching: find.byType(Text),
        )
        .evaluate()
        .map((e) => (e.widget as Text).data!.trim())
        .toList();
    expect(
      texts.where((t) => t.startsWith('+')).length,
      2,
      reason: 'mana and armour: $texts',
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('the spells list shows each spell\'s effect beside its cost', (
    tester,
  ) async {
    final scene = await open(tester, ratDamage: 2, faces: [guard]);
    await scene.roll();
    await tester.tap(find.byKey(const Key('spells_button')).first);
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 60));
    }
    final effects = find.byKey(const Key('spell_effect'));
    expect(effects, findsWidgets);
    expect(
      [for (final e in effects.evaluate()) (e.widget as Text).data!.trim()],
      contains(startsWith('+')),
      reason: 'a heal reads "+n"',
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
