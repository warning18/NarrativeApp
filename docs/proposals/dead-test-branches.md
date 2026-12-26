# Dead branches in the tests after 2.10.522-524

Many tests press a button only `if` it is there (Enter Battle, Confirm, the ambush banner, the floor page's Fight). Since 2.10.522-524 some of those buttons never come. This lists the branches no test takes any more. Core's and UX's are removed, but for the five left for a second pass; QA removes its own.

**How it was measured** (main 0081603dd): each such condition was wrapped in a recorder in a throwaway worktree, then the 246 test files that reach one were run; all passed. A branch is listed when its condition was evaluated and never true. The line numbers are main's.

## To remove: 49 branches

### Core: 4

| Branch | Button it waits for | Times checked, never true |
|---|---|---|
| `test/tower_auto_roll_test.dart:150` | Enter Battle | 5 |
| `test/tower_empty_face_fight_test.dart:165` | Enter Battle | 20 |
| `test/tower_fight_plates_test.dart:63` | Enter Battle | 1 |
| `test/tower_whirlwind_splash_test.dart:64` | Confirm | 2 |

### UX: 28

| Branch | Button it waits for | Times checked, never true |
|---|---|---|
| `test/ux_armour_chip_test.dart:101` | Enter Battle | 3 |
| `test/ux_boss_hero_plate_test.dart:43` | ambush banner | 12 |
| `test/ux_boss_hero_plate_test.dart:45` | floor-page Fight | 12 |
| `test/ux_boss_hero_plate_test.dart:63` | Enter Battle | 1 |
| `test/ux_boss_scene_test.dart:72` | Enter Battle | 4 |
| `test/ux_colossus_b_test.dart:71` | Enter Battle | 2 |
| `test/ux_colossus_page_test.dart:89` | Enter Battle | 5 |
| `test/ux_dice_board_test.dart:78` | Enter Battle | 2 |
| `test/ux_die_tag_hint_test.dart:74` | Enter Battle | 2 |
| `test/ux_feedback_header_test.dart:120` | Enter Battle | 1 |
| `test/ux_fight_beats_wired_test.dart:44` | floor-page Fight | 7 |
| `test/ux_fight_beats_wired_test.dart:57` | Enter Battle | 1 |
| `test/ux_fight_face_tip_test.dart:29` | Enter Battle | 1 |
| `test/ux_fight_mark_legend_test.dart:77` | Enter Battle | 1 |
| `test/ux_fight_turn_test.dart:117` | Enter Battle | 4 |
| `test/ux_foe_dice_screen_test.dart:92` | Enter Battle | 1 |
| `test/ux_hp_display_giant_test.dart:73` | Enter Battle | 1 |
| `test/ux_panel_fx_test.dart:80` | Enter Battle | 2 |
| `test/ux_tower_card_effect_test.dart:116` | Confirm | 1 |
| `test/ux_tower_card_effect_test.dart:137` | Confirm | 2 |
| `test/ux_tower_die_chip_test.dart:29` | Enter Battle | 1 |
| `test/ux_tower_discovery_fight_test.dart:37` | Enter Battle | 2 |
| `test/ux_tower_kept_strip_test.dart:96` | Enter Battle | 1 |
| `test/ux_tower_newcomer_test.dart:101` | Enter Battle | 2 |
| `test/ux_tower_no_retreat_test.dart:120` | Enter Battle | 1 |
| `test/ux_tower_panel_layouts_test.dart:103` | Enter Battle | 6 |
| `test/ux_tower_short_board_test.dart:25` | Enter Battle | 1 |
| `test/ux_tower_targeting_test.dart:105` | Enter Battle | 6 |

### QA: 17

| Branch | Button it waits for | Times checked, never true |
|---|---|---|
| `test/qa_fight_page_signs_test.dart:329` | Enter Battle | 2 |
| `test/qa_tower_anchors_test.dart:69` | ambush banner | 28 |
| `test/qa_tower_anchors_test.dart:73` | floor-page Fight | 28 |
| `test/qa_tower_anchors_test.dart:87` | Enter Battle | 4 |
| `test/qa_tower_app_kill_test.dart:97` | Enter Battle | 5 |
| `test/qa_tower_app_kill_test.dart:176` | Enter Battle | 1 |
| `test/qa_tower_back_same_fight_test.dart:140` | Enter Battle | 7 |
| `test/qa_tower_coins_test.dart:476` | Enter Battle | 1 |
| `test/qa_tower_december_core_test.dart:49` | Enter Battle | 2 |
| `test/qa_tower_dice_tab_skill_test.dart:340` | Confirm | 2 |
| `test/qa_tower_die_bag_test.dart:89` | Confirm | 1 |
| `test/qa_tower_face_confirm_test.dart:73` | Enter Battle | 3 |
| `test/qa_tower_place_skill_faces_test.dart:385` | Confirm | 7 |
| `test/qa_tower_preview_true_test.dart:113` | Enter Battle | 6 |
| `test/qa_tower_season_layer_test.dart:840` | Enter Battle | 1 |
| `test/qa_tower_weather_layer_test.dart:761` | Enter Battle | 2 |
| `test/support/tower_playthrough.dart:376` | Enter Battle | 9 |

### Left for a second pass: 5

Open branches change these files (as of 26 December 2026):

- `tower_auto_roll_test.dart:150`, `ux_armour_chip_test.dart:101`: UX-2's 526 and 527.
- `ux_tower_card_effect_test.dart:116` and `:137`: UX-3's lean-b.
- `ux_tower_newcomer_test.dart:101`: Maps' `maps-2`.

Remove the `if` and its body. Where a line above only finds the button, remove it too. In a chain (`if … else if …`), the live arm stays: the tap on the flag (`tower_foe_banner`).

## Never true, but keep: 6

- Two `tower_confirm` checks in climbs that can meet any card: `support/tower_playthrough.dart:663`, `qa_tower_boss_win_test.dart:199`. The button still exists for a gamble and a spoils pick.
- Four waiting loops, whose condition is "not there yet": `qa_tower_event_over_pouch_test.dart:493`, `support/tower_playthrough.dart:353`, `ux_fight_turn_test.dart:111`, `ux_tower_storm_line_test.dart:102`.

## Not dead: the page before the fight

19 more conditions are always true. Most press Enter Battle on a fight the test opens itself, without `onFirstRoll`. The app still shows that page in story fights and in the Tower's practice fight. Two comments there say it is "gone in v2.10.522" (`tower_warden_win_test`, `tower_fight_session_test`): for these tests it is not. A Tower climb always takes the direct path, so tests meant to play a climb's fight as the player does should pass `onFirstRoll`.

## Not measured: 43

These were never evaluated in a plain run (screenshot tests and long walks behind a flag, or a path not taken). Nothing is claimed about them.

- `test/qa_chapter1_playthrough_test.dart:185`
- `test/qa_chapter1_playthrough_test.dart:192`
- `test/qa_fight_page_parity_test.dart:273`
- `test/qa_five_fights_test.dart:157`
- `test/qa_hand_test_shots_test.dart:627`
- `test/qa_hand_test_shots_tower_test.dart:211`
- `test/qa_l3_shots_test.dart:96`
- `test/qa_tower_flow_walk_test.dart:400`
- `test/qa_tower_flow_walk_test.dart:476`
- `test/qa_tower_flow_walk_test.dart:531`
- `test/qa_tower_flow_walk_test.dart:743`
- `test/qa_tower_flow_walk_test.dart:765`
- `test/qa_tower_flow_walk_test.dart:774`
- `test/qa_tower_flow_walk_test.dart:786`
- `test/qa_tower_hand_test.dart:222`
- `test/qa_tower_real_fight_sample_test.dart:186`
- `test/qa_tower_screens_152_test.dart:465`
- `test/support/fight_page_driver.dart:26`
- `test/support/fight_page_driver.dart:184`
- `test/support/fight_page_driver.dart:192`
- `test/support/tower_playthrough.dart:668`
- `test/support/tower_transitions.dart:148`
- `test/support/tower_transitions.dart:149`
- `test/support/tower_transitions.dart:158`
- `test/support/tower_transitions.dart:466`
- `test/support/tower_transitions.dart:512`
- `test/support/tower_transitions.dart:526`
- `test/support/tower_transitions.dart:531`
- `test/support/tower_transitions.dart:537`
- `test/support/tower_transitions.dart:558`
- `test/support/tower_transitions.dart:561`
- `test/support/tower_transitions.dart:567`
- `test/support/tower_transitions.dart:599`
- `test/support/tower_transitions.dart:602`
- `test/support/tower_transitions.dart:731`
- `test/ux_boss5_shots_test.dart:71`
- `test/ux_dice_roll_shots_test.dart:74`
- `test/ux_dice_throw_tower_shots_test.dart:78`
- `test/ux_snow_field_shots_test.dart:72`
- `test/ux_snow_shots_test.dart:76`
- `test/ux_tower_fight_full_shots_test.dart:86`
- `test/ux_tower_ink_pr3_shots_test.dart:83`
- `test/ux_tower_polish_shots_test.dart:77`
