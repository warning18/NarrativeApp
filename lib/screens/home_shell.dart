import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/camp_state.dart';
import '../data/chapter_grid_layout.dart';
import '../data/port_helpers.dart';
import '../data/world_map.dart' show mapChapters;
import '../l10n/app_locale.dart';
import '../l10n/app_strings.dart';
import '../gamedata/db_schema.dart';
import '../providers/app_mode_provider.dart';
import '../providers/camp_presence_provider.dart';
import '../providers/chapter_loop_provider.dart' show chapterLoopsProvider;
import '../providers/clans_provider.dart';
import '../providers/combat_active_provider.dart';
import '../providers/game_db_providers.dart';
import '../providers/home_tab_provider.dart';
import '../providers/expedition_active_provider.dart';
import '../providers/player_session_provider.dart';
import '../providers/politics_provider.dart';
import '../providers/story_providers.dart';
import '../providers/story_recruits_provider.dart';
import '../providers/tab_badges_provider.dart';
import '../tutorial/guide_tour.dart';
import '../widgets/camp_travel.dart';
import '../widgets/feature_unlock.dart';
import '../widgets/moments.dart';
import '../widgets/throne_widgets.dart' show showHostSheet;
import 'camp_screen.dart';
import 'character_screen.dart';
import 'clans_politics_screen.dart';
import 'game_data_home_screen.dart';
import 'journey_screen.dart';
import 'offer_autopilot.dart';
import 'play_screen.dart';
import 'quest_autopilot.dart';
import 'settings_screen.dart';
import 'ship_screen.dart';
import 'story_graph_screen.dart';
import 'story_player_screen.dart';
import 'full_map_screen.dart';
import 'world_map_screen.dart';
import '../theme/icon_sizes.dart';
import '../widgets/pixel_glyph.dart';

