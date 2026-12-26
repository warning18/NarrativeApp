// The Tower's trials made rules in v2.10.200 (the user: "All yellow become
// integrated in the game"). A test file written with them off calls
// [towerPinRulesOff] at the top of its main until it moves to them; every
// other test plays them as the game does.

import 'package:narrative_data_app/combat/armour_meter.dart';
import 'package:narrative_data_app/combat/foe_real_dice.dart';
import 'package:narrative_data_app/data/tower/tower_basic_skills.dart';
import 'package:narrative_data_app/data/tower/tower_calm_first.dart';
import 'package:narrative_data_app/data/tower/tower_clan_rank.dart';
import 'package:narrative_data_app/data/tower/tower_clans_open.dart';
import 'package:narrative_data_app/data/tower/tower_coin_sink.dart';
import 'package:narrative_data_app/data/tower/tower_presence.dart';
import 'package:narrative_data_app/data/tower/tower_rules4.dart';
import 'package:narrative_data_app/data/tower/tower_skill_face.dart';

/// Plays the rules of v2.10.200 off for the rest of this test file: the
/// skill face, the riskier gamble, Presence, the coin sink, the calm first
/// fight, the clans from the hero and clan rank; the armour meter (live
/// since v2.10.24x) too, and the foes' own dice (live since v2.10.393).
void towerPinRulesOff() {
  towerSkillFaceOverride = false;
  towerRiskyGambleOverride = false;
  towerPresenceOverride = false;
  towerCoinSinkOverride = false;
  towerCalmFirstOverride = false;
  towerClansOpenOverride = false;
  towerClanRankOverride = false;
  towerCallingsOpenOverride = false;
  armourMeterOverride = false;
  basicSkillsOverride = false;
  foeRealDiceOverride = false;
}
