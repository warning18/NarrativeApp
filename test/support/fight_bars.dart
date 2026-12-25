// The health a fight's page shows for each fighter, on whatever page is up:
// the bars of the panels (a story fight's page, and the Tower's before
// December 2026) or the plates of the Tower's and the Descent's page. A test
// of what a strike promises reads it here and holds on both.
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/screens/fight/fight_page_parts.dart';
import 'package:narrative_data_app/screens/tower/ink/ink_hp_bar.dart';

/// A fighter's health as its page says it: [pending] is what the blow
/// announced would take.
typedef FightBar = ({int current, int max, int pending});

/// Every fighter's, in the page's order.
List<FightBar> fightBars(WidgetTester tester) => [
      for (final b in tester.widgetList<InkHpBar>(find.byType(InkHpBar)))
        (current: b.current, max: b.max, pending: b.pending),
      for (final p
          in tester.widgetList<FightFoePlate>(find.byType(FightFoePlate)))
        (current: p.hp, max: p.maxHp, pending: p.preview),
      for (final p
          in tester.widgetList<FightHeroPlate>(find.byType(FightHeroPlate)))
        (current: p.hp, max: p.maxHp, pending: p.incoming),
    ];

/// The foes whose plate says "?" beside the number, by their full health: the
/// strike's element was not tried on them yet, so the number is the sure loss,
/// the half a resistance would leave (#1918).
Set<int> unsureFoes(WidgetTester tester) => {
      for (final p
          in tester.widgetList<FightFoePlate>(find.byType(FightFoePlate)))
        if (p.unsure) p.maxHp,
    };
