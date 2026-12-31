# The 25 sixth-face skills: Core's check of the manager's draft

**Status:** proposal check only. Branch `claude/core-heritage`. No code, no PR. The user hasn't approved the 25 skills.

**Scope:** Tower and Descent, new climbs. The lore is the user's (peoples-lore.md on `claude/narrative-race-skills`). The five calling faces are in heritage-faces.md (version A). This page checks the sixth face, one skill per people and calling.

All numbers are for a hero of 4 damage.

**Points of comparison, the same hero's card values:**

| what | value |
|---|---|
| Strike | about 5 |
| Heavy Blow | 7 |
| today's people techniques | heal 3, heal 4, hit 5 + heal 2, hit 7, hit 9 |
| a rare | 8–13 |
| Execute (epic) | 11 |
| Falling Ink (epic) | 14 |

## Facts of the fight these skills must fit

- **Three rolls a turn:** one roll and two rerolls (`maxRollsPerTurn`). The Dominion oath takes one away.
- **Every calling's gauge fills on each roll, rerolls included:**
  - Fury, Edge and Aim: each striking face rolled;
  - the Drawer's ink: each Mana face rolled;
  - the Watchfire: each Mana or Heal face rolled.

  So the number of rolls is income for every calling, not only choice.
- **The Kindler:** a heal from the cleric's die also burns the foe for its amount, once. Every cleric heal below is also damage.
- **The skies** (rules 29), one per five floors:
  - rain: heals +15%, fire −30%;
  - fog: foes −5%, the hero hidden;
  - dust: strikes +10%, foes +5%;
  - ash: strikes +10%, heals −20%;
  - snow: foes −5%, strikes −10%;
  - clear and cloud: nothing.

  Floors 1–5 are always clear (rules 37). The **storm** only comes with the guardians' fights. The Descent keeps its own weather of the same kinds.
