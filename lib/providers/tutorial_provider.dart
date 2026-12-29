import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/tower/tower_save.dart'
    show towerMarksPrefsKey, towerRunPrefsKey;
import '../tutorial/tutorial_topics.dart';

const String _tutorialEnabledPrefsKey = 'tutorial_enabled';
// The single guided tour this replaced: a player who saw it has seen the
// Story tab's tour.
const String _legacySeenPrefsKey = 'tutorial_seen';
const String _seenTopicsPrefsKey = 'tutorial_seen_topics';
const String _voicePrefsKey = 'tutorial_voice';

/// The callings whose practice was offered (practice_fight.dart).
const String practiceOfferedPrefsKey = 'tower_practice_played';

/// Set once the save was asked whether its player already knows the Tower
/// ([_knowsTower]): asked once, by the first version that keeps a skip.
const String _towerKnownAskedPrefsKey = 'tower_tutorial_known_asked';

/// Whether a save from before a skip was kept is of a player who knows the
/// Tower: a practice was offered, and a climb begun. Such a save can't tell a
/// practice skipped from one played, so it is taught nothing more (the user
/// had skipped it).
bool _knowsTower(SharedPreferences prefs) {
  if (prefs.getStringList(practiceOfferedPrefsKey)?.isEmpty ?? true) {
    return false;
  }
  if (prefs.containsKey(towerRunPrefsKey)) return true;
  final marks = prefs.getString(towerMarksPrefsKey);
  if (marks == null) return false;
  try {
    return (((jsonDecode(marks) as Map)['runs'] as num?) ?? 0) > 0;
  } catch (_) {
    // A record that can't be read is still one of a player who climbed.
    return true;
  }
}

class TutorialSettings {
  const TutorialSettings({
    required this.enabled,
    required this.seen,
    this.voice = false,
    this.loaded = false,
  });

  /// Whether a feature's tour shows by itself the first time the player
  /// reaches it. On by default; Settings turns it off. Tours can always be
  /// replayed from the Other tab.
  final bool enabled;

  /// The tours already shown, by [TutorialTopic.name].
  final Set<String> seen;

  /// Whether the guide reads its lines aloud.
  final bool voice;

  /// Whether the saved values have been read yet: nothing shows before.
  final bool loaded;

  bool hasSeen(TutorialTopic topic) => seen.contains(topic.name);

  /// Whether the one-time tip [id] has been shown (a ship battle's rules,
  /// one at a time as each first comes up; see ShipBattlePanel).
  bool hasSeenTip(String id) => seen.contains('tip:$id');

  TutorialSettings copyWith({
    bool? enabled,
    Set<String>? seen,
    bool? voice,
    bool? loaded,
  }) =>
      TutorialSettings(
        enabled: enabled ?? this.enabled,
        seen: seen ?? this.seen,
        voice: voice ?? this.voice,
        loaded: loaded ?? this.loaded,
      );
}

class _TutorialNotifier extends StateNotifier<TutorialSettings> {
  _TutorialNotifier() : super(const TutorialSettings(enabled: true, seen: {})) {
    ready = _load();
  }

