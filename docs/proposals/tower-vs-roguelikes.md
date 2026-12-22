# The Tower against the best roguelikes (Core)

The user's question of 22 December 2026: how do the Tower's skills, mechanics and
roguelike experience compare with the top games on the market?
- the addictive loop;
- the need for reward, and the pleasure it gives;
- the joy of new mechanics showing up over many runs.

**What the comparison rests on.**
- **The Tower side** is measured: `tower-mechanics-core.md` (210,000 bot climbs,
  v2.10.411) and `tower-complexity-by-floor.md`.
- **The other games' side** is their well-known, public design, not numbers: no
  figure here is claimed about another game.
- **The references:**
  - *Slay the Spire* (card choice, Ascension);
  - *Balatro* (combo discovery, deck unlocks);
  - *Hades* (narrative meta-progression, Heat, boons);
  - *Dicey Dungeons* and *Slice & Dice* (dice roguelikes);
  - *Monster Train* (clans, Covenant);
  - *Dead Cells* and *Rogue Legacy* (power meta-progression);
  - *Vampire Survivors* (pure reward cadence);
  - *Into the Breach* (telegraphs).

---

## 1. The loop, second by second and run by run

A roguelike runs three loops inside one another. The best games make each of them pay
on its own.

| Loop | The best games | The Tower today | Verdict |
|---|---|---|---|
| **Seconds: the action** | *Balatro*: every hand scores visibly, numbers climb, chips fly. *Dicey Dungeons*: put a die in a slot, see it fire. | Roll, reroll up to 3 times, lock, confirm. The class bar fills (Fury, Edge, Aim, ink, fire). | **Good base.** The dice are tactile and the bars give a second goal each turn. |
| **Minutes: a floor** | *Slay the Spire*: fight, then **pick 1 of 3 cards**, then a map choice. Every floor ends on a decision that shapes the run. | Fight, then a table: a pouch, then 1 of 3 cards. Doors every ~5 floors. | **Strong.** It is the Tower's best part: the card choice decides wins (random picks keep a quarter of the wins). |
| **Hours: between runs** | *Hades*: every death moves the story and buys a choice. *Balatro*: every run unlocks a joker, deck or stake to try. | Marks buy 10 unlocks (start dice, start gear, clans), then perks. Heat after the first win. The Descent. | **Weakest loop.** See section 3. |

**Where the Tower matches the best.**
- The floor loop is *Slay the Spire*'s: fight, choose, build.
- Its five callings each have a bar to fill in combat, like *Slay the Spire*'s
  characters' signature mechanics (the Defect's orbs, the Watcher's stances): a
  reason to play each differently.

**Where it falls short.** The best games make the *choice* readable and the
*consequence* visible. In the Tower:
- the strongest decisions are hidden: the Carver's fishing (+6.7 points), the
  Kindler's spells (+4.1), the Inker's trap (−6.8);
- the newer fight systems change nothing that can be felt: the armour meter, skill
  placement, foe dice, weather.

*Into the Breach* shows every enemy intent and makes reading it the whole game. The
Tower has wind-ups that a quarter-health hit breaks, its best fight decision, and the
game never shows that line.

---

## 2. Reward: frequency, size, surprise

What keeps a player pressing "one more run" is the rhythm of rewards: small ones
often, big ones sometimes, rare ones that change everything.

