# Tower signals: before and after

One board for the manager before the PR: `board.png`.

| Issue | What changed | Where |
|---|---|---|
| #1849 | A foe that flees shows "Flees!", runs off and keeps a "Fled" tag; one line on the board when a pack breaks. Tower and Descent fights only. | `lib/widgets/foe_flight.dart`, a few lines of `fight_board_view.dart` |
| #1850 | A foe that freezes reads "FROZEN", not "FROST MELTED"; the Chill and Shock pop-in no longer counts 1048576 turns. | `lib/widgets/pool_meter.dart`, `fight_board_view.dart` |
| #1842 (one line) | A boss at full Frost that does not freeze shows "Resists!". | `lib/widgets/effect_word.dart`, `fight_effects.dart` |
| #1855 | A race won is told above the fork's doors; a Warden beaten gets one line with what it paid. | `tower_door_step.dart`, `tower_warden_word.dart`, two insertions in `tower_offer_view.dart` |
| #1729 | The stall says why it refuses: coins short, or health full, bag full, nothing to fuse or rank. The price is red only when coins are short. | `tower_store_refusal.dart`, two lines of `tower_store_menu.dart` |

No rule, number or id changed. The pictures come from widget tests
(`test/tower_signals_test.dart` with `UX_SHOTS=<folder>` for the two pages; the
fight, the stall and the Frost label from throw-away tests), not from a phone.
The pop-in's turn count is a code change with no picture: no test stages a
Chill on a foe.
