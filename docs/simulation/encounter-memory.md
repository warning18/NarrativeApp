# Encounter memory (rules 36, live in 2.10.540)

The user's idea of 27 December: weigh the elements a player has not seen for
a while more, so that nobody goes twenty climbs without meeting the Stranger
or a rare merchant, and the same event does not come back game after game.

Studied on branch `claude/core-memory` (a switch over the draws, not
shipped); built as option (c) below in 2.10.540: `lib/data/tower/tower_memory.dart`,
the counts in `TowerProgress.memorySince` / `memoryMet`, the weights frozen on
`TowerRun.memory` as a run begins (`towerWithPast`), what it showed in
`TowerRun.seen`. The live job is `test/sim_job_memory_test.dart` (skipped
unless `RN` is set): series of games with the record's memory carried over.

## What is measured

"Met" means put on the player's screen, not only drawn:

- a landing's event: the rival, the shortcut and the parley as the landing
  tells them; the skill test once its check is rolled;
- a store opened: the bargain, or the merchant and who keeps it (the trader,
  the Hooded Stranger, the skill, dice or relic seller);
- a fork's three doors, as shown;
- a Descent's stop, entered, and its event.

Three players: a **new** one (no unlocks), an **average** one (the six
unlocks of 20 marks or less, best floor 14) and one with **every unlock**.
Calling drawn as the game does. Heat 0, today's rules (35). 2,000 games a
player kind; "never after N" reads 100 players of 20 games each, the seeds in
a row; "again" is the chance to meet it in the next game when it was met in
this one.

## Today

Chance to meet it in one game, then the share of players who have still
not met it after 5, 10 and 20 games, new / average / every unlock:

| Element | Meet in one game | Never after 5 | Never after 10 | Never after 20 | Again next game |
|---|---|---|---|---|---|
| trader | 92 / 99 / 99 % | 0 | 0 | 0 | 92 / 99 / 99 % |
| Hooded Stranger | 16 / 22 / 25 % | 47 / 33 / 30 % | 24 / 10 / 6 % | 4 / 0 / 0 % | 20 / 24 / 28 % |
| skill seller | 0.8 / 1.2 / 1.2 % | 96 / 92 / 93 % | 93 / 87 / 88 % | **85 / 77 / 79 %** | 0 |
| dice seller | 1.1 / 2.1 / 2.2 % | 96 / 89 / 88 % | 88 / 80 / 78 % | **81 / 68 / 66 %** | 2–5 % |
| relic seller | 0.4 / 1.1 / 1.7 % | 99 / 97 / 94 % | 97 / 91 / 84 % | **94 / 82 / 76 %** | 0–5 % |
| bargain | 88 / 92 / 93 % | 0 | 0 | 0 | 88 / 92 / 93 % |
| skill test | 63 / 77 / 81 % | 1 / 0 / 0 % | 0 | 0 | 63 / 78 / 81 % |
| rival | 22 / 31 / 34 % | 26 / 19 / 14 % | 11 / 6 / 3 % | 0 | 24 / 32 / 35 % |
| shortcut | 63 / 73 / 75 % | 1 / 0 / 0 % | 0 | 0 | 63 / 73 / 75 % |
| parley | 50 / 60 / 64 % | 6 / 4 / 1 % | 0 | 0 | 51 / 59 / 64 % |
| Market door | 92 / 95 / 96 % | 0 | 0 | 0 | |
| Rest door | 62 / 69 / 77 % | 0 | 0 | 0 | |
| Elite door | 62 / 84 / 89 % | 0–1 % | 0 | 0 | |

The Descent (average / every unlock):

| Element | Meet in one descent | Never after 5 | Never after 10 | Never after 20 | Again next descent |
|---|---|---|---|---|---|
| the trader's stop | 65 / 70 % | 0 | 0 | 0 | 66 / 70 % |
| skill seller | 2.1 / 2.2 % | 92 / 91 % | 81 / 81 % | **68 / 64 %** | 3 / 7 % |
| dice seller | 2.5 / 3.0 % | 83 / 80 % | 76 / 72 % | **64 / 60 %** | 2 / 4 % |
| relic seller | 0.5 / 0.5 % | 99 / 98 % | 97 / 96 % | **89 / 89 %** | 0 |
| each of the 8 plain events | 17–22 % | 21–42 % | 6–16 % | 0–3 % | 16–25 % |
| lost path | 11 / 12 % | 60 / 57 % | 36 / 31 % | **13 / 12 %** | 11 % |
| bridge | 9 / 11 % | 65 / 62 % | 44 / 35 % | **14 / 10 %** | 8 / 11 % |

