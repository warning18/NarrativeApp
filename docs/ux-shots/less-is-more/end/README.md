# End of the climb: less is more

Question the screen answers: **"What did I get, and do I go again?"**

Before (real code, 384 wide): the whole screen is 2600 px tall at 1.0 scale, three phone screens, and the buttons sit under the cards (on a death, the recap panel adds more above). After (real code, a prototype not shipped): first screen only, buttons pinned, detail folded.

| Element | Verdict | Why |
|---|---|---|
| Band: "Floor 12 of 30" + the line | KEEP | where it ended, the one thing to read first |
| Close-call / fight-left / old-rules line | ONLY WHEN IT MATTERS | already conditional |
| Recap panel (what killed me, hint) | KEEP on a death | the decision for the next climb; stays above the fold |
| Red plate "You earn 22 Ash Marks" | KEEP | the reward |
| "0 Ash Marks · Best floor 0" | KEEP (one line) | the bank |
| Tally: Floors / Wardens / Bosses / Refusals / banked / coins left | ON TAP ("Details") | arithmetic behind the plate |
| Heat lines | ONLY WHEN IT MATTERS | a new level opened / won |
| Mastery card (+18, bar, next rank) | ON TAP, one-line summary when a rank is gained | |
| Clan favour card (3 bars) | ON TAP | |
| Climb again, same hero | KEEP, pinned, primary | the next action |
| Climb again, other hero | KEEP, pinned | |
| Marks | MERGE into a small pinned row | |
| Back to the menu | KEEP, pinned, plain | |

Gain: three screens to one; the way on never scrolls away. Already right: the band, the red plate, the painted plate behind.
Limits kept: no information a decision needs is lost (Details is a visible row with a chevron); original pixel look unchanged.
Note: the harness run has no killer, so the recap panel is not drawn here.

## Round 2 (real code, not shipped): the Manager's five points
Files `board-end-en-384.png`, `board-end-fr-360.png` (today, new death, new win) and the single stills `end-*`.
1. Death with its recap (killer, place, tags, the one hint; the last blows and potions left are inside Details) and a win: one screen at 384 and 360, English and French.
2. The bank line shows the total after the gain ("160 Ash Marks · Best floor 12") right under the red plate.
3. Outside Details only when it happens: a gold line for a mastery rank gained, a clan rank reached, a Heat opened. Otherwise nothing.
4. Marks shows a gold number (what can be bought now: unlocks, perks, trims) only when it is above 0.
5. The buttons share one width (the main one full, the two others half each, same height); the snow now falls behind the band, the cards and the buttons (the page takes the flakes over, as the fight does).
Words and numbers on the first screen, death: today 31 words + 11 numbers before the buttons appear (and the buttons are on the third screen); new: 38 words + 7 numbers, buttons included, nothing below.
Note: the enemy in the death picture reads "tower_slum_thug" only because the test harness has no enemy names loaded.
