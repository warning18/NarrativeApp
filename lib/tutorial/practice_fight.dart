// The Tower's practice fight (the user's request of 18 December 2026: "It's
// not about the rule, it's how it is explained and discovered … a tutorial
// fight before floor 1 to explain everything"; and the answers: "first climb
// of each calling, keep the fixed first rolls, and for a new climb just
// propose the option: do you want to play the tutorial again?").
//
// A Tower fight on today's live rules for the calling (floor 1, Heat 0, the
// calling's starting die and kit) against a practice dummy that cannot win.
// Nothing counts: no loss, no reward, nothing saved (an Edit Mode test fight
// under a throwaway Tower session). The hero's first rolls are fixed
// (EncounterModifiers.practiceFaces), so that the calling's meter fills and
// its payoff is shown; then the dice are random. A coach
// (practice_coach.dart) talks the player through it, one bubble at a time,
// each waiting for what it asks (a roll, a reroll, a confirm, the meter at
// its top) or for Next. The rules and numbers are the fight's own.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../combat/carver_core.dart' show carverFuryApi;
import '../combat/encounter.dart';
import '../combat/field_anomaly.dart' show FightStage;
import '../combat/fight_goal.dart';
import '../combat/battlefield_condition.dart';
import '../combat/inker_core.dart' show inkerEdgeApi;
import '../combat/kindler_core.dart' show kindlerFireApi;
import '../combat/profession_cores.dart' show furyMax;
import '../combat/tracker_core.dart' show trackerAimApi;
import '../data/tower/tower_run.dart';
import '../l10n/app_strings.dart';
import '../providers/combat_active_provider.dart';
import '../providers/tower_fight_session.dart';
import '../providers/tutorial_provider.dart'
    show
        practiceDoneTip,
        practiceMuteTip,
        practiceOfferedPrefsKey,
        tutorialAutoShowProvider,
        tutorialProvider;
import '../screens/fight_screen.dart';
import '../screens/tower/tower_backdrop.dart'
    show towerBackdropAsset, towerFloorPlate, towerPlateBandOf;
import '../screens/tower/tower_look.dart' show TowerNight;
import '../screens/tower/tower_providers.dart';
import '../widgets/fight_plates.dart' show FightPlateOverride;
import '../widgets/practice_offer_sheet.dart';
import 'practice_coach.dart';

/// The practice dummy's id. Its record is built here, not in enemies.json,
/// so that no story encounter or Tower floor can ever draw it.
const String practiceDummyId = 'practice_dummy';

/// The dummy: sturdy enough to last the lesson, and its blows are light (1
/// a round, no skills), so the hero sees its intent and never falls.
Map<String, dynamic> practiceDummyRecord(String name) => {
      'enemyName': name,
      'maxHealth': 40,
      'damage': 1,
      'guile': 0,
      'reaction': 'none',
      'weakTo': const <String>[],
      'resists': const <String>[],
      'xpReward': 0,
      'goldReward': 0,
      'lootTable': const <dynamic>[],
      'skillMoves': const <dynamic>[],
      'kind': 'construct',
    };

/// Each calling's fixed first rolls: face indices of its starting die, in
/// order, rerolls included, nine landings (three rounds' worth), then the
/// dice are random. Slots 0 to 4 are the same for every people (5 is the
/// heritage face, never fixed). However the player paces the rerolls, the
/// meter reaches its top by the fifth landing.
///
/// - mage (apprentice die: 0 Focus, 4 the calling's technique; 2, its Arcane
///   Jab, is the Empty Face from rules 28): Focus pours first, mana for a
///   spell, then the technique strikes.
/// - warrior, rogue and ranger (starter die: 0 Strike; 1, its second Strike,
///   is the Empty Face from rules 28): every landing
///   strikes, so Fury, Edge or Aim tops out on the fifth (and, for the
///   ranger, the next face strikes too: the bar warns a reroll would
///   scatter the Aim).
/// - cleric (apprentice die: 0 Focus, 3 Ward, 4 Holy Light; 2 the Empty
///   Face, never rolled): a Ward rerolled
///   away (Ember Ward kindles), then Focus and Holy Light kindle the fire.
const Map<String, List<int>> practiceFacesByCalling = {
  // Was 0, 0, 0, 0, 2, 0, 4, 0, 2 (2: Arcane Jab, now the Empty Face).
  'mage': [0, 0, 0, 0, 4, 0, 4, 0, 4],
  // The starter die's one Strike (face 1): from rules 28 its second Strike
  // is the Empty Face, which a lesson never rolls (was 0, 1, 0, 1...).
  'warrior': [0, 0, 0, 0, 0, 0, 0, 0, 0],
  'rogue': [0, 0, 0, 0, 0, 0, 0, 0, 0],
  // Was 3, 0, 4, 0, 4, 2, 0, 4, 0 (2: Arcane Jab, now the Empty Face).
  'cleric': [3, 0, 4, 0, 4, 4, 0, 4, 0],
  'ranger': [0, 0, 0, 0, 0, 0, 0, 0, 0],
};

