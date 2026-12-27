import '../widgets/feature_unlock.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/chapter_grid_layout.dart';
import '../data/factions.dart' show ClanData;
import '../data/geography.dart' show Geography;
import '../data/people_codex.dart';
import '../data/port_helpers.dart';
import '../data/quest_objectives.dart';
import '../data/quest_tracking.dart';
import '../data/road_events.dart' show caravanShopId;
import '../data/settlements.dart';
import '../data/story_repository.dart';
import '../gamedata/db_schema.dart';
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../providers/app_mode_provider.dart';
import '../providers/clans_provider.dart' show clanDataProvider;
import '../providers/combat_active_provider.dart';
import '../providers/game_db_providers.dart';
import '../providers/geography_provider.dart';
import '../providers/permadeath_provider.dart';
import '../providers/player_session_provider.dart';
import '../providers/save_game_provider.dart';
import '../providers/story_providers.dart';
import '../providers/tab_badges_provider.dart';
import '../providers/tutorial_provider.dart';
import '../tutorial/guide_tour.dart';
import '../tutorial/tutorial_launcher.dart';
import '../tutorial/tutorial_topics.dart';
import '../utils/game_icons.dart';
import '../widgets/player_stats_bar.dart';
import '../widgets/quest_turn_in.dart';
import '../widgets/save_slots_sheet.dart';
import '../widgets/clan_widgets.dart';
import '../widgets/geography_widgets.dart' show LandsCodex;
import '../widgets/people_widgets.dart';
import 'achievements_screen.dart';
import 'ship_screen.dart';
import 'camp_screen.dart';
import 'character_screen.dart';
import 'fight_lab_screen.dart';
import 'fight_screen.dart';
import 'npc_detail_screen.dart';
import 'shop_detail_screen.dart';
import 'port_screen.dart';
import '../theme/palette.dart';
import '../theme/stitched_ink.dart' show InkFonts;
import '../widgets/ink_loading.dart';
import '../theme/icon_sizes.dart';
import '../widgets/pixel_glyph.dart';
import '../widgets/story_panel.dart' show StoryPlate, storyInkOn;
import '../data/story_plates.dart' show questClanOf;