Plainly: every common element (trader, bargain, test, shortcut, parley, the
doors) is met in most games, and the same one comes back the next game about
as often as it is met at all (the draws hold no memory). What players miss
is the rare merchants: after 20 climbs, two players in three to nine in ten
have still not met a given one, in the Tower and in the Descent alike. The
Stranger is missed by a new player for a while (one in four has not met him
after 10 climbs). In the Descent, the lost path and the bridge come half as
often as the other events (they need a second branch), and one player in
eight has met neither after 20 descents.

Found on the way (not memory): **a rare merchant's stall in a Descent shows
the trader's picture, or the hooded one's**, while his stock is the rare
merchant's. `towerKeeperOf` reads the Descent's own rules (16, under the
Stranger's 19) and returns the old two-look draw before it asks for a rare
merchant. Every rare stall in 4,000 descents had the wrong keeper (101 and
116 descents). A one-line Core fix (ask for the rare merchant first); the
hooded look there may also read as the Stranger, who never comes down.

## The rule proposed

Each element keeps a count of the games since it was last met, and only
games that reached a place where it could appear count (a relic seller's
count moves only in climbs that passed floor 21, the Elite door's only past
floor 12; a Descent's events in every descent).

- **Weight**: 1 + 0.5 per game not met, at most 3.5 (reached after 5 games);
  **0.8** the game right after it was met (a little less of the same).
- **Only WHICH, never HOW MANY**: each draw that picks among elements keeps
  its total. The floor events' 45 % is shared among rival, test and shortcut
  by their weights; the landing stores' share among parley, merchant and
  bargain; a fork's left-out door by the inverse of its weight (the door met
  least stays in); the Event door's event and the Market's merchant or
  bargain by their weights; a Descent event among the ten.
- **The merchant's keeper**: the trader and the hooded half split by the
  trader's and the Stranger's weights (half and half today). The rare
  merchants take from the hooded half only, each 8 % of it times his weight
  (today's 4 % of all chance merchants), **at most 20 % of the half (10 % of
  chance merchants)**; the Stranger keeps the rest of the half. Floor bands
  and the once-a-climb rule are untouched.
- **Frozen at the start**: the weights are read once when a climb or a
  descent begins and saved with it; a resumed game draws the same. No memory
  (a new save, or every count at 0) gives exactly today's draws: the switch
  off was checked seed by seed.
- **Tower and Descent apart**: two memories. The Descent's stores are a node
  the player picks on the map, its events are its own, and a Tower climb's
  trader met should not hold back the Descent's. The rare merchants are
  counted apart too (a Descent's rare stall stays the Descent's).
- **New climbs and descents only**, rules 36. Saved games keep their draws.

What it costs to build (Core): the counts in TowerProgress (one number and
one flag an element, about 25 elements), the weights saved on TowerRun,
a "met" list the run fills (the same points the study reads), and the draws
above. Nothing for UX unless a codex wants to say "not seen for N climbs".

## Today against the memory

Series of 20 games a player, the memory carried over (2,000 games a cell;
new / average / every unlock):

| Element | Meet in one game | Never after 10 | Never after 20 | Again next game |
|---|---|---|---|---|
| Hooded Stranger | 16→21 / 22→28 / 25→30 % | 24→6 / 10→2 / 6→1 % | 4→0 / 0 / 0 | 20→12 / 24→16 / 28→20 % |
| skill seller | 0.8→3.4 / 1.2→4.8 / 1.2→4.8 % | 93→65 / 87→59 / 88→56 % | **85→46 / 77→38 / 79→35 %** | 0 |
| dice seller | 1.1→4.7 / 2.1→5.8 / 2.2→6.3 % | 88→63 / 80→52 / 78→46 % | **81→37 / 68→28 / 66→26 %** | 2–5 % |
| relic seller | 0.4→1.1 / 1.1→2.2 / 1.7→3.2 % | 97→91 / 91→82 / 84→77 % | **94→79 / 82→61 / 76→52 %** | 0–5 % |
| rival | 22→28 / 31→38 / 34→40 % | 11→2 / 6→0 / 3→0 % | 0 | 24→20 / 32→29 / 35→30 % |
| skill test | 63→57 / 77→73 / 81→76 % | 0 | 0 | 63→49 / 78→68 / 81→72 % |
| shortcut | 63→57 / 73→67 / 75→70 % | 0 | 0 | 63→50 / 73→62 / 75→64 % |
| parley | 50→49 / 60→59 / 64→63 % | 0 | 0 | 51→42 / 59→51 / 64→57 % |
| bargain | 88→81 / 92→87 / 93→90 % | 0 | 0 | 88→79 / 92→86 / 93→88 % |

The Descent (average / every unlock):

| Element | Meet in one descent | Never after 10 | Never after 20 | Again next descent |
|---|---|---|---|---|
| skill seller | 2.1→4.9 / 2.2→4.8 % | 81→57 / 81→61 % | **68→38 / 64→38 %** | 3→2 / 7→2 % |
| dice seller | 2.5→6.2 / 3.0→6.7 % | 76→54 / 72→48 % | **64→22 / 60→22 %** | 2→3 / 4→3 % |
| relic seller | 0.5→0.7 / 0.5→1.0 % | 97→94 / 96→92 % | 89→87 / 89→80 % | 0 |
| the 8 plain events | about the same | 6–16 → 3–9 % | 0–3 → 0–1 % | **16–25 → 7–11 %** |
| lost path | 11→11 / 12→12 % | 36→28 / 31→23 % | **13→7 / 12→5 %** | 11→3 / 11→5 % |
| bridge | 9→12 / 11→12 % | 44→23 / 35→18 % | **14→3 / 10→1 %** | 8→8 / 11→5 % |

Plainly: the memory does what was asked where it was needed. The players who
have still not met the skill or dice seller after 20 climbs fall from about
two in three (four in five for a new player) to about one in three; the
Stranger is met by nearly everyone within 10 climbs; a Descent event comes
back the very next descent half as often, and the two branch events are
missed by almost nobody after 20 descents.

What it does not fix: the **relic seller** (floors 21–29 only) stays rare:
a new player rarely climbs that high, and his share hits the 20 % ceiling.
Raising the ceiling to 30 % would help only climbs that reach floor 21.

A side effect to know: the rival draws more (his count climbs, as his
appearances need a grudge), but a drawn rival with no grudge holds nothing,
so a few landings that would have held a test or a shortcut hold nothing:
about 3 % fewer landing events a game (1.97 → 1.91 kinds a game, new player).
If the build keeps "never HOW MANY" strictly, cap the rival's weight at 1.5
or let a rival with no grudge fall to the next kind. Not measured yet.

## Balance

Paired on the same seeds (95 %), the memory carried over in series of 20:

| Guard | Today | Memory | Change | Cap |
|---|---|---|---|---|
| new player, 16,000 climbs | 3.93 % | 3.71 % | −0.22 ± 0.34 | 4 |
| every unlock, 8,000 climbs | 24.73 % | 25.14 % | +0.41 ± 0.97 | |
| careful mage, 2,400 (greedy / spell) | 23.04 / 17.71 % | 22.38 / 19.17 % | −0.67 / +1.46 (± 1.7) | 25 |
| careful cleric, 2,400 (greedy / spell) | 23.12 / 22.96 % | 23.75 / 23.75 % | +0.62 / +0.79 (± 1.6) | 27 |
| Descent, average, 2,000 | 18.95 % | 18.85 % | −0.10 ± 1.47 | |
| Descent, every unlock, 2,000 | 31.35 % | 32.65 % | +1.30 ± 1.76 | |

No change outside the noise, every guard under its cap. Meeting a rare
merchant three times as often does not show in the wins: games with a rare
merchant are 2–5 % of games today and 8–13 % with the memory, and his three
wares are one stall among a climb's many cards. So no counterweight is
needed; if the ceiling is raised later, measure again (a careful player's
reading is the one to watch: ±1.7 on 2,400).

## Other elements that could use the same memory

Not built; my view of each:

1. **Foe groups by floor** (which pack a floor deals among those of its
   band): yes, the next best use. Players remember fights more than stores;
   the same pack three climbs running reads as a small game. The packs of a
   band are meant to be equal, so the balance risk is small, but measure.
2. **Clans offered** (the oath cards): yes, with care. A player who never
   sees a clan never learns it; but clans differ in power, and pushing the
   weaker ones forward costs wins. Weigh by "not offered", never by "not
   sworn", and measure each calling.
3. **Relics and rare cards** (the rare card table, the relic seller's
   wares): yes for discovery, small weight (at most ×2). Some relics are
   much stronger; a memory that brings the strong ones forward lifts wins.
4. **Weather**: cheap and harmless (a look and a few numbers), but players
   barely notice repeats. Low priority.
5. **Skill cards on level-up**: no. The offer already follows the build;
   pulling in unseen skills fights the build and weakens every calling's
   climb. At most a "new skill" mark on a card never taken before (UX).
6. **Words** (parley lines, companion remarks, a Descent event's scene):
   yes, and outside Core: Narrative's text pools could use the same count so
   the same line is not read twice running. Cheapest win of all.

## "Never how many": the rival options (manager's follow-up)

Landing events counted directly (a landing telling a rival, a test, a
shortcut or a parley), 2,000 games a cell, events a game (±0.08) and wins:

| Option | New | Average | Every unlock |
|---|---|---|---|
| today | 2.96 / 3.60 % | 3.93 / 16.05 % | 4.26 / 24.20 % |
| memory as proposed | 2.87 / 3.85 % | 3.79 / 15.80 % | 4.13 / 26.15 % |
| (a) rival weight at most 1.5 | 2.94 / 3.95 % | 3.83 / 15.20 % | 4.16 / 25.65 % |
| (b) a rival with no grudge falls to the next kind | 2.92 / 3.95 % | 3.83 / 15.80 % | 4.17 / 26.30 % |
| (a) + parley apart from the stores | 2.92 / 4.00 % | 3.85 / 15.40 % | 4.18 / 25.90 % |
| (b) + parley apart from the stores | 2.90 / 4.25 % | 3.85 / 15.95 % | 4.19 / 26.25 % |
| **(c) floor events untouched + parley apart** | **2.98 / 4.15 %** | **3.92 / 15.85 %** | **4.24 / 25.55 %** |

Neither rival option holds the count alone: about 2.5 % of the loss is the
rival, the rest is the merchant (weighed up when the Stranger was not seen)
taking parleys' landings (a store is no event), and the floor band itself:
its three events hold on different floors (the rival and the shortcut need a
skip that fits, the rival a grudge, the test neither), so any reweighting
among them moves share onto floors where it holds nothing.

**Kept: (c).** The floor events' draw (rival, test, shortcut) is left as it
is; the landing's parley keeps its share and only the merchant and the
bargain share theirs by weight; the keeper, the doors and the Descent events
as proposed. Events a game match today's on all three players. Those three
floor events were the ones every player already meets within 5 to 10 games
(rival not met after 10: 11 / 6 / 3 %), so nothing that needed the memory is
lost; the rare merchants and the Stranger keep their whole gain (skill seller
met 0.8 → 3.5 %, dice seller 1.1 → 3.8 %, Stranger 16 → 20 %, new player).

New player on (c), 16,000 climbs, paired: **3.93 → 3.89 % (−0.04 ± 0.32)**,
under the 4 % cap. (The 2,000-game cell's 4.15 % above is noise.)

## Live (2.10.540)

Built as (c): the Stranger and the three rare merchants (the keeper draw),
the merchant or the bargain (their own share; the parley keeps his), the
fork's doors (the one left out, the Market's store) and the Descent's ten
events; the Tower's floor events and the Event door's event untouched. The
counts live in the record, the Tower's and the Descent's apart; a run counts
once, as it is banked (`TowerProgress.afterRun`); a save from before reads
no memory, and no memory draws exactly as rules 35 (checked climb by climb
and descent by descent, `tower_rules36_test.dart`).

The live code against the study's (c) on the same seeds, series of 20, the
memory carried by the record itself (2,000 games a cell; study / live):

| | New | Average | Every unlock | Descent, average | Descent, every unlock |
|---|---|---|---|---|---|
| wins | 4.15 / 3.95 % | 15.85 / 15.40 % | 25.55 / 24.45 % | 18.85 / 18.55 % | 32.65 / 32.50 % |
| skill seller met | 3.5 / 3.6 % | 4.8 / 4.6 % | 4.8 / 4.8 % | 4.8 / 4.6 % | 4.8 / 4.5 % |
| dice seller met | 3.8 / 3.9 % | 5.5 / 5.8 % | 6.2 / 6.0 % | 6.2 / 6.6 % | 6.7 / 7.0 % |
| relic seller met | 1.1 / 1.1 % | 2.5 / 2.5 % | 3.5 / 3.5 % | 0.7 / 0.6 % | 1.0 / 0.8 % |
| Stranger met | 20.1 / 20.1 % | 27.2 / 27.0 % | 28.4 / 28.9 % | | |
| skill seller never after 20 | 48 / 48 % | 40 / 40 % | 38 / 39 % | 38 / 41 % | 38 / 40 % |

Every rate within the noise. A seed plays the same in both on about three
climbs in four (95 % of descents): the study redrew a fork's doors on their
own stream as soon as any weight moved, the live code only when a door's
own weight does, so the climbs part at the first fork where the two differ.

New player, 16,000 climbs, paired with today: **3.93 → 3.86 %
(−0.07 ± 0.29)**, under the 4 % cap. The careful caps read single climbs
with no record, so they play exactly as on rules 35.
