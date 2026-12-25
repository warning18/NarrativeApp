// In-app feedback notes (the user's request of 2 December 2026): a small
// button over every screen opens a sheet where the player writes a comment
// about the screen they are on; the notes are kept (they survive closing the
// app) until cleared, and "Copy all" puts them on the clipboard as one block of
// plain Markdown with fixed labels that can be pasted into a conversation.
//
// Each note carries what is needed to reproduce what the player saw: the
// comment, the app version and build, the date and time, the screen, the
// language, the screen size and text scale, the theme; and on the Tower's
// screens the run's seed, floor, band, calling, people, Heat, rules number,
// switches, sky and season, health, coins and the step it is at.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../app_info.dart';
import '../data/tower/tower_doors.dart';
import '../data/tower/tower_events.dart' show towerEventOf;
import '../data/tower/tower_hero.dart' show towerHeroOf;
import '../data/tower/tower_pouch.dart' show towerPouchOn;
import '../data/tower/tower_rare_cards.dart'
    show towerFillerCutOn, towerFuseCardOn, towerRareCardsOn;
import '../data/tower/tower_run.dart';
import '../l10n/app_locale.dart';
import '../providers/combat_active_provider.dart';
import '../providers/combat_settings_provider.dart' show PersistedFlagNotifier;
import '../providers/home_tab_provider.dart';
import '../providers/fight_snapshot_provider.dart';
import '../providers/palette_provider.dart';
import '../screens/tower/ink/ink_seasons.dart'
    show seasonOfFloor, towerSeasonsLive;
import '../screens/tower/tower_backdrop.dart' show towerPlateBandOf;
import '../screens/tower/tower_providers.dart'
    show towerDataProvider, towerProvider;
import '../screens/tower/tower_sky.dart' show towerDriftOn, towerSkyOf;

/// Whether the feedback button shows (Settings: "Feedback notes"). On by
/// default for now.
final feedbackEnabledProvider =
    StateNotifierProvider<PersistedFlagNotifier, bool>((ref) =>
        PersistedFlagNotifier('feedback_notes_enabled', defaultValue: true));

/// One line of a note: a fixed label and its value.
typedef FeedbackLine = (String label, String value);

/// A note: the comment, where and when it was written, and what the app
/// was showing.
class FeedbackNote {
  const FeedbackNote({
    required this.comment,
    required this.screen,
    required this.time,
    required this.lines,
    this.tower = const [],
    this.fight = const [],
  });

  final String comment;

  /// The screen's name (the heading of the note).
  final String screen;
  final DateTime time;

  /// version, build, time, screen, language, size, theme, ...
  final List<FeedbackLine> lines;

  /// The Tower's run and step, when the screen is one of the Tower's.
  final List<FeedbackLine> tower;

  /// The fight on screen (Core's snapshot): round, foes, hero, mana, dice,
  /// anomaly, weather, ground, modifiers. Empty outside a fight.
  final List<FeedbackLine> fight;

  Map<String, dynamic> toJson() => {
        'comment': comment,
        'screen': screen,
        'time': time.toIso8601String(),
        'lines': [
          for (final l in lines) [l.$1, l.$2]
        ],
        'tower': [
          for (final l in tower) [l.$1, l.$2]
        ],
        if (fight.isNotEmpty)
          'fight': [
            for (final l in fight) [l.$1, l.$2]
          ],
      };

  static FeedbackNote? fromJson(Object? json) {
    if (json is! Map) return null;
    List<FeedbackLine> pairs(Object? v) => [
          for (final p in (v as List?) ?? const [])
            if (p is List && p.length >= 2) ('${p[0]}', '${p[1]}'),
        ];
    return FeedbackNote(
      comment: '${json['comment'] ?? ''}',
      screen: '${json['screen'] ?? ''}',
      time: DateTime.tryParse('${json['time']}') ?? DateTime.now(),
      lines: pairs(json['lines']),
      tower: pairs(json['tower']),
      fight: pairs(json['fight']),
    );
  }
}

String _two(int n) => n.toString().padLeft(2, '0');

String _stamp(DateTime t) =>
    '${t.year}-${_two(t.month)}-${_two(t.day)} ${_two(t.hour)}:${_two(t.minute)}:${_two(t.second)}';

/// The notes as one block of Markdown: "## Note 1 · Tower floor screen", the
/// comment as a quote, then fixed "- label: value" lines.
String feedbackMarkdown(List<FeedbackNote> notes) {
  final b = StringBuffer('# Feedback notes (${notes.length})\n');
  for (var i = 0; i < notes.length; i++) {
    final n = notes[i];
    b.writeln();
    b.writeln('## Note ${i + 1} · ${n.screen}');
    b.writeln();
    for (final line in n.comment.trim().split('\n')) {
      b.writeln('> $line');
    }
    b.writeln();
    for (final l in n.lines) {
      b.writeln('- ${l.$1}: ${l.$2}');
    }
    if (n.tower.isNotEmpty) {
      b.writeln();
      b.writeln('Tower:');
      for (final l in n.tower) {
        b.writeln('- ${l.$1}: ${l.$2}');
      }
    }
    if (n.fight.isNotEmpty) {
      b.writeln();
      b.writeln('Fight:');
      for (final l in n.fight) {
        b.writeln('- ${l.$1}: ${l.$2}');
      }
    }
  }
  return b.toString().trimRight();
}