/// What a coach step waits for before it moves on by itself. Such a step
/// shows no Next (2.10.445, #1747: the gesture moves the lesson on); Skip
/// always ends it, so the lesson can never stick.
enum PracticeUntil {
  /// The first roll of a round.
  rolled,

  /// A reroll.
  rerolled,

  /// The round confirmed.
  confirmed,

  /// The calling's meter at its top (Fury, Edge, Aim; the cleric's fire lit).
  meterFull,

  /// A spell cast.
  spellCast,

  /// A die held down: its sheet opened (2.10.445, "Hold the die to read it").
  held,
}

/// One bubble of the practice: its text (`practice_*` in app_strings.dart),
/// the part of the fight it lights up (a TutorialTarget id), and what it
/// waits for.
class PracticeStep {
  const PracticeStep(
    this.textKey, {
    this.target,
    this.until,
    this.speaker = PracticeSpeaker.guide,
    this.sheet = false,
  });

  final String textKey;
  final String? target;
  final PracticeUntil? until;

  /// On the new fight page: a step to read, shown in the strip sheet's place
  /// (else one short line at the top of the scene).
  final bool sheet;

  /// Who says it (v2.10.393): the guide, Vica (her name,
  /// practice_coach_name; her portrait, the dog's, guide_tour.dart's
  /// guidePortraitAsset), or nobody.
  final PracticeSpeaker speaker;
}

/// Who speaks a practice bubble.
enum PracticeSpeaker {
  /// The guide (the companion, Vica): her name and portrait.
  guide,

  /// No one: no title.
  none,
}

const _opening = [
  PracticeStep('practice_intro'),
  PracticeStep(
    'practice_roll',
    target: 'fight.actions',
    until: PracticeUntil.rolled,
  ),
  PracticeStep(
    'practice_face',
    target: 'fight.dice',
    until: PracticeUntil.held,
  ),
  PracticeStep(
    'practice_reroll',
    target: 'fight.actions',
    until: PracticeUntil.rerolled,
  ),
];

const _confirm = [
  PracticeStep(
    'practice_confirm',
    target: 'fight.actions',
    until: PracticeUntil.confirmed,
  ),
  PracticeStep('practice_intent'),
];

/// The bubbles of [calling]'s practice, in order.
List<PracticeStep> practiceStepsFor(String calling) => [
      ..._opening,
      PracticeStep('practice_${calling}_meter', target: 'fight.meter'),
      ..._confirm,
      ...switch (calling) {
        'mage' => const [
            PracticeStep(
              'practice_mage_spell',
              target: 'fight.meter',
              until: PracticeUntil.spellCast,
            ),
          ],
        'cleric' => const [
            PracticeStep('practice_cleric_burn', target: 'fight.meter'),
          ],
        // The payoff told once the meter tops out (Next: the fight may
        // already have played it, a last reroll confirming by itself).
        'ranger' => const [
            PracticeStep(
              'practice_ranger_full',
              target: 'fight.meter',
              until: PracticeUntil.meterFull,
            ),
            PracticeStep('practice_ranger_scatter', target: 'fight.meter'),
            PracticeStep('practice_ranger_shot', target: 'fight.actions'),
          ],
        _ => [
            PracticeStep(
              'practice_${calling}_full',
              target: 'fight.meter',
              until: PracticeUntil.meterFull,
            ),
            PracticeStep('practice_${calling}_strike', target: 'fight.actions'),
          ],
      },
      PracticeStep('practice_${calling}_starters', target: 'fight.meter'),
      const PracticeStep('practice_close'),
    ];