| Reward rhythm | The best games | The Tower | Verdict |
|---|---|---|---|
| **Small, often** (every fight) | *Vampire Survivors*: a level-up every few seconds. *Slay the Spire*: gold and a card after every fight. | A table after nearly every floor (loot every 3rd, Level Up between). Coins each floor. | **Good.** |
| **Medium, regular** (every ~5 floors) | *Slay the Spire*: elites give relics. *Hades*: a boon room, a Daedalus hammer. | Doors at forks (Elite door +1 tier), wardens at 5/15/25, stores. | **Fair.** The Elite door's reward is small, and shortcuts are won 94 % of the time, so a risk that isn't one. |
| **Big, rare** (a run-defining find) | *Slay the Spire*: a boss relic that changes your energy. *Balatro*: the legendary joker that breaks the run open. *Hades*: a Duo boon. | Rare rule cards (in 46 % of climbs, about once), the fuse card (5 % of climbs), clan dice (never dealt with every unlock). | **Weak.** The Tower has the cards, but they are too rare or absent to be the story of a run. |
| **Surprise** | *Balatro*: an unexpected joker combo. *Slay the Spire*: an event that offers a curse for a relic. | Gambles (face-down card), bargains (taken 90 %, so close to free), events. | **Fair.** Surprise exists but rarely bites; few choices are truly double-edged. |
| **Leftovers** | *Slay the Spire*: gold spent at the last shop. *Hades*: Charon's well. | A third of the coins earned end unspent (the bot ends with a median of 17). | **A leak.** Being fixed (2.10.429). |

**What the best games do that the Tower doesn't yet.**
- **The "broken run" feeling.** *Balatro* and *Slay the Spire* are loved for the run
  where two pieces click and the player feels clever. The Tower's fusion (two skills
  merge into one) is exactly that hook, but it shows up in 5 % of climbs. Dealing the
  fuse card whenever the hero holds both halves (proposed, C3) would turn it into a goal
  the player builds toward.
- **Rewards you can see coming.** *Slay the Spire*'s map shows elites, shops and rest
  sites ahead, so the player plans around rewards. The Tower's doors show only the
  next fork.

---

## 3. Progression between runs: power against variety

There are two schools.
- **Power** (*Rogue Legacy*, *Dead Cells*): each run makes the next one stronger. It
  is satisfying early, but the skill matters less.
- **Variety** (*Slay the Spire*, *Balatro*): unlocks add *options*, not strength. The
  player wins because they learned, and every unlock is something new to try.

*Hades* blends them: its Mirror gives power, but most of what you unlock is weapons,
aspects, story and choices.

**The Tower today is almost pure power.**
- With no unlocks, every calling wins under 4 % and a quarter of first climbs die at the
  floor-10 Legate.
- With every unlock, 10-22 %.
- The ten unlocks are start dice, start gear and clans: strength. Mastery and clan
  ranks add nothing measurable.

That makes the first hours a grind toward unlocks rather than a series of discoveries,
which is the opposite of what makes *Balatro*'s first hours famous.

**What's already moving.**
- The first Legate at 85 % health (2.10.426): fewer new players die at floor 10, 23 in
  200 against 37.
- The discovery system (oaths, Marks, Heat and Descent opening one by one) is the
  *Hades* idea, and version (b) of the ladder, just chosen, extends it.

**What would bring the Tower closer to the best.**
1. **Unlocks that add options, not only strength.** For example: a calling's second
   orientation (Bastion or another way for the Carver; Rime or another for the
   Drawer), a new starter to pick, a new die face type. Each unlock then reads as
   "something to try next run", like *Balatro*'s decks.
2. **Mastery that you feel.** Today it gives one sidegrade die. *Hades*' weapon aspects
   show the model: a small change to how a calling plays, unlocked by playing it.
3. **Make the story move with deaths.** *Hades*' biggest hook is that dying is how
   the story advances. The Tower's clans, rivals and the Stranger could carry that, for
   instance a line from a clan after you fall with its oath. That is Narrative's area.

---

## 4. New mechanics over runs: the pleasure of discovery

The best games pace novelty across the *whole* time a player spends with them:
- *Balatro* hides most jokers until you have played with what you have;
- *Hades* adds a new character, weapon or upgrade almost every run for dozens of
  hours;
- *Slay the Spire* unlocks cards per character as you play them.

**The Tower front-loads everything.**
- About two thirds of its ideas arrive by floor 3 of the first climb (15 on floor 1
  alone).
- Floors 11-30 add almost nothing new, and later climbs add nothing at all.

That is the reverse of the best games: too much at once, then nothing left to discover.