/// The game under the main menu. In play: Story, Journey (the story on a
/// map, its ways on as steps to pick), Character, Camp and Other (quests,
/// shops, bestiary, people, saves); while the party is at
/// the camp (its scene, or gone back to it from a town), the camp takes
/// the Story tab's place until the party leaves; away from it the Camp tab
/// is the way back, and the ship while the Eel is out. In Edit Mode: Story,
/// Play, Generate and Data. The header opens a map in both: the story's
/// scenes in Edit Mode, the world the story has reached in play.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  static const List<Widget> _editScreens = [
    StoryPlayerScreen(),
    PlayScreen(),
    // Slot 2 was the AI generator (removed): kept empty so the other
    // tabs' indexes (Data 3, Journey 4) hold.
    SizedBox.shrink(),
    GameDataHomeScreen(),
    // The Journey's map of the edited scene (v1.209), with no fog.
    JourneyScreen(),
  ];

  static const List<Widget> _inGameScreens = [
    StoryPlayerScreen(),
    CharacterScreen(embedded: true),
    _CampTab(),
    PlayScreen(),
    JourneyScreen(),
  ];

  /// The story tab last open in play (Story or Journey): leaving the camp
  /// goes back to it.
  int _storyTab = 0;

  /// "Your Host" after the story mustered it (see
  /// hostMusteredNoticeProvider), once.
  void _showMusteredHost() {
    ref.read(hostMusteredNoticeProvider.notifier).state = false;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) showHostSheet(context);
    });
  }

  /// The quests that settle themselves (see quest_autopilot.dart), out of
  /// any fight or expedition (their end changes the party's state again,
  /// and the quests settle then). The dialogs open over whatever screen of
  /// the story is on top.
  void _settleQuests() {
    if (!mounted ||
        ref.read(combatActiveProvider) ||
        ref.read(expeditionActiveProvider)) {
      return;
    }
    settleQuests(context, ref);
  }

  @override
  Widget build(BuildContext context) {
    // Reset to the Story tab whenever the mode changes, so a stale index
    // from the other mode's tab list never points at the wrong page.
    ref.listen<AppMode>(appModeProvider, (previous, next) {
      ref.read(homeTabIndexProvider.notifier).state = storyTabIndex(next);
    });
    // Main quests are taken on, and quests whose objectives are met
    // complete, on their own (Wave 6, see quest_autopilot.dart): whenever
    // the party's state changes in play, out of any fight.
    ref.listen(playerSessionProvider, (previous, next) {
      if (previous == null || ref.read(combatActiveProvider)) return;
      WidgetsBinding.instance.addPostFrameCallback((_) => _settleQuests());
    });
    ref.listen<bool>(combatActiveProvider, (previous, next) {
      // A goal reached in the fight completes once it is over.
      if ((previous ?? false) && !next) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _settleQuests());
      }
      if ((previous ?? false) &&
          !next &&
          ref.read(hostMusteredNoticeProvider)) {
        _showMusteredHost();
      }
    });
    // The story mustered the Host (v1.196): "Your Host", once, out of any
    // fight.
    ref.listen<bool>(hostMusteredNoticeProvider, (previous, next) {
      if (next && !ref.read(combatActiveProvider)) _showMusteredHost();
    });
    // Vica joins when the story reaches her scene (story_recruits_provider).
    ref.watch(storyRecruitsProvider);
    // The story coming to the camp brings the party home, the Rusty Eel
    // with it; the camp then opens in the Story tab's place, and the story
    // comes back when the party leaves.
    ref.listen<StoryPlayState>(storyPlayProvider, (previous, next) {
      if (previous == null || ref.read(appModeProvider) == AppMode.edit) {
        return;
      }
      if (previous.currentNodeId == next.currentNodeId ||
          next.history.isEmpty ||
          next.history.last != previous.currentNodeId) {
        return;
      }
      final story = ref.read(storyDataProvider).value;
      bool isCamp(String id) => story?.nodeFor(id)?.settlement?.isCamp ?? false;
      if (!isCamp(next.currentNodeId) || isCamp(previous.currentNodeId)) {
        return;
      }
      final ports = ref.read(gameDbProvider(portsSchema)).value;
      final home = ports == null ? null : homePortId(ports);
      if (home != null) {
        ref.read(playerSessionProvider.notifier).arriveAtPort(home);
      }
    });
    // The coast moves with the days (v1.195): each new day of the story
    // fires the politics events it brings (see politics_events.dart); their
    // news waits at the camp and in the journal.
    ref.listen<int>(playerSessionProvider.select((s) => s.day), (
      previous,
      next,
    ) {
      if (previous == null || next <= previous) return;
      if (!ref.read(playerSessionProvider.notifier).isLoaded ||
          !ref.read(storyDataProvider).hasValue) {
        return;
      }
      runCoastEvents(ref);
    });
    // A scene entered however the story got there (a walk from the camp, a
    // jump) moves the coast once, by its politics on entry.
    ref.listen<String>(storyPlayProvider.select((s) => s.currentNodeId), (
      previous,
      next,
    ) {
      if (previous == null || previous == next) return;
      if (!ref.read(playerSessionProvider.notifier).isLoaded) return;
      applyEnterPolitics(ref, next);
    });
    ref.listen<bool>(partyAtCampProvider, (previous, next) {
      if (previous == null ||
          previous == next ||
          ref.read(appModeProvider) == AppMode.edit) {
        return;
      }
      ref.read(homeTabIndexProvider.notifier).state = next
          ? _campTab
          : _storyTab;
    });

    final isEditMode = ref.watch(appModeProvider) == AppMode.edit;
    final screens = isEditMode ? _editScreens : _inGameScreens;
    final presence = ref.watch(campPresenceProvider);
    // The camp's tab is the ship only while the Eel is out on an
    // expedition from the camp.
    final atCampTab = presence != CampPresence.sailedOut;
    final titles = isEditMode
        ? [
            tr(ref, 'title_story'),
            tr(ref, 'title_play'),
            '',
            tr(ref, 'title_data'),
            tr(ref, 'nav_journey'),
          ]
        : [
            tr(ref, 'title_story'),
            tr(ref, 'character'),
            tr(ref, atCampTab ? 'camp_title' : 'boat_title'),
            tr(ref, 'title_other'),
            tr(ref, 'nav_journey'),
          ];
    final language = ref.watch(appLanguageProvider);
    // While the story stands at the camp its tabs are closed: the tabs are
    // Camp, Character and Other, and the Story tab's index means the camp.
    final storyHidden = !isEditMode && ref.watch(partyAtCampProvider);
    // In play the story is followed on the Journey (v1.201: no Story
    // tab); the reader stays index 0 for Edit Mode and the ending.
    final visibleTabs = isEditMode
        ? const [0, journeyTabIndex, 1, 3]
        : storyHidden
        ? const [_campTab, 1, 3]
        : const [journeyTabIndex, 1, 2, 3];
    var index = ref.watch(homeTabIndexProvider).clamp(0, screens.length - 1);
    if (!visibleTabs.contains(index)) {
      index = isEditMode
          ? 0
          : storyHidden
          ? _campTab
          : journeyTabIndex;
      // Written back, so what reads the index (a scene's clock, the
      // tours) sees the tab that is shown.
      final shown = index;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final notifier = ref.read(homeTabIndexProvider.notifier);
        if (!visibleTabs.contains(notifier.state)) notifier.state = shown;
      });
    }
    if (!isEditMode && index == journeyTabIndex) _storyTab = index;
    final canLeave = Navigator.of(context).canPop();
    final badges = ref.watch(tabBadgesProvider);

    // A dot on a tab when something there waits on the player; the
    // tooltip (and screen readers) say what.
    NavigationDestination dotted(
      IconData icon,
      String label, {
      required bool show,
      required String reason,
    }) => NavigationDestination(
      icon: Badge(isLabelVisible: show, child: Icon(icon)),
      label: label,
      tooltip: show ? '$label · $reason' : label,
    );

    final List<NavigationDestination> destinations = isEditMode
        ? [
            NavigationDestination(
              icon: const Icon(Icons.menu_book),
              label: tr(ref, 'nav_story'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.alt_route),
              label: tr(ref, 'nav_journey'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.videogame_asset),
              label: tr(ref, 'nav_play'),
            ),
            NavigationDestination(
              icon: const Icon(Icons.storage),
              label: tr(ref, 'nav_data'),
            ),
          ]
        : [
            for (final tab in visibleTabs)
              switch (tab) {
                0 => NavigationDestination(
                  icon: const Icon(Icons.menu_book),
                  label: tr(ref, 'nav_story'),
                ),
                journeyTabIndex => NavigationDestination(
                  icon: const Icon(Icons.alt_route),
                  label: tr(ref, 'nav_journey'),
                ),
                1 => dotted(
                  Icons.person_outline,
                  tr(ref, 'nav_character'),
                  show: badges.character,
                  reason: tr(ref, 'badge_points_waiting'),
                ),
                2 =>
                  atCampTab
                      ? dotted(
                          Icons.local_fire_department_outlined,
                          tr(ref, 'nav_camp'),
                          show: badges.camp,
                          reason: tr(
                            ref,
                            badges.campMerge
                                ? 'badge_merge_ready'
                                : 'badge_house_affordable',
                          ),
                        )
                      : NavigationDestination(
                          icon: const Icon(Icons.sailing_outlined),
                          label: tr(ref, 'nav_ship'),
                        ),
                _ => dotted(
                  Icons.more_horiz,
                  tr(ref, 'nav_other'),
                  show: badges.other,
                  reason: tr(ref, 'badge_quest_ready'),
                ),
              },
          ];

    // A tablet (or a desktop window) puts the tabs in a rail down the left
    // edge and gives the page the rest, instead of a bar under it.
    final window = MediaQuery.sizeOf(context);
    final wide =
        window.width >= _wideShellWidth && window.height >= _wideShellHeight;
    // The clans' offers open on their own while one waits (never later).
    final pages = OfferAutopilot(
      child: Stack(
        fit: StackFit.expand,
        children: [
          IndexedStack(index: index, children: screens),
          // The screen's edges throb red while the hero's health is low.
          if (ref.watch(
            playerSessionProvider.select(
              (s) =>
                  s.characterName.isNotEmpty &&
                  s.maxHealth > 0 &&
                  s.currentHealth * 10 <= s.maxHealth * 3,
            ),
          ))
            const LowHealthEdge(),
        ],
      ),
    );
    final rail = TutorialTarget(
      id: 'home.nav',
      child: NavigationRail(
        key: const Key('home_nav_rail'),
        selectedIndex: visibleTabs.indexOf(index),
        onDestinationSelected: (i) =>
            ref.read(homeTabIndexProvider.notifier).state = visibleTabs[i],
        labelType: NavigationRailLabelType.all,
        destinations: [
          for (final d in destinations)
            NavigationRailDestination(
              icon: d.icon,
              selectedIcon: d.selectedIcon,
              label: Text(d.label),
            ),
        ],
      ),
    );

    // At 320 px the five bar buttons left the title one or two letters
    // ("Pe..."): narrower buttons give it room (#892); at 360 "Character"
    // was still cut to "Chara...", so up to 400.
    final barButton = MediaQuery.sizeOf(context).width < 400
        ? IconButton.styleFrom(
            minimumSize: const Size(36, 40),
            padding: EdgeInsets.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          )
        : null;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leadingWidth: barButton == null ? null : 40,
        titleSpacing: barButton == null ? null : 4,
        leading: canLeave
            ? IconButton(
                style: barButton,
                icon: const Icon(Icons.home_outlined),
                tooltip: tr(ref, 'menu_back_to_menu'),
                onPressed: () =>
                    Navigator.of(context).popUntil((route) => route.isFirst),
              )
            : null,
        title: !isEditMode && (index == 0 || index == journeyTabIndex)
            ? TutorialTarget(
                id: 'home.chapter',
                child: _ChapterTitle(fallback: titles[0]),
              )
            : Text(titles[index]),
        actions: [
          // Edit Mode maps the story's scenes and paths; play mode shows
          // the world the story has reached, once the game has started
          // (no map before the hero is made, v1.692) and while the
          // Journey's page leaves a way to it (v1.697).
          if (isEditMode ||
              !isFreshStoryStart(ref.watch(storyPlayProvider)) &&
                  !ref.watch(journeyMapClosedProvider))
            TutorialTarget(
              id: 'home.map',
              child: IconButton(
                style: barButton,
                key: const Key('home_full_map'),
                icon: Icon(
                  isEditMode ? Icons.account_tree_outlined : Icons.map_outlined,
                ),
                tooltip: tr(ref, isEditMode ? 'title_map' : 'world_map_title'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => isEditMode
                        ? const StoryMapPage()
                        : const FullMapScreen(),
                  ),
                ),
              ),
            ),
          // Edit Mode also has the world chart, whole: no fog, every place
          // and every chapter's road (v1.209).
          if (isEditMode)
            IconButton(
              style: barButton,
              key: const Key('home_world_map'),
              icon: const Icon(Icons.map_outlined),
              tooltip: tr(ref, 'world_map_title'),
              onPressed: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const WorldMapPage())),
            ),
          // Clans & Politics (v1.193): standing, relations, their history
          // and the intrigues. In the story (v1.196) the same place opens
          // its read-only view, a dot while the coast's news waits unread.
          FeatureGate(
            feature: GameFeature.politics,
            child: IconButton(
              style: barButton,
              key: const Key('home_clans_politics'),
              icon: Stack(
                clipBehavior: Clip.none,
                children: [
                  Badge(
                    isLabelVisible:
                        !isEditMode &&
                        ref.watch(
                          politicsProvider.select(
                            (p) => p.unreadNews.isNotEmpty,
                          ),
                        ),
                    child: const Icon(Icons.balance),
                  ),
                  const Positioned(
                    right: -9,
                    top: -9,
                    child: UnlockDot(feature: GameFeature.politics),
                  ),
                ],
              ),
              tooltip: tr(ref, isEditMode ? 'clans_title' : 'clans_title_play'),
              onPressed: () {
                acknowledgeOnOpen(ref, GameFeature.politics);
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => ClansPoliticsScreen(play: !isEditMode),
                  ),
                );
              },
            ),
          ),
          IconButton(
            style: barButton,
            icon: Text(language == AppLanguage.fr ? '🇫🇷' : '🇬🇧'),
            tooltip: tr(ref, 'language'),
            onPressed: () {
              ref
                  .read(appLanguageProvider.notifier)
                  .setLanguage(
                    language == AppLanguage.fr
                        ? AppLanguage.en
                        : AppLanguage.fr,
                  );
            },
          ),
          IconButton(
            style: barButton,
            icon: const Icon(Icons.settings),
            tooltip: tr(ref, 'settings'),
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const SettingsScreen()));
            },
          ),
        ],
      ),
      body: FeatureUnlockHost(
        child: wide
            ? Row(
                children: [
                  rail,
                  const VerticalDivider(width: 1),
                  Expanded(child: pages),
                ],
              )
            : pages,
      ),
      bottomNavigationBar: wide
          ? null
          : TutorialTarget(
              id: 'home.nav',
              child: NavigationBar(
                selectedIndex: visibleTabs.indexOf(index),
                onDestinationSelected: (i) =>
                    ref.read(homeTabIndexProvider.notifier).state =
                        visibleTabs[i],
                destinations: destinations,
              ),
            ),
    );
  }
}

