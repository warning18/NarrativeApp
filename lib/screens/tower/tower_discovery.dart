// Discovering the Tower as the climb goes on (the user's answer, "build as
// shown"): a feature is not hidden behind a tip, it arrives when the climb
// reaches it (the first reward opens the Stats tab, the first loot Gear and
// Dice, the first coin the purse, the first fight's weather its numbers), with
// one glow and one line, once. What a player has met is kept for good
// (`tower_discovery_v1`): the second climb starts with everything open. A
// player who already has Tower data when this arrives finds everything open
// and is told nothing. "Show everything" (Settings) opens all of it.
//
// Looks only: what the player can do is the Tower's (Core's locks, such as the
// oaths after the first boss or the Marks shop after the first death, come
// through their own query and use [towerShows] the same way).
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/tower/tower_discovery.dart' as core;
import '../../data/tower/tower_progress.dart' show TowerProgress;
import '../../data/tower/tower_run.dart' show TowerRun;
import '../../data/tower/tower_save.dart'
    show towerMarksPrefsKey, towerRunPrefsKey;

/// Whether the discovery is on. The tests turn it off (everything shown, as
/// before); test/ux_tower_discovery_test.dart plays it.
bool towerDiscoveryOn = true;

/// Whether Core's lock on [feature] is open for [progress] (and [run], the
/// climb under way, for the oaths): everything with the screens' discovery
/// off (the tests).
bool towerLockOpen(
  core.TowerFeature feature,
  TowerProgress progress, {
  TowerRun? run,
}) =>
    !towerDiscoveryOn || core.towerFeatureUnlocked(feature, progress, run: run);

/// The features that arrive, in the order the climb reaches them.
const List<String> towerDiscoveryIds = [
  'stats',
  'gear',
  'dice',
  'gold',
  'marks',
  'weather',
  // Gates of the fight's panels, with no line of their own.
  'kept',
  'odds',
];

/// The firsts Vica says that came with her (2.10.415/416): a player who had
/// already met all of [towerDiscoveryIds] knows them too, and is not told.
const List<String> towerDiscoveryLaterIds = [
  'spells',
  'cards',
  'oaths',
  'descent',
  'heat',
  // A first climb (2.10.445): the flag on floor 1.
  'flag',
];

const String _prefsKey = 'tower_discovery_v1';
const String _showAllKey = 'tower_show_all';

@immutable
class TowerDiscoveryState {
  const TowerDiscoveryState({
    this.loaded = false,
    this.unlocked = const {},
    this.pending = const [],
    this.showAll = false,
  });

  /// Whether the saved state has been read.
  final bool loaded;

  /// What the player has met, for good.
  final Set<String> unlocked;

  /// What arrived in this session and has not been read yet (one line each).
  final List<String> pending;

  /// The Settings switch: everything open.
  final bool showAll;

  TowerDiscoveryState copyWith({
    bool? loaded,
    Set<String>? unlocked,
    List<String>? pending,
    bool? showAll,
  }) =>
      TowerDiscoveryState(
        loaded: loaded ?? this.loaded,
        unlocked: unlocked ?? this.unlocked,
        pending: pending ?? this.pending,
        showAll: showAll ?? this.showAll,
      );

  /// Whether [id] is on the screen.
  bool shows(String id) =>
      !towerDiscoveryOn || showAll || unlocked.contains(id);
}

