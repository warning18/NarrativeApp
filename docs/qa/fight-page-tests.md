# The tests that assume today's fight page

24 December 2026. How the list was made: the 203 test files that open a fight
or name one of its controls, run twice on `claude/ux-2-colossus` (22bdcf445),
with the new page on (`--dart-define=SIMPLE_FIGHT=true`) and off. **120 tests
in 54 files pass with it off and fail with it on.** No test fails the other
way round. A story fight keeps today's page, so its tests are not here.

What each needs is one of three things.

## A. A rule: only the presses change

The test plays a fight and checks a rule. It finds Roll, Reroll and Confirm by
their words. It goes through `test/support/fight_page_driver.dart` and keeps
every one of its checks.

| File | What it checks |
|---|---|
| `carver_core`, `inker_core`, `kindler_core`, `tracker_core` | each craft's meter as a face lands |
| `carver_bastion`, `carver_starters`, `tracker_warning` | Brace, Blood Price, the warning at 5 Aim |
| `ux_core_pop`, `ux_fury_bar`, `ux_payoff_preview`, `ux_core_starters_locked` | the notch's pop, the bar, the preview, the arts |
| `foe_real_dice_view` | the foe throws, acts, then Roll |
| `tower_auto_roll` (4 tests) | the first roll made for the player |
| `tower_warden_win`, `qa_tower_boss_win`, `qa_tower_coins` | a win lets the hero out and pays |
| `qa_tower_app_kill`, `qa_tower_event_over_pouch`, `qa_tower_face_confirm` (3) | a killed app, the pouch, the Tower Face |
| `qa_chapter_goals_flow`, `tower_story_anomaly` | what a Tower fight must not do |
| `qa_tower_foes_turn_roll` (4), `qa_tower_foes_turn_actions` (4), `..._real_dice` (4) | no roll, spell or potion in the foes' turn |
| `ux_fight_turn` (4), `ux_tower_tap_skip`, `ux_tower_tap_to_land` | the turn's order and pace, the hurrying tap |
| `ux_tower_targeting`, `ux_tower_no_retreat` | aiming a die, no retreat |

## B. A reading: the rule stays, the place on the page changes

The player must still be able to read it. The driver says where; the numbers
expected stay the test's own.

| File | What must stay readable |
|---|---|
| `qa_tower_fight_read` (19), `..._real_dice` (17) | the blow to come, what gets past the armour, poison, stun, weaken |
| `qa_tower_anchors` (4), `qa_skill_no_lines` (2) | hits land on the figures, no stray lines |
| `qa_tower_fight_weather`, `qa_tower_weather_layer`, `qa_tower_season_layer` | the weather never hides the controls |
| `ux_armour_chip`, `ux_fight_mark_legend`, `ux_foe_dice_screen` | the armour, the marks explained, the foes' dice |
| `ux_fight_face_tip`, `ux_tower_die_chip` | what a face does |
| `ux_tower_newcomer`, `ux_tower_discovery_fight`, `ux_feedback_header` | a first climb's lighter page, the notes button |

## C. Today's page itself

They measure the panels of today's page. They have no meaning on a page with
no panels. Their owner (UX) decides: they go with the panels, or stay on the
old page for as long as a switch can show it.

`tower_fight_plates`, `ux_tower_panel_layouts` (6), `ux_tower_kept_strip`,
`ux_tower_short_board`, `ux_dice_board` (2), `ux_die_tag_hint` (2),
`ux_boss_hero_plate`, `ux_boss_scene` (3), `ux_panel_fx`, and on UX-2's branch
`ux_colossus_page` (3, its "off" cases).

No test of A or B may be dropped with the old page: what it protects has to be
true on the new one.
