// QA's board B, screen 2 (seed 239, floor 6, a Dwarf cleric of Wisdom 4):
// the word under the die said "Mana +1" while the armour meter took 4. The
// face gives its value and Wisdom's bonus (combat_engine.dart: 1 + 4 ~/ 2 =
// 3 mana) and the meter a share of that (armourMeterFromMana(3) = 4): the
// meter was right, the word told the face's bare value. The word says the
// mana the face gives; the armour told before Confirm is the armour after.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:narrative_data_app/combat/armour_meter.dart';
import 'package:narrative_data_app/combat/spells.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _en = AppLanguage.en;

void main() {
  final was = simpleFightPage;
  setUpAll(loadAppFonts);
  setUp(() {
    rootBundle.clear();
    InkSprites.reset();
    simpleFightPage = true;
  });
  tearDown(() => simpleFightPage = was);

  testWidgets('a Mana face says the mana it gives, Wisdom\'s bonus in it', (
    tester,
  ) async {
    const wisdom = 4;
    final gives = 1 + wisdomManaBonusFor(wisdom);
    expect(gives, 3);
    expect(armourMeterFromMana(gives), 4);
    final scene = await openStill(
      tester,
      Still(
        'mana_word',
        (_) async {},
        calling: 'cleric',
        armourMeter: true,
        faces: const [
          {'faceName': 'Mana', 'type': 'Mana', 'value': 1},
        ],
        foes: [
          (
            'harbor_rat',
            foe(
              'harbor_rat',
              health: 900,
              also: {
                'weakTo': <String>[],
                'resists': <String>[],
                'damage': 1,
                'phases': <dynamic>[],
              },
            ),
          ),
        ],
        session: const {
          'wisdom': wisdom,
          'baseArmor': 2,
          'maxHealth': 400,
          'currentHealth': 400,
        },
      ),
      _en,
      '',
    );
    int? shown(String key) {
      final f = find.byKey(Key(key));
      if (f.evaluate().isEmpty) return null;
      return int.tryParse(tester.widget<Text>(f.first).data!.split('/').first);
    }

    final before = shown('fight_plate_armour')!;
    await scene.roll();
    // A face with two parts says each by its sign and number, no words: the
    // mana it gives (Wisdom's bonus in it) and the armour the meter takes.
    final word = find.descendant(
      of: find.byKey(const Key('simple_strike_word')),
      matching: find.byType(Text),
    );
    expect([
      for (final e in word.evaluate()) (e.widget as Text).data!.trim(),
    ], contains('+$gives'));
    final told =
        shown('fight_plate_armour_after') ?? shown('fight_plate_armour')!;
    // The meter at the foes' turn holds the face's share; the rat's blow of
    // 1 (if any) is told off it.
    expect(told, inInclusiveRange(before + 4 - 1, before + 4));
    await scene.confirm();
    await scene.until(() => scene.page.canRoll);
    expect(
      shown('fight_plate_armour'),
      told,
      reason: 'the armour told before Confirm is not what it came to',
    );
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 5));
  });
}
