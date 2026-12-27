// The Tower's own save (v1.845, docs/proposals/tower-mechanics.md §8): two
// keys of its own, apart from the story's saved_game_slot_N. Deleting the
// story saves never touches them, and nothing here touches the story's.

import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tower_clans_open.dart' show towerCallingsOpenOn, towerClansOpenOn;
import 'tower_progress.dart';
import 'tower_run.dart';
import 'tower_tables.dart';

/// The run in progress (a TowerRun's JSON), absent when there is none.
const String towerRunPrefsKey = 'tower_run_v1';

/// The marks, unlocks and counts (a TowerProgress's JSON).
const String towerMarksPrefsKey = 'tower_marks_v1';

/// The last run save that could not be read, kept as it was (each one
/// replaces the one before): [TowerSave.loadRun].
const String towerRunUnreadablePrefsKey = '${towerRunPrefsKey}_unreadable';

/// The last marks save that could not be read, kept as it was:
/// [TowerSave.loadProgress].
const String towerMarksUnreadablePrefsKey = '${towerMarksPrefsKey}_unreadable';

/// Reads and writes the Tower's two keys.
class TowerSave {
  const TowerSave(this.prefs);

  final SharedPreferences prefs;

  static Future<TowerSave> open() async =>
      TowerSave(await SharedPreferences.getInstance());

  /// The run in progress, or null when there is none.
  ///
  /// TowerRun.fromJson reads tolerantly (an unknown name or a missing field
  /// takes its default). A save that still can't be read (not JSON, a
  /// field of the wrong type, no seed, race or calling) is not dropped in
  /// silence: its text is kept under [towerRunUnreadablePrefsKey], the
  /// marks it had earned are banked when they can be read from it (as
  /// [endRun] would, the climb ended as abandoned), the run is cleared, and
  /// the error is reported (FlutterError.reportError). Returns null then.
  TowerRun? loadRun() {
    final raw = prefs.getString(towerRunPrefsKey);
    if (raw == null) return null;
    Object? decoded;
    try {
      decoded = jsonDecode(raw);
      return TowerRun.fromJson(decoded as Map<String, dynamic>);
    } catch (error, stack) {
      _unreadableRun(raw, decoded, error, stack);
      return null;
    }
  }

  void _unreadableRun(
    String raw,
    Object? decoded,
    Object error,
    StackTrace stack,
  ) {
    // SharedPreferences keeps its values in memory at once; the writes to
    // disk follow.
    unawaited(prefs.setString(towerRunUnreadablePrefsKey, raw));
    final ended = towerUnreadableRunEnd(decoded);
    if (ended != null) {
      unawaited(saveProgress(loadProgress().afterRun(ended)));
    }
    unawaited(prefs.remove(towerRunPrefsKey));
    FlutterError.reportError(
      FlutterErrorDetails(
        exception: error,
        stack: stack,
        library: 'tower save',
        context: ErrorDescription(
          ended == null
              ? 'while reading the Tower run; kept under '
                    '$towerRunUnreadablePrefsKey, no marks could be read'
              : 'while reading the Tower run; kept under '
                    '$towerRunUnreadablePrefsKey, ${ended.marks} marks banked',
        ),
      ),
    );
  }

  /// Saves [run]; an ended run clears the key (bank its marks first, see
  /// [endRun]).
  Future<void> saveRun(TowerRun run) => run.isOver
      ? prefs.remove(towerRunPrefsKey)
      : prefs.setString(towerRunPrefsKey, jsonEncode(run.toJson()));

  /// [run] as its fight left it, kept even when it is over (a defeat, or
  /// floor 30 won): the end screen has not banked it yet. Should the app
  /// close before it does, the next load ends it as it was ([endRun] there,
  /// TowerController's load), so its marks are banked once either way.
  Future<void> saveFightResult(TowerRun run) =>
      prefs.setString(towerRunPrefsKey, jsonEncode(run.toJson()));

  /// The marks, unlocks and counts. TowerProgress.fromJson gives every
  /// field a default; a save that still can't be read is kept under
  /// [towerMarksUnreadablePrefsKey] and reported, and a fresh record is
  /// returned.
  TowerProgress loadProgress() {
    final raw = prefs.getString(towerMarksPrefsKey);
    if (raw == null) return const TowerProgress();
    try {
      final progress = TowerProgress.fromJson(
        jsonDecode(raw) as Map<String, dynamic>,
      );
      // The clans from the hero for good (v2.10.201) and every calling
      // open for good (v2.10.236): the marks paid for clans and callings
      // given back once each, saved at once.
      var refunded = progress;
      if (towerClansOpenOn) refunded = refunded.withClansRefunded();
      if (towerCallingsOpenOn) refunded = refunded.withCallingsRefunded();
      // A first win taken at Embers, whose 30 marks were never paid (#1842).
      refunded = refunded.withFirstWinCredited();
      if (!identical(refunded, progress)) unawaited(saveProgress(refunded));
      return refunded;
    } catch (error, stack) {
      unawaited(prefs.setString(towerMarksUnreadablePrefsKey, raw));
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stack,
          library: 'tower save',
          context: ErrorDescription(
            'while reading the Tower marks; kept under '
            '$towerMarksUnreadablePrefsKey',
          ),
        ),
      );
      return const TowerProgress();
    }
  }

  Future<void> saveProgress(TowerProgress progress) =>
      prefs.setString(towerMarksPrefsKey, jsonEncode(progress.toJson()));

  /// An ended [run]: its marks banked, then the run cleared. Returns the
  /// record with them.
  Future<TowerProgress> endRun(TowerRun run) async {
    final progress = loadProgress().afterRun(run);
    await saveProgress(progress);
    await prefs.remove(towerRunPrefsKey);
    return progress;
  }
}

/// What an unreadable run save ([decoded], its JSON) banks: a run ended
/// as abandoned with the height, refusals, Heat, rules and marks spent the
/// save holds, so TowerProgress.afterRun pays what endRun would have; null
/// when [decoded] is not a map or holds no floor to count from.
@visibleForTesting
TowerRun? towerUnreadableRunEnd(Object? decoded) {
  if (decoded is! Map) return null;
  final floor = decoded['floor'];
  if (floor is! num) return null;
  int intOf(String key, int fallback) {
    final value = decoded[key];
    return value is num ? value.toInt() : fallback;
  }

  final refused = decoded['refused'];
  return TowerRun(
    seed: intOf('seed', 0),
    raceId: '',
    professionId: '',
    health: 0,
    floor: max(1, floor.toInt()),
    crest: intOf('crest', 0),
    refused: {
      if (refused is List)
        for (final f in refused)
          if (f is num) f.toInt(),
    },
    heat: towerHeatKept(intOf('heat', 0)),
    rules: intOf('rules', 1),
    marksSpent: intOf('spent', 0),
    status: TowerStatus.abandoned,
  );
}