/// The saved notes.
class FeedbackNotesNotifier extends StateNotifier<List<FeedbackNote>> {
  FeedbackNotesNotifier() : super(const []) {
    loaded = _load();
  }

  static const _key = 'feedback_notes_v1';

  late final Future<void> loaded;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    final saved = prefs.getString(_key);
    if (saved == null) return;
    try {
      final list = [
        for (final j in jsonDecode(saved) as List)
          if (FeedbackNote.fromJson(j) case final n?) n,
      ];
      // A note written before the saved ones arrived stays after them.
      state = [...list, ...state];
    } on FormatException {
      // A damaged save is dropped.
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _key, jsonEncode([for (final n in state) n.toJson()]));
  }

  Future<void> add(FeedbackNote note) async {
    state = [...state, note];
    await _save();
  }

  Future<void> clear() async {
    state = const [];
    await _save();
  }
}

final feedbackNotesProvider =
    StateNotifierProvider<FeedbackNotesNotifier, List<FeedbackNote>>(
        (ref) => FeedbackNotesNotifier());

// ---------------------------------------------------------------------------
// Which screen the player is on.

/// The routes on the navigator, to name the screen on top.
class FeedbackRouteObserver extends NavigatorObserver {
  final List<Route<dynamic>> stack = [];

  /// Bumped (after the frame) each time the routes change: what shows the
  /// button where the top screen asks for it listens to it.
  final ValueNotifier<int> version = ValueNotifier(0);

  void _changed() => WidgetsBinding.instance
      .addPostFrameCallback((_) => version.value = version.value + 1);

  /// The top page route (a screen, not a dialog or a sheet), or null.
  PageRoute<dynamic>? get topPage {
    for (final r in stack.reversed) {
      if (r is PageRoute) return r;
    }
    return null;
  }

  /// Something over the top screen: a dialog or a sheet.
  bool get overlayOpen => stack.isNotEmpty && stack.last is! PageRoute;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.add(route);
    _changed();
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.remove(route);
    _changed();
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.remove(route);
    _changed();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    final at = oldRoute == null ? -1 : stack.indexOf(oldRoute);
    if (at >= 0) stack.removeAt(at);
    if (newRoute != null) {
      stack.insert(at < 0 ? stack.length : at, newRoute);
    }
    _changed();
  }
}

final feedbackRoutesProvider =
    Provider<FeedbackRouteObserver>((ref) => FeedbackRouteObserver());

/// The routes whose header holds the button (the Tower's screens): each puts a
/// [FeedbackSlot] in its app bar. The button lies in the slot while one of them
/// is the top screen, and in the status bar's strip on every other screen.
class FeedbackSlots {
  /// Each route and how many slots it holds (a screen swapping its loading bar
  /// for its own has two for a frame).
  final Map<Route<dynamic>, int> _held = {};
  final ValueNotifier<int> version = ValueNotifier(0);

  Iterable<Route<dynamic>> get routes => _held.keys;

  bool has(Route<dynamic> route) => _held.containsKey(route);

  void _changed() => WidgetsBinding.instance
      .addPostFrameCallback((_) => version.value = version.value + 1);

  void add(Route<dynamic> route) {
    _held[route] = (_held[route] ?? 0) + 1;
    _changed();
  }

  void remove(Route<dynamic> route) {
    final n = (_held[route] ?? 0) - 1;
    if (n <= 0) {
      _held.remove(route);
    } else {
      _held[route] = n;
    }
    _changed();
  }
}

final feedbackSlotsProvider = Provider<FeedbackSlots>((ref) => FeedbackSlots());

/// The widgets of the framework that sit between a route and its screen.
bool _isScreenType(String name) =>
    !name.startsWith('_') &&
    RegExp('(Screen|Page|View|Moment|Sheet|Body)\$').hasMatch(name);

/// The screen's class name: the first widget under the top page route whose
/// type reads as a screen ("TowerFloorScreen"), else the route's name.
String feedbackScreenOf(PageRoute<dynamic>? route) {
  final context = route?.subtreeContext;
  if (context == null) return route?.settings.name ?? 'unknown';
  String? found;
  void visit(Element e) {
    if (found != null) return;
    final name = e.widget.runtimeType.toString();
    if (_isScreenType(name)) {
      found = name;
      return;
    }
    e.visitChildren(visit);
  }

  (context as Element).visitChildren(visit);
  return found ?? route?.settings.name ?? '${route.runtimeType}';
}

/// "TowerFloorScreen" as words: "Tower floor screen".
String feedbackScreenWords(String type) {
  final words =
      type.replaceAllMapped(RegExp('(?<=[a-z])(?=[A-Z])'), (m) => ' ');
  if (words.isEmpty) return type;
  return words[0] + words.substring(1).toLowerCase();
}

