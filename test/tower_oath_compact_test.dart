// The Compact's oath (rules 38, the user's yes of 30 December 2026): the
// riposte. 25/40/55% of what the hero blocks is stored and added to its
// next hit that lands; the plate's word counts it, the hit spends it. And
// the card's figures for every oath (Narrative's {n}, {m}, {max}).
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

import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _id = 'street_bandit';

void main() {
  test('the riposte: 25/40/55% stored, all on the next hit', () {
    for (final (step, share) in [(1, 0.25), (2, 0.4), (3, 0.55)]) {
      final t = TowerOathTerms.of(TowerOath.compact, step);
      expect(t.storeShare, share);
      expect(t.hitLess, 2);
      expect(t.view().gainFigure, (share * 100).round());
    }
    final t = TowerOathTerms.of(TowerOath.compact, 2);
    final store = t.stored(t.stored(0, 5), 5); // 4.0
    expect(t.riposteFrom(store), 4);
    expect(t.stored(store, 0), store);
    // Another oath stores nothing.
    final v = TowerOathTerms.of(TowerOath.vigil, 2);
    expect(v.stored(0, 9), 0);
    expect(v.riposteFrom(7), 0);
  });

  test("the cards' figures: each {n}, Dominion's {m}, Mire's {max}", () {
    final dom = [
      for (final s in [1, 2, 3]) TowerOathTerms.of(TowerOath.dominion, s).view()
    ];
    expect([for (final v in dom) v.gainFigure], [1, 2, 3]);
    expect([for (final v in dom) v.skillGainFigure], [1, 1, 2]);
    expect([for (final v in dom) v.nextSkillGainFigure], [1, 2, null]);
    expect(dom.first.costFigure, 1);
    final vig = [
      for (final s in [1, 2, 3]) TowerOathTerms.of(TowerOath.vigil, s).view()
    ];
    expect([for (final v in vig) v.gainFigure], [1, 2, 3]);
    expect([for (final v in vig) v.costFigure], [2, 3, 4]);
    final mire = TowerOathTerms.of(TowerOath.mire, 1).view();
    expect((mire.gainFigure, mire.mireCap, mire.costFigure), (1, 4, 3));
    final crows = [
      for (final s in [1, 2, 3]) TowerOathTerms.of(TowerOath.crows, s).view()
    ];
    expect([for (final v in crows) v.gainFigure], [1, 2, 3]);
    expect(
        TowerOathTerms.of(TowerOath.vigil, 1).view().skillGainFigure, isNull);
  });

  test('every oath word has both languages and its placeholders', () {
    const keys = {
      'tower_oath_dominion_gain': ['{n}', '{m}'],
      'tower_oath_dominion_cost': <String>[],
      'tower_oath_vigil_gain': ['{n}'],
      'tower_oath_vigil_cost': ['{n}'],
      'tower_oath_compact_gain': ['{n}'],
      'tower_oath_compact_gain_short': ['{n}'],
      'tower_oath_compact_cost': ['{n}'],
      'tower_oath_mire_gain': ['{n}', '{max}'],
      'tower_oath_mire_cost': ['{n}'],
      'tower_oath_crows_gain_1': <String>[],
      'tower_oath_crows_gain_2': <String>[],
      'tower_oath_crows_gain_3': <String>[],
      'tower_oath_crows_cost': <String>[],
      'tower_oath_riposte_stored_log': ['{n}'],
      'tower_oath_riposte_struck_log': ['{n}'],
      'tower_oath_mire_start_log': ['{n}'],
      'tower_oath_blow_log': ['{n}'],
      'tower_oath_grows': ['{gain}'],
      'tower_oath_grows_note': ['{a}', '{b}'],
      'descent_oath_grows_note': ['{a}', '{b}'],
      'tower_oath_level': ['{clan}', '{level}'],
      'tower_oath_die_yours': <String>[],
      'tower_oath_tip_riposte': <String>[],
      'tower_oath_tip_momentum': <String>[],
      'tower_clan_sworn_hint': ['{n}'],
      'descent_clan_sworn_hint': ['{n}'],
    };
    keys.forEach((key, holes) {
      for (final lang in AppLanguage.values) {
        final text = trFor(lang, key);
        expect(text, isNot(key), reason: '$key, $lang');
        for (final h in holes) {
          expect(text, contains(h), reason: '$key, $lang');
        }
      }
    });
  });

  group('in the fight', () {
    final was = simpleFightPage;
    setUpAll(loadAppFonts);
    setUp(() {
      rootBundle.clear();
      InkSprites.reset();
      simpleFightPage = true;
    });
    tearDown(() => simpleFightPage = was);

    FightFoePlate plate(WidgetTester tester) =>
        tester.widget<FightFoePlate>(find.byType(FightFoePlate).first);

    Future<(List<int>, List<int>)> play(
        WidgetTester tester, TowerOathParts parts) async {
      final scene = await openStill(
          tester,
          Still('compact', (_) async {},
              // A Guard face blocks a blow: the store's.
              faces: [attack('None', 9), guard],
              foes: [
                (
                  _id,
                  foe(_id, health: 400, also: {
                    'weakTo': <String>[],
                    'resists': <String>[],
                    'damage': 8,
                    'phases': <dynamic>[],
                  })
                )
              ],
              oath: TowerOathTerms.of(TowerOath.compact, 3, parts: parts),
              session: const {'maxHealth': 400, 'currentHealth': 400}),
          AppLanguage.en,
          '');
      final said = <int>[];
      final landed = <int>[];
      for (var r = 0; r < 6; r++) {
        await scene.roll();
        said.add(plate(tester).preview);
        final before = plate(tester).hp;
        await scene.confirm();
        await scene.until(() => scene.page.canRoll || scene.won != null);
        landed.add(before - plate(tester).hp);
        if (scene.won != null) break;
      }
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 5));
      return (said, landed);
    }

    testWidgets('the riposte: the plate says the bonus, the hit spends it',
        (tester) async {
      final (said, landed) = await play(tester, TowerOathParts.both);
      // The same fight, the same rolls, with the cost alone (nothing stored).
      final (plain, _) = await play(tester, TowerOathParts.costOnly);
      // Every round, the plate says what lands.
      expect(landed, said);
      // What was blocked rides a later hit: the plate says more than the
      // same hit with nothing stored.
      expect([for (var i = 0; i < said.length; i++) said[i] - plain[i]],
          contains(greaterThan(0)),
          reason: 'said $said, with nothing stored $plain');
    });
  });
}
