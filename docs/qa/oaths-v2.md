# The five new oaths, played (rules 38)

29 December 2026. Core's branch `claude/core-553` at `fe2b25be0`, not merged.
The user asked for a playthrough before deciding.

## In short

**Keep Dominion and Crows, change Vigil, Mire and Compact, drop none.** That
was the first pass; with Core's new numbers Vigil and Mire are keeps too: see
[Final advice](#final-advice).
None of the five broke a climb. The bigger problem is the screen: it doesn't
say what an oath does, and under Vigil and Compact it announces blows that are
too strong. A player can't judge these oaths until that is fixed.

| Oath | Gain felt? | Cost felt? | Changed the choices? | Clear on screen? | Feel | Advice | One proposal |
|---|---|---|---|---|---|---|---|
| **Dominion** | Yes, a little, on every blow | Yes: "Reroll (1)" on the button | Yes: fewer rerolls, first faces kept more often | Half: the higher blow and the reroll count show, the reason doesn't | Simple, quick | **Keep** | Add "+1 Dominion" beside the blow, so the gain is seen |
| **Vigil** | Yes, in long fights: health climbs back each round | Yes, hard on the first floors (a blow of 8 becomes 5) | Little: same faces, longer fights | No: the blow announced is 3 too high | Safe, slow | **Change** | Let the cost grow with the gain: 1, 2, then 3 less a blow, not 3 from floor 1 |
| **Compact** | Hardly: a few damage a fight | Hardly: 2 less a blow | No: as many blocks kept as with no oath | No: the blow announced is 2 too high | Dull | **Change** | Send back more of the blocked blow (half, three quarters, all), so a block is worth choosing |
| **Mire** | Hardly on short fights, some on giants | No: about 3 health a fight | No | Half: the poison mark shows, not where it comes from | Flat | **Change** | Let the poison add up with each hit instead of staying at 1 or 2 |
| **Crows** | In the numbers yes: more critical blows | Not noticed | No: nothing tells you to protect it | No: Momentum shows nowhere on the fight page | Strong but invisible | **Keep** | Show Momentum as a small gauge on the fight page |

The three proposals that change numbers need Core's simulator before anyone
adopts them. I haven't tried them.

The table and the climbs below are for Core's first numbers. The changed
numbers for Dominion, Mire and Crows are in
[Second pass](#second-pass-the-changed-numbers); they don't change the advice.

## What was played first, and how

- **By hand** (I chose every roll): eight fights. Vigil on floors 1, 15 and 20;
  Mire on 25; Crows on 20; Dominion and Compact on 16; no oath on 20. From
  floor 15 up these start from a saved climb, not from floor 1.
- **By a scripted player in the real app**: 28 climbs from floor 1 (14 pairings,
  2 seeds) and 14 more from floor 14 to 27, for the growth. About 740 fights.
  It reads the page, keeps good faces, rerolls poor ones and drinks when low.
  In the floor-14 runs a lost fight is counted as won at half health, so those
  runs say nothing about who survives.
- **By the simulator**: the cards and paths taken between fights, everywhere,
  and the climbs up to floor 14 in the second group. So this play can't say
  whether an oath changes the cards a real player picks.
- **Not played**: the Green Descent, the Tracker, a sworn climb begun under the
  old rules, any proposal above.

## Where the climbs ended

Floor of defeat on seed 1 / seed 2. All oaths sworn at floor 1.

| Calling | No oath | Sworn |
|---|---|---|
| Warrior | 21 / 17 | Dominion 20 / 17 · Compact 21 / 17 · Crows 21 / 17 |
| Mage | 21 / 14 | Dominion **30** / 14 · Mire 21 / 14 |
| Rogue | 21 / 11 | Vigil 20 / **17** · Mire **30** / 14 · Crows **29** / **17** |
| Cleric | won / 17 | Vigil won / 17 · Compact won / 17 |

Two climbs each is far too few to rank the oaths: one lucky fight moves a
climb by nine floors. For win rates, use Core's 3,200 climbs per calling
(`docs/simulation/oaths-v2-playthrough.md` on that branch). What this table
does show: for the warrior and the cleric, an oath changed almost nothing.

## Oath by oath

**Dominion** (warrior suits, mage doesn't). On the same dice the warrior's
Execute announced 20 with Dominion and 18 with Compact, and landed for 20. The
cost bites when the second roll is bad and there is no third: it used its last
roll in 27% and 37% of rounds. With no oath the third roll was used in about
15%. The mage did as well or better, though its spells don't get the bonus.

**Vigil** (cleric suits on paper, rogue doesn't). On the floor-20 giant I went
from 53 to 74 health and won in 14 rounds; with no oath it took 13. It is the
wrong way round for the cleric, who starts only one round in four or five below
full health: the heal is mostly wasted and the cost stays. For the rogue, hurt
in 63 to 88% of rounds, the heal works.

**Compact** (warrior suits, cleric doesn't). The warrior kept a guard face in
15% of rounds, sworn or not, so the oath doesn't make you play the block. What
it sends back about pays for the weaker blows, and the climbs end on the same
floor.

**Mire** (rogue suits, mage doesn't). On the floor-25 giant (240 health) the
poison took 2 a round however often I hit. I lost with 8 health left on the
giant, so it did count there. In ordinary fights the foe falls before it matters.
The mage kills with spells in a round or two and gets nearly nothing.

**Crows** (rogue suits, warrior doesn't). Rounds with a critical blow, against
the same seeds with no oath: warrior 14% against 6 or 7%, rogue 37% against 28%,
then 29% against 17%. That is a real gain, but in the hand fight I couldn't tell
the oath was there.

## What the screen gets wrong

![Start window, oath card, Vigil's blow announced, the same blow landed, Crows](oaths-v2/screens.png)

1. **Vigil and Compact announce too strong a blow.** Third and fourth pictures:
   "306→291" announces 15, and 12 lands. It can also promise a kill that doesn't
   come: the page said KO 54 times under Vigil and the foe lived 8 times, and
   once in 53 under Compact. Never under the other oaths or with no oath.
   (Recounted foe by foe; the first version of this report counted wrongly in
   fights with several foes.) The Vigil and
   Compact cost is taken in `_rollDamage`
   (`fight_dice_rules.dart:304`) and the preview doesn't count it.
2. **The oath card tells neither the gain nor the cost.** Second picture: a
   motto, the die, the standing.
3. **The start window is now false**: "its die is in your bag from the first
   floor". The die comes after floor 15.
4. **The growth is silent.** After the floor-15 guardian nothing says the oath
   grew or that a new die is in the bag. The die does arrive.
5. **Nothing recalls the oath** in the fight or on the Stats and Dice pages I
   opened.
6. **Momentum has no gauge on the new fight page.** Fifth picture: Edge is the
   rogue's own gauge, not Momentum.
7. **Two texts are missing** (read in the code): `tower_oath_thorns_log` and
   `tower_oath_mire_start_log` have no entry in `app_strings.dart`.

Points 1 to 4 should be fixed before the oaths reach players. Core has since
fixed 7. Its fix of 1 works for every calling but the rogue, whose blow is
now announced 3 too low under Vigil and 2 too low under Compact: the cost is
counted twice (`fight_queries.dart:696` at `080b15d54`). Fixed since on both
play branches; checked by hand on set B (`fb3712ae1`), three blows by the
rogue: two land exactly as announced, one takes 4 more. The same blow in the
same fight also took 4 more with no oath, so that isn't the oath's cost; I
haven't looked for its cause.

## Second pass: the changed numbers

Core's `claude/core-553-mix`: Dominion's skill blows +1/+1/+2 (not +1/+2/+3),
Mire starts with 2 poison (not 3), Crows' Momentum holds through 1/2/3 hits
(not 0/1/2). The same scripted player, the same seeds: 12 climbs from floor 1
and 6 from floor 14 to 27, at `0b3d5bb10`. By hand, one fight for each at
`080b15d54`: Dominion on floor 16, Crows on 20, Mire on 25.

| Oath | Floor of defeat, first numbers | Changed numbers | By hand |
|---|---|---|---|
| Dominion, warrior | 20 / 17 | 20 / 17 | The same fight, won in the same round; Execute 19, not 20 |
| Dominion, mage | 30 / 14 | 21 / 14 | not played |
| Mire, rogue | 30 / 14 | 30 / 17 | Lost to the giant again; I drank no potion this time, so not a comparison |
| Mire, mage | 21 / 14 | 21 / 14 | not played |
| Crows, rogue | 29 / 17 | 24 / 17 | The same fight, blow for blow; won |
| Crows, warrior | 21 / 17 | 21 / 17 | not played |

The two big moves (mage 30 to 21, rogue 29 to 24) are one climb each: chance as
much as the numbers. What does show is Crows with the warrior: a critical blow
in 23% and 17% of rounds, against 14% before and 6 or 7% with no oath. Holding
through one hit from the start is what makes Crows work for a calling that gets
hit. Mire's start with one poison less can't be noticed.

| Oath | Understood without help? | Cost felt? | Changes how you play? | Fun? | Advice |
|---|---|---|---|---|---|
| Dominion | Half: one reroll is shown, not why | Yes | Yes | Yes, simple | **Keep** |
| Vigil | No | Yes, too early | Little | Yes in long fights | **Change** |
| Compact | No | Hardly | No | No | **Change** |
| Mire | No | No | No | Little | **Change** |
| Crows | No | No | Not while Momentum is hidden | It could be | **Keep**, with the new holds and a gauge |

"Understood" is judged with today's old words on the oath card; it has to be
asked again once the card says the gain and the cost.

## Third pass: set B, Vigil and Mire

Core's `claude/core-553-b`: a Vigil hit costs 2, 3, then 4 as the oath grows
(not 3 all along); Mire's poison adds up with each hit, to 4 at most, and the
hero starts each fight with 3 poison. Core measured the larger Compact (half,
three quarters, all) as far too strong, so it is out.

Same scripted player and seeds, at `93024f7a1`: 8 climbs from floor 1, 4 from
floor 14 to 27. By hand: Vigil on floor 1, Mire on the floor-25 giant.

| Oath | First numbers | Mix | Set B |
|---|---|---|---|
| Vigil, rogue | 20 / 17 | not played | won / 17 |
| Vigil, cleric | won / 17 | not played | won / 17 |
| Mire, rogue | 30 / 14 | 30 / 17 | 30 / 11 |
| Mire, mage | 21 / 14 | 21 / 14 | 25 / 14 |

The rogue's Vigil climbs were played before the double-count fix: the page
announced its blows too low, so the scripted player rerolled more than it
should have. Don't read much into its win.

- **Vigil: set B feels better.** On floor 1 a blow of 8 lands for 6, not 5, and
  the first fight took two rounds. The harsher step comes when blows are
  20 to 30, where 4 less is hard to notice. The cleric still has little use for
  the heal.
- **Mire: set B feels better, still quiet.** The tick grows from 2 to 4 on the
  second hit, and you can see it happen. On the same dice the giant had 20
  health left where the mix left it 34; I lost both. In short fights you still
  hardly notice it, and the mark on the foe shows the rounds left, not the
  amount: showing the amount would help more than another number.

## Final advice

| Oath | Advice |
|---|---|
| Dominion | **Keep**, with the mix's numbers: simple, and you feel both sides |
| Vigil | **Keep, set B**: safer and slower, no longer harsh at the start |
| Compact | **Keep, as Riposte** ([below](#fourth-pass-two-new-rules-for-compact)); the first version, change |
| Mire | **Keep, set B**, once the poison's amount shows on the foe |
| Crows | **Keep**, with the mix's holds, once Momentum shows on the fight page |

All five need a card that says the gain and the cost before players see them.

## Fourth pass: two new rules for Compact

`claude/core-553-b` at `a2f6c5828`; hits still deal 2 less.

- **Burst**: half of what you block is stored; at 6, 8 or 10 (by step) it
  strikes back all at once, on the foe's turn.
- **Riposte**: 25, 40 or 55% of what you block is added to your next hit.

**Riposte is the better one.** By hand, the same floor-10 fight with the same
dice, a warrior keeping his Guard faces (step 1):

| | Burst | Riposte |
|---|---|---|
| After four blocks | the foe had taken 7 (7 more came in the round after) | nothing yet |
| My next blow | 7 | **12**, announced before I confirmed |
| What I was thinking | nothing: it goes off by itself | "I've blocked enough, now I hit" |

Burst deals more over a long fight, but it isn't a choice: armour fills it too,
and nothing on the page shows how full it is. Riposte gives a rhythm, block then
hit, and the page's number already includes it.

Climbs by the scripted player, floor of defeat on seeds 1 / 2, as before:

| | No oath | Burst | Riposte |
|---|---|---|---|
| Warrior | 21 / 17 | 21 / 17 | 21 / 17 |
| Mage | 21 / 14 | 21 / past 19 | 29 / past 19 |

"Past 19": my player got stuck in a fight there; the hero had not lost.

**Is either too strong if you always block?** No. A warrior who keeps every
Guard while the foe swings (a third to a half of the rounds), seeds 1 / 2 / 3:
no oath 10 / 15 / 4, Burst 10 / 15 / 4, Riposte 10 / 11 / 4. Blocking all the
time loses, sworn or not. Past floor 14 or so the question fades: skills have
replaced most of the plain Guard faces.

Two proposals: show what Riposte holds ("+5" by the shield), and keep it when
the foe dodges, since losing it to a dodge would feel unfair. I read that rule,
I didn't meet the case.

