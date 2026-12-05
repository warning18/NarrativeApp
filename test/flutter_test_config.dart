// Every test file starts here. The story text writes itself out in play (the
// choices wait for it); the tests read a scene at once, and the ones about
// the typewriter turn it back on (test/story_text_test.dart). The first-launch
// intro stays off the same way (test/intro_screen_test.dart plays it). A move over
// the world chart takes a third of its time, so the waits stay short.
import 'dart:async';

import 'package:narrative_data_app/data/tower/tower_run.dart'
    show towerRetireOldRulesOn;
import 'package:narrative_data_app/data/tower/tower_skill_face.dart'
    show towerSkillFaceOverride;
import 'package:narrative_data_app/screens/intro_screen.dart'
    show introOnNewGame;
import 'package:narrative_data_app/widgets/hero_anim.dart' show heroAnimOn;
import 'package:narrative_data_app/widgets/journey_world_map.dart'
    show worldMoveTimeScale;
import 'package:narrative_data_app/widgets/story_text.dart';

Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  storyTypewriterOn = false;
  introOnNewGame = false;
  worldMoveTimeScale = 0.3;
  // The hero's idle loop never settles: off, the still figure (test/ux_hero_anim_test.dart).
  heroAnimOn = false;
  // A Tower climb on rules 1 loads as it was saved: many fixtures start one
  // (test/tower_old_rules_test.dart turns the app's retirement on).
  towerRetireOldRulesOn = false;
  // "Place your new skill" is on by default since v2.10.200; the fixtures
  // and flows were written with it off (test/tower_skill_face_test.dart
  // reads the live default and turns it on).
  towerSkillFaceOverride = false;
  await testMain();
}