class PlayScreen extends ConsumerWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(playerSessionProvider);
    final playState = ref.watch(storyPlayProvider);
    final isEditMode = ref.watch(appModeProvider) == AppMode.edit;
    final hasSavedGame = ref
        .watch(savedGamesProvider)
        .any((slot) => slot != null);
    // Ironman: with permadeath on, a saved game can't be loaded.
    final ironman = ref.watch(permadeathEnabledProvider);
    final questsAsync = ref.watch(localizedDbProvider(questsSchema));
    final shopsAsync = ref.watch(localizedDbProvider(shopsSchema));
    final enemiesAsync = ref.watch(localizedDbProvider(enemiesSchema));
    final npcsAsync = ref.watch(localizedDbProvider(npcsSchema));
    final achievementsCount =
        ref.watch(localizedDbProvider(achievementsSchema)).value?.length ?? 0;

    // The town is a place in the story: its page opens only while the
    // story stands in it (the town's own node or one of its scenes).
    final story = ref.watch(storyDataProvider).value;
    final townNode = story == null
        ? null
        : settlementNodeAt(playState.currentNodeId, story);
    final town = townNode?.settlement;
    final townPortId = town != null && !town.isCamp ? town.portId : null;
    final townHubUnlocked = townPortId != null;
    // The camp (and the boat with it) once it stands: landfall in chapter
    // 3 comes a scene before it is founded.
    final campUnlocked = session.flags.contains(campFoundedFlag);
    // In play this page is the Other tab: the character and the camp (with
    // the boat) have tabs of their own.
    final asOtherTab = !isEditMode;
    final boatUnlocked = campUnlocked;
    final ports =
        ref.watch(localizedDbProvider(portsSchema)).value ??
        const <String, dynamic>{};
    final mooredPortId = currentPortIdFor(ports, session.currentPortId);
    final mooredPortName = mooredPortId == null
        ? ''
        : portNameFor(
            ports[mooredPortId] as Map<String, dynamic>,
            ref.watch(appLanguageProvider) == AppLanguage.fr,
          );

    final unseenQuests = session.unlockedQuestIds
        .where((id) => !session.seenQuestIds.contains(id))
        .length;
    final unseenShops = session.unlockedShopIds
        .where((id) => !session.seenShopIds.contains(id))
        .length;
    final unseenEnemies = session.unlockedEnemyIds
        .where((id) => !session.seenEnemyIds.contains(id))
        .length;
    // The people known (v1.204, see people_codex.dart): by the scenes
    // stood in, the flags held and the shops found.
    final npcRecords = npcsAsync.value ?? const <String, dynamic>{};
    final peopleKnown = isEditMode
        ? npcRecords.keys.toList()
        : discoveredNpcIds(
            npcRecords,
            session,
            currentChapter: chapterOfNode(playState.currentNodeId),
            visitedNodeIds: {
              ...playState.visitedNodeIds,
              playState.currentNodeId,
            },
          );
    final unseenPeople = isEditMode
        ? 0
        : unseenNpcCount(peopleKnown, session.seenNpcIds);

    final list = ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (isEditMode)
          Card(
            child: ListTile(
              key: const Key('open_fight_lab'),
              leading: const Icon(Icons.science_outlined),
              title: Text(tr(ref, 'fight_lab_title')),
              subtitle: Text(tr(ref, 'fight_lab_card_desc')),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const FightLabScreen())),
            ),
          ),
        if (ref.read(playerSessionProvider.notifier).loadFailed)
          Card(
            color: Theme.of(context).colorScheme.errorContainer,
            child: ListTile(
              leading: const Icon(Icons.report_problem_outlined),
              title: Text(tr(ref, 'session_unreadable_notice')),
            ),
          ),
        const PlayerStatsBar(),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                tr(ref, 'player_session'),
                style: Theme.of(context).textTheme.titleMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TutorialTarget(
              id: 'other.saves',
              child: Wrap(
                spacing: 4,
                children: [
                  IconButton(
                    icon: const Icon(Icons.save_outlined),
                    tooltip: tr(ref, 'save_game_tooltip'),
                    onPressed: () => showSaveSlotsSheet(context, saving: true),
                  ),
                  IconButton(
                    icon: const Icon(Icons.folder_open_outlined),
                    tooltip: ironman
                        ? tr(ref, 'ironman_load_tooltip')
                        : tr(ref, 'load_game_tooltip'),
                    onPressed: !hasSavedGame || ironman
                        ? null
                        : () => showSaveSlotsSheet(context, saving: false),
                  ),
                  if (isEditMode)
                    TextButton.icon(
                      onPressed: () async {
                        await ref
                            .read(playerSessionProvider.notifier)
                            .resetSession(keepLegacy: false);
                        ref
                            .read(storyPlayProvider.notifier)
                            .restart(StoryRepository.startNodeId);
                      },
                      icon: const Icon(Icons.restart_alt),
                      label: Text(tr(ref, 'reset')),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        if (!asOtherTab)
          Card(
            child: ListTile(
              leading: const Icon(Icons.person),
              title: Text(tr(ref, 'character')),
              subtitle: Text(
                '${tr(ref, 'level_abbrev')} ${session.level} · ${session.inventoryItemIds.length} '
                '${tr(ref, 'item_count_label')} · ${session.pendingOffers.length} ${tr(ref, 'offer_count_label')} · '
                '${session.statPoints} ${tr(ref, 'stat_pt_label')}',
              ),
              // Spending stat points is entirely manual and nothing else
              // nudges toward it, so an unspent balance is easy to forget —
              // same badge treatment as the unseen-content sections below.
              // An offer to choose, or Titan's Blood to spend, too (the
              // Character tab's own badge, see tabBadgesProvider).
              trailing: ref.watch(tabBadgesProvider).character
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${session.statPoints + session.pendingOffers.length}',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onError,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const Icon(Icons.chevron_right),
                      ],
                    )
                  : const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const CharacterScreen()),
                );
              },
            ),
          ),
        // Places open as the story reaches them; until then they share one
        // quiet line instead of a locked card each.
        if (campUnlocked && !asOtherTab)
          Card(
            child: ListTile(
              leading: const Icon(Icons.local_fire_department_outlined),
              title: Text(tr(ref, 'camp_title')),
              subtitle: Text(
                '${session.recruitedAllies.length} ${tr(ref, 'roster_section').toLowerCase()} · '
                '${session.activeAllyIds.length} ${tr(ref, 'active_label').toLowerCase()}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const CampScreen())),
            ),
          ),
        if (boatUnlocked && !asOtherTab)
          Card(
            child: ListTile(
              leading: const Icon(Icons.sailing),
              title: Text(tr(ref, 'boat_title')),
              subtitle: Text(
                '${tr(ref, 'boat_at_port_prefix')}: $mooredPortName',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => const ShipScreen())),
            ),
          ),
        if (townHubUnlocked)
          Card(
            child: ListTile(
              leading: const Icon(Icons.cottage_outlined),
              title: Text(
                town!.nameFor(ref.watch(appLanguageProvider) == AppLanguage.fr),
              ),
              subtitle: Text(
                '${session.completedZoneIds.length} '
                '${tr(ref, 'zones_cleared_label').toLowerCase()}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PortScreen(portId: townPortId),
                ),
              ),
            ),
          ),
        _LockedPlacesLine(
          entries: [
            if (!campUnlocked && !asOtherTab)
              (tr(ref, 'camp_title'), tr(ref, 'camp_locked_subtitle')),
            if (!boatUnlocked && !asOtherTab)
              (tr(ref, 'boat_title'), tr(ref, 'boat_locked_subtitle')),
            if (!townHubUnlocked)
              (tr(ref, 'town_hub_title'), tr(ref, 'town_hub_locked_subtitle')),
          ],
        ),
        TutorialTarget(
          id: 'other.achievements',
          child: Card(
            child: ListTile(
              leading: const Icon(Icons.emoji_events_outlined),
              title: Text(tr(ref, 'achievements_title')),
              subtitle: Text(
                '${session.unlockedAchievementIds.length} / $achievementsCount '
                '${tr(ref, 'achievements_progress_label').toLowerCase()}',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const AchievementsScreen()),
                );
              },
            ),
          ),
        ),
        const Divider(height: 24),
        TutorialTarget(
          id: 'other.sections',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FeatureGate(
                feature: GameFeature.quests,
                locked: const FeatureLockedTile(feature: GameFeature.quests),
                child: _CollapsibleSection(
                  title: tr(ref, 'quests'),
                  badgeCount: unseenQuests,
                  readyCount: isEditMode
                      ? 0
                      : ref.watch(tabBadgesProvider).readyQuestCount,
                  readyLabel: tr(ref, 'quests_ready_label'),
                  mark: const UnlockDot(feature: GameFeature.quests),
                  onExpanded: () {
                    acknowledgeOnOpen(ref, GameFeature.quests);
                    ref
                        .read(playerSessionProvider.notifier)
                        .markAllSeenInCategory(quests: true);
                  },
                  child: questsAsync.when(
                    data: (records) => _QuestList(records: records),
                    loading: () => const InkLoading(),
                    error: (error, stack) =>
                        Text('${tr(ref, 'failed_to_load_quests')}: $error'),
                  ),
                ),
              ),
              const Divider(height: 24),
              _CollapsibleSection(
                title: tr(ref, 'shops'),
                badgeCount: unseenShops,
                onExpanded: () => ref
                    .read(playerSessionProvider.notifier)
                    .markAllSeenInCategory(shops: true),
                child: shopsAsync.when(
                  data: (records) => _ShopList(records: records),
                  loading: () => const InkLoading(),
                  error: (error, stack) =>
                      Text('${tr(ref, 'failed_to_load_shops')}: $error'),
                ),
              ),
              const Divider(height: 24),
              _CollapsibleSection(
                title: tr(ref, 'bestiary'),
                badgeCount: unseenEnemies,
                onExpanded: () => ref
                    .read(playerSessionProvider.notifier)
                    .markAllSeenInCategory(enemies: true),
                child: enemiesAsync.when(
                  data: (records) => _EnemyList(records: records),
                  loading: () => const InkLoading(),
                  error: (error, stack) =>
                      Text('${tr(ref, 'failed_to_load_enemies')}: $error'),
                ),
              ),
              const Divider(height: 24),
              _CollapsibleSection(
                title: tr(ref, 'people_section'),
                badgeCount: unseenPeople,
                onExpanded: () => ref
                    .read(playerSessionProvider.notifier)
                    .markAllSeenInCategory(npcs: true, npcIds: peopleKnown),
                child: npcsAsync.when(
                  data: (records) =>
                      _PeopleList(records: records, known: peopleKnown),
                  loading: () => const InkLoading(),
                  error: (error, stack) =>
                      Text('${tr(ref, 'failed_to_load_npcs')}: $error'),
                ),
              ),
              // The clans and others met so far (see factions.dart), with
              // the standing and the signs' favour.
              const Divider(height: 24),
              _CollapsibleSection(
                title: tr(ref, 'patrons_section'),
                child: const ClansCodex(),
              ),
              // The lands reached (v1.197, see geography.dart): their
              // biomes and the places found in them.
              const Divider(height: 24),
              _CollapsibleSection(
                title: tr(ref, 'geo_lands_section'),
                child: const LandsCodex(),
              ),
            ],
          ),
        ),
        if (asOtherTab) ...[
          const Divider(height: 24),
          TutorialTarget(
            id: 'other.tutorials',
            child: _CollapsibleSection(
              title: tr(ref, 'tutorials_section'),
              child: const _TutorialList(),
            ),
          ),
        ],
      ],
    );
    return asOtherTab
        ? TutorialTrigger(topic: TutorialTopic.other, child: list)
        : list;
  }
}