/// The practice on the new fight page (#1747; pictures first): the same
/// lesson in fewer, shorter steps, each pointing at a part of that page
/// (`page.*`, found by the coach), the gesture steps waiting for their
/// gesture. The gauge is explained in its own words (its strip sheet's).
List<PracticeStep> practiceStepsNewPageFor(String calling) => [
      const PracticeStep('practice_intro', sheet: true),
      const PracticeStep(
        'practice_new_roll',
        target: 'page.roll',
        until: PracticeUntil.rolled,
      ),
      const PracticeStep('practice_new_face', target: 'page.die'),
      const PracticeStep(
        'practice_new_reroll',
        target: 'page.reroll',
        until: PracticeUntil.rerolled,
      ),
      PracticeStep(practiceGaugeTipKey(calling),
          target: 'page.gauge', sheet: true),
      const PracticeStep('practice_new_foe', target: 'page.foe'),
      const PracticeStep(
        'practice_new_confirm',
        target: 'page.confirm',
        until: PracticeUntil.confirmed,
      ),
      ...switch (calling) {
        'mage' => const [
            PracticeStep(
              'practice_mage_spell',
              target: 'page.spells',
              until: PracticeUntil.spellCast,
            ),
          ],
        'cleric' => const [
            PracticeStep('practice_cleric_burn', target: 'page.gauge'),
          ],
        'ranger' => const [
            PracticeStep(
              'practice_ranger_full',
              target: 'page.gauge',
              until: PracticeUntil.meterFull,
            ),
            PracticeStep('practice_ranger_scatter', target: 'page.gauge'),
            PracticeStep('practice_ranger_shot', target: 'page.confirm'),
          ],
        _ => [
            PracticeStep(
              'practice_${calling}_full',
              target: 'page.gauge',
              until: PracticeUntil.meterFull,
            ),
            // A Next, not the game's Confirm: the payoff may already have
            // played, or the dummy fallen, so no Confirm may come.
            PracticeStep('practice_${calling}_strike', target: 'page.confirm'),
          ],
      },
      const PracticeStep('practice_close_page', sheet: true),
    ];

/// The words the new page's gauge says when tapped, for [calling]: the
/// practice reads them out (Fury's for the Carver; the others' own).
String practiceGaugeTipKey(String calling) => switch (calling) {
      'warrior' => 'fury_tip_tower',
      'cleric' => 'watchfire_tip_tower',
      _ => 'practice_${calling}_meter',
    };

/// Whether [calling]'s meter is at its top in the open fight (the Carver's
/// Fury, the Inker's Edge, the Tracker's Aim; the Kindler's fire lit).
bool practiceMeterFull(String calling) => switch (calling) {
      'warrior' => (carverFuryApi?.fury() ?? 0) >= furyMax,
      'rogue' => () {
          final api = inkerEdgeApi;
          return api != null && api.edge() >= api.top;
        }(),
      'cleric' => (kindlerFireApi?.fire() ?? 0) > 0,
      'ranger' => () {
          final api = trackerAimApi;
          return api != null && api.aim() >= api.top;
        }(),
      _ => false,
    };

// --- The fight's signals --------------------------------------------------

/// What the open practice fight has just done (the fight screen calls
/// [practiceNote]; the coach listens). Null with no practice open.
class PracticeSignals {
  final ValueNotifier<int> changes = ValueNotifier(0);
  final Map<PracticeUntil, int> counts = {};

  void note(PracticeUntil cue) {
    counts[cue] = (counts[cue] ?? 0) + 1;
    changes.value++;
  }

  /// The dummy has fallen: the coach goes to its last word.
  bool won = false;

  void fightWon() {
    won = true;
    changes.value++;
  }

  /// The coach reached its last step: leaving now ends the lesson, before it
  /// skips it.
  bool finished = false;

  int countOf(PracticeUntil cue) => counts[cue] ?? 0;
}

PracticeSignals? practiceSignals;

/// The fight screen's hook: [cue] just happened (a no-op outside the
/// practice).
void practiceNote(PracticeUntil cue) => practiceSignals?.note(cue);

// --- Asked once per calling ----------------------------------------------

/// Tests: true offers the practice under widget tests (where the tours, and
/// so the offer, stay quiet: tutorialAutoShowProvider), false never.
@visibleForTesting
bool? practiceOfferOverride;

/// The callings whose practice the player has been offered on a first climb
/// (played or not): later climbs ask "again?".
Future<Set<String>> practiceOfferedCallings() async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(practiceOfferedPrefsKey) ?? const []).toSet();
}

/// Every calling's practice is a first offer again (Settings' "Show all
/// tutorials again").
Future<void> forgetPracticeOffers() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove(practiceOfferedPrefsKey);
}

Future<void> _markOffered(String calling) async {
  final prefs = await SharedPreferences.getInstance();
  final done = (prefs.getStringList(practiceOfferedPrefsKey) ?? const [])
      .toSet()
    ..add(calling);
  await prefs.setStringList(practiceOfferedPrefsKey, done.toList()..sort());
}