/// From this room's width and height the tabs sit in a rail at the side (a
/// tablet in either direction, a desktop window); under either, the bar at
/// the bottom. The height keeps a phone on its side (844 x 390) on the bar:
/// a rail of five tabs needs about 470 px. The room is the page's own
/// (main.dart: the screen less the phone's bars and the 12 dp at the foot),
/// so a 480 px window without bars keeps its rail as before.
const double _wideShellWidth = 840;
const double _wideShellHeight = 468;

/// The Camp tab's index among the play-mode tabs.
const int _campTab = 2;

/// The Camp tab: the camp while the party is at it, the Rusty Eel while
/// it has sailed out from it, the way back to it when the story has taken
/// the party away, and before chapter 3 a word on what it will be.
class _CampTab extends ConsumerWidget {
  const _CampTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    switch (ref.watch(campPresenceProvider)) {
      case CampPresence.atCamp:
        return const CampScreen(embedded: true);
      case CampPresence.sailedOut:
        return const ShipScreen(embedded: true);
      case CampPresence.away:
        return const CampAwayView();
      case CampPresence.notYet:
        break;
    }
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PixelGlyph(
              PixelGlyphs.lock,
              size: IconSize.s48,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 12),
            Text(tr(ref, 'camp_title'), style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              tr(ref, 'camp_tab_locked_body'),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The Story tab's header in play: the chapter the story is in, its
/// number over its name, in the chapter's colour. The prologue shows
/// [fallback], and so does a chapter title with no name after its colon.
/// Large text sizes shrink it to fit the app bar rather than overflow.
class _ChapterTitle extends ConsumerWidget {
  const _ChapterTitle({required this.fallback});

  final String fallback;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final number = chapterOfNode(ref.watch(storyPlayProvider).currentNodeId);
    var chapter = mapChapters.where((c) => c.number == number).firstOrNull;
    String? label;
    String? name;
    if (chapter == null && number > 0) {
      // A chapter the map's list has no heading for yet (one added to
      // chapters.json, v1.196): its own label and title there, in the
      // colours of the latest chapter before it.
      final loop = ref
          .watch(chapterLoopsProvider)
          .where((l) => l.chapter == number)
          .firstOrNull;
      final before = mapChapters.where((c) => c.number < number);
      if (loop != null && loop.title.isNotEmpty && before.isNotEmpty) {
        chapter = before.last;
        label = loop.label.isEmpty ? '$number' : loop.label;
        name = loop.title;
      }
    }
    if (chapter == null) return Text(fallback);
    final title = chapter.title(ref.watch(appLanguageProvider));
    final split = title.indexOf(':');
    label ??= split < 0 ? title : title.substring(0, split).trim();
    name ??= split < 0 ? fallback : title.substring(split + 1).trim();
    final theme = Theme.of(context);
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              letterSpacing: 1.5,
              color: theme.brightness == Brightness.dark
                  ? chapter.dark
                  : chapter.light,
            ),
          ),
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.appBarTheme.titleTextStyle?.copyWith(fontSize: 19),
          ),
        ],
      ),
    );
  }
}