  /// Completes once the saved values are read: whoever asks once, not on
  /// each build, waits for it (a skip saved must not be missed).
  late final Future<void> ready;

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = {...?prefs.getStringList(_seenTopicsPrefsKey)};
    if (prefs.getBool(_legacySeenPrefsKey) ?? false) {
      seen.add(TutorialTopic.story.name);
    }
    final ask = !(prefs.getBool(_towerKnownAskedPrefsKey) ?? false);
    final knows = ask && _knowsTower(prefs);
    if (knows) {
      seen.addAll(const {
        'tip:$practiceMuteTip',
        'tip:$towerLessonsSkippedTip',
      });
    }
    state = TutorialSettings(
      enabled: prefs.getBool(_tutorialEnabledPrefsKey) ?? true,
      seen: seen,
      voice: prefs.getBool(_voicePrefsKey) ?? false,
      loaded: true,
    );
    if (knows) {
      await prefs.setStringList(_seenTopicsPrefsKey, state.seen.toList());
    }
    if (ask) await prefs.setBool(_towerKnownAskedPrefsKey, true);
  }

  Future<void> setEnabled(bool enabled) async {
    state = state.copyWith(enabled: enabled);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_tutorialEnabledPrefsKey, enabled);
  }

  Future<void> setVoice(bool voice) async {
    state = state.copyWith(voice: voice);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_voicePrefsKey, voice);
  }

  Future<void> markSeen(TutorialTopic topic) async {
    if (state.hasSeen(topic)) return;
    state = state.copyWith(seen: {...state.seen, topic.name});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_seenTopicsPrefsKey, state.seen.toList());
  }

  /// Marks the one-time tip [id] shown (see [TutorialSettings.hasSeenTip]).
  Future<void> markTipSeen(String id) async {
    if (state.hasSeenTip(id)) return;
    state = state.copyWith(seen: {...state.seen, 'tip:$id'});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_seenTopicsPrefsKey, state.seen.toList());
  }

  /// The player skipped the Tower's practice (its offer, or midway): no
  /// practice is offered again, for any calling, and the Tower's lessons stop,
  /// unless a practice was once played to its end.
  Future<void> skipTowerTutorial() async {
    await markTipSeen(practiceMuteTip);
    if (!state.hasSeenTip(practiceDoneTip)) {
      await markTipSeen(towerLessonsSkippedTip);
    }
  }

  /// Forgets the one-time tips whose ids start with [prefix], so they
  /// show again (the Ship battle entry of the Tutorials list).
  Future<void> forgetTips(String prefix) async {
    final seen = {
      for (final id in state.seen)
        if (!id.startsWith('tip:$prefix')) id,
    };
    if (seen.length == state.seen.length) return;
    state = state.copyWith(seen: seen);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_seenTopicsPrefsKey, state.seen.toList());
  }

  /// Forgets every tour and tip shown, so each plays again the next time its
  /// feature is reached (Settings' "Replay tutorials").
  Future<void> reset() async {
    state = state.copyWith(seen: {});
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_seenTopicsPrefsKey, const []);
    await prefs.setBool(_legacySeenPrefsKey, false);
  }
}

final tutorialProvider =
    StateNotifierProvider<_TutorialNotifier, TutorialSettings>(
  (ref) => _TutorialNotifier(),
);

/// The tip that says no practice is offered any more, for any calling: the
/// player skipped it, or ticked "Don't ask again".
const String practiceMuteTip = 'tower_practice_mute';

/// The tip that says the Tower's tutorial was skipped: no lesson of the Tower
/// or the Green Descent shows again ([towerLessonsProvider]).
const String towerLessonsSkippedTip = 'tower_tutorial_skipped';

/// The tip that says a practice fight was played to its end: that player
/// keeps Vica's tips, even if they skip a later practice.
const String practiceDoneTip = 'tower_practice_done';

/// Whether [towerLessonsProvider] follows Settings' Tutorials switch. The
/// tests turn it off (nearly all of them start with the switch off, only to
/// keep the story's tours away); test/tower_tutorial_skip_test.dart turns it
/// on.
bool towerLessonsFollowSwitch = true;

/// Whether the Tower and the Green Descent teach: Vica's lines, the gold
/// rings, the lines that say how to take a card, aim or hurry. Not once the
/// tutorial was skipped, nor with Settings' Tutorials off. What the climb
/// opens and what the game tells (arrivals, warnings, the weather) are no
/// lesson and never read this.
final towerLessonsProvider = Provider<bool>((ref) {
  final t = ref.watch(tutorialProvider);
  return t.loaded &&
      (t.enabled || !towerLessonsFollowSwitch) &&
      !t.hasSeenTip(towerLessonsSkippedTip);
});

/// Whether tours start by themselves when a feature is first reached. Off
/// under `flutter test`, where a tour would cover what a test taps; tests
/// of the tours themselves override it.
final tutorialAutoShowProvider = Provider<bool>(
  (ref) => kIsWeb || !Platform.environment.containsKey('FLUTTER_TEST'),
);

/// A tour asked for from the Tutorials list: the screen it belongs to plays
/// it once it is showing, then clears this.
final pendingTourProvider = StateProvider<TutorialTopic?>((ref) => null);
