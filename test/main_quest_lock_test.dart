// The chapter's main quest is shut until the camp opens it: in the story
// view too (Edit Mode shows the camp's scene as a story page), where it
// reads "Not yet" until the chapter is explored, its quests done and its
// town visited.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:narrative_data_app/data/settlements.dart';
import 'package:narrative_data_app/main.dart';
import 'package:narrative_data_app/models/story_node.dart';
import 'package:narrative_data_app/providers/player_session_provider.dart';
import 'package:narrative_data_app/providers/story_providers.dart';
import 'package:narrative_data_app/screens/story_player_screen.dart';

import 'support/pump.dart';
import 'support/mocks.dart';

void main() {
  testWidgets(
    'the story view keeps the main quest shut until the camp opens it',
    (tester) async {
      mockTts();
      SharedPreferences.setMockInitialValues({});
      usePhone(tester, const Size(420, 1400));

      await tester.pumpWidget(const ProviderScope(child: MyApp()));
      await settleApp(tester);
      // Edit Mode shows the camp's scene as a story page, choices and all.
      await tester.tap(find.byKey(const Key('menu_edit_mode')));
      await settleApp(tester);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MaterialApp)),
      );
      final notifier = container.read(playerSessionProvider.notifier);
      final play = container.read(storyPlayProvider.notifier);
      await tester.runAsync(
        () => notifier.loadSession(
          PlayerSession.fromJson({
            'raceId': 'human',
            'professionId': 'warrior',
            'flags': [campFoundedFlag, placeFoundFlag('3005')],
          }),
        ),
      );
      play.jumpTo('3005');
      await settleApp(tester);
      play.jumpTo('3001_camp');
      await settleApp(tester);
      await tester.pump(const Duration(seconds: 3));
      await settleApp(tester);
      const shut = 'Not yet: the camp shows what this chapter still asks.';
      // The story view says so (the Journey tab, offstage beside it since
      // v1.209, shuts the same way on its own map).
      expect(
        find.descendant(
          of: find.byType(StoryPlayerScreen),
          matching: find.text(shut, skipOffstage: false),
          skipOffstage: false,
        ),
        findsOneWidget,
      );

      // Explored and with two of the chapter's quests done, the way opens.
      await tester.runAsync(
        () => notifier.loadSession(
          container
              .read(playerSessionProvider)
              .copyWith(
                completedZoneIds: const ['z_cinder_row', 'z_scaffold_yards'],
                completedQuestIds: const [
                  'q_ch3_ashen_oath',
                  'q_ch3_void_relic',
                ],
                flags: [
                  ...container.read(playerSessionProvider).flags,
                  'hub_3005_oath',
                  'hub_3005_wisp',
                  'hub_3005_acolyte',
                  'hub_3005_relic',
                  'hub_3005_golem',
                  'hub_3005_stalker',
                ],
              ),
        ),
      );
      await settleApp(tester);
      expect(find.text(shut, skipOffstage: false), findsNothing);
      expect(
        find.descendant(
          of: find.byType(StoryPlayerScreen),
          matching: find.text(
            'Once the coast is known, climb the Spire',
            skipOffstage: false,
          ),
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    },
  );
}
