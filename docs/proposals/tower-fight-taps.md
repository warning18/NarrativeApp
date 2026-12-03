# Tower fights: fewer taps a round (F8)

**Ask (the user, through the manager, 3 December 2026; QA's numbers, `docs/qa/tower-transitions-2.10.113.md`):** a won climb is about 800 taps. About 530 of them are in fights, at 2.66 taps a round: Roll, its rerolls, then Confirm. Cut that without losing a real choice.

**Status:** design only, no code.
- Each option sits behind its own switch, off at first, saved per climb like the doors.
- UX draws the one or two the user prefers as picture strips, under `docs/proposals/tower-fight-taps/`.

## How a round goes today

The code is `fight_rounds.dart`, `_rollDice` and `_confirmRoll`.
1. **Roll dice.** The hero's die shows a face. This tap is never a choice: every round starts with it.
2. **Keep or reroll, up to `maxRollsPerTurn` = 3 rolls in all.** Tap the die to keep it, or Roll again. The third roll locks in and resolves by itself, so there is already no Confirm there.
3. **Confirm.** The kept face plays, then the foes' turn.

Mean: 1 Roll + 0.66 rerolls + about 1 Confirm = 2.66 taps a round, over about 200 rounds in a won climb.

The real choices in a round are:
- whether to reroll, and which die to keep (one die in the Tower: the hero fights alone);
- the target, with several foes;
- a potion;
- a nudge (Luck).

## The options

| # | Option | Taps a round | Taps saved in a won climb | Real choice lost | Risk | Switch |
|---|---|---|---|---|---|---|
| A | **The first roll is automatic.** Each round opens with the die already rolled; the player keeps (Confirm) or rerolls. | 2.66 → 1.66 | about 200 (25% of the climb) | none: the first Roll never was one | Low. A potion or a nudge before rolling is still possible during the reroll step; a round never rolls under a modal | `towerAutoFirstRoll` |
| B | **Keep is a tap on the face.** No separate Confirm: tapping the shown face plays it; Roll rerolls. The Confirm button goes. | same count, but one place to tap, not two buttons apart | about 0 taps, but less travel | none | Low. A misread face plays at once (Confirm was the undo); keep a short hold-to-cancel beat | `towerTapFaceToKeep` |
| C | **Auto round on easy fights.** A "fast" toggle on the fight screen. The bot's own keep/reroll rule (`towerBotRollBest`, the simulator's) plays each round until the hero drops below 50% health, a foe telegraphs a big blow, or the player taps the board. It is the story's quick resolve (`fight_quick.dart`), opened to the Tower; today `lossContinues` keeps it out. | about 0 while on | up to 200+ on revisits and the Stairs | the keep/reroll choice, only while the player leaves it on | Medium. The bot keeps worse faces than a careful player, so it stops on danger, never on a boss or warden floor, never at Heat 4 or 5 | `towerFastRounds` |
| D | **No reroll worth taking: the round plays itself.** When the shown face is the best the die can give for this round (its top attack against a foe in reach, or a heal at low health), Confirm is skipped. | 2.66 → about 2.3 | about 70 | almost none | Medium. "Best" must be cheap to compute and obvious to the player, or it reads as a surprise | `towerAutoKeepBest` |

**Recommendation: A, then C.**
- A alone takes about a quarter of all the climb's taps, with nothing lost and little risk.
- C turns the dull fights (revisited floors after a fall, the Stairs' small foes) into a few seconds, while the boss and warden floors stay hand-played.
- B is cheap to add with A if UX likes the single target.
- D is the riskiest for the least gain; keep it for later.

With A and C, a won climb should drop from about 800 taps to roughly 450–550, depending on how often C is left on. QA's harness can measure the real number: same climbs, switches on.

## Where it lives
- **A, B and D** are fight-screen behaviour: `fight_rounds.dart`, `fight_controls.dart` and `fight_view.dart`. The rules files are Core's and the controls UX's, so one PR each, Core first, with the switch read through `EncounterModifiers` (Tower only).
- **C:** Core adds the Tower's eligibility (`towerFastRoundsOffered`: no boss or warden, health above 50%, Heat 3 or less) and reuses `quickResolve`'s loop with the Tower bot's keep rule. UX draws the toggle and the stop beat.
- The simulator plays rounds unchanged: the bot already does what A and C do.

## Back during a fight
It is intended. The Tower has no retreat: once a fight's first round begins, it is won or lost (`tower_fight_launcher.dart`; `PopScope(canPop: !_started)` in `fight_screen.dart`). Before the first roll, Back leaves with the floor unfought.

QA saw four Back presses with nothing shown. Proposal: on a Back during a begun Tower fight, a short line ("No retreat in the Tower") instead of silence. UX's look; the string is Narrative's.
