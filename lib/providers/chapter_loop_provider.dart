import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/camp_errands.dart';
import '../data/chapter_conditions.dart';
import '../data/chapter_loop.dart';
import '../data/politics_events.dart'
    show ChoiceGate, CoastWorld, choicePoliticsGate;
import '../gamedata/db_schema.dart';
import '../models/story_node.dart';
import 'clans_provider.dart';
import 'game_db_providers.dart';
import 'player_session_provider.dart';
import 'story_providers.dart';

/// The open chapters (chapters.json), in the reader's language.
final chapterLoopsProvider = Provider<List<ChapterLoop>>((ref) {
  final chapters =
      ref.watch(localizedDbProvider(chaptersSchema)).value ?? const {};
  return chapterLoopsFrom(chapters);
});

/// Where the story stands: its scene and the scenes behind it, and nothing
/// else of the story's state (an excursion queued doesn't move a chapter).
final _storyPlaceProvider =
    Provider<({String currentNodeId, List<String> history})>(
      (ref) => ref.watch(
        storyPlayProvider.select(
          (p) => (currentNodeId: p.currentNodeId, history: p.history),
        ),
      ),
    );

/// The open chapter the story is in (see [currentLoop]), if any.
final currentLoopProvider = Provider<ChapterLoop?>((ref) {
  final play = ref.watch(_storyPlaceProvider);
  return currentLoop(
    currentNodeId: play.currentNodeId,
    history: play.history,
    loops: ref.watch(chapterLoopsProvider),
  );
});

/// The camp the story comes back to (see [currentCampNodeId]).
final currentCampNodeIdProvider = Provider<String?>((ref) {
  final play = ref.watch(_storyPlaceProvider);
  return currentCampNodeId(
    currentNodeId: play.currentNodeId,
    history: play.history,
    loops: ref.watch(chapterLoopsProvider),
  );
});

/// Every camp errand of the story, as the camp's way into each (see
/// campErrandChoices), shown or not: the camp lists them after its own
/// choices, under the same visibility as those.
final campErrandChoicesProvider = Provider<List<StoryChoice>>((ref) {
  final story = ref.watch(storyDataProvider).value;
  return story == null ? const [] : campErrandChoices(story.nodes.values);
});

/// The chapter the party has reached (see [reachedChapter]): what the
/// chart, the expeditions and the places open to.
final reachedChapterProvider = Provider<int>((ref) {
  final play = ref.watch(_storyPlaceProvider);
  return reachedChapter(
    currentNodeId: play.currentNodeId,
    history: play.history,
    loops: ref.watch(chapterLoopsProvider),
    story: ref.watch(storyDataProvider).value,
  );
});

/// The level advice for [chapter] at the party's level (see
/// [chapterLevelAdvice]), null when that chapter recommends none.
final _chapterLevelAdviceProvider = Provider.family<ChapterLevelAdvice?, int>((
  ref,
  chapter,
) {
  return chapterLevelAdvice(
    chapter: chapter,
    playerLevel: ref.watch(playerSessionProvider.select((s) => s.level)),
    loops: ref.watch(chapterLoopsProvider),
  );
});

/// The level advice for the chapter the party is heading to: the one
/// after [reachedChapterProvider]'s.
final nextChapterLevelAdviceProvider = Provider<ChapterLevelAdvice?>((ref) {
  return ref.watch(
    _chapterLevelAdviceProvider(ref.watch(reachedChapterProvider) + 1),
  );
});

/// The condition of the chapter the party has reached (see
/// chapter_conditions.dart), if it has one.
final chapterConditionProvider = Provider<ChapterCondition?>((ref) {
  final chapter = ref.watch(reachedChapterProvider);
  final seed = ref.watch(
    playerSessionProvider.select(
      (s) => conditionSeedFor(
        runSeed: s.runSeed,
        characterName: s.characterName,
        raceId: s.raceId,
        professionId: s.professionId,
        cycle: s.newGamePlusCycle,
      ),
    ),
  );
  return chapterConditionFor(seed: seed, chapter: chapter);
});

/// Where the open chapter stands: its activities done, its goal, and
/// whether its main quest is open.
class _ChapterProgress {
  const _ChapterProgress({
    required this.loop,
    required this.done,
    required this.missingPlaceIds,
    this.questsDone = 0,
  });

