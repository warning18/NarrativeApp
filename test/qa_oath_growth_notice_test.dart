// QA guard (561, the oaths' climbs played in the app, 30 December 2026): the
// message that the oath grew never stands over another panel of the floor
// (floor 16's foe has its gifts to explain first), its tap closes it alone,
// and it says the cost too when the cost grows with the gain (the Vigil's).
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/data/tower/tower_oath_terms.dart';
import 'package:narrative_data_app/data/tower/tower_run.dart';
import 'package:narrative_data_app/data/tower/tower_tables.dart';
import 'package:narrative_data_app/l10n/app_locale.dart';
import 'package:narrative_data_app/l10n/app_strings.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_sprites.dart';
import 'package:narrative_data_app/screens/tower/tower_oath_grows.dart';

import 'support/fonts.dart';
import 'support/tower_screens_152.dart';

void main() {
  for (final (oath, lang, size, text) in [
    (TowerOath.vigil, AppLanguage.fr, const Size(360, 640), 1.3),
    (TowerOath.mire, AppLanguage.en, const Size(384, 832), 1.0),
  ]) {
    testWidgets('${oath.name}, ${lang.name}: the growth is told by itself',
        (tester) async {
      await tester.runAsync(loadAppFonts);
      rootBundle.clear();
      InkSprites.reset();
      tester.platformDispatcher.textScaleFactorTestValue = text;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final run = towerStart(
              seed: 1,
              raceId: 'human',
              professionId: 'warrior',
              clanId: oath.name,
              favour: {for (final c in towerClans) c: 1000},
              data: data152)
          .copyWith(floor: 16);
      expect(run.mainClanId, oath.name);
      final rig = Rig152(tester, '', lang);
      await rig.boot({
        ...runPrefs152(run, arrival: true),
        towerOathToldKey: '${run.seed}:${run.mode.name}:1',
      }, size: size);
      await rig.openTower();
      await rig.settle(16);

      bool told() => rig.has('tower_oath_grows_notice');
      final close = trFor(lang, 'tower_arrival_tap');
      bool panel() => find.text(close).evaluate().isNotEmpty;
      var panels = 0;
      for (var i = 0; i < 8; i++) {
        if (panel()) panels++;
        expect(told() && panel(), isFalse,
            reason: 'it stands over another panel');
        if (told()) break;
        await tester.tapAt(Offset(size.width / 2, size.height * .3));
        await rig.settle(8);
      }
      expect(panels, greaterThan(0),
          reason: 'floor 16 has a panel of its own to show first');
      expect(told(), isTrue, reason: 'the growth is told');

      final view = TowerOathTerms.of(oath, 2).view();
      final words = [
        for (final e in find
            .descendant(
                of: find.byKey(const Key('tower_oath_grows_notice')),
                matching: find.byType(RichText))
            .evaluate())
          (e.widget as RichText).text.toPlainText()
      ].join(' ');
      expect(words, contains('${view.gainFigure}'));
      if (view.costFigure != TowerOathTerms.of(oath, 1).view().costFigure) {
        final cost = trFor(lang, 'tower_oath_${oath.name}_cost')
            .replaceAll('{n}', '${view.costFigure}');
        expect(words, contains(cost.substring(0, cost.length - 1)),
            reason: 'its cost grew too');
      }

      await tester.tapAt(Offset(size.width / 2, size.height * .3));
      await rig.settle(8);
      expect(told(), isFalse, reason: 'a tap puts it away');
    });
  }
}
