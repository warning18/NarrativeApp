# Tests on the direct path (2.10.522)

## State on the real page (26 December, `claude/ux-3-direct` a68befea0)

**No test file turns the direct path off: 0 left.** `fightDirectStart = false`
is gone from `test/flutter_test_config.dart`. Of the 214 files that draw one of the
two old pages or changed since, 12 failed with the direct path on: far fewer than
the forecast below, as only the fights opened by the Tower itself go direct.

- 9 pressed "Enter Battle" themselves: they now press it only when it is there.
- 1 (`dec_review_fight`) lost its press to a boss's entrance, which now takes
  the first tap: `dec_fight_harness` presses again.
- 2 stay red because of the page itself, with the direct path on or off:
  - `tower_weather_bars`: at 360x640 the first foe's plate lies 21 px over the
    sky's name before the first roll (the back arrow pushes the name down).
    Green on main.
  - `tower_cleared_rest`: the health bar by the fire overflows its 88 px when
    letters are wide; with the game's font, from enlarged text x1.3
    (100/113: 7.5 px too wide). A `FittedBox` is enough.

All of it is on `claude/qa-direct-kill`. What follows is the forecast made
before the page existed.

The fire's banner opens the fight waiting on Roll; the floor page and the page
before the fight go. This is what that does to the tests.

**How it was measured.** All 783 test files were run on 2.10.515 with a mark
printed each time one of the two pages is drawn. 133 files draw the page
before a Tower fight, 121 the floor page, 195 at least one of the two.
The 133 were then run on `claude/core-direct` with a throwaway change (never
pushed) that starts the Tower's fight by itself: 54 failed, and all 54 pass
without the change.

## The page before the fight

**Already moved** (`claude/qa-direct-kill`): `carver_harness`,
`dec_fight_harness`, `support/tower_foes_turn` and the QA files open the fight
with or without the page. 54 failing files become 18. The 56 files that use
them also pass with the page still there.

**Left for their owners** (18). Most only press "Enter Battle" themselves: press it only
when it is there (`FightPageDriver.enter()` does that already).

- **Core** (5): `tower_fight_plates`, `tower_fight_session`, `tower_rules13`,
  `tower_story_anomaly`, `tower_warden_win`
- **UX** (8, the button only, as far as the error says): `ux_boss_hero_plate`,
  `ux_feedback_header`, `ux_fight_mark_legend`, `ux_panel_fx_keys`,
  `ux_tower_newcomer`, `ux_fight_face_tip`, `ux_tower_die_chip`,
  `ux_tower_discovery_fight` (the last three hide their first error behind
  their own `FlutterError.onError`)
- **UX, to read rather than patch** (5):
  - `ux_tower_prefight_chips`: checks the page that goes. Its rules chips and
    mana note need a new home, or the test goes with them.
  - `ux_tower_caps_fight`: snow on the page before the fight; keep the board's half.
  - `ux_tower_no_retreat`: Back is refused only after the first roll now.
  - `ux_fight_turn`: an ambush's first throw comes as the page opens.
  - `ux_foe_tops`: three foes at 360x640, a plate 1.5 px too low (175 for
    173.5). Not explained: check whether it is a real overlap.

The story's fights keep their page: 98 files draw it and must not change.

## The floor page

Not tried by experiment: what replaces it is UX-3's to draw. Read from the
code, so a guide and not a verdict.

**Press its Fight button by name** (58): these break if `tower_fight` goes.
The cheapest way through is to keep that key on whatever opens the fight.

