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
