// Rules 38's oaths and the fight page's word (QA's playthrough of the oaths,
// 29 December 2026): under every oath, what the foe's plate says the strike
// takes is what it takes, on the first roll and after a reroll, and KO is
// said on a blow that fells and on no other. Vigil's and Compact's cost (hits
// deal less) once went to the hit but not to the word.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_page_driver.dart';
import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _en = AppLanguage.en;
const _id = 'street_bandit';

Map<String, dynamic> _foe(int health) => foe(_id, health: health, also: {
      'weakTo': <String>[],
      'resists': <String>[],
      'damage': 1,
      'phases': <dynamic>[],
    });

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

  Future<Scene> open(
          WidgetTester tester, TowerOath oath, int health, String calling) =>
      openStill(
          tester,
          Still('oath', (_) async {},
              calling: calling,
              faces: [attack('None', 9)],
              foes: [(_id, _foe(health))],
              oath: TowerOathTerms.of(oath, 2, parts: TowerOathParts.both),
              session: const {'maxHealth': 400, 'currentHealth': 400}),
          _en,
          '');

  FightFoePlate plate(WidgetTester tester) =>
      tester.widget<FightFoePlate>(find.byType(FightFoePlate).first);

  // The warrior strikes once; the rogue's Flurry strikes twice and lands as
  // one hit, the oath's cost taken once (QA, 29 December 2026).
  for (final calling in ['warrior', 'rogue']) {
    for (final oath in TowerOath.values) {
      if (towerOathsSetAside.contains(oath.name)) continue;
      for (final reroll in [false, true]) {
        testWidgets(
            '$calling, ${oath.name}: the plate says what lands'
            '${reroll ? ', after a reroll' : ''}', (tester) async {
          final scene = await open(tester, oath, 400, calling);
          await scene.roll();
          if (reroll && scene.page.canReroll) {
            await scene.page.reroll();
            await scene.tick(6);
            await scene.until(() => scene.page.canConfirm);
            await scene.tick(6);
          }
          final said = plate(tester).preview;
          final before = plate(tester).hp;
          await scene.confirm();
          await scene.until(() => scene.page.canRoll || scene.won != null);
          // The Mire's poison, laid by the hit, ticks in the foes' turn of
          // the same round: the plate says the hit alone.
          final tick = TowerOathTerms.of(oath, 2).poisonOnHit;
          expect(before - plate(tester).hp, said + tick, reason: oath.name);
          expect(said, greaterThan(0));
          await close(tester);
        });
      }

      testWidgets(
          '$calling, ${oath.name}: KO on a blow that fells, and on no other',
          (tester) async {
        var scene = await open(tester, oath, 400, calling);
        await scene.roll();
        final said = plate(tester).preview;
        // The floor scales the record's health: the plate's for 400.
        final scale = plate(tester).hp / 400;
        await close(tester);
        // One under what is said: a blow that fells, so KO and a win; a word
        // that promised more than lands (the bug) says KO and the foe lives.
        // And a foe three times as hale: no KO (just over what is said, the
        // foe's last point falls to the execute rule, fight_length.dart).
        for (final (want, falls) in [(said - 1, true), (said * 3, false)]) {
          // The floor's scale steps the plate's health by more than 1 (the
          // rogue's 1.36): a health near [want] on the right side will do.
          bool fits(int hp) =>
              falls ? hp <= want && hp >= want - 3 : (hp - want).abs() <= 3;
          var base = (want / scale).round();
          var hp = 0;
          for (var tries = 0; tries < 6; tries++) {
            scene = await open(tester, oath, base, calling);
            hp = plate(tester).hp;
            if (fits(hp)) break;
            await close(tester);
            base += hp < want ? 1 : -1;
          }
          expect(fits(hp), isTrue,
              reason: '${oath.name}: the foe set, $hp for $want');
          await scene.roll();
          final word = tester
              .widget<Text>(keyed((k) => k == 'simple_strike_word'))
              .data!;
          final ko = trFor(_en, 'preview_lethal_label');
          expect(word.endsWith(' $ko'), falls,
              reason: '${oath.name}: "$word", $hp left');
          await scene.confirm();
          await scene.until(() => scene.won != null || scene.page.canRoll);
          expect(scene.won, falls ? isTrue : isNull, reason: oath.name);
          await close(tester);
        }
      });
    }
  }

  test('every oath line of the fight has its words', () {
    for (final key in [
      'tower_oath_riposte_struck_log',
      'tower_oath_mire_start_log'
    ]) {
      for (final lang in AppLanguage.values) {
        expect(trFor(lang, key), isNot(key), reason: '$key, $lang');
        expect(trFor(lang, key), contains('{n}'), reason: '$key, $lang');
      }
    }
  });
}