**The ladder already fixes the first half.**
- Version (b): class powers grow along the floors of every climb, and the shared
  systems open one by one over a player's first climbs.

**The second half is still open: something new on the 10th or 30th climb.** Options,
from lightest to heaviest:
- clan pouches and oaths that open after the first floor-10 win (already proposed);
- the calling orientations above, unlocked by mastery;
- Heat levels that each add a *rule* rather than only bigger numbers. *Hades*' Pact of
  Punishment and *Slay the Spire*'s Ascension are both mostly new rules. The Tower's
  Smoke and Flame do this; Embers and Ash are mostly numbers.

---

## 5. Skill expression: does playing well feel good?

In the best games a better player wins more, and **can feel why**.

| | The best games | The Tower |
|---|---|---|
| Can a good player tell their decision was good? | *Into the Breach*: everything is shown, so every loss is your mistake. *Slay the Spire*: intents are shown, damage is exact. | Partly. The foe's move is shown; the wind-up's break line and the class levers are not. |
| Is the instinctive play right? | Mostly, and the depth is layered on top. | Not for three callings (the Carver, Inker and Tracker). The ladder changes those rules. |
| How much does skill matter? | A lot: expert players win far more often than beginners. | A lot in card choice (random keeps a quarter of the wins). Little in the fight beyond the bars. |

---

## 6. Summary: the Tower against the best

| | The Tower | Where the best games are |
|---|---|---|
| Floor loop (fight, then choose) | ★★★★ | *Slay the Spire* level |
| Dice feel | ★★★ | *Dicey Dungeons* has more ways to *use* a die (slots, splitting) |
| Class identity | ★★★ | five distinct bars; let the instinct be right (the ladder) |
| Reward rhythm (small, medium) | ★★★ | good |
| Big rare rewards ("broken run") | ★★ | fusion and rare cards are too rare |
| Readable decisions | ★★ | hidden levers, unshown break lines |
| Meta-progression | ★★ | almost pure power; few new options |
| Novelty over many runs | ★ | front-loaded, then nothing new |
| Difficulty curve | ★★ | wall at floor 10 for new players, steep at Heat 3 |

**The five changes that would close most of the gap**, in order:
1. **The ladder**, version (b) (chosen): 5 ideas on floor 1 instead of 15, class depth
   growing every climb, instinct made right by the rules.
2. **Make the big rewards findable**: the fuse card when both halves are held, dice
   back in the rewards (2.10.428), rare cards a little more often.
3. **Unlocks that add options**: calling orientations and starters to choose from
   (each a new way to play), alongside the start gear.
4. **Show the decision**: the wind-up's break line, the scatter warning on the Reroll
   button, what a pouch deals. This is information, not explanation: what *Into the
   Breach* and *Slay the Spire* show by default.
5. **Something new on the 10th climb**: Heat levels that each add a rule; story beats
   that move when you fall (with Narrative).

Points 1 and 2 are under way or decided. Points 3 to 5 are proposals for the user.

---

## 7. Casino mechanics: what to borrow, what to leave

Casino games are the most studied reward machines there are, and roguelikes already
use many of their tools: dice, face-down cards, rerolls. *Balatro* is built on poker
and wears slot-machine juice openly.

Some of those tools are simply good game feel, and the Tower can use more of them.
Others work only by exploiting the player, usually around real money. The line used
below:
- **borrow** what makes a choice exciting while the player keeps real control and can
  read the odds;
- **leave** what hides the odds, punishes stopping, or disguises a loss as a win.

### The mechanisms, and where the Tower stands

