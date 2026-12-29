// The Compact's two gains put to the user (29 December 2026): the burst
// (what is blocked is stored; at a set amount it all strikes back) and the
// riposte (the store rides the hero's next hit). The rules, the card's
// figures, and the fight: the plate's word takes the riposte's bonus, and
// the hit spends it.
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/fight_screen.dart'
    show simpleFightPage;
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';

import 'support/fight_stills.dart';
import 'support/fonts.dart';

const _id = 'street_bandit';

void main() {
  final wasGain = oathCompactGain;
  final wasShare = [...oathCompactRiposteShare];
  final wasStore = [...oathCompactStoreShare];
  tearDown(() {
    oathCompactGain = wasGain;
    oathCompactRiposteShare = [...wasShare];
    oathCompactStoreShare = [...wasStore];
  });

  test('the burst: half of the blocked stored, all back at 6/8/10', () {
    oathCompactGain = OathCompactGain.burst;
    final t = TowerOathTerms.of(TowerOath.compact, 1);
    expect(t.thornShare, 0);
    expect(t.riposte, isFalse);
    var store = t.stored(0, 5); // 2.5
    expect(t.burstFrom(store), 0);
    store = t.stored(store, 7); // 6.0
    expect(t.burstFrom(store), 6);
    expect(t.riposteFrom(store), 0);
    expect(TowerOathTerms.of(TowerOath.compact, 3).burstAt, 10);
    final v = t.view();
    expect(v.compactGain, OathCompactGain.burst);
    expect(v.gainFigure, 6);
    expect(v.nextGainFigure, 8);
    expect(v.storePercent, 50);
  });

  test('the riposte: 25/40/55% stored, all on the next hit', () {
    oathCompactGain = OathCompactGain.riposte;
    final t = TowerOathTerms.of(TowerOath.compact, 2);
    expect(t.riposte, isTrue);
    final store = t.stored(t.stored(0, 5), 5); // 4.0
    expect(t.burstFrom(store), 0);
    expect(t.riposteFrom(store), 4);
    final v = t.view();
    expect(v.compactGain, OathCompactGain.riposte);
    expect(v.gainFigure, 40);
    expect(v.storePercent, isNull);
  });

  test('the first version stays one switch away', () {
    oathCompactGain = OathCompactGain.thorns;
    final t = TowerOathTerms.of(TowerOath.compact, 1);
    expect(t.thornShare, 0.25);
    expect(t.storeShare, 0);
    expect(t.stored(0, 9), 0);
    expect(t.view().gainFigure, 25);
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

    Future<(List<int>, List<int>)> play(WidgetTester tester) async {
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
              oath: TowerOathTerms.of(TowerOath.compact, 1,
                  parts: TowerOathParts.both),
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
      oathCompactGain = OathCompactGain.riposte;
      // A store worth seeing in one blow.
      oathCompactRiposteShare = [3, 3, 3];
      final (said, landed) = await play(tester);
      // The same fight with nothing stored (the same seed, the same rolls).
      oathCompactRiposteShare = [0, 0, 0];
      final (plain, _) = await play(tester);
      // Every round, the plate says what lands.
      expect(landed, said);
      // What was blocked rides a later hit: the plate says more than the
      // same hit with nothing stored.
      expect([for (var i = 0; i < said.length; i++) said[i] - plain[i]],
          contains(greaterThan(0)),
          reason: 'said $said, with nothing stored $plain');
    });

    testWidgets('the burst: the store strikes back in the foes\' turn',
        (tester) async {
      oathCompactGain = OathCompactGain.burst;
      oathCompactStoreShare = [3, 3, 3];
      final (said, landed) = await play(tester);
      // The hero's hit is said; the burst comes on top, once full (6).
      expect([for (var i = 0; i < said.length; i++) landed[i] - said[i]],
          contains(greaterThanOrEqualTo(6)),
          reason: 'said $said, landed $landed');
    });
  });
}