  final ChapterLoop loop;
  final int done;

  /// Places the main quest still needs visited.
  final List<String> missingPlaceIds;

  /// The chapter's quests turned in (see [chapterQuestCount]).
  final int questsDone;

  int get goal => loop.activityGoal;

  int get questGoal => loop.questGoal;

  bool get mainQuestOpen =>
      done >= goal && questsDone >= questGoal && missingPlaceIds.isEmpty;
}

final chapterProgressProvider = Provider<_ChapterProgress?>((ref) {
  final loop = ref.watch(currentLoopProvider);
  final story = ref.watch(storyDataProvider).value;
  if (loop == null || story == null) return null;
  final flags = ref.watch(playerSessionProvider.select((s) => s.flags));
  final visited = ref.watch(storyPlayProvider.select((p) => p.visitedNodeIds));
  final completedZoneIds = ref.watch(
    playerSessionProvider.select((s) => s.completedZoneIds),
  );
  final zones = ref.watch(gameDbProvider(zonesSchema)).value ?? const {};
  final quests = ref.watch(gameDbProvider(questsSchema)).value ?? const {};
  final completedQuestIds = ref.watch(
    playerSessionProvider.select((s) => s.completedQuestIds),
  );
  return _ChapterProgress(
    loop: loop,
    done: chapterActivityCount(
      story: story,
      chapter: loop.chapter,
      flags: flags,
      completedZoneIds: completedZoneIds,
      zones: zones,
    ),
    missingPlaceIds: missingMainQuestPlaces(
      loop,
      story,
      flags,
      visitedNodeIds: visited,
    ),
    questsDone: chapterQuestCount(
      chapter: loop.chapter,
      quests: quests,
      completedQuestIds: completedQuestIds,
    ),
  );
});

/// The places the party can travel to now (see [knownPlaces]).
final knownPlacesProvider = Provider<List<StoryNode>>((ref) {
  final story = ref.watch(storyDataProvider).value;
  if (story == null) return const [];
  return knownPlaces(
    story,
    chapter: ref.watch(reachedChapterProvider),
    flags: ref.watch(playerSessionProvider.select((s) => s.flags)),
  );
});

/// The known places with a companion still to meet there (see
/// [placeCompanionLeads]): place id to the companions' ids. The camp says
/// so, so a party in a hurry does not walk past them.
final companionLeadsProvider = Provider<Map<String, List<String>>>((ref) {
  final story = ref.watch(storyDataProvider).value;
  if (story == null) return const {};
  final quests = ref.watch(gameDbProvider(questsSchema)).value ?? const {};
  // Only what the leads read: a purse, a potion or the clock changing
  // recomputes nothing (the camp watches this).
  final session = ref.watch(
    playerSessionProvider.select(
      (s) => (
        recruitedAllies: s.recruitedAllies,
        lostAllyIds: s.lostAllyIds,
        departedAllyIds: s.departedAllyIds,
        flags: s.flags,
        alignmentScore: s.alignmentScore,
        charisma: s.charisma,
        politics: s.politics,
      ),
    ),
  );
  final unavailable = [
    for (final ally in session.recruitedAllies) ally.companionId,
    ...session.lostAllyIds,
    ...session.departedAllyIds,
  ];
  // A choice behind a politics gate that fails (v1.196) leads nowhere yet.
  final gateWorld = CoastWorld(
    data: ref.watch(clanDataProvider),
    chapter: ref.watch(reachedChapterProvider),
  );
  final leads = <String, List<String>>{};
  for (final place in ref.watch(knownPlacesProvider)) {
    final allies = placeCompanionLeads(
      place,
      story,
      quests,
      flags: session.flags,
      alignmentScore: session.alignmentScore,
      charisma: session.charisma,
      unavailableAllyIds: unavailable,
      gateOpen: (c) =>
          choicePoliticsGate(
            c,
            politics: session.politics,
            flags: session.flags,
            world: gateWorld,
          ) ==
          ChoiceGate.open,
    );
    if (allies.isNotEmpty) leads[place.id] = allies;
  }
  return leads;
});
