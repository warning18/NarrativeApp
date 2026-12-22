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

---

## 8. The die as a card hand: the Tower against card roguelikes

The user's angle: a die is a deck in disguise. Six faces are six cards, and each roll
draws one, with the card going straight back. Seen that way, the Tower is a
deckbuilder, and it can be compared point by point with:
- *Slay the Spire*: draw 5, energy, card removal;
- *Balatro*: a hand of 8, discards as a resource;
- *Monster Train*, *Wildfrost*, *Inscryption*;
- the two dice deckbuilders: *Dicey Dungeons* (dice put into card slots) and
  *Slice & Dice* (a party of dice, faces as cards).

| Card-game idea | In a card roguelike | In the Tower (the die as a deck) | What it suggests |
|---|---|---|---|
| **The deck** | 10-40 cards; it grows as you add cards | 6 faces, always 6 | The Tower can never bloat, which is good. But it also has no "thin deck" strategy |
| **The draw** | 5 cards a turn from a shuffled pile; you see your whole turn | 1 face a roll, with replacement; up to 3 rolls | **The Tower plays one card a turn.** The joy of card games is *sequencing*: playing three cards in the right order, a combo in one turn. The Tower almost never has two "cards" at once (see 8.1) |
| **The discard / mulligan** | *Balatro*: a few discards a round, a resource you manage | 3 rolls a turn, every turn, free | Rerolls are generous and flat, so there's no tension in spending them. The class bars (Fury, Edge, Aim) are what give a reroll a price, and that is why their rules matter so much |
| **Energy / cost** | Each card costs energy, so you choose *which* of your drawn cards to play | No cost on a face. Spells cost mana (the Drawer's whole game) | The Drawer is the Tower's most "card-like" calling, and its strongest (22 %). That is a hint: choosing among options in a turn is where the fun and the power are |
| **Adding a card** | Pick 1 of 3 after a fight; **skipping is often right** (bloat) | Pick 1 of 3; **skipping never wins** (refuse = 0 %) | In *Slay the Spire* the skip is a skill. In the Tower taking is always right, so one decision layer is missing. It is fine as long as the *which* stays hard |
| **Removing / transforming a card** | Card removal at shops and events is among the most valued choices | Putting a skill on a face **replaces** that face: removal and addition in one move | **This is the Tower's hidden gem.** "Which face do I give up?" is the deckbuilder's removal decision. Today it barely matters (−1.4 to +0.7), because a skill simply replaces a face. The manager's study (A, B, C) is exactly how to make it matter (8.2) |
| **Upgrading a card** | The smith at the rest site, against resting: one of the game's key choices | Face hones only from floor 21 (the smith); rank-ups on skills | Bring a "hone or rest" choice to the bonfire early (proposal D6). It is the best-loved choice of *Slay the Spire*'s map |
| **Scry / seeing the next draw** | *Slay the Spire*'s Watcher scries; many games let you look ahead | The Tracker's Trail shows the next face | Already the Tracker's identity. Could become a shared reward later (one look a fight) |
| **Archetypes** | Builds around a theme (poison, strength, exhaust): synergy between cards | Clan pouches give a direction; faces fire alone, with no synergy between them | Six slots make deep archetypes hard **unless faces interact**: the "neighbours" idea (B), or a class bar that rewards a mix of faces |
| **Hand size growth** | *Balatro*: more hand size, more discards. *Slay the Spire*: draw relics | One die in play for the whole climb | **The strongest growth lever the Tower doesn't use** (8.1) |

### 8.1 A second die: the hand grows along the floors

Card roguelikes get much of their late-game joy from a bigger hand: more options, more
combos in one turn. The Tower could grow the same way: **from a set floor, two dice in
play**, so that each turn offers a choice between two "cards".
- **It fits the ladder (b).** One die on the first floors (simple, one decision a
  turn); a second die as a felt upgrade around floor 10-12, when the class bars and
  kits are already learned.
- **It turns every turn into a card-game turn**: which die strikes, which defends,
  which one I reroll. The class bars gain depth for free: two strikes in one turn fill
  Fury faster; the Drawer pours twice.
- **The engine already knows several dice.** The hero owns a bag (`ownedDice`) and
  chooses which to roll; the fight plays one. Two in play is a real fight-engine
  change: M/L size, Core and UX, picture first.
- **Balance**: large, since every number moves. It would need its own sweep and
  likely a foe-health step at the floor it opens.

This is the biggest idea in this section, and the most expensive. I'd put it to the
user as a direction, not a next step.

### 8.2 "Which face do I give up?": the removal decision

The manager's skill-placement study (A "the face leaves its mark", B "neighbours",
C "second layer") is, in card terms, how to make **removal** interesting. The card
lens helps choose between them:

- **A (a skill keeps half of the face it covers)** is a *transform*: the card isn't
  lost, it changes. It is the safest fit, it keeps the preselected face sensible, and
  it ties in with the class bars (a skill on an Attack face still counts as a strike
  for Fury, Edge and Aim).
- **B (a skill strengthens its neighbours)** is *synergy*. It is the most
  deckbuilder-like (archetypes on a ring), but the hardest to read on a small screen.
- **C (a second skill on the same face ranks up or merges)** is *stacking and
  fusion*. It is close to the Tower's fusion, and makes the "broken run" more
  findable (section 2).

My expectation before measuring: **A as the base rule, C as its upgrade later in the
ladder** (a face can hold two skills from floor ~12). The manager's section, with
numbers, follows after 426 and 430.