// ---------------------------------------------------------------------------
// What the app shows: the general lines and the Tower's.

/// A note's lines for the screen the player is on, read from the app as it is
/// now.
FeedbackNote captureFeedback(WidgetRef ref, BuildContext context,
    {required String comment, PageRoute<dynamic>? page, bool overlay = false}) {
  final media = MediaQuery.of(context);
  // The phone's own screen: a page is told only its room (main.dart).
  final phone = MediaQueryData.fromView(View.of(context)).size;
  final screenType = feedbackScreenOf(page);
  final now = DateTime.now();
  final fight = ref.read(combatActiveProvider);
  final tab = ref.read(homeTabIndexProvider);
  final run = ref.read(towerProvider).value?.run;
  final towerScreen = screenType.startsWith('Tower') ||
      (run != null && !run.isOver && (fight || screenType == 'FightScreen'));
  final palette = ref.read(appPaletteProvider);
  final screen = feedbackScreenWords(screenType);
  return FeedbackNote(
    comment: comment,
    screen: screen,
    time: now,
    lines: [
      ('version', '${AppInfo.version} (build ${appBuildNumber ?? 'unknown'})'),
      ('time', _stamp(now)),
      ('screen', '$screenType${overlay ? ' (a dialog or sheet is open)' : ''}'),
      if (fight) ('fight', 'in a fight'),
      ('home tab', '$tab'),
      ('language', ref.read(appLanguageProvider).name),
      (
        'size',
        '${phone.width.round()} x ${phone.height.round()} dp, '
            'text scale ${media.textScaler.scale(1).toStringAsFixed(2)}'
      ),
      (
        'theme',
        '${Theme.of(context).brightness.name}, palette ${palette.name}'
      ),
    ],
    tower: towerScreen && run != null ? _towerLines(ref, run) : const [],
    fight: [
      for (final e in (ref.read(fightSnapshotProvider).read() ??
              const <String, String>{})
          .entries)
        (e.key, e.value),
    ],
  );
}

String _on(bool v) => v ? 'on' : 'off';

/// The Tower's run and step, for a note.
List<FeedbackLine> _towerLines(WidgetRef ref, TowerRun run) {
  final data = ref.read(towerDataProvider).value;
  final sky = towerSkyOf(run.seed, run.floor,
      rules: run.rules, clearUntil: run.skyClearUntil);
  final health = data == null ? '${run.health}' : null;
  var healthText = health ?? '${run.health}';
  if (data != null) {
    healthText = '${run.health} / ${towerHeroOf(run, data).maxHealth}';
  }
  final step = <String>[
    if (towerDoorPending(run)) 'door step (fork ${towerDoorPendingFork(run)})',
    if (run.atPouchStep) 'pouch step',
    if (run.status == TowerStatus.choosing && !run.atPouchStep)
      'offer (${run.table?.name} table, ${run.offer.length} cards)',
    if (run.status == TowerStatus.climbing && run.fightBegun) 'fight begun',
    if (run.status == TowerStatus.climbing &&
        !run.fightBegun &&
        !towerDoorPending(run))
      'floor, before the fight',
    if (run.status != TowerStatus.climbing &&
        run.status != TowerStatus.choosing)
      run.status.name,
  ];
  return [
    ('seed', '${run.seed}'),
    ('floor', '${run.floor} (band ${towerPlateBandOf(run.floor)})'),
    ('calling', run.professionId),
    ('people', run.raceId),
    ('heat', '${run.heat}'),
    ('rules', '${run.rules}'),
    (
      'switches',
      'pouches ${_on(run.pouches)} (app ${_on(towerPouchOn)}), '
          'doors ${_on(run.doorsOn)} (app ${_on(towerDoorsOn)}), '
          'rare cards ${_on(run.rareCards)} (app ${_on(towerRareCardsOn)}), '
          'fuse ${_on(run.fuseCards)} (app ${_on(towerFuseCardOn)}), '
          'filler cut ${_on(run.fillerCut)} (app ${_on(towerFillerCutOn)}), '
          'weather drift ${_on(towerDriftOn)}, seasons ${_on(towerSeasonsLive)}'
    ),
    (
      'sky',
      '${sky.kind.name}${sky.storm ? ' (storm)' : ''}, fall '
          '${sky.fall.toStringAsFixed(2)}'
    ),
    ('season', seasonOfFloor(run.floor).name),
    ('health', healthText),
    ('coins', '${run.coins}'),
    ('step', step.isEmpty ? run.status.name : step.join(', ')),
    if (data != null && towerEventOf(run, data) != null)
      ('event', '${towerEventOf(run, data)!.kind?.name}'),
  ];
}

/// Puts [notes] on the clipboard as Markdown.
Future<void> copyFeedback(List<FeedbackNote> notes) =>
    Clipboard.setData(ClipboardData(text: feedbackMarkdown(notes)));