class TowerDiscovery extends StateNotifier<TowerDiscoveryState> {
  TowerDiscovery() : super(const TowerDiscoveryState()) {
    unawaited(_load());
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final raw = prefs.getString(_prefsKey);
    final showAll = prefs.getBool(_showAllKey) ?? false;
    if (raw != null) {
      final json = (jsonDecode(raw) as Map).cast<String, dynamic>();
      final unlocked = {
        for (final s in (json['unlocked'] as List? ?? const [])) '$s',
      };
      if (unlocked.containsAll(towerDiscoveryIds)) {
        unlocked.addAll(towerDiscoveryLaterIds);
      }
      state = state.copyWith(
        loaded: true,
        showAll: showAll,
        unlocked: unlocked,
      );
      return;
    }
    // Never seen: a player with Tower data already knows the Tower.
    final knows = prefs.containsKey(towerRunPrefsKey) ||
        prefs.containsKey(towerMarksPrefsKey);
    state = state.copyWith(
      loaded: true,
      showAll: showAll,
      unlocked:
          knows ? {...towerDiscoveryIds, ...towerDiscoveryLaterIds} : const {},
    );
    await _save();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _prefsKey,
      jsonEncode({'unlocked': state.unlocked.toList()}),
    );
  }

  /// The climb reached [id]: it opens for good, and its line is told once.
  void reach(String id, {bool tell = true}) {
    if (state.unlocked.contains(id)) return;
    state = state.copyWith(
      unlocked: {...state.unlocked, id},
      pending: tell ? [...state.pending, id] : state.pending,
    );
    unawaited(_save());
  }

  /// The player read the line of [id].
  void told(String id) {
    if (!state.pending.contains(id)) return;
    state = state.copyWith(
      pending: [
        for (final p in state.pending)
          if (p != id) p,
      ],
    );
  }

  /// Vica says every line again, once each, the next time what it presents
  /// is on the screen (Settings: a long save that met everything before her).
  /// What the player has met stays open.
  Future<void> replayLines() async {
    state = state.copyWith(
      pending: [
        for (final id in [...towerDiscoveryIds, ...towerDiscoveryLaterIds])
          if (state.unlocked.contains(id)) id,
      ],
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('tower_inventory_hint_seen');
  }

  /// Every lesson of the Tower again (Settings' "Show all tutorials again"):
  /// Vica's lines, and [firsts], the one-time hints that go once their first
  /// is done, forgotten. What the climb opened stays open.
  Future<void> replayLessons(Set<String> firsts) async {
    state = state.copyWith(unlocked: state.unlocked.difference(firsts));
    await _save();
    await replayLines();
  }

  Future<void> setShowAll(bool value) async {
    state = state.copyWith(showAll: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_showAllKey, value);
  }
}

final towerDiscoveryProvider =
    StateNotifierProvider<TowerDiscovery, TowerDiscoveryState>(
  (ref) => TowerDiscovery(),
);

/// Whether [id] is on the screen (watching, so the screen redraws when it
/// arrives).
bool towerShows(WidgetRef ref, String id) =>
    ref.watch(towerDiscoveryProvider.select((s) => s.shows(id)));

/// Sits on a floor and tells the discovery what the climb has reached:
/// the first reward chosen (floor 2) opens the Stats tab and the weather's
/// numbers, the first coin the purse.
class TowerDiscoveryWatch extends ConsumerStatefulWidget {
  const TowerDiscoveryWatch({
    super.key,
    required this.floor,
    required this.coins,
  });

  final int floor;
  final int coins;

  @override
  ConsumerState<TowerDiscoveryWatch> createState() => _WatchState();
}

class _WatchState extends ConsumerState<TowerDiscoveryWatch> {
  @override
  Widget build(BuildContext context) {
    final loaded = ref.watch(towerDiscoveryProvider.select((s) => s.loaded));
    if (loaded && towerDiscoveryOn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final d = ref.read(towerDiscoveryProvider.notifier);
        if (widget.floor >= 2) {
          d.reach('stats');
          d.reach('weather');
        }
        // The first landing: Vica shows the flag (2.10.445).
        if (widget.floor <= 1) d.reach('flag');
        if (widget.floor >= 3) {
          // The third fight opens the odds' gate (the weather row and the
          // unread blow); no line says it.
          d.reach('odds', tell: false);
        }
        if (widget.coins > 0) d.reach('gold');
      });
    }
    return const SizedBox.shrink();
  }
}