- **The stun rule** (rules 34): a turn lost to a stun or freeze is never followed by another.
- **Poison:** one at a time (it doesn't add up); only the Mire's oath adds to it.
- **Giants and bosses:** big health and big blows; most guardian fights are one enemy.
- **The Carver:** has no spells (rules 27).
- **The Descent:** Edge and Aim sleep there. These skills don't use them, so nothing changes.

## 1. What the fight can't do as written, or what clashes with a rule in force

These are new things for the engine, not impossible. Each needs one hook:
- **"As the next turn opens"** (Naga, Human vow, voidkin ranger): a pending effect resolved at the start of the hero's next turn. The Watchfire's round-end burn and the oath's terms are the nearest existing hooks. The work is in the shared base (section 5).
- **Troll day and night:** a per-fight state that flips each hero turn and changes the roll count.
- **Goblin's use counter and explosion:** a per-fight counter and a 1-in-3 draw from the fight's own random stream, so a replay explodes the same way.

**Clashes and gaps:**

| skill | problem | proposed fix |
|---|---|---|
| **every Human vow** | The stun rule: a hero stunned on the vow's turn can't keep it, through no fault of their own. | A turn lost to a stun or freeze doesn't count: the vow waits for the next turn the hero plays. |
| Human vow aimed at an enemy (ranger "This one", warrior's attack) | The enemy dies before the next turn. | A vow whose target is gone is kept, so the bonus goes to the next enemy. |
| **Voidkin "given back if the blow kills"** | The mage's, rogue's and cleric's voidkin skills aren't blows. | Make it one rule for all five: "the 3 health come back if a foe falls before your next turn". |
| **Rogue voidkin** "hits as hard as the enemy was about to hit" | Against a giant (a 20+ blow) it is the best skill in the game, for 3 health. Against an enemy that is about to guard or heal, it hits 0. | Read the enemy's told move: at least 4, at most 12. |
| **Cleric voidkin** "what you lose, the enemy loses too" | A giant's 20+ blow reflected; the reflect already exists in the engine (`reflectMagnitude`). | Cap the reflected damage at 10. |
| **Rogue human** "lose no health until next turn" | As an effect it is full immunity for a whole foe turn, which against a guardian is a free turn. | Make it the vow, as the other humans' are: "No one will touch me: take no damage before your next turn (by Guard or block) → your next hit counts double; broken → lose 2". |
| **Rogue goblin** poison on every enemy | Poison doesn't add up: a second use only raises it to the new number. | Fine as is: 1/2/3 sets the poison; say "sets poison to". |
| **"Every enemy" skills** (ranger troll night, ranger naga, goblin explosions) | Half the floors' hardest fights are one enemy, where "5 to every enemy" is a plain 5. | "5 to every enemy, 8 when it stands alone". The rogue troll's 3 random hits already all land on a lone enemy (12), so that one is fine. |
| **Mage troll night** "fills the ink" | The pool's top differs by gear and level; a full pool is several spells in one face. | A fixed number (section 2). |
| **Mage human / voidkin** "free spell" | The careful mage always casts its dearest spell (Three Strokes costs 8), so "free" is worth up to 8 ink. | "Up to 3 ink back / 3 ink off" (section 2). |
| **Naga's storm extra** | Storms come only with the guardians (and some Descent depths); it is the strongest extra. | Fine, but say so on the card. Clear and cloud give no extra, so floors 1–5 never do. |
| **Goblin explosion "on everyone"** | Whether it hits the hero, and for how much, isn't said. | "Everyone, the hero too, takes 3" (the mage's: ink lost too; the cleric's: heals everyone instead, as drafted). |

## 2. Too strong or too weak, with a better number

Marked **strong**, **weak** or ok, against the comparison points above. A skill on the starting die rolls in every fight from floor 1, so it should sit near today's techniques (about 6 a landing), not near the epics.

### Warrior

| people | draft | call | proposed |
|---|---|---|---|
| troll | day block 4 / night hit 11 | ok (night is Execute-level, as intended) | as drafted |
| goblin | hit 5 / 9 / 15 | **strong** (a Falling Ink every third use) | 4 / 8 / 13 |
| naga | wave hits 9 next turn | ok (the wait pays for it) | 9, +weather |
| human | "I will strike": attack next turn, +7 | **strong**: four of the warrior's five faces attack, so it is nearly always kept | +5 |
| voidkin | hit 9, ignores guard, 3 health | ok | as drafted |

### Mage (the careful mage is the first limit at risk)

| people | draft | call | proposed |
|---|---|---|---|
| troll | day 1 ink / night fills the ink | **strong** at night | day 1 / night +5 ink |
| goblin | 1 / 2 / 4 ink, explosion loses ink and hurts everyone | ok | as drafted |
| naga | 3 ink next turn | slightly weak (Channel gives 2 now) | 4 ink |
| human | "I will speak": cast next turn, its ink comes back | **strong** (always kept, up to 8 ink) | "up to 3 ink back" |
| voidkin | next spell free | **strong**, same reason | "your next spell costs 3 less" |

### Rogue

| people | draft | call | proposed |
|---|---|---|---|
| troll | day: next blow taken halved / night: 3 hits of 4 on random enemies | ok | as drafted |
| goblin | poison 1 / 2 / 3 on every enemy (explosion: you too) | **weak** (poison doesn't add up; 1 a turn is little) | poison 2 / 3 / 5 |
| naga | enemy's attack halved next turn | ok | as drafted |
| human | as a vow (section 1): next hit counts double | ok as a vow; **strong** as immunity | the vow |
| voidkin | hits as hard as the enemy was about to hit | **strong** against giants | between 4 and 12 |

### Cleric (every heal also burns, through the Watchfire)

| people | draft | call | proposed |
|---|---|---|---|
| troll | day heal 4 / night hit 6 and heal as much | **strong** at night: 6 + 6 + the heal's burn 6 = 18 | night: hit 5, heal 5, and this heal doesn't burn |
| goblin | heal 2 / 5 / 10 (explosion heals enemies too) | **strong** at 10 (heal 10 and burn 10) | 2 / 4 / 8 |
| naga | heal 7 next turn | ok | 7, +weather (rain heals 2 more) |
| human | "I will protect": play a guard next turn, heal 6 | ok | as drafted |
| voidkin | until next turn, what you lose the enemy loses | ok, with the 10 cap | cap 10 |

### Ranger

| people | draft | call | proposed |
|---|---|---|---|
| troll | day: next shot ignores guard / night: 5 on every enemy | day **weak**, night ok | day: next shot ignores guard **and** +2; night: 5 each, 8 if alone |
| goblin | 1 / 2 / 4 arrows of 4 (explosion: at everyone) | **strong** at 4 arrows (16) | arrows of 3: 3 / 6 / 12 |
| naga | roots strike every enemy, 5 each, next turn | ok | 5 each, 8 if alone |
| human | "This one": hit the same enemy next turn, twice | ok (the second hit is the bonus) | as drafted; a dead target counts as kept |
| voidkin | hit 5, strikes again next turn | ok (10 over two turns) | as drafted |

**In short:**
- **Too strong:** warrior goblin and human; mage troll night, human and voidkin; rogue voidkin and human-as-immunity; cleric troll night and goblin; ranger goblin.
- **Too weak:** rogue goblin, ranger troll by day, mage naga (slightly).

## 3. The troll's day and night rolls: the effect on every calling

As drafted, **day gives 4 rolls, night gives 1**: an average of 2.5 rolls a turn against everyone else's 3.

Because every gauge fills on each roll, night isn't only "no choice", it is lost income. The troll's own skill face also lands less often at night (one look at the die instead of three).

| calling | what a roll gives | troll by day (+1) | troll by night (−2) | overall |
|---|---|---|---|---|
| warrior (Fury) | a notch per striking face | +0.6 Fury | −1.3 Fury, rarely a heavy blow at night | **weaker** |
| rogue (Edge) | a notch per striking face | +0.6 Edge | −1.3 Edge | **weaker** |
| ranger (Aim) | a notch, but past the top it scatters | +1 roll is a scatter risk too | fewer scatters | **about even**; the least hurt |
| mage (ink) | ink per Mana face rolled; the Drawer fishes for it | +0.7 ink | −1.4 ink, no fishing | **much weaker**: ink is the mage's whole game |
| cleric (fire) | fire per Mana or Heal face | +0.5 fire | −1 fire | **weaker** |

**Estimate:** the troll alone, before its skill, about −1 to −3 points of win rate. Least for the ranger, most for the mage. Trolls replace orcs, already the weakest new player (2.7%).

**Proposal:** **day 4 rolls, night 2 rolls** (one reroll). The average stays 3, so trolls lose nothing on average, and day and night still feel different:
- day is patient: fish for the face you want;
- night is reckless: take what comes.

The skill's "much stronger night" then pays for a real constraint, not a penalty on top of a penalty.

With the Dominion oath (one roll fewer), a troll at night keeps 1 roll, never 0.

## 4. Risk to the limits, and what the vow asks of the bot

**Today:**
- new players 4.92% of 5 (on 16,000 seeds);
- careful mage 24.33% of 26;
- careful cleric 25.71% of 27.

### New players: the tightest

This face is on every new player's die from floor 1, so any average gain over today's people techniques shows up at once.

Humans are already the strongest new player (8.0% today). The human vows as drafted are nearly always kept (+7, a free spell), which would push humans and the pooled rate over 5%.

With the numbers of section 2, the 25 average about today's techniques. Expect the pooled new-player rate to move by ±0.3: right on the limit. Plan on one tuning round. The first lever is the human vow's bonus. The fallback is a floors 1–5 foes' health step for new climbs.

### Careful mage (1.7 points of room)

Highest risk:
- the troll's night ink;
- the human's and voidkin's spell refunds;
- the goblin's 4 ink.

The careful player converts ink into spells better than anyone, so the mage's numbers are capped at "3 back / 3 off / +5", and must be measured first among the mage's.

### Careful cleric (1.3 points of room)

Highest risk:
- every heal also burns: troll night, goblin 3rd use;
- the voidkin's reflect against guardians.

Hence the cap of 10 and "this heal doesn't burn" for the troll's night.

### What the vow asks of the simulator's bot

The bot (`tower_bot.dart`, `simulateSimFight`) must play the vow, or the measure understates the humans, the strongest new players, and the limit check is wrong in the unsafe direction.

1. When the face lands, it takes the vow. Automatic: the face is the vow.
2. **On the next turn, it steers its rerolls to keep it:**
   - warrior: keep an Attack face;
   - mage: keep enough ink and cast a spell;
   - cleric: keep a Defend face;
   - rogue: guard or block enough to take no damage;
   - ranger: target the same enemy.

   This is a new reroll preference, like the Drawer's fishing bot.
3. **The careful player** (the sweeps' greedy and spell policies) gets the same rule.
4. **A broken-vow counter** in the sim's stats, so we see how often each vow is kept. Players will keep it more often than a bot does; I'll report both.

About half a day of bot work. The troll (day fishing, night take-what-comes) and the goblin (when to risk the third use) need small policies too, about another half day.

## 5. Build order, one calling at a time

**Shared base first: about 1.5 days.**
- The sixth face as a "people skill" face on the starting die.
- The climb flag: a new rules number; old climbs keep today's technique.
- The five people rules:
  - troll day/night with the roll counts;
  - the goblin's counter and explosion;
  - the naga's next-turn hook with the weather extras;
  - the human vow's state (kept or broken, stun-safe);
  - the voidkin's cost and refund.
- The bot policies of section 4.
- One test per rule. Nothing visible changes until a calling's five skills exist.

**Then one calling at a time.** Each is about half a day to a day of work, then one measuring round (about 3 hours: new players on 16,000 seeds, every unlock on 4,000, the careful mage and cleric on 2,400 each, the Descent on 2,000), then the re-pins with QA's OK.

| order | calling | why here | work |
|---|---|---|---|
| 1 | **warrior** | no spells, every skill a hit or a block: the simplest proof of the five rules | ½ day |
| 2 | **ranger** | hits and "every enemy" arrows, the one-enemy rule | ½ day |
| 3 | **rogue** | poison on all, the next blow halved, the told move read (voidkin) | ¾ day |
| 4 | **cleric** | heals that burn through the Watchfire, the reflect cap: careful cleric risk | ¾ day |
| 5 | **mage** | ink and spell refunds: careful mage risk, last so the other four are settled | ¾ day |

**Total:** about 5 working days of Core and five measuring rounds (about 15 hours of simulation, mostly overnight). Plus one spare round for the new-player limit.

**Others:**
- UX: 25 face icons, the troll's day/night mark, the goblin's counter, the vow's banner on the next turn.
- Narrative: the 25 names and card lines, once the numbers hold.
- Art: through UX.

## Questions for the user

1. The troll at **day 4 / night 2 rolls** (average 3, recommended) or **day 4 / night 1** (as drafted, trolls weaker overall)?
2. The vows **stun-safe** and **kept if the target dies**? (Recommended.)
3. The rogue human as a **vow** (take no damage before your next turn → next hit double) rather than immunity?
4. The **caps**: rogue voidkin 4–12, cleric voidkin reflect 10, mage refunds 3?
