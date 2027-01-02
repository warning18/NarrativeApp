// Every test file starts here. The story text writes itself out in play (the
// choices wait for it); the tests read a scene at once, and the ones about
// the typewriter turn it back on (test/story_text_test.dart). The first-launch
// intro stays off the same way (test/intro_screen_test.dart plays it). A move over
// the world chart takes a third of its time, so the waits stay short.
import 'dart:async';

import 'package:narrative_data_app/combat/fight_events.dart'
    show fightWaitsForBeats;
import 'package:narrative_data_app/data/tower/tower_descent.dart'
    show descentOverride;
import 'package:narrative_data_app/data/tower/tower_run.dart'
    show towerRetireOldRulesOn;
import 'package:narrative_data_app/screens/tower/tower_arrival.dart'
    show towerArrivalWeatherStays;
import 'package:narrative_data_app/screens/tower/tower_bonfire.dart'
    show towerBonfireOn;
import 'package:narrative_data_app/screens/tower/tower_market_screen.dart'
    show towerMarketScreenOn;
import 'package:narrative_data_app/screens/tower/tower_floor_screen.dart'
    show towerAmbushSkipsFire;
import 'package:narrative_data_app/screens/tower/tower_pouch_step.dart'
    show towerPouchTakeOn, towerPouchUnlaceOn;
import 'package:narrative_data_app/screens/tower/tower_discovery.dart'
    show towerDiscoveryOn;
import 'package:narrative_data_app/screens/tower/tower_entry_door.dart'
    show towerEntryPlays;
import 'package:narrative_data_app/providers/tutorial_provider.dart'
    show towerLessonsFollowSwitch;
import 'package:narrative_data_app/screens/intro_screen.dart'
    show introOnNewGame;
import 'package:narrative_data_app/widgets/hero_anim.dart' show heroAnimOn;
import 'package:narrative_data_app/widgets/tower_transition.dart'
    show towerTransitionsOff;
import 'package:narrative_data_app/widgets/journey_world_map.dart'
    show worldMoveTimeScale;
import 'package:narrative_data_app/widgets/story_text.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  storyTypewriterOn = false;
  // The fight goes on without waiting for its words and effects (the sync
  // hook, v2.10.320): the fight tests' pumps are timed without it
  // (test/fight_beats_test.dart turns it on).
  fightWaitsForBeats = false;
  introOnNewGame = false;
  worldMoveTimeScale = 0.3;
  // The hero's idle loop never settles: off, the still figure (test/ux_hero_anim_test.dart).
  heroAnimOn = false;
  // The Tower's way between fights and fires (tower_transition.dart): its
  // steps at zero, the flow as before (the transition's own test turns them
  // on).
  towerTransitionsOff = true;
  // A Tower climb on rules 1 loads as it was saved: many fixtures start one
  // (test/tower_old_rules_test.dart turns the app's retirement on).
  towerRetireOldRulesOn = false;
  // The Tower's entry (door, zoom) takes 2.85 s: off, Enter goes straight on
  // (test/ux_tower_entry_test.dart plays it).
  towerEntryPlays = false;
  // The Tower's tabs and chips arrive with the climb: off, all shown
  // (test/ux_tower_discovery_test.dart plays it).
  towerDiscoveryOn = false;
  // Most tests start with Settings' Tutorials off, only to keep the story's
  // tours away: Vica still speaks there (test/tower_tutorial_skip_test.dart
  // turns the switch's hold on the Tower back on).
  towerLessonsFollowSwitch = false;
  // An ordinary floor shows the foes' preview, not the bonfire (the tests read
  // the foes there; test/ux_tower_bonfire_test.dart plays the bonfire).
  towerBonfireOn = false;
  // The store's menu stays on the floor in the tests; the Market's room is
  // played by test/ux_tower_market_test.dart (v2.10.276).
  towerMarketScreenOn = false;
  // A tap on a pouch opens it at once in the older tests (v2.10.280's Take
  // button is played by test/ux_tower_pouch_take_test.dart).
  towerPouchTakeOn = false;
  // An ambush floor skipping the bonfire (v2.10.291) is played by
  // test/ux_tower_ambush_flow_test.dart; the older tests keep the old landing.
  towerAmbushSkipsFire = false;
  // The unlacing before a pack opens is played by test/ux_tower_pouch_unlace_test.dart
  // (v2.10.286); the older tests have the table move on at once.
  towerPouchUnlaceOn = false;
  // The weather's pop-in closes by itself in the tests (the fight tests tap
  // Fight under it); the tests about it turn it on.
  towerArrivalWeatherStays = false;
  // The Green Descent (live since v2.10.256) beside the climb: off, the
  // Tower's start shows the climb alone; the Descent's own tests turn it on
  // (test/ux_descent_entry_test.dart, test/tower_descent_test.dart).
  descentOverride = false;
  await testMain();
}
