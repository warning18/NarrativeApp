# Narrative deep review: the story and the Tower

Review only. No code or data was changed. Written by Narrative, on main at
`e32e9806` (v2.10.9x), 2 December 2026. A PR for it is not opened and it has no
version.

**How this was done.** I ran scripts over `Cleaned_Narrative_DAG.json`
(491 nodes, 1,187 choices), `quests.json` (51), `companions.json` (9),
`companion_remarks.json` (418), `npcs.json` (80), `intrigues.json` (11),
`politics_events.json` (28), `achievements.json` (19) and `chapters.json`, and I
read the Tower's strings (`tower_*`, 484 keys) and `lib/data/tower/`. I did not
re-read every scene, so the lore-contradiction pass is a sample, not a proof
(see "What I did not check").

Size: S under a day, M a few days, L a week or more. Anything the player sees
needs a picture first (marked **[picture first]**).

---

## Top 5

| # | Proposal | Size | Who | Why it ranks |
|---|---|---|---|---|
| 1 | **Put the Tower in the story** (T1) | M | Narrative; UX for the intro card **[picture first]** | The Tower is named 0 times in the story, the NPCs, the clans and the achievements. It is a second game next to the first. |
| 2 | **A narrator for the climb** (T2): lines for the wardens, the bosses, the forks, the death and the victory | M | Narrative alone for the words; UX for where they show **[picture first]** | Today the climb has 3 boss lines (floors 10, 20, 30), one death line and one victory line for every run. |
| 3 | **Companions speak in chapters 3 to 5** (S1) | S to M | Narrative alone | 40 to 70% of every companion's story reactions sit in the 7xxx scenes (chapters 6 to 8). Vica has none in chapter 5's 6xxx scenes. |
| 4 | **Tower lore as an unlock** (T3): a codex that opens with wins, Heat and oaths | L | Core (unlock hook), UX (screen) **[picture first]**, Art; Narrative writes it | Marks buy only mechanics today. Nothing the player earns is a story. |
| 5 | **Side quests where the story is thin** (S2): chapter 1 (0), chapter 6 (2), chapter 7 (3) | M each | Narrative drafts; Core sets rewards and numbers | Chapter 2 has 14 side quests, chapter 1 none. The weight is uneven. |

---

## 1. The story

### What is sound

- **Graph.** `story_graph_integrity_test` is clean. The only scene no entry
  reaches is the parked `270`. Reachability by choices alone shows 307 nodes
  unreached, but these are entered by the map, the camps, the hubs and the
  quests (3005, 5010, 6010 and the like); the test counts those entries.
- **No dead ends.** No node has an empty `choices`. The only unknown targets
  are the four `EXIT` ones in the 7005 scenes, which is the exit marker.
- **French.** No scene or choice has a French text equal to its English one,
  and no length ratio falls outside 0.8 to 1.6. No quest, NPC, achievement or
  politics event lacks a French field.