/// Every feature's tour, to play again: those not seen yet marked New.
class _TutorialList extends ConsumerWidget {
  const _TutorialList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(tutorialProvider);
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          tr(ref, 'tutorials_section_hint'),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        for (final topic in TutorialTopic.values)
          // The reader's tour belongs to Edit Mode (v1.201: the game has
          // no Story tab).
          if (topic != TutorialTopic.story ||
              ref.watch(appModeProvider) == AppMode.edit)
            ListTile(
              key: Key('tutorial_replay_${topic.name}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(topic.icon),
              title: Text(tr(ref, topic.titleKey)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    tr(
                      ref,
                      settings.hasSeen(topic)
                          ? 'tut_seen_label'
                          : 'tut_new_label',
                    ),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: settings.hasSeen(topic)
                          ? theme.colorScheme.onSurfaceVariant
                          : theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.play_arrow_rounded),
                ],
              ),
              onTap: () => playTutorial(context, ref, topic),
            ),
      ],
    );
  }
}

/// A titled section that can be collapsed to reduce scrolling once the
/// player has several quests/shops/enemies unlocked. Collapsed by default;
/// each section remembers its own open/closed state independently. An
/// optional [badgeCount] shows how many entries were newly unlocked and not
/// yet viewed, cleared via [onExpanded] the first time the section opens.
class _CollapsibleSection extends StatelessWidget {
  const _CollapsibleSection({
    required this.title,
    required this.child,
    this.badgeCount = 0,
    this.readyCount = 0,
    this.readyLabel = '',
    this.onExpanded,
    this.mark,
  });

