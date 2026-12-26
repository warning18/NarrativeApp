# The Inker (the rogue): Edge

The user's go of 18 December 2026 (through the manager): *"go ahead with the
other mechanics so that I can test a maximum"*. The rogue's rework, after the
Drawer (mage) and the Carver (warrior), by the same method, faster: one core the
player feels every round, three starters, Tower only, new climbs only, behind
its own switch. Numbers: `docs/simulation/inker-sweeps.md`.

## The core: Edge, carved as the die lands

- **A striking face carves 1 Edge the moment it lands**, on the roll and on every
  reroll; a face rolled away keeps its notch. (A striking face: an Attack face, or
  a Skill face that deals damage, the Carver's rule.)
- **At 5 Edge, the next strike is an Edge strike**: both of the rogue's Flurry hits
  are **sure criticals** (the live Flurry: two hits at 55 % each, each its own
  critical), and the strike spends the Edge.
- A notch carved at 5 is lost (the bar shows it, as the Fury bar's OVER).
- **Edge is kept from round to round**, and gone when the fight ends.

What the player does each round: roll; a Slash lands, +1 Edge. Reroll to fish for a
better face, and the notch stays. At 4, the next striking face that lands makes the
strike an Edge strike. The rogue reads as the Carver's cousin (both carve as the die
lands), and plays differently: its payoff is two sure criticals, not one heavy blow,
and its starters work on the foe, not on the armour.

**What we tried first and dropped** (the sweeps):
- *The shadow* (the face rolled away is Flurry's second hit): the rogue rerolls its
  weak faces, so the shadow was the weak face: 8.4 % against today's 10.1 %.
- *Sharpen* (each reroll adds critical chance): too small a lift (11.7 %), and
  fishing for it threw good faces away (3 to 4 %).

## The three starters (every Inker, from the first fight)

| Starter | Effect |
|---|---|
| **Quick Hands** | Once a round, a face rolled away that does not strike (a Guard, a heal) carves 1 Edge too |
| **Low Blow** | An Edge strike Weakens its target by 10 % for a turn (the live Weaken) |
| **Twist the Knife** | An Edge strike on a foe below half its health hits 2 harder |

All three are passive: the bar needs no button.

## The trial kit

Not in this first build. Every kit tried lifted the careful player past the band
before it lifted the fresh one (Venom from floor 3, an Edge strike poisons: +2 careful,
+0.5 fresh floor). It waits for the user's first rogue climbs.

## The numbers

Targets (the Drawer's and the Carver's): careful about 15 % / 5 % at Heat 0 / 3
(±3), fresh floor 14 to 15. Today's rogue (QA's seeds): 10.1 % / 2.5 %, fresh floor
11.8. The Inker (Edge top 5, the three starters, Low Blow 10 %): 17.9 % / 4.5 %, fresh
floor 13.2 (1,500 climbs; the 4,000-seed confirmation is in the sweep doc). The fresh
floor stays about a floor under its target; no lever tried moved it without pushing
the careful player out of the band.

## For UX-2: the Edge bar

`inkerEdgeApi` (`lib/combat/inker_core.dart`): `edge()`, `top` (5), and `changes` (a
Listenable that fires on a carve, Quick Hands and an Edge strike). The bar shows 5
pips that fill as the die lands, a mark when it is full ("the next strike is an Edge
strike: two sure criticals"), and a notch lost at the top. No buttons: the three
starters are passive; their three chips read as the Drawer's.

## Choices for the user

1. **The trial kit (Venom: an Edge strike poisons) now or later.** (a) **Later**,
   after the first rogue climbs *(recommended: it pushes the careful player out of the
   band)*; (b) now, from floor 3.
2. **What the bar shows at 5.** (a) **The pips glow and the next striking face shows
   "EDGE ×2 crit"** *(recommended, as the Fury bar's HEAVY)*; (b) only the pips.
