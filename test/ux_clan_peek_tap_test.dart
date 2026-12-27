// ClanPeek opens a clan's details on a simple tap as well as on the long press
// (527, the user's rule: details open with a simple tap, the long press still
// works); a tap its child already handles stays the child's own.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:narrative_data_app/gamedata/db_schema.dart';
import 'package:narrative_data_app/providers/game_db_providers.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/widgets/clan_peek.dart';
import 'package:narrative_data_app/widgets/title_widgets.dart';

import 'qa_smoke_harness.dart';

Future<void> _load(ProviderContainer container) async {
  for (final schema in [
    factionsSchema,
    subclansSchema,
    relationsSchema,
    titlesSchema,
    intriguesSchema,
    geographySchema,
    biomesSchema,
  ]) {
    await container.read(gameDbProvider(schema).notifier).whenLoaded();
  }
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadSmokeFonts();
  });

  testWidgets('a tap on a clan opens its details; the child\'s own tap wins', (
    tester,
  ) async {
    var childTaps = 0;
    await runSmoke(
      tester,
      [
        SmokeCase(
          'clan_peek_tap',
          Column(
            children: [
              const ClanPeek(
                tapOpens: true,
                factionId: 'dominion',
                child: SizedBox(key: Key('plain'), width: 80, height: 80),
              ),
              ClanPeek(
                tapOpens: true,
                factionId: 'dominion',
                child: GestureDetector(
                  key: const Key('acting'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => childTaps++,
                  child: const SizedBox(width: 80, height: 80),
                ),
              ),
            ],
          ),
          session: PlayerSession.fromJson({
            'raceId': 'human',
            'professionId': 'warrior',
          }),
          prepare: _load,
          after: (tester) async {
            childTaps = 0;
            // A child with a tap of its own keeps it; no details open.
            await tester.tap(find.byKey(const Key('acting')));
            await tester.pumpAndSettle();
            expect(childTaps, 1);
            expect(find.byType(ClanDetailsCard), findsNothing);
            // Where it has none, the tap opens the details.
            await tester.tap(find.byKey(const Key('plain')));
            await tester.pumpAndSettle();
            expect(find.byType(ClanDetailsCard), findsOneWidget);
          },
        ),
      ],
      sizes: const [Size(320, 568)],
    );
  });

  testWidgets('a curse\'s title reads on a simple tap', (tester) async {
    await runSmoke(
      tester,
      [
        SmokeCase(
          'title_negative_tap',
          const TitleChips(),
          session: PlayerSession.fromJson({
            'raceId': 'human',
            'professionId': 'warrior',
            'heldTitleIds': ['the_marked'],
          }),
          prepare: _load,
          after: (tester) async {
            expect(find.byKey(const Key('title_toggle')), findsNothing);
            await tester.tap(find.byKey(const Key('title_the_marked')));
            await tester.pumpAndSettle();
            // The reading opens (there is nothing to wear on it).
            expect(find.byKey(const Key('title_badge')), findsOneWidget);
            expect(find.byKey(const Key('title_toggle')), findsNothing);
          },
        ),
      ],
      sizes: const [Size(320, 568)],
    );
  });
}