  final String title;
  final Widget child;
  final int badgeCount;

  /// A small mark after the title (the dot of a feature just opened).
  final Widget? mark;

  /// Entries ready to act on (quests to turn in), shown whether or not
  /// the section has been opened before.
  final int readyCount;
  final String readyLabel;
  final VoidCallback? onExpanded;

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Row(
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            if (mark != null) ...[const SizedBox(width: 6), mark!],
            const Spacer(),
            if (readyCount > 0)
              Container(
                margin: const EdgeInsets.only(left: 8, right: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Palette.goodDeep,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.check,
                      size: IconSize.s16,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '$readyCount $readyLabel',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            if (badgeCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.error,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$badgeCount',
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onError,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        initiallyExpanded: false,
        onExpansionChanged: (expanded) {
          if (expanded) onExpanded?.call();
        },
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(top: 8, bottom: 8),
        children: [child],
      ),
    );
  }
}

class _QuestList extends ConsumerWidget {
  const _QuestList({required this.records});

  final Map<String, dynamic> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (records.isEmpty) {
      return Text(tr(ref, 'no_quests_defined'));
    }
    final session = ref.watch(playerSessionProvider);
    final isEditMode = ref.watch(appModeProvider) == AppMode.edit;
    // In play, only the quests the player has come across -- offered,
    // taken on or done -- the followed one first. Edit Mode lists all.
    final keys = isEditMode
        ? (records.keys.toList()..sort())
        : questDisplayOrder(
            records.keys.where((id) => questDiscovered(id, session)),
            records,
            session,
          );
    if (keys.isEmpty) {
      return Text(
        tr(ref, 'quests_none_found'),
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    final followedId = followedQuestIdOf(session);
    final clanData = ref.watch(clanDataProvider);

    return Column(
      children: keys.map((questId) {
        final quest = records[questId] as Map<String, dynamic>;
        final questName = quest['questName']?.toString() ?? questId;
        final category = quest['category']?.toString();
        final objectivesList =
            (quest['objectives'] as List?)?.cast<Map<String, dynamic>>() ??
            const [];
        final firstObjectiveType = objectivesList.isEmpty
            ? null
            : objectivesList.first['type']?.toString();
        final dialogue = quest['npcDialogueText']?.toString() ?? '';
        final isCompleted = session.completedQuestIds.contains(questId);
        final isActive = session.activeQuestIds.contains(questId);
        final isFollowed = isActive && questId == followedId;
        final isDiscovered = isEditMode || questDiscovered(questId, session);
        final requiredGold = (quest['requiredGold'] as num?)?.toInt() ?? 0;
        final requiredFlags =
            (quest['requiredFlags'] as List?)
                ?.map((e) => e.toString())
                .toList() ??
            const [];
        final meetsRequirements =
            isEditMode ||
            session.meetsRequirements(
              reqGold: requiredGold,
              reqFlags: requiredFlags,
            );
        final objectiveStatuses = objectiveStatusesFor(questId, quest, session);
        final objectivesMet =
            isEditMode || allObjectivesMet(questId, quest, session);

        String statusLabel;
        if (isCompleted) {
          statusLabel = tr(ref, 'status_completed');
        } else if (isActive) {
          statusLabel = objectivesMet
              ? tr(ref, 'quest_goal_ready')
              : tr(ref, 'status_active');
        } else if (!isDiscovered) {
          statusLabel = tr(ref, 'status_undiscovered');
        } else if (!meetsRequirements) {
          statusLabel = tr(ref, 'status_locked');
        } else {
          statusLabel = tr(ref, 'status_available');
        }

        Widget trailing;
        if (isCompleted) {
          trailing = const Icon(Icons.check_circle, color: Palette.good);
        } else if (!isDiscovered) {
          trailing = const PixelGlyph(PixelGlyphs.lock);
        } else if (isActive) {
          trailing = ElevatedButton(
            onPressed: !objectivesMet
                ? null
                : () => turnInQuest(context, ref, questId),
            child: Text(tr(ref, 'complete')),
          );
        } else {
          trailing = ElevatedButton(
            onPressed: !meetsRequirements
                ? null
                : () => acceptQuestWithNotice(context, ref, questId),
            child: Text(tr(ref, 'accept')),
          );
        }

        final theme = Theme.of(context);
        final clanFaction = clanData.factions[questClanOf(quest)];
        final plateColor = clanFaction == null
            ? (category == 'Main'
                  ? Palette.goldDark
                  : theme.colorScheme.outline)
            : Color(clanFaction.color);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: StoryPlate(
            key: ValueKey('quest_plate_$questId'),
            title: questName,
            color: plateColor,
            frame: isFollowed ? theme.colorScheme.primary : null,
            lead: Icon(
              questIcon(category, firstObjectiveType),
              size: IconSize.s16,
              color: storyInkOn(plateColor),
            ),
            trail: isActive && !isEditMode
                ? InkResponse(
                    onTap: isFollowed
                        ? null
                        : () => ref
                              .read(playerSessionProvider.notifier)
                              .trackQuest(questId),
                    child: Tooltip(
                      message: isFollowed
                          ? tr(ref, 'quests_section_following')
                          : tr(ref, 'quest_follow_button'),
                      child: Icon(
                        isFollowed ? Icons.push_pin : Icons.push_pin_outlined,
                        size: IconSize.s16,
                        color: storyInkOn(plateColor),
                      ),
                    ),
                  )
                : null,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (category != null && category.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.zero,
                    child: Text(
                      tr(ref, category == 'Main' ? 'quest_main' : 'quest_side'),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (dialogue.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    dialogue,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontFamily: InkFonts.prose,
                      height: 1.55,
                      letterSpacing: 0.1,
                    ),
                  ),
                ],
                // What is asked: shown before the quest is taken on too,
                // so the player knows the goal when choosing.
                if (!isCompleted && objectiveStatuses.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  ...objectiveStatuses.map(
                    (status) => Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            isActive && status.met
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: IconSize.s16,
                            color: isActive && status.met
                                ? Palette.good
                                : theme.colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              isActive && status.required > 1
                                  ? '${status.description} '
                                        '(${status.current}/${status.required})'
                                  : status.description,
                              style: theme.textTheme.bodySmall?.copyWith(
                                decoration: isActive && status.met
                                    ? TextDecoration.lineThrough
                                    : null,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        '${tr(ref, 'status_label')}: $statusLabel',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                    trailing,
                  ],
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}

class _ShopList extends ConsumerWidget {
  const _ShopList({required this.records});

  final Map<String, dynamic> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (records.isEmpty) {
      return Text(tr(ref, 'no_shops_defined'));
    }
    final session = ref.watch(playerSessionProvider);
    final isEditMode = ref.watch(appModeProvider) == AppMode.edit;
    final currentNodeId = ref.watch(storyPlayProvider).currentNodeId;
    // In play, only the shops the player has found.
    final keys = [
      for (final id in records.keys)
        if (isEditMode || session.unlockedShopIds.contains(id)) id,
    ]..sort();
    if (keys.isEmpty) {
      return Text(
        tr(ref, 'shops_none_found'),
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }

    return Column(
      children: keys.map((shopId) {
        final shop = records[shopId] as Map<String, dynamic>;
        final shopName = shop['shopName']?.toString() ?? shopId;
        final discovered = session.unlockedShopIds.contains(shopId);
        final foundAt = session.shopUnlockNodeIds[shopId];
        // The caravan is only ever met on the road, whatever an older save
        // recorded for it.
        final onRoad = foundAt == roadShopNodeId || shopId == caravanShopId;
        final onTriggerNode = foundAt == currentNodeId && !onRoad;
        final accessible = isEditMode || (discovered && onTriggerNode);
        return Card(
          child: ListTile(
            leading: Icon(accessible ? shopIcon : Icons.lock_outline),
            title: Text(shopName),
            subtitle: Text(
              accessible
                  ? shop['shopDescription']?.toString() ?? ''
                  : !discovered
                  ? tr(ref, 'shop_undiscovered')
                  : onRoad
                  ? tr(ref, 'shop_met_on_road')
                  // A camp house's shop was found by building it.
                  : foundAt == null
                  ? tr(ref, 'shop_at_camp')
                  : tr(ref, 'shop_back_where_found'),
            ),
            trailing: accessible ? const Icon(Icons.chevron_right) : null,
            onTap: !accessible
                ? null
                : () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            ShopDetailScreen(shopId: shopId, shop: shop),
                      ),
                    );
                  },
          ),
        );
      }).toList(),
    );
  }
}

class _EnemyList extends ConsumerWidget {
  const _EnemyList({required this.records});

  final Map<String, dynamic> records;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (records.isEmpty) {
      return Text(tr(ref, 'no_enemies_defined'));
    }
    final session = ref.watch(playerSessionProvider);
    final isEditMode = ref.watch(appModeProvider) == AppMode.edit;
    // In play, only the creatures the party has met and beaten; the rest
    // stay a count, not a list of names.
    final keys = [
      for (final id in records.keys)
        if (isEditMode || enemyDiscovered(id, session)) id,
    ]..sort();
    final unmet = records.length - keys.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (keys.isEmpty)
          Text(
            tr(ref, 'bestiary_none_met'),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ..._enemyCards(context, ref, keys, session, isEditMode),
        if (!isEditMode && unmet > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              tr(ref, 'bestiary_unmet_count').replaceAll('{n}', '$unmet'),
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }

  List<Widget> _enemyCards(
    BuildContext context,
    WidgetRef ref,
    List<String> keys,
    PlayerSession session,
    bool isEditMode,
  ) {
    return [
      ...keys.map((enemyId) {
        final enemy = records[enemyId] as Map<String, dynamic>;
        final enemyName = enemy['enemyName']?.toString() ?? enemyId;
        final maxHealth = (enemy['maxHealth'] as num?)?.toInt() ?? 0;
        final damage = (enemy['damage'] as num?)?.toInt() ?? 0;
        final accessible = isEditMode || enemyDiscovered(enemyId, session);
        return Card(
          child: ListTile(
            leading: Icon(accessible ? enemyIcon : Icons.lock_outline),
            title: Text(enemyName),
            subtitle: Text(
              accessible
                  ? '${tr(ref, 'hp_label')} $maxHealth · ${tr(ref, 'damage_label')} $damage'
                  : tr(ref, 'not_yet_encountered'),
            ),
            trailing: !accessible
                ? null
                : ElevatedButton.icon(
                    onPressed: () async {
                      ref.read(combatActiveProvider.notifier).state = true;
                      await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              FightScreen(enemyId: enemyId, enemy: enemy),
                        ),
                      );
                      ref.read(combatActiveProvider.notifier).state = false;
                    },
                    icon: const Icon(Icons.sports_martial_arts),
                    label: Text(tr(ref, 'fight')),
                  ),
          ),
        );
      }),
    ];
  }
}

/// The People codex (v1.204, see people_codex.dart): the people known,
/// grouped by chapter -- an icon for their kind, their role and place,
/// their faction as a tag -- then how many are still to meet.
class _PeopleList extends ConsumerWidget {
  const _PeopleList({required this.records, required this.known});

  final Map<String, dynamic> records;

  /// The ids on show (every record in Edit Mode).
  final List<String> known;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (records.isEmpty) {
      return Text(tr(ref, 'no_npcs_defined'));
    }
    final session = ref.watch(playerSessionProvider);
    final isEditMode = ref.watch(appModeProvider) == AppMode.edit;
    final language = ref.watch(appLanguageProvider);
    final french = language == AppLanguage.fr;
    final geography = ref.watch(geographyProvider);
    final clanData = ref.watch(clanDataProvider);
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final groups = npcsByChapter(known, records);
    final unmet = records.length - known.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (known.isEmpty)
          Text(tr(ref, 'npcs_none_met'), style: theme.textTheme.bodyMedium),
        for (final group in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
            child: Text(
              '${tr(ref, 'chapter_label')} ${group.key}',
              key: Key('people_chapter_${group.key}'),
              style: theme.textTheme.labelLarge?.copyWith(color: muted),
            ),
          ),
          for (final npcId in group.value)
            _personTile(
              context,
              ref,
              npcId,
              records[npcId] as Map<String, dynamic>,
              session: session,
              language: language,
              french: french,
              geography: geography,
              clanData: clanData,
            ),
        ],
        if (!isEditMode && unmet > 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              tr(ref, 'people_unmet_count').replaceAll('{n}', '$unmet'),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
      ],
    );
  }

  Widget _personTile(
    BuildContext context,
    WidgetRef ref,
    String npcId,
    Map<String, dynamic> npc, {
    required PlayerSession session,
    required AppLanguage language,
    required bool french,
    required Geography geography,
    required ClanData clanData,
  }) {
    final theme = Theme.of(context);
    final npcName = npc['npcName']?.toString() ?? npcId;
    final talkedTo = session.talkedToNpcIds.contains(npcId);
    final fresh = !session.seenNpcIds.contains(npcId);
    final role = npcText(npc, 'role', french);
    final place = npcPlaceName(
      geography,
      npc['placeId']?.toString() ?? '',
      language,
    );
    final line = [
      if (role.isNotEmpty) role,
      if (place.isNotEmpty) place,
    ].join(' · ');
    final subtitle = line.isNotEmpty
        ? line
        : npcText(npc, 'description', french);
    return Card(
      child: ListTile(
        key: Key('person_$npcId'),
        leading: Icon(
          npcKindIcon(npc['kind']?.toString()),
          color: talkedTo ? theme.colorScheme.primary : null,
        ),
        title: Row(
          children: [
            Expanded(child: Text(npcName)),
            NpcFactionTag(
              data: clanData,
              factionId: npc['faction']?.toString() ?? '',
              language: language,
            ),
          ],
        ),
        subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Newly met: a red dot until the section has been opened.
            if (fresh)
              Icon(
                Icons.circle,
                key: Key('person_new_$npcId'),
                size: IconSize.inline,
                color: theme.colorScheme.error,
              ),
            const Icon(Icons.chevron_right),
          ],
        ),
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (_) => NpcDetailScreen(npcId: npcId, npc: npc),
            ),
          );
        },
      ),
    );
  }
}

/// The places not open yet (camp, boat, town), on one dimmed line grouped
/// by what opens them: "Camp, The Rusty Eel: Reach Chapter 3 to unlock".
/// Nothing when every place is open.
class _LockedPlacesLine extends StatelessWidget {
  const _LockedPlacesLine({required this.entries});

  /// Each place's name and what opens it.
  final List<(String, String)> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final byReason = <String, List<String>>{};
    for (final (name, reason) in entries) {
      byReason.putIfAbsent(reason, () => []).add(name);
    }
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PixelGlyph(PixelGlyphs.lock, size: IconSize.s16, color: muted),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              [
                for (final entry in byReason.entries)
                  '${entry.value.join(', ')}: ${entry.key}',
              ].join('\n'),
              style: theme.textTheme.bodySmall?.copyWith(color: muted),
            ),
          ),
        ],
      ),
    );
  }
}