- **Flags.** 702 flags are set; 7 are never read: `feat_quests`,
  `feat_inventory`, `feat_conditions`, `feat_politics`, `feat_clans`,
  `feat_skills` (the tutorial's) and `open_hand_6`.
- **Pacing in the small.** 205 of 491 nodes have one choice (42%), but the
  longest run of them is 2. No page drags.

### Findings

**S1. Companions go quiet in the middle (the main finding).**
Choice-keyed reactions (`trigger: "choice"` in `companion_remarks.json`), by
the chapter of the scene that sets the key:

| Companion | 2xxx | 3xxx | 4xxx | 5xxx | 6xxx | 7xxx |
|---|---|---|---|---|---|---|
| Kelda | 5 | 0 | 3 | 0 | 4 | 16 |
| Sable | 5 | 0 | 1 | 1 | 1 | 12 |
| Maren | 0 | 1 | 3 | 2 | 4 | 21 |
| Liora | 5 | 1 | 0 | 1 | 1 | 9 |
| Vess | 4 | 1 | 2 | 3 | 3 | 17 |
| Grosh | 0 | 1 | 1 | 3 | 2 | 15 |
| Tobin | 0 | 0 | 0 | 3 | 3 | 19 |
| Malrik | 0 | 0 | 0 | 2 | 3 | 13 |
| Vica | 5 | 1 | 2 | 3 | **0** | 10 |

(Columns are scene-id ranges, not chapter numbers: 2xxx is chapter 2, 3xxx
chapter 3, 4xxx the chapter 4 camp, 5xxx the Hollow Court (chapter 4), 6xxx
chapter 5, and 7xxx chapters 6, 7 and 8 together. Tobin and Malrik join late,
so their early zeros are by design.) The generic triggers
(approved, drink, walk and so on) fill the gaps with 70 to 80 lines each, but
they are not about the story. The second beats and loyalty scenes
(`beat2_*`, `loyal_*`) are shipped and cover each companion once.
- **Proposal.** 25 to 30 more choice-keyed remarks on keys that already exist
  in chapters 3 to 5 (`flagsToAdd` set in 3xxx, 5xxx and 6xxx), two or three a
  chapter per companion in the party, and Vica's missing 6xxx ones.
  Text only; no new flag needed.
- **Size S to M. Narrative alone. Rank 3.**

**S2. Side quests are uneven.** Count by chapter: ch1 Main 2, Side 0
(plus 2 Side with chapter 0); ch2 Side 14; ch3 Side 4; ch4 Side 3, Nemesis 6;
ch5 Side 4; ch6 Side 2; ch7 Side 3; ch8 Main only. Chapter 6 (the Hollow Shore)
is the thin one in the middle of the climb; the 7xxx scenes (chapters 6 to 8)
hold 108 nodes for 6 side quests between them.
- **Proposal.** Two side quests for chapter 6 and two for chapter 7, each on a
  place the chapter already draws and a clan or companion already in play (the
  White Fleet's grave, the Shore's keeper, a Hall scene for the Throne). One
  for chapter 1 for the first hours.
- **Size M each. Narrative drafts; Core adds the rewards, `quests.json` ids and
  numbers. Rank 5.**

**S3. Consequence-free choices are most common in chapter 2.** Choices in
multi-choice nodes with no flag, no alignment, no politics, no gold, no fight,
no approval, no unlock and no check, by scene-id range: 2xxx 39 of 135 (29%),
3xxx 21 of 108 (19%), 5xxx 25 of 120 (21%), 6xxx 37 of 161 (23%), 7xxx 54 of
292 (18%). Many are fine (a line of colour). But
in chapter 2, the only chapter with 14 side quests, a third of the choices
change nothing.
- **Proposal.** Review those 39 and give a third of them a small flag or a
  companion reaction so that a late scene can call it back (the callback
  engine already exists: `flag_callbacks`, `callback_cap`).
- **Size M. Narrative alone. Rank 7.**

**S4. Achievements are few and say nothing about the story.** 19 in all.
Companions have the 3 (first, full roster, full party); the 9 loyalty and 9
second-beat scenes have no achievement; no clan oath or quest line has one past
`sworn_to_a_clan`; there is not one for the Tower, the sea or the nemeses.
- **Proposal.** 12 to 15 achievements, named and worded by Narrative, on
  conditions Core already tracks (a loyal companion, a nemesis ended, a clan
  chain completed, a Tower win).
- **Size S (words) + S (Core wiring). Needs Core for the conditions, UX for
  icons if new. Rank 6.**

**S5. Small tidy-ups.**
- Five `title` effects in `intrigues.json` (`dying_lantern_bearer` outcomes 0
  to 2, `broken_charter` outcome 1, `the_returned` outcome 0) have no French
  sibling in my scan. They may be player-title ids rather than texts; I did not
  open the code to confirm. Check before anything else.
- `open_hand_6` is set and never read: either a hook was meant (a Hand callback
  in the late chapters) or the flag can go.
- The 7xxx scenes hold the richest choice reactions of the game, and chapter 8 (the
  ending) has the 4 alignment epilogues but no per-companion epilogue line,
  although every companion has a loyalty scene. A one-line farewell per
  loyal companion is the cheapest warm ending there is.
  - **Size S. Narrative alone, text in `alignment_epilogues` or a new field
    that Core reads. Rank 8.**

### What I did not check

- Lore contradictions beyond names. I scanned the names (Candlehold, the
  Dominion, the Crows, the Mire Courts, the Hollow Court): each has one
  spelling in the story. I did not read the 491 scenes against one another for
  facts (who was where, dates, ranks). That is a read-through, two or three
  sessions of work, and I would do it on request.
- The long scenes of chapter 7 for pace on a real phone.
- The NPCs' descriptions against the scenes where they speak.

---

## 2. The Tower's words and fiction

### What the Tower has

Thirty named floors ("The Foot of the Stair", "Cinder Turn", "The Quiet
Chapel", "The Summit"), a good voice in the events and in the two shopkeepers
(the Stair-Chandler, the Tally-Clerk), five Heat names (Embers, Smoke, Flame,
Pyre, Ash), six clan oaths with their own lines, a run recap with 13 hints,
and the doors (names and lines shipped in v2.10.96, still off).

### Findings

**T1. The Tower is not in the story.** Counts in the story's text, the NPCs,
the clans and the achievements: "Tower", 0; "Ashen Tower", 0; "Ash Marks", 0.
The Tower is a place in the app, not a place in the world. A player of the story
never learns it exists; a player of the Tower never learns why it stands.
- **Proposal.**
  1. One scene, early in chapter 2 or 3, where an NPC or a rumour names the
     Tower (a stair on the coast that "keeps what you cannot carry", the
     words of `tower_death` already say so). One line from a companion.
  2. An intro card the first time the Tower opens: three sentences, who built
     it, why people climb, what the Marks are. **[picture first]**
  3. A callback the other way: after the first Tower win, one line in the next
     camp scene.
  4. A line or two in `npcs.json` and the clans' text tying the six oaths to
     what they are in the story.
- **Size M. Narrative writes all words and scenes; UX for the card.
  Rank 1.**

**T2. The climb has no narrator.**
- Boss lines: 3 (`tower_boss_line_10`, `_20`, `_30`). The wardens (5, 15, 25)
  have none. A boss is announced by a tag ("FLOOR 10 · BOSS") and one line.
- End: one `tower_death` ("The stair keeps what you could not carry. You
  reached floor {n}.") and one `tower_victory` for every calling, Heat and oath.
- The floor names are the only text that changes floor to floor. Nothing
  marks the thirds (the foot, the middle, the roof), though the names clearly
  mean them.
- Heat lines are rules ("Every foe hits a little harder."), not fiction.
- **Proposal.**
  - A line for each warden (5, 15, 25) and a second for each boss when you
    arrive, one when you win.
  - Three narrator lines per third, shown once on the first floor of each
    (floors 1, 11, 21), told in the Tower's voice.
  - Death and victory by variant: by calling (4), and by whether you are
    sworn or at Heat. 8 to 12 lines each.
  - A foe line (what the fight's first enemy says) for the wardens and
    bosses only.
  - A line per fork (floors 4, 8, 13, 18, 23, 28) above "Three doors".
- **Size M. Narrative alone for the strings (keyed by floor, calling and
  heat; no numbers). UX decides where they sit **[picture first]**. Core is
  not needed. Rank 2.**

**T3. Nothing the player earns is lore.** The Marks buy dice, callings, clans
and perks. The recap's hints are advice.
- **Proposal.** A "codex" of 30 short entries, one for each floor, that opens
  the first time you pass a floor; a second set of clan tales that open with
  standing. Each is 2 to 4 lines. Same words used for the Heat names' own
  stories (Embers to Ash, one paragraph each, opened when the Heat opens).
- **Size L. Core for the unlock record, UX for the screen, Art for the plates
  **[picture first]**; Narrative writes the 40 or so entries. Rank 4.**

**T4. A recurring cast.** The Stair-Chandler and the Tally-Clerk are the best
voices in the Tower, but they are a title each, with no name and no memory.
- **Proposal.** Name them, give each a second line that depends on how many
  climbs you have made or won, and let the rival (the `rival` door) be "the last
  climber who fell here" when the records hold one.
- **Size M. Narrative for words; Core to expose the records as a read-only
  fact. Rank 9.**

**T5. Clan names in two registers.** The Tower says "the Grey Vigil", "the
Cinder Compact"; the story says "the Vigil" 32 times, "the Compact" 21, never
"Grey Vigil". Probably intentional (full name for a card, short name in
prose), but it deserves a canon line in `docs/` so that a later writer does
not break it.
- **Size S. Narrative alone. Rank 10.**

**T6. The fuse and the Hex are rules, not tales.** `tower_rare_*` (Brimming,
Spare die, Grudge, Hexborn) and the gamble lines are clear and short but have
no flavour line, unlike the events. A one-line second sentence each (in the
voice of the stair) would make the cards memorable.
- **Size S. Narrative alone; UX to show it if the card has room (360 px
  check). Rank 8.**

### The climb as a tale

What would make a run feel like a tale, in order of cost:

1. **A reason** (T1): the Tower is a place in the world, with a word of why.
2. **A voice** (T2): one narrator, three lines a third, and an end that depends
   on how you climbed.
3. **A face** (T4): the same two shopkeepers every time, remembering.
4. **A reward that is a story** (T3): the codex.
5. **A thread across runs**: the recap already says what went wrong; a
   one-line "the stair remembers" that names one thing from the last climb
   (the floor you fell from, the oath you kept) is the cheapest thread. Core
   exposes the last record; Narrative writes the 20 lines. Size S to M.

---

## 3. New features worth building

Each with what the player gets.

| Feature | The player gets | Size | Who |
|---|---|---|---|
| Tower intro and world link (T1) | A reason to climb and a place on the map of the story | M | Narrative, UX |
| Narrator and end variants (T2) | A climb that reads like a tale, and a death that depends on how they climbed | M | Narrative, UX |
| Companion reactions in chapters 3 to 5 (S1) | A party that talks about what just happened, all game long | S to M | Narrative |
| Tower codex (T3) | Something to read for every Mark earned | L | Core, UX, Art, Narrative |
| Chapter 6 and 7 side quests, one for chapter 1 (S2) | More to do where the story is thin | M each | Narrative, Core |
| Achievements for companions, nemeses, clans, the Tower (S4) | Goals that tell the story back | S + S | Narrative, Core |
| Per-companion epilogue lines (S5) | A last word from each loyal friend | S | Narrative |
| "The stair remembers" line (climb thread) | A link between one climb and the next | S to M | Narrative, Core |

---

## Held and not repeated here

The drafts the user already holds (P4, P1b, P9, the "Vide" or "Néant" label)
are not in this list. The companion second beats (P3) and the intrigue hints
(P1c) are shipped (v2.7.1 and v2.7.2); the items above build on them.
