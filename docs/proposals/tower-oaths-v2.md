# Tower oaths, second version: a gain, a cost, and they grow

A proposal (Core, 29 December 2026). Nothing is built yet, and no number here
has been measured. It answers the user's note from floor 10 of a 2.10.548
climb: "We don't understand what the oath gives. I think we could review it
to make it more interesting and maybe change a bit the way the player plays,
with a pro and a con. Also the oath should grow maybe?"

## 1. What an oath gives today

| What | How much | How often the player sees it |
|---|---|---|
| The clan's die, in the bag | one die | at once |
| +1 on that die's faces of value 1 to 3 (Resonance) | about +1 a face | every roll of that die, but never told |
| Half price at that clan's stall | salve 4→2, potions 5→3, boon 15→8 | stalls are 5 % of the quiet floors, and only 1 clan in 6 is yours |
| That clan's parley lets you pass, no roll | 100 % | parleys are 15 % of the quiet floors, 1 clan in 6 |
| Favour between climbs | +3, +2 a boss, +5 at the top | after the climb |
| **Cost** | "only one oath a climb" | it costs nothing in play |

The card reads "Gain: the clan's die, a free parley, half-price stalls. Cost:
only one oath a climb." The die is the only thing that shows. Half price and
the free pass come up on maybe one floor in fifty, the +1 is never told, and
the cost is not really a cost. So the user is right: you swear, and nothing
you can feel changes.

## 2. The proposal in one line

Each oath gets **one gain and one cost that change how you fight**, each told
in one short sentence. The gain **grows twice**, at the guardians of floors
15 and 25. The cost stays the same. The clan's die stays as the oath's
welcome gift.

## 3. The six oaths

| Clan | Gain (I → II → III) | Cost (stays) | How it changes play | Fits |
|---|---|---|---|---|
| **Dominion** (lamps, order) | Your Attack faces hit +1 (+2, +3). | You roll twice a round, not three times. | Hit hard, but take what the dice give you: less fishing for the right face. | warrior (Carver), ranger (Tracker) |
| **Vigil** (the watch) | At the start of each round, heal 2 (3, 4). | Your hits deal 1 less. | Slow and sure: long fights are fine, quick kills are gone. | cleric (Kindler), warrior |
| **Compact** (stone, traps) | When you block, the foe takes half the blocked damage (two thirds, all of it). | Your Heal faces heal half. | Turtle: Defend faces become your attack, and you stop counting on heals. | warrior, ranger |
| **Mire** (venom, the wilds) | Every hit you land poisons for 1 (2, 3). | You start each fight with 1 poison on yourself. | Poison everything, then outlast it: short fights favour the foe, long ones favour you. | rogue (Inker), ranger |
| **Crows** (the tally) | Your momentum builds twice as fast (and stays at its top for one hit, then two). | A hit you take ends your momentum. | Strike in a streak and never get hit: dodge, block, then burst. | rogue, mage (Drawer) |
| **Penitents** (bone, devotion) | Spells cost no mana (and +1 power, +2 power). | Each spell costs 2 health. | Cast all you like, paid in blood: you decide when health is worth a spell. | mage, cleric |

Every calling has two or three oaths that fit it. A climb's pool is still the
clans behind its race and calling (tower_clans_open.dart), so a player is
offered oaths that suit them most of the time.

### What the card would read (English)

The oath card and the Swear screen show the same lines:

> **Oath of the Dominion**
> **+** Your Attack faces hit +1.
> **−** You roll twice a round, not three times.
> Grows at floor 15 and floor 25.
> Their die: Lantern die.

Once sworn, the floor panel shows the oath's line with its level: "Dominion II:
Attack faces +2 · two rolls a round". At floors 15 and 25 the win screen says
"Your oath grows: Attack faces +2."

French follows the same pattern. Narrative writes the wording for both
languages; the lines above are only Core's draft.

## 4. What to drop

- **Half price at the clan's stall** and **the free parley pass**: drop them
  from the oath. They come up too rarely to feel, and they need a long
  sentence. Clan rank 2 and 3 keep their own parley and bargain perks
  (tower_clan_rank.dart), which are earned between climbs.
- **Resonance** (+1 on the die's low faces): fold it into the die's own
  faces, so the die simply shows its real numbers. Nothing hidden.
- **"Only one oath a climb"** as the cost: it stays a rule, but it is no
  longer the card's cost line. The card names a real cost.
- Kept: the clan's die, favour between climbs, the floor-15 late oath, and
  starting sworn at clan rank 4.

## 5. Numbers: a first guess

| Oath | I | II | III | Cost |
|---|---|---|---|---|
| Dominion | Attack +1 | +2 | +3 | 2 rolls, not 3 |
| Vigil | heal 2 a round | 3 | 4 | hits −1 (never below 1) |
| Compact | thorns ½ of the blocked damage | ⅔ | all | Heal faces ×½ |
| Mire | 1 poison a hit | 2 | 3 | 1 poison on yourself at the start |
| Crows | momentum ×2 | ×2, kept for 1 hit | ×2, kept for 2 hits | a hit taken ends it |
| Penitents | spells cost 0 mana | +1 power | +2 power | 2 health a spell |

These are aimed at "a sworn climb wins about as often as today's sworn
climb", within 1.5 points on average and per calling. The cost lines are
meant to bite. If an oath comes out too strong, I would raise its cost
before lowering its gain, so the choice stays a real choice.

## 6. What the simulator must check before any build

1. **The bot must play each oath.** It needs a rule for when to take a
   Penitents spell, and how to use two rolls under Dominion. Without that,
   the figures measure the bot's mistakes, not the oath.
2. **Win rate per calling and per oath**, paired seeds, against today's oath:
   new player and every unlock, Tower and Descent. The target is within 1.5
   points on average, with no calling moving more than 1.5 without the
   user's yes.
3. **No oath dominates.** For each calling, the best oath should not beat the
   worst by more than about 5 points. Otherwise everyone takes the same one.
4. **The cost really costs.** For each oath, a run with only the cost should
   lose clearly, and a run with only the gain should win clearly. If either
   is near zero, that line isn't doing anything.
5. **Growth.** The win rate from floor 15 to 30 with II and III, against I
   held all the way: growth should be felt, not decide the climb on its own.
6. **Fight length and health.** Vigil and Mire make fights longer, and
   Crows and Dominion shorter. Check the rounds per fight and the health
   left after each guardian, so no oath makes a floor last too long.
7. **Sworn share.** How many climbs swear, before and after. Before the
   late oath about one climb in five never swore (tower-oath-floor15.md);
   a real cost may make some players say no, and that is allowed.

## 7. What it would take

- Core: six effects in the fight (four have a hook already: the rolls in a
  round, poison, the ward's bite, momentum; the per-round heal and the spell
  price are new), the levels at 15 and 25, a rules bump (new climbs only),
  the bot's play, and the measure above.
- UX: the card's two lines and the level on the floor panel.
- Narrative: the wording, in English and French.
- About two Core PRs: the effects behind a switch with the measure, then
  turned on once the user says yes.