/// Before a new climb with [calling]: offers the practice (on the calling's
/// first climb, "A practice fight first?"; after it, "Play the tutorial
/// again?") and plays it if taken. Returns once the player is ready to
/// climb. A calling with no practice (none fixed) asks nothing.
///
/// A skip, here or midway, is for good and for every calling (the user's
/// feedback of 28 December 2026): nothing is offered again, and the Tower's
/// lessons stop (skipTowerTutorial), until Settings' "Show all tutorials
/// again". Nor is anything offered with Settings' Tutorials off.
Future<void> offerTowerPractice(
  BuildContext context,
  WidgetRef ref, {
  required String raceId,
  required String calling,
}) async {
  if (!practiceFacesByCalling.containsKey(calling)) return;
  // As the tours: not under widget tests, unless a test asks for it.
  if (!(practiceOfferOverride ?? ref.read(tutorialAutoShowProvider))) return;
  await ref.read(tutorialProvider.notifier).ready;
  if (!context.mounted) return;
  final tutorials = ref.read(tutorialProvider);
  if (!tutorials.enabled || tutorials.hasSeenTip(practiceMuteTip)) return;
  final first = !(await practiceOfferedCallings()).contains(calling);
  if (!context.mounted) return;
  // The sheet is the practice look's (widgets/practice_offer_sheet.dart); the
  // first offer names the calling's own meter (placeholder wording per
  // calling: Narrative's to reword).
  final answer = await showPracticeOfferSheet(
    context,
    title: tr(ref, first ? 'practice_offer_title' : 'practice_again_title'),
    body: tr(
      ref,
      first ? 'practice_offer_body_$calling' : 'practice_again_body',
    ),
    play: tr(ref, 'practice_play'),
    skip: tr(ref, 'practice_skip'),
    muteLabel: first ? null : tr(ref, 'practice_mute'),
  );
  final yes = answer.yes;
  final mute = answer.mute;
  await _markOffered(calling);
  final settings = ref.read(tutorialProvider.notifier);
  if (mute) await settings.markTipSeen(practiceMuteTip);
  if (!yes) return settings.skipTowerTutorial();
  if (!context.mounted) return;
  final finished = await playTowerPractice(
    context,
    ref,
    raceId: raceId,
    calling: calling,
  );
  if (finished == null) return;
  if (finished) {
    await settings.markTipSeen(practiceDoneTip);
  } else {
    await settings.skipTowerTutorial();
  }
}

/// The practice fight's modifiers: a Tower fight on floor 1's live rules
/// (the reworked callings and the starters as a new climb plays them), an
/// Edit Mode test fight (no permadeath, no reward kept) and a lesson (never
/// Elite, no affix, no battlefield condition), its first rolls [faces].
EncounterModifiers practiceModifiers(List<int> faces) => EncounterModifiers(
      tower: true,
      towerCarver: true,
      towerFloor: 1,
      isTest: true,
      tutorial: true,
      keepWounds: true,
      lossContinues: true,
      calmOpening: true,
      noAmbush: true,
      forcedCondition: BattlefieldCondition.highGround,
      forcedGoal: FightGoal.slay,
      practiceFaces: faces,
    );

/// Plays [calling]'s practice fight, for a hero of [raceId]. Nothing it
/// does is kept: the Tower session it plays under is thrown away after.
/// Returns whether the lesson was played to its end (false, left midway), or
/// null when none was played.
Future<bool?> playTowerPractice(
  BuildContext context,
  WidgetRef ref, {
  required String raceId,
  required String calling,
}) async {
  final faces = practiceFacesByCalling[calling];
  if (faces == null) return null;
  final data = await ref.read(towerDataProvider.future);
  if (!context.mounted) return null;
  // A climb that is never saved: the hero as floor 1 would see it.
  final run = towerStart(
    seed: 1,
    raceId: raceId,
    professionId: calling,
    events: 0,
    data: data,
  );
  final session = TowerFightSession(run, data);
  final signals = practiceSignals = PracticeSignals();
  ref.read(combatActiveProvider.notifier).state = true;
  try {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => TowerNight(
          floor: 1,
          frames: false,
          sky: true,
          drift: false,
          child: FightPlateOverride(
            asset:
                towerFloorPlate(1) ?? towerBackdropAsset(towerPlateBandOf(1)),
            boardStage: FightStage.hall,
            floor: 1,
            child: Stack(
              children: [
                Positioned.fill(
                  child: session.wrap(
                    FightScreen(
                      enemyId: practiceDummyId,
                      enemy: practiceDummyRecord(
                        tr(ref, 'practice_dummy_name'),
                      ),
                      modifiers: practiceModifiers(faces),
                      // The practice opens on the fight itself, as the real fights
                      // do (no pre-battle page): nothing is committed by a roll.
                      onFirstRoll: () {},
                    ),
                  ),
                ),
                Positioned.fill(
                  child: PracticeCoach(calling: calling, signals: signals),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  } finally {
    if (identical(practiceSignals, signals)) practiceSignals = null;
    ref.read(combatActiveProvider.notifier).state = false;
  }
  return signals.finished;
}

/// For tests: the practice's steps all have their strings.
@visibleForTesting
Iterable<String> practiceTextKeys(String calling) => [
      for (final step in practiceStepsFor(calling)) step.textKey,
    ];
