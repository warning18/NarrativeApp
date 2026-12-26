# Tower: calling mastery and clan rank (design note)

Core, 4 December 2026. A note for pictures first: no code and no version yet.
The user chose both as the next Tower work. UX draws from this note, Narrative
writes the names and lines, and Core builds after the pictures are approved.

## Two rules for both

1. **Long-term goals, not power.** Each rank opens a *choice*, a *look* or a
   *word*, and never a bigger number in a fight.
   - Two rewards add a small edge: the parley's +1 (clan rank 2) and the
     Bargain's sweeter numbers (clan rank 3).
   - Both are capped, and the sweep must show they stay under the bounds
     below.
   - The Heat targets are read without them, as they are without perks
     today.
2. **Tower only.** Both live in `TowerProgress`, beside marks, perks and
   `heatWonBy`. Nothing reads story state, and a Tower fight never depends
   on it.
   - Clan rank is **not** linked to the story's standing. I see no strong
     reason to link it, and two reasons not to:
     - the Tower is played without the story;
     - the sim and the Heat targets could not be pinned if a story save
       moved them.
   - If the user wants an echo, the only safe one is a story-side line that
     *reads* the Tower rank (Narrative's choice, no rule). Not proposed for
     now.

## 1. Calling mastery

### What the player earns, and when

**Mastery points** go to the calling played, at the end of every climb (won,
dead or abandoned):

| Deed | Points |
|---|---|
| Each floor cleared | 1 |
| Each Warden beaten (floors 5, 15, 25) | +2 |
| Each boss beaten (floors 10, 20) | +5 |
| The top won | +10 |
| Each Heat level of the climb, per boss beaten | +1 |

- **Same deeds as the marks.** These are the deeds the marks already count
  (`towerMarksPerFloor` and the rest), so the end screen can show both with
  one count.
- **Heat à la carte climbs count too;** the Heat bonus uses their Heat.
- **Rate, from the v2.10.150 sweep** (Heat 0, records of the bot's climbs):
  - about **15 points a climb with no unlocks** (warrior 13.7, mage 14.8,
    rogue 16.4);
  - about **34 with all unlocks** (every calling 33 to 35).
  - The callings are close, so one table of ranks fits all five.

### The ranks and what each opens

Points add up per calling (five callings, five ladders):

| Rank | Points | Climbs (early / late) | Opens |
|---|---|---|---|
| 1 | 25 | about 2 / 1 | The calling's **rank title** on the end screen and the hero choice (word) |
| 2 | 75 | about 5 / 2 | **A second starting die**, a sidegrade of the calling's die (same total face value, other faces), chosen at the hero choice |
| 3 | 150 | about 9 / 5 | The **calling's banner trim** (look; Art draws it in the Apollo palette, beside the bought trims) |
| 4 | 300 | about 18 / 9 | **A second starting item**, a sidegrade (the same slot and value as today's, another shape), chosen at the hero choice |
| 5 | 500 | about 30 / 15 | The **master's title and doll pose** on the end screen and the hero choice (word, look) |

- **Sidegrades are hand-made**, one per calling, so 5 dice and 5 items.
  They are Core's data, with Narrative's names.
- **The test of a sidegrade:** the bot, given the choice, must not win more
  than **+0.5 points** with it than with today's die or item. Otherwise the
  sidegrade is reshaped, not shipped.

### Where it's saved, how old saves load

- `TowerProgress.mastery`: `Map<String, int>` (calling id → points). It is
  written only when not empty and added in `afterRun`.
- An old save loads with no points, with one exception: **a calling that has
  won at the top starts at rank 2's 75 points.** `heatWonBy` already records
  each calling's wins (R6), so a player's past wins aren't lost.
- Nothing else is reconstructable (the floors of past climbs aren't kept).

## 2. Clan rank

### What the player earns, and when

**Favour** goes to a clan at the end of every climb, for that climb's deeds
with it:

| Deed | Favour |
|---|---|
| Sworn to the clan (its oath taken) | 3 |
| Each of its gift cards taken (`TowerReward.clan`) | 1 |
| Sworn, each boss beaten (floors 10, 20) | +2 |
| Sworn, the top won | +5 |
| Its Bargain character's deal accepted | 1 |
| Its parley guardian talked past (a parley door or event passed) | 1 |

The Bargain characters and their clans:

| Character | Clan |
|---|---|
| Tally-Clerk | Dominion |
| Cup-Factor | Salt Crows |
| Ember Sister | Penitents |
| Deaf Smith | Compact |
| Courtier of the Reeds | Mire |

- **No favour is ever lost.** A rival's gift doesn't lower a clan; the run's
  standing does that within a climb, as today.
- **Rate:** a climb sworn to one clan earns it about 5 to 9 favour (the oath,
  a gift or two, a boss or two). A clan met only in a Bargain or a parley
  earns about 1.

### The ranks and what each opens

Six clans (`towerClans`), six ladders. A rank's reward works only on a climb
that meets the clan (sworn to it, or its merchant, guardian or Bargain
character on the landing):

| Rank | Favour | Climbs sworn | Opens |
|---|---|---|---|
| 1 Known | 10 | about 1–2 | The clan's people **greet the hero by rank**: a line on its merchant, its guardian and its Bargain (words) |
| 2 Trusted | 30 | about 4 | **Parley:** +1 on the d20 check against its guardian (small, capped at one) |
| 3 Friend | 60 | about 8 | **Its Bargain:** the character's cost one step lower (one less blood, one coin less); the gain unchanged |
| 4 Kin | 100 | about 13 | **The oath at the door:** the climb may start sworn to it, instead of waiting for its oath on the way up (`towerStart`'s `clanId` already supports this; nothing opens it to the player today), and the clan's **banner trim** (look) |
| 5 Honoured | 160 | about 20 | The clan's **title** on the end screen, and its emblem on the hero's banner (look) |

- **Bounds for the small edges (ranks 2 and 3), by the sweep:** all six clans
  at rank 5, against none, must move the wins at Heat 0 by
  - at most **+1.0 point** with all unlocks;
  - at most **+0.5** with none.
- **A clan earns favour only once it is open.** It must be one of
  `towerStartClans`, or bought in the unlock tree (crows, vigil, compact),
  so the unlocks keep their place.
- **A start oath is measured as its own sweep.** It is the one rank-4 reward
  that changes a climb: the oath's die comes from floor 0. It is measured
  inside the bounds above, and on its own (all clans at rank 4, start oath
  taken, against none).

### Where it's saved, how old saves load

- `TowerProgress.favour`: `Map<String, int>` (clan id → favour). It is
  written only when not empty and added in `afterRun`, from the run's oath
  (`clanIds`), its cards, `bargainDeals`/`bargainTaken` and its parley
  records.
- **Old saves load with no favour.** Past oaths aren't kept, so nothing can
  be rebuilt.

## Switches and the sweep

### The switches

- **Two trials:** `towerMasteryLive` and `towerClanRankLive`, both off,
  following the usual pattern:
  - an override;
  - a `TowerRun` bool saved with the climb;
  - a Settings row each;
  - a sweep knob.
- **Points and favour are counted even with a switch off,** so turning it on
  later doesn't throw away the climbs already played. Only the rewards wait
  for the switch.

### The sweep plan

1. **Pace.**
   - From the sweep records (per calling, per policy): climbs to each rank,
     with and without unlocks, at Heat 0 and Heat 3.
   - Then the thresholds above are adjusted so rank 5 takes about 15 late
     climbs a calling and about 20 climbs sworn to a clan.
2. **Power.** A new knob `TOWER_SWEEP_RANKS=none|max`, compared as max
   against none:
   - all callings at mastery 5 (the bot picks the sidegrade it values most);
   - all clans at rank 5.
   - The runs: 12,500 climbs with all unlocks and 7,500 without, at Heat 0
     and Heat 3, run separately for mastery and for clan rank.
   - **Pass:** the wins move by at most the bounds above, and the Heat 3 wins
     by at most +1.0.
3. **Sidegrades one by one:** the five dice and the five items, each at most
   +0.5 points of wins against today's.
4. **The live pin** (`qa_tower_live_pin_test`) doesn't move while the
   switches are off.

## What Narrative writes (EN and FR)

**Calling mastery:**
- five rank titles per calling (ranks 1 to 5; for example "Sword-hand",
  "Blade of the Stair"…), 25 in all;
- names and one line each for the 5 sidegrade dice and the 5 sidegrade items;
- one end-screen line for a new rank: "{calling}: {title}".

**Clan rank:**
- rank names: five shared, or five per clan if Narrative wants the clans to
  differ (up to 30);
- greetings by rank:
  - for each clan's merchant, guardian and Bargain character;
  - ranks 1, 3 and 5 at least, so 6 clans × 3 speakers × 3 ranks = 54 lines,
    fewer if a speaker shares a line;
- the clan's title at rank 5 (6);
- one line each for the parley's +1 and the Bargain's lower cost, as the
  pop-in shows them.

## What UX draws

**Pictures first, before anything is built:**

1. **End screen:**
   - the climb's mastery points and favour, counted up beside the marks;
   - a bar per ladder touched;
   - a short "new rank" moment.
   No new screen.
2. **Hero choice:**
   - the calling's rank title and a small bar under each calling;
   - from rank 2 and rank 4, the choice of die and item (two cards, the
     sidegrade beside today's).
3. **The clans:** a page or a sheet (from the Tower's start or its record)
   listing six banners, each with:
   - its rank name;
   - a bar;
   - what the next rank opens.
4. **On the landing:**
   - the greeting line on the merchant, guardian and Bargain card;
   - the parley's "+1 (Trusted)" and the Bargain's lowered cost, shown where
     the numbers already are.
5. **Banners:** the calling trims (rank 3), the clan trims (rank 4) and the
   emblem (rank 5) sit among today's bought trims. Art makes them in the
   Apollo palette.

## Open questions for the user

1. **Old saves' mastery:** give a calling that has won its rank 2 at once
   (proposed), or start everyone at zero?
2. **Clan rank names:** five shared (simpler), or each clan its own (more
   flavour, about 30 names)?
3. **Clan rank 4:** open the start oath (proposed), or keep rank 4 a look
   only (the trim) if the user wants the oath to stay a moment of the climb?
