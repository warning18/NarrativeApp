# The one fight page: what must stay true

For the new page of every Tower and Green Descent fight (UX-2, side view, the
die in a strip at the bottom). Same rules, strictly turn by turn; story fights
do not change. Written as what a player sees and what the fight does, not as
widgets, so the page can be built freely.

Checked on UX-2's branch by `test/qa_fight_page_parity_test.dart` (**P**: a
machine compares it with today's page), by a guard already in the suite
(**G**), or by hand with `hand-check-fight-page.md` (**H**).

## A. The same fight (P)

One fight, one seed, the same presses, on today's page and on the new one: the
same diary. The diary is every round's dice, every blow (who, on whom, how
much, critical, dodge), every tick and status, in order, then the health, the
mana and the potions left, the win or the loss.

| | Case |
|---|---|
| A1 | the five callings, against one foe, two foes, three foes |
| A2 | the guardians: Tower 5, 10, 15, 20, 25, 30; Descent 6, 12, 18, 24 |
| A3 | an Elite, a pack with a leader, a rival |
| A4 | an ambush (the foes strike first), and the Spare die rolled as the fight opens |
| A5 | weather and an anomaly on the floor |
| A6 | reroll, a die kept, a target changed, a potion, an antidote, a spell, a Fury art |
| A7 | hurried by taps, or never touched: the same diary |
| A8 | a win, a loss, a foe that flees (Skittish, wavering, a pack that breaks) |
| A9 | Reduce Motion, and each dice speed: the same diary |

## B. Turn by turn

| | Case | |
|---|---|---|
| B1 | Roll does nothing until every foe still standing has acted: pressed at any moment of their turn, no die moves | G |
| B2 | the same for a spell, an art, a potion, an antidote, a target | G |
| B3 | nothing acts between Confirm and the foes' turn (#1812) | G |
| B4 | one foe acts at a time, and it is clear which one | P, H |
| B5 | a tap may hurry, but every blow shows for 0.6 s at least and a press never carries over to Roll or Confirm (2.10.460) | G |
| B6 | the last reroll plays by itself, as today | P |
| B7 | on an ambush, Roll waits for the foes | G |

## C. Nothing happens unseen

Each of these has something on the screen when it happens, not only in the log.

| | What happens | Must be seen |
|---|---|---|
| C1 | a blow, a critical, a dodge, a parry, a block, a splash on the others | its number or its word, on the right figure |
| C2 | Poison, Burn, Chill or Frost, Charge, Stun, Shocked, Frozen, Weaken, on a foe **and** on the hero | a mark that stays while it lasts, its count, its text on a tap |
| C3 | a tick of Poison or Burn; a Burn put out; ice that shatters or melts | its number or its word |
| C4 | a boss that resists Frost or Charge | a word (today: nothing, #1842) |
| C5 | a wind-up begun, held, broken, and the big hit that follows | before it lands, with its figure ("Big hit! this turn") |
| C6 | a foe that heals, raises its guard, rallies, tampers with a die | which foe, what, how much |
| C7 | a foe that flees, and a pack that breaks | the foe, and why (today: the log only, #1849) |
| C8 | a boss's new phase, with its new move on its die (#1825) | yes |
| C9 | the hero's bar for the five callings: Fury, ink and Frost, Edge, Fire, Aim; full, spent, scattered; the arts and starters, ready and used | yes |
| C10 | a spell cast, its cost, a line paid in health (#1853) | yes |
| C11 | a potion, an antidote, a heal, health past full for the Kindler | its number |
| C12 | the foe's weakness and known resistance; the coming loss on its bar, equal to what lands (#1848) | yes |
| C13 | what a foe is about to do, as far as Perception reads it; "?" when it does not; never more than it reads | yes |
| C14 | the sky, the anomaly, the place's rule, a curse, a silence, a Hex | yes |
| C15 | the execute line, a yield, the Tide | yes |
| C16 | a win (what it brings), a loss (what killed), a rival's round count | yes |
| C17 | the foes' names, whole or cut with "…"; "+n" when marks do not all fit | yes |

## D. Every size

360x640, 360x740, 412x860 and 320x640; English and French; text 1.0, and 1.3 at
360x640. In each: no overflow, the whole die and its number, Roll, Reroll and
Confirm in full, three foes told apart, the hero's health.

| | Case |
|---|---|
| D1 | three foes with long French names, all carrying three marks or more |
| D2 | a giant: Bone Keeper, Waking Finger, Strand Colossus. Its head and its bar on screen |
| D3 | the Gardener, the Void Sovereign (two figures, one bar) |
| D4 | the Drawer: ink, starters, passives, spells, all on one page |
| D5 | a die of twelve faces; a long face name in French |
| D6 | a fighter at the hero's side, once the clan fighters exist (none in the Tower today) |

## E. What else lives on this page

| | Case | |
|---|---|---|
| E1 | the log, the leave question, the feedback note, the help sheets | H |
| E2 | Vica's lessons point at things that exist (weak, foe's die, starters), and the practice fight | G, H |
| E3 | closed in the middle of a fight, opened again: the same fight from its start, the same dice (2.10.436) | G |
| E4 | the win button only for who turned edit mode on (#1841) | G |
| E5 | a screen reader hears the die, its face, each foe's health and what it is about to do | P |
| E6 | nothing moves for ever under Reduce Motion | P |
| E7 | a **story** fight: not one pixel moved | H |

## What the check needs from the page

1. The fight still publishes on `fightEventsProvider` and still lends its
   snapshot to `fightSnapshotProvider`. They are the diary.
2. The words on the buttons stay those of the strings: Roll Dice, Reroll,
   Confirm, Enter Battle. The check presses what a player reads.
3. If a gesture changes (keeping a die, aiming, opening the spells), only
   `test/support/fight_page_driver.dart` is changed, with it.
4. The guards marked **G** read some keys: `foe_turn_banner`,
   `foe_die_acting_<foe>`, `die_cube_<id>`, `spells_button`, `foe_dice_tray`.
   Keep the key on whatever plays that part, or tell QA what replaces it.