- **Core** (9): `descent_ambush_told`, `tower_auto_roll`, `tower_climb`, `tower_empty_face_fight`, `tower_event_cards`, `tower_fight_plates`, `tower_parley_card`, `tower_store_cards`, `tower_weather_bars`
- **UX** (31): `ux_armour_chip`, `ux_boss_hero_plate`, `ux_boss_scene`, `ux_colossus_b`, `ux_colossus_fit`, `ux_colossus_page`, `ux_dice_board`, `ux_die_tag_hint`, `ux_event_modal_screen`, `ux_feedback_header`, `ux_fight_face_tip`, `ux_fight_mark_legend`, `ux_fight_turn`, `ux_foe_dice_screen`, `ux_hp_display_giant`, `ux_hp_display`, `ux_panel_fx`, `ux_tower_bonfire`, `ux_tower_die_chip`, `ux_tower_discovery_fight`, `ux_tower_discovery`, `ux_tower_door_open`, `ux_tower_door_step`, `ux_tower_kept_strip`, `ux_tower_landing_one_choice`, `ux_tower_newcomer`, `ux_tower_no_retreat`, `ux_tower_panel_layouts`, `ux_tower_short_board`, `ux_tower_storm_line`, `ux_tower_targeting`
- **QA** (18): `qa_fight_health_shown`, `qa_fight_page_signs`, `qa_fight_shield_shown`, `qa_tower_app_kill`, `qa_tower_arrival_stays`, `qa_tower_back`, `qa_tower_boss_win`, `qa_tower_coins`, `qa_tower_december_core`, `qa_tower_distinct_foes`, `qa_tower_event_over_pouch`, `qa_tower_face_confirm`, `qa_tower_fight_crowd`, `qa_tower_popins`, `qa_tower_preview_true`, `qa_tower_season_layer`, `qa_tower_sky_draws`, `qa_tower_weather_layer`

**Name the floor screen without pressing Fight** (38): safe if
`TowerFloorScreen` stays as the fire's host; otherwise to read one by one.

- **Core** (6): `dec_review_climb`, `dec_review_core_lines`, `descent_store_tap_through`, `tower_cleared_rest`, `tower_elite_chip`, `tower_resume_held`
- **UX** (27): `ux_descent_entry`, `ux_die_disc_skill`, `ux_feedback_notes`, `ux_gear_replace_screen`, `ux_tower_ambush_flow`, `ux_tower_ambush_tag`, `ux_tower_arrival`, `ux_tower_back_closes`, `ux_tower_bookmarks`, `ux_tower_check_flow`, `ux_tower_clear_numbers`, `ux_tower_die_faces`, `ux_tower_door_double_tap`, `ux_tower_fight_no_ink`, `ux_tower_heat_screens`, `ux_tower_inventory`, `ux_tower_loot_table`, `ux_tower_panel_tabs_fr`, `ux_tower_place_skill`, `ux_tower_popins`, `ux_tower_rules4`, `ux_tower_setback_card`, `ux_tower_small_screen`, `ux_tower_vica`, `ux_tower_weather_once`, `ux_tower_weather_tag`, `ux_turnable_die`
- **QA** (5): `qa_descent_boss_words`, `qa_tower_ambush`, `qa_tower_dice_tab_skill`, `qa_tower_place_skill_faces`, `qa_tower_second_test`

**Only pass through, by a helper** (25): helpers to change first are
`support/tower_playthrough`, `support/tower_transitions`,
`support/fight_stills`, `support/tower_foes_turn`.

- **Core** (1): `tower_screens`
- **UX** (8): `ux_tower_cards`, `ux_tower_climb_same`, `ux_tower_descent_again`, `ux_tower_hurry`, `ux_tower_spells_carver`, `ux_tower_spells_empty`, `ux_tower_spells_tab`, `ux_tower_tap_skip`
- **QA** (16): `qa_fight_which_page`, `qa_skill_no_lines`, `qa_tower_climb_again`, `qa_tower_die_bag`, `qa_tower_empty_table`, `qa_tower_fight_read_real_dice`, `qa_tower_fight_read`, `qa_tower_foes_turn_actions_real_dice`, `qa_tower_foes_turn_actions`, `qa_tower_foes_turn_roll`, `qa_tower_ink_360`, `qa_tower_ink_412`, `qa_tower_ink_screens`, `qa_tower_no_old_frame`, `qa_tower_pick_before_ambush`, `qa_tower_resume_no_reroll`