### What the card lens adds to the priorities

1. **The draw is the Tower's weak spot**: one card a turn. A second die later in the
   climb (8.1) is the largest lever, and the most costly.
2. **Removal is its hidden gem**: make "which face do I give up" matter (8.2, with the
   manager's study).
3. **Price the reroll**: through the class bars (the ladder's new Carver and Inker
   rules), not by cutting rolls.
4. **"Hone or rest" at the bonfire, early**: the choice deckbuilder players love most.

---

## 9. Slice & Dice, and the companion as a second die

The user's two questions of 22 December 2026:
- compare the Tower with *Slice & Dice*, the mobile dice roguelike;
- is the second die like the companion who joins the party in story mode?

**The answer to the second is yes, and it changes the cost of the idea.**

### 9.1 What *Slice & Dice* does (its public design)

- **A party of five heroes, each one a die.** Each turn you roll the whole party, keep
  some dice, reroll the rest a couple of times, then pick targets. Each hero's class
  sets what its faces do: damage, shields, heals, mana for shared spells.
- **Every enemy shows exactly what it will do**: how much damage, to which hero. The
  game is reading that and answering it with the dice you rolled.
- **Growth is a hero levelling into a new hero.** After some fights, a hero is replaced
  by a stronger one of the same colour, picked from two (a whole new die). Items stick
  onto a hero and change its faces.
- **Runs are short** (about twenty fights), and modes and curses add rules for
  replays.

### 9.2 The Tower against *Slice & Dice*

| | *Slice & Dice* | The Tower | What it suggests |
|---|---|---|---|
| Dice per turn | Five (the party) | **One** | The single biggest difference. Five dice make every turn a small puzzle (who shields, who strikes, what to reroll); one die makes it one decision. This is section 8's "one card a turn" |
| Enemy intent | Exact damage and target, always shown | The foe's die and its move are shown; the wind-up's break line is not | Show the break line (a quarter of its health). *Slice & Dice* proves full information is fun on a phone |
| Growth | A hero becomes a new, stronger hero (a whole new die), picked from two | Small steps: a skill on a face, a rank-up, a hone; the starters and kits by floor | The Tower has no "my die just became something new" moment. A companion who joins (9.3), or a die that evolves at a set floor, would give it |
| Items | Stick onto a hero and change its faces | Gear adds stats; skills sit on faces | Close. The Tower's skill-on-a-face is *Slice & Dice*'s item-on-a-face |
| Spells | Shared, paid by mana faces | Per calling, paid by mana (the Drawer's whole game) | Close |
| Run length | ~20 fights | 30 floors, plus tables, events and doors | The Tower's climb is long. The ladder's lighter early floors help, and so does saving and resuming |
| Replays | Modes, curses | Heat, the Descent | Heat that adds rules (section 4) is the *Slice & Dice* way |

**What the Tower has that *Slice & Dice* lacks**: one hero to identify with, with a
story; the class bars (Fury, ink, Edge, the Watchfire, Aim), which give the single die
a goal across turns; the clans; and the card choice after each floor.

### 9.3 The second die as a companion who joins the climb

In the story fights the engine already runs a party:
- the hero plus up to two companions, each with their own die (`signatureDiceId` in
  `companions.json`), their own health, and their own lines (crit, dodge, knock-out);
- the fight screen builds them (`fight_setup.dart`, `_fieldParty`);
- the playthrough simulator plays them (`SimAlly`, `sim_companions.dart`);
- the Tower's fights simply never seat one.

So **a second die in the Tower can be a companion who joins the climb**: the same
engine, the same screen and the same simulator, and nearly *Slice & Dice*'s party at a
smaller size. That turns section 8's most expensive idea (two dice for one hero, a new
fight engine) into a moderate one: seat an ally in the Tower's fights from a set floor.

**How it could join, in the ladder's spirit**:
- **When:** around floor 10-12, after the class's bar and starters are learned. It
  arrives as a felt upgrade, the "my party just grew" moment *Slice & Dice* builds its
  growth on.
- **Who:** tied to the clans, which the ladder also opens at floor 10.
  - The clan you swear to sends one of its fighters.
  - Or the climb offers a choice of two companions, as *Slice & Dice* offers two heroes
    (a calling that complements yours: a healer for the Carver, a shield for the
    Drawer).
  - Story companions could appear here too: Narrative's area.
- **What it adds every turn:** two dice to read, keep and reroll; which one strikes and
  which one guards. The class bars gain depth for free (two strikes fill Fury faster).
- **Its own growth:** it levels with the floors, and a companion's die could evolve
  once (at floor 20, say), the *Slice & Dice* "new hero" moment.
- **Risk and readability:** a second health bar to watch, and the foe's blows now pick
  a target. Both are already handled in story fights.

**What it would take**:

| Part | Who | Size |
|---|---|---|
| Seat an ally in the Tower's fights; its stats by floor; saved with the climb | Core | M |
| The simulator: a companion from floor N, then measure and counterweight (foes face two dice) | Core | S/M (the sim already plays allies) |
| Which companions, their join scene, lines | Narrative | M |
| The party on the Tower's fight screen (the story's layout exists), the join moment | UX | S/M |

**Balance**: large. A second die roughly doubles what the hero does in a turn, so the
foes from that floor on need their own step. The simulator can measure it before
anything is built. That's the next step I'd take: a prototype in the simulator, a
companion seated from floor 10 or 12, measured per calling, with the counterweight
that keeps the total win rate where it is.
