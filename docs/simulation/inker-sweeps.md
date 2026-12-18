# The Inker's sweeps (the rogue)

The numbers behind `docs/proposals/inker-skills.md`, as `carver-sweeps.md` holds the
warrior's. Every cell: QA's seeds (2001 on), the Tower with every unlock, rogue only;
**careful** = greedy cards at Heat 0 / Heat 3, 1,500 climbs; **fresh** = no unlock,
1,000 climbs. Sweep switch: `TOWER_SWEEP_INKER` (qa_tower_sweep_test.dart).

**Targets:** careful about 15 % / 5 % (±3); fresh floor 14 to 15.

| Cell | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| **Today's rogue** | 10.1 % | 2.5 % | 11.8 |
| *The shadow* (`shadow`): Flurry's second hit is the face rolled away | 8.4 % | 1.9 % | 11.6 |
| the shadow, fishing for it (`shadow,fish`) | 6.1 % | 1.4 % | 11.3 |
| *Sharpen* (`sharp=10`): +10 % critical chance a reroll | 11.7 % | 3.0 % | 12.1 |
| Sharpen, rerolling every face (`sharp=10,fishall`) | 3.3 % | 0.9 % | 9.8 |
| **Edge**, top 3 (`edge=3`) | 18.1 % | 4.7 % | 13.3 |
| Edge 3, fishing for Edge (`edge=3,fish`) | 12.3 % | 2.9 % | 12.6 |
| Edge, top 4 | 16.3 % | 4.1 % | 12.9 |
| Edge 4 + Quick Hands, Low Blow (20 %), Twist the Knife | 23.3 % | 6.8 % | 13.9 |
| Edge 3 + the three starters | 27.6 % | 7.8 % | 14.4 |
| Edge 4, no Quick Hands | 21.2 % | 5.3 % | 13.4 |
| Edge 4, no Low Blow | 19.3 % | 4.7 % | 13.4 |
| Edge 4, no Twist the Knife | 22.1 % | 6.7 % | 13.8 |
| Edge 4, Low Blow 10 % | 19.9 % | 6.0 % | 13.6 |
| Edge 5, the three starters (Low Blow 20 %) | 20.4 % | 4.3 % | 13.5 |
| **Edge 5, the three starters, Low Blow 10 %** (built) | **17.9 %** | **4.5 %** | **13.2** |
| the same, the fight opens at 1 Edge (`open=1`) | 18.3 % | 4.5 % | 13.3 |
| the same, opens at 2 | 20.8 % | 5.0 % | 13.6 |
| + Venom (an Edge strike poisons 2 for 2 turns) from floor 3 | 20.1 % | 4.8 % | 13.7 |
| + Venom from floor 3, Sly (Quick Hands twice) from 6 | 21.1 % | 4.7 % | 13.7 |
| + Venom at 1 poison, floor 3 | 19.7 % | 4.1 % | 13.4 |
| Edge 5, Quick Hands and Twist only, Venom from 3 | 18.9 % | 4.4 % | 13.5 |

Fishing hurts the rogue (its faces matter more than the warrior's): the careful
rogue is the bot's own rerolls.

**Confirmed at 4,000 seeds** (fresh 2,500), v2.10.366's build (`TOWER_SWEEP_INKER=on`,
the live numbers of `inker_core.dart`; at 1,500 seeds it gives exactly the built cell
above):

| | Careful H0 | H3 | Fresh floor |
|---|---|---|---|
| Today's rogue | 10.6 % | 2.4 % | 11.9 |
| **The Inker** | **18.4 %** | **5.5 %** | **13.1** |

The careful rogue sits on the band's top (0.4 over, within noise at 4,000 seeds). The
fresh floor stays about a floor under its target: no lever tried moved it without
lifting the careful player more (the fresh rogue dies on floors 10 to 14, where the
Edge strike's two criticals are already in reach of the careful one).