| Casino mechanism | What it does to the player | In the Tower today | Borrow or leave |
|---|---|---|---|
| **Variable reward** (you don't know when the big one comes) | The strongest pull there is: an unpredictable reward keeps people going far longer than a fixed one | The dice, the table's three cards, rare cards (12 % of tables, from floor 6) | **Borrow**, inside the run. The Tower's big rewards are too rare (section 2): a rare card once a climb, fusion in 5 % of climbs. A slightly higher, clearly visible chance of a big find would strengthen the pull without hiding anything |
| **The reveal** (the reels slowing, the card turning over) | Anticipation is a pleasure of its own, often more than the result | Dice land at once; the gamble card turns over | **Borrow.** A short, skippable reveal for the big moments (a rare card, a gamble, the heavy blow, a Called Shot). It is UX's work, and *Balatro*'s scoring count-up is the model |
| **Celebration out of proportion** (lights and sound for a win) | Makes the win memorable, so the player wants it again | Little: the heavy blow and Called Shot hit harder but look like other hits | **Borrow**, but only for real wins: a full bar firing, a fusion, a boss down. Never celebrate a loss |
| **Near miss** (two cherries and a lemon) | A loss that looks almost like a win pushes for another try. On a slot machine it is a pure illusion | The Tracker's scatter (one notch too many); a check failed by 1; death on the boss's last few points of health | **Borrow it as information, not illusion.** Showing "the Legate had 6 health left" or "Dex check: rolled 9 against 10" is honest and makes the next run feel winnable. Never fake a near miss: the Tower's draws are seeded and must stay true |
| **Illusion of control** (blowing on dice, choosing when to pull) | The player feels skilful in a game of pure chance | Real control: locks, rerolls, which face to keep. Real skill matters, since random choices keep a quarter of the wins | **The Tower is on the right side**, with real control, not the illusion. Keep it that way: no "lucky" buttons that change nothing |
| **Rerolls that cost more each time** (re-spin) | The cost climbs while the hope stays | Table reroll: 3 coins, then +2 each time; banish 4 (5 a climb) | **Fine as is**: coins are earned in the run and can't be bought. The escalation is a real trade-off |
| **Gamble with readable odds** (the double-or-nothing button) | A pure risk choice is exciting when the player knows the stakes | The face-down gamble card. Perception 3 hints good or bad; 57 % of those the bot takes are good | **Borrow, and make it fairer to read.** Show the odds on the card ("about half the time this is better than a normal card"). With Perception 3 the hint makes it a skill choice, which is the right direction |
| **Losses disguised as wins** (a slot win smaller than the bet, with lights) | Feels like winning while losing | Not present | **Leave.** Never present a bad bargain as a gift |
| **Chasing losses** (play again to win it back) | The player stays after losing to recover | Not present: a climb ends; Marks are kept either way | **Leave.** The Tower's "you keep your Marks and unlocks" is the healthy version: a fall still pays something |
| **Streaks and "come back tomorrow"** (daily bonus, loss of a streak) | Pulls the player back by fear of losing something, not by fun | Not present | **Leave**, or only as a gift with no penalty for missing a day (a daily seed to try, like *Slay the Spire*'s daily climb) |
| **No clocks, no exits** (the casino floor) | The player loses track of time | A climb of 30 floors is long, though it saves and resumes | **Leave.** Keep clear stopping points: the bonfire, the floor-10 boss, saving on exit |
| **Real money** | The core of a casino | None | **Leave, always.** No paid rerolls, no paid loot. Everything that feels like a casino in the Tower must use in-run currency only |

### What it suggests for the Tower

**Worth building** (fun and fair):
1. **A reveal and a celebration for the big moments**: a full class bar firing, a
   rare card dealt, a fusion, a gamble turning over. It is UX's work, at the scale of
   *Balatro*'s count-up. It makes the wins memorable without changing a number.
2. **Honest near misses at a death**: "the Legate had 6 health left", "one more round
   of fire would have burned it". This is Core's number and UX's line. It turns a loss
   into "next time" instead of "unfair".
3. **The gamble card as a skill bet**: show its rough odds, and keep Perception's
   reading as the edge. The rule is Core's; the display is UX's.
4. **A bigger, visible jackpot**: rare cards and the fuse card a little more often,
   so the "broken run" happens often enough to be the story players tell (sections 2
   and 6).

**Never**: real money, fake near misses, losses dressed as wins, streak penalties, or
anything that makes stopping feel like a loss.
