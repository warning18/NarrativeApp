# The story as it is, chapter by chapter, and where it could go

Review only. No data, string or code has been changed. Written by Narrative,
2 December 2026, on branch `claude/narrative-review`.

**What this is.** The user asked for (1) an overall review of the story, (2) a
detailed summary of each chapter, readable without playing, and (3) proposals
per chapter that keep the player surprised and emotionally involved in a dark,
epic world that stays close to reality (Dune and war-as-lived as touchstones),
with the Titan myth and a tower in every town woven in. All 491 scenes were
read in full, together with the quests, NPCs, companions, remarks, intrigues
and politics events.

**How it is organised.**

| File | What it holds |
|---|---|
| this file | the overall review, the through-lines I propose, the chapter map, the questions only the user can answer |
| [`story-chapters/ch1-alster.md`](story-chapters/ch1-alster.md) | Chapter 1: the prologue, Alster, the flight, the three origins |
| [`story-chapters/ch2-saltmouth.md`](story-chapters/ch2-saltmouth.md) | Chapter 2: Saltmouth |
| [`story-chapters/ch3-spire.md`](story-chapters/ch3-spire.md) | Chapter 3: The Spire of Judgment |
| [`story-chapters/ch4-hollow-court.md`](story-chapters/ch4-hollow-court.md) | Chapter 4: The Hollow Court |
| [`story-chapters/ch5-shrouds-truth.md`](story-chapters/ch5-shrouds-truth.md) | Chapter 5: The Shroud's Truth |
| [`story-chapters/ch6-hollow-shore.md`](story-chapters/ch6-hollow-shore.md) | Chapter 6: The Hollow Shore |
| [`story-chapters/ch7-lantern-throne.md`](story-chapters/ch7-lantern-throne.md) | Chapter 7: The Lantern Throne |
| [`story-chapters/ch8-beyond-the-tear.md`](story-chapters/ch8-beyond-the-tear.md) | Chapter 8: Beyond the Tear |
| [`story-chapters/companions.md`](story-chapters/companions.md) | the nine companions: arcs, what they have, what they lack |

Each chapter file has two parts: **A. What happens** (the summary, with scene
ids) and **B. Proposals** (each with a size, who builds it, and whether it
breaks an existing branch).

**Tags used in the proposals.**
- Size: **S** under a day, **M** a few days, **L** a week or more.
- Needs: **Narrative** (words and scenes only), **Core** (rules, numbers,
  data), **UX** (screens), **Art** (pictures), **Maps**.
- **[picture first]**: the player sees it; show a picture before building.
- **Breaks a branch?** "No" means it only adds text or a scene that existing
  saves can skip. "Yes" says what.
- **[user's call]**: a creative decision that is yours, not mine. They are
  collected in section 7.

**Two corrections to my earlier notes.**
- The Regent is **Cassian Oriel**. **Aurel Vane** is his **Inquisitor-General**.
  The flags and scene ids say `vane` for the whole Inquisition party, and the
  scene `7520_vane` blurs the two in one sentence. I use the correct titles
  throughout.
- The id ranges do not match the chapters one to one (see the map in section 4).

---

## 1. The story in one page

A gambler from the lower town of Alster loses a hand of cards on the night the
Lantern Dominion's Inquisition burns the city from the sky. Under the family
house is a grey cloth with an open-handed figure on it, which the player's
mother made her children swear never to dig for. The player's sister Lysa is
carried off by the Inquisitor-General, Aurel Vane, or saved, depending on one
fight. Either way the player crosses a desert with the cloth, meets a dog
(Vica) and a stranger who wears "the same cold, patient wrongness" as the
cloth (Vess), and reaches the sea.

The cloth is a piece of the **Grey Shroud**, cut in six. The story is the
gathering of the pieces: the heirloom, the Spire's standard (chapter 3), the
twin under the Hollow Court (chapter 4), the fourth in the Black Reliquary
(chapter 5), the fifth in a dead admiral's mainsail (chapter 6), the sixth
worn by the thing beyond the tear (chapter 8). On the way the player builds a
camp, a ship's crew and a Host; swears or refuses oaths to six clans;
collects nine companions; and learns what the Shroud is, who cut it, and why
the Inquisition buys every scrap of grey that the tear washes up. In chapter 7
the player takes the Lantern Throne at Candlehold. In chapter 8 the tear
answers the crowning; the Host crosses the Hollow Shore; the Sovereign is
killed; the Shroud is whole and, in all four endings, **undoes the night the
door was made**: the player wakes at the card table before the invasion,
remembering.

The shape is unusual and good: a tight, personal, mostly linear chapter 1; five
wide hub chapters in which a short main line (10 to 12 scenes) is surrounded by
sixty or more optional scenes; a funnel chapter (7) where seven banners lead to
seven coronations; and a short finale that ends by erasing the throne.

## 2. Themes, and the threads that carry them

**The story's real engine is bookkeeping of the dead.** Who counts, who is
counted, who keeps the list. The Inquisition's chalk lists (chapter 1); the
Court's skin-bound ledger and its "second ledger" of the takers (4); the Wall of
Names and the four hundred hanged (3); Orsabet's 411 and the Reliquary's roll
of four hundred "returned" children (5); the White Fleet's log (6); the three
thousand nine hundred and six names cut on the back of the Throne with "a
hand's breadth of bare stone" after the last (8). The best scenes in the game
are all about a name read aloud, copied, scratched twelve times on a wall, or
refused.

**Power is worn, not held.** Sewn, painted, cut, inked, or left by the tear.
The game states it in its first paragraph and then shows it in every clan
(masks, banners, lanterns, bells, dice, the Shroud on a back).

**Complicity.** Maren held the torch. Tobin sang over the burning. The
penitent Inquisitor "burned the Quarter on an order he had never read". The
player's own Lysa, in some branches, cannot be saved without a crime. The
story is at its strongest where the player must stand next to someone who did
the thing.

**Lines and inheritance.** The Open Hand's line, the Returned children, the
Wickwardens' fish baskets, Lysa, the mother who never explains.

**Threads, and how well they are carried:**

| Thread | Chapters | Verdict |
|---|---|---|
| **Lysa** | 1, 3 to 8 | The spine of the personal story. Seven resolutions in chapter 5 are the best writing in the game. Thin in 3 and 4 (a runner, a mask), almost absent in 7, and her one speaking scene (the needle, chapter 8) is not planted anywhere. |
| **The Shroud's pieces** | 1 to 8 | Clear and well counted. The fourth piece is "taken" without a scene, and is placed in three different rooms. |
| **Aurel Vane / the Inquisition** | 1 to 8 | The villain is on stage in chapter 1 and again only at the Hall (7), six chapters later. In between he is a name, a purse, a note signed "A. V." and a hooded lantern. His presence is too thin for the confrontation to land. |
| **The tear / the Void** | 1, 2, 3, 5, 6, 8 | Atmospheric, patient, restrained. Frequently touched, never explained; the Void speaks once (5) and the Sovereign once (8). **Left open on purpose** (see section 7, Q1). |
| **The Open Hand** | 1 to 8 | A superb slow reveal: a cloth, a sign-painter, a ledger page, a burned clan, a Wickwarden's fish baskets, a coronation by drawing. The best-built thread in the game. |
| **The Dominion's succession** | 2 to 7 | Interesting (Oriel / Morrow / Tallis, a will naming a fourth) but delivered mostly as flag-callbacks; the Hall is decided by a politics event, not by the player. |
| **Clans** | 2 to 8 | Each clan has a real voice. The seven coronations (7) are the strongest writing in the late game. |
| **Companions** | 1 to 8 | Excellent loyalty scenes (see the companions file); almost mute in the narration; second beats set flags nobody reads. |
| **The towers** | not yet | Do not exist as a thread. See section 5. |
| **The Titans** | not yet | Do not exist. The giants, the stone giants, the Sleeper's Face and the "before there were Houses" lines are existing hooks. |

## 3. What works, what sags

### What works (keep and protect)

1. **The voice.** First person, dry, noir, a gambler's idiom ("patient as a
   creditor"). It survives the grimmest scenes without ever turning cute.
2. **Chapter 1** as a unit: tight, escalating, with a villain who wants "two
   halves of something".
3. **The Lysa scenes** of chapter 5, above all `6010_lysa_dead` ("Not hers.
   Mine.") and `6010_masked` ("You told me she was dead." "It was kinder. It is
   nearly true now.").
4. **The Open Hand reveal chain**, from the raised hand on the grey cloth in
   `470` to the player drawing the whole figure at the Throne in
   `7590_open_hand`.
5. **The loyalty scenes** (nine of them, each with one object and one
   sentence): the dog-tags, the markers, the roll with the tick beside her
   name, the plank on the roof, the black book.
6. **The seven coronations** and the clan arrivals that precede them.
7. **Small, human beats inside hubs**: Tern Row's eleven boats, the helmsman
   who "cuts the rope again every night", Hathra's "Do not be kind", the
   Horn-Taker's 306 horns, the oni smith finding his own horn.
8. **The politics news lines** (short, specific, dryly funny).
9. **The time-loop ending** as an idea: the Shroud "undoes the night the door
   was made".

### What sags (ranked by how much the player feels it)

1. **The main line is short and the hubs are long.** In chapters 2 to 6 the
   must-play path is 10 to 12 scenes and the rest (55 to 80 scenes each) is
   optional hub content, much of it one paragraph, one button and a point of
   alignment. The player's best story is buried at the same level as the
   flavour.
2. **Consequence is mostly a callback sentence.** About 700 flags are set;
   most are read once, two chapters later, as one line. Twenty flags in
   chapter 2 are read nowhere. This is why choices *feel* weightless even when
   the writing is strong. (Detail per chapter.)
3. **The villain is offstage.** Vane meets the player twice (chapter 1 and the
   Hall in 7). The Void speaks once. The Sovereign speaks once. Epic stories
   need an opposition the player has heard.
4. **Companions are silent in the narration.** No companion speaks inside a
   scene in chapters 2 to 7. Their voices live in a remark system that reacts
   to about 60 choices, nearly half of them in chapter 7.
5. **Chapter 7 is a template** (one of 7 banners, one of 3 rivals, one of 7
   coronations). The best of it is the coronations; the middle is repeated.
6. **The ending undoes the story and the epilogues contradict it.** The four
   endings share a reset epilogue, while the alignment epilogues describe a
   built city or a worn crown.
7. **Promises not kept.** The alleys door at Saltmouth, the Court Inquisitor
   and the wall of names, the six Nemesis quests with no scenes, the note "I
   have the door", the Regent's trial, the cellar in the Reliquary Quarter,
   the keeper's daughter, a clause in each of the four `price_*` bargains.
8. **Lore numbers do not agree.** The tear is 38, 40 and 49 years old in
   different scenes; "the Long Night" names two events; three "Hesk" and two
   "Tallis" characters (details in the chapter files and the companions file).
9. **Hygiene.** About a dozen button texts disagree with their scene, a
   `{name}` placeholder is left in two scenes, one orphan scene (`270`), and
   two quests whose chapter tags are wrong. These are listed per chapter.

---

## 4. Chapter map

| Chapter | Title | Scene ids | Scenes | Shape | Main line | Fights / checks |
|---|---|---|---|---|---|---|
| 1 | Alster (prologue, flight, three origins) | `0`, `100`..`965`, `1000`..`1210` | 52 | mostly linear, one big fork (Lysa) | about 18 to 24 scenes | 20 / 10 |
| 2 | Saltmouth | `2xxx` | 71 | one hub of about 40 spokes, then a short run | about 10 | 18 / 14 |
| 3 | The Spire of Judgment | `3xxx`, camp `4999*` | 70 | three hubs, a short Spire spine | about 11 | 21 / 9 |
| 4 | The Hollow Court | `5xxx` | 71 | a 7-scene spine and three hubs | 7 | 12 / 14 |
| 5 | The Shroud's Truth | `6xxx` | 89 | a short spine and three hubs | about 10 to 12 | 23 / 12 |
| 6 | The Hollow Shore | `7001`, `7100*`, `7200*`, `7300`, `7002_orders`, `7002_throne` | about 55 | two hubs and a closer | 2 | few |
| 7 | The Lantern Throne | `7400`..`7590` + `beat2_*` | 38 | a funnel: banner, route, rival, coronation | 10 to 14 | 50 / 7 |
| 8 | Beyond the Tear | `7800*`, `7810`, then `7002_*`, `7003`..`7005_*`, `names_*`, `price_*` | about 30 | muster, then a short final run | about 12 | 3 / 0 |

Note: the `7002*` to `7005*` scenes sit in the chapter-6 id range but are the
chapter-8 finale. The nine `loyal_*`, nine `beat2_*`, six `names_*` and six
`price_*` scenes carry non-numeric ids.

---

## 5. The proposal layer: ten through-lines

The per-chapter proposals hang from ten ideas. Each chapter file names which
through-line it serves, so you can accept the idea once and see where it
lands. **Nothing here settles what the Void is** (your instruction); where a
reveal could be misread as doing so, I say how to word it.

### G1. The Chronicle: a book the player ends up writing

*The Titan myth enters as a chronicle, and the chronicle turns out to be the
narrator's own.* Every chapter opens with one or two lines from the
"Chroniques du Voile de la Lanterne", taken from the user's text, in the order
of the myth (the epigraph first, then the Titans, then the peoples, then the
dissidents, the sigil, the Tearing, the rot). Players read them as quotation
from an old book. The prologue already says: "I have asked it at many card
tables since." At the end (chapter 8), after the player wakes in the card room
before the invasion, remembering, the last page shows the **Chronicle is what
the claimant writes next**: a warning, in the dissidents' voice, to whoever
reads it ("the only workable tactic is to dig the abyss where it will fall").
It explains why a gambler's voice and a chronicler's voice coexist, makes the
loop a deliberate act, and costs only words (and a chapter-card line for UX).

- **Size** S for the nine epigraphs and the last page; M for the card.
- **Needs** Narrative, UX **[picture first]** for the epigraph on the chapter card.
- **Breaks a branch?** No.

### G2. The Muster Roll: the camp has faces

Losses hurt when the player has met the person. Today the camp is a number.
Proposal: a small recurring cast of named camp people, introduced early and
tracked by flags the story already sets: the cleric with three orphans from the
Saltmouth wharf (`2900_boat_fixed`), Dunn the lantern-maker, Nell from the
Kindly Hill, Ide and her mother from Wrack's End, the fire-keeper at the
camp, a cook. The chapter-5 siege and the chapter-8 muster then take the dead
**from this list**, so the player reads names they know. No new system: callbacks
and flags, plus an optional one-page roll.

- **Size** M (writing and flags across chapters 2, 4, 5, 8); optional screen M.
- **Needs** Narrative; UX only if the roll is shown on a screen.
- **Breaks a branch?** No (adds callbacks; the siege outcomes keep their ids).

### G3. The Winter Count: scarcity and logistics

The Dune touchstone, in small. The camp lives on stores; the Eel carries twenty
or a hundred; a Host has to be fed to cross a shore. Each chapter gets one or
two short scenes or callbacks about **who eats**, **water**, **who is owed**,
**who carries what**: a ration decision at the camp in chapter 3 whose weight
depends on the refugee choice from chapter 2; a salt-and-water line at Rimewell;
the cook who "knew everything" at the muster. War becomes what it is: arithmetic
and mouths.

- **Size** S to M. **Needs** Narrative (gold values may be tuned by Core).
- **Breaks a branch?** No.

### G4. A tower in every town

The user's brief: each town has a huge, ancient tower, a symbol of power, that
nobody has seen the end of, perhaps with deep relics. Working names (all
subject to the user):

| Town | The tower | What people say | What nobody has seen | A deep relic | Chapter |
|---|---|---|---|---|---|
| Alster | **the Mast** (la Mâture), where the white airships moor | "The Inquisition ties up to the Lantern." | its top, above the cloud | a mooring ring too large for any ship | 1 |
| Saltmouth | **the Rope Stair**, behind the Crows' green door | the Keyholders hold forty keys | the stair has forty-one doors | a chair facing the last one | 2 |
| Ashen Quarter | **the Spire of Judgment** (exists) | the Inquisition's mother-house | its foundation: the Spire is built on an older stair | the High Warden's grey standard | 3 |
| Drowned Cloister | **the Drowned Stair**, an inverted tower dug downward | "go down loud; quiet is what it likes" | its bottom | a ceramic mask fired in the dark | 4 |
| Reliquary Quarter | **the Black Stump** at the city's centre | nobody looks up at it | both ends | the muniment room, the roll | 5 |
| White Anchorage | **the Glass Spar**, half-buried at the Glass Strand | a footprint, say the giants | where it goes down | a die, cut from the glass | 6 |
| Candlehold | **the First Lantern's stair**, eight flights | "a city grown around one lamp" | the top of the lamp's post | the ledge Perrin Ash trimmed for nine years | 7 |

- The **game's Tower mode** (the Ashen Tower, thirty floors) becomes the one
  tower the player can actually *enter*: the Spire's older stair, the one that
  does not burn. It already reads like an inverted tower climbed out of (wet
  steps, a drip hall, a flooded hall, then wind and sky; the victory line is
  "no door, only sky"). This is the answer to "the Tower is in the story 0
  times".
- **Size** M for the seven short scenes and the Tower link; L if the user wants
  a map marker or a screen for each tower.
- **Needs** Narrative; Maps (markers), Art **[picture first]** for tower
  silhouettes; UX for any panel.
- **Breaks a branch?** No (additions to existing places).

### G5. The Veil: the hooded lantern gets its meaning

The game is full of *hooded* lanterns: the black hood at Vane's collar, the
Regent's Hooded Lantern on a chain, the chalk lantern on the camp's barrel with
an untouched purse under it, the wax seal, the knife, the clerk's note. They
are a motif nobody explains. The myth explains it: the dissidents' lantern was
**hooded**, to hide the flame from what could see it. The "Veil of the
Lantern" is the hood. Over the story:

- ch1 to ch5: the hood is only seen (cheap added images: "a lantern covered the
  way you cover a candle in a room where someone sleeps").
- ch6: the Admiral's log: the rite "had been tried before".
- ch7: the Dominion's coronation hands over a lamp "and watches to see whether
  they let it go out"; the Kindly Ones' bargain: the First Lantern was dark
  **eleven minutes**, and in them the tear began (`price_kindly`). The hood
  slipped. The Regent's Hooded Lantern is the hood, now kept as an emblem by
  people who forgot what it hid from.
- ch8: what the hood hid from stays unnamed. (This keeps the Void open.)

- **Size** S to M, spread over chapters. **Needs** Narrative.
- **Breaks a branch?** No.

### G6. The list with a place left ready

The Throne's three thousand nine hundred and six names end with "a hand's
breadth of bare stone" (`names_throne`: "Somebody left the place ready"). The
Herald cries the player's name (`7800`). They are the same fact. Proposal: let
the story *say so* when the player sits: the back of the Throne is cold, the
bare stone is exactly a name wide. And let the **Chronicle** (G1) answer the
cry. The reveal costs no scene, only the order of three sentences.

- **Size** S. **Needs** Narrative. **Breaks a branch?** No.

### G7. The Line: the claimant as instrument *[user's call, Q2]*

The darkest, Dune-shaped twist, and it is **already latent in the text**: the
Dominion's rite needs "the blood of the hand that drew [the pieces]" (`6010_record`);
the Open Hand was burned "to the last grown hand"; a note signed "A. V." says
"The line survives. Find it."; Vane "looked at the two siblings the way a man
looks at two halves of something he has been told belong together" (`450`);
the Inquisition buys grey cloth at a premium (`2015_informant`) and **collects**
the Shroud instead of burning it (`5010_letter`); a note says "You have four. I
have the door." Read together: **the Inquisition did not hunt the claimant. It
herded them.** Every piece the player gathers is carried toward the door the
Inquisition cannot open without the line. Chapter 7 is the moment the player
learns it, at the Hall, from Vane: "You carried them well."

The player's choice, then, is Dune's: obey the shape of the prophecy, or break
it. The existing ending (the Shroud undoing the night the door was made) is
already the breaking; the story only has to say so.

- **Size** M (about 8 short passages across chapters 1 to 7, plus the Hall).
- **Needs** Narrative. **Breaks a branch?** No.
- **The player's origin.** Three of the Wickwardens' lines (`6010_wickwarden`,
  `7520_tallis`: "We put them in fish baskets. I carried two myself.") fit the
  player and Lysa being *those two children*. Proposal: say it plainly in
  `7520_tallis`, for players who hold `open_hand_4` or `open_hand_5`.

### G8. Lysa's needle, planted

In `7004_stitch` Lysa says "I am better with a needle", which is a great line
and a new fact. Plant it: Lysa mending sailcloth in chapter 1 (`965`, `1000`),
the cloth's torn corner in chapter 2, a line in chapter 5 if she lives, so the
ending is a payoff and not an introduction.

- **Size** S. **Needs** Narrative. **Breaks a branch?** No.

### G9. Vane on stage, three times before the Hall

The confrontation in `7520_vane` has to land on six chapters of absence.
Proposal: three short appearances of Vane in person, each a different face of
the same man: a masked figure on the Saltmouth gate (chapter 2), the thin
clerk-envoy's visit made his own (chapter 3, `3005_lysa_price`, if Lysa was
lost), and the Cloister's drowned courier read aloud in his hand (chapter 4,
`5010_letter`). Each is one scene or a rewritten callback.

- **Size** M. **Needs** Narrative. **Breaks a branch?** No.

### G10. The loop, finished

Four endings share one epilogue paragraph. Proposal: four epilogues (what the
player *keeps* in each: a name, a scar, the dice, a date), the alignment
epilogues moved *after* the reset so they stop contradicting it, and the last
page of the Chronicle (G1).

- **Size** M. **Needs** Narrative. **Breaks a branch?** No.

---

## 6. How the proposals are sized and checked

- A proposal that adds a sentence or a scene to a scene that already exists
  **breaks nothing**: no ids change, no flags are renamed, the graph test still
  passes.
- A proposal that **adds an edge** to the story graph (for example wiring the
  orphan `270`, or a new choice in a hub) is marked "adds an edge". The graph
  integrity test lists `270` as parked, so that test changes with it.
- A proposal that **moves** a scene (for example the `beat2_*` scenes to the
  chapter-8 eve) is marked "Yes: moves", and says what reads the moved flags.
- Anything that touches rules, rewards or enemy data is marked **Core**. I
  propose no number.

---

## 7. What it adds up to

About **100 proposals** across the eight chapters and the companions file:
**52 small** (a sentence to a day), **43 medium** (a scene, a few days; counting
the S-to-M and M-to-L ones), **5 large**. Twelve touch the story graph and say so
(a new edge, a moved scene, a renamed id); every other proposal adds text to a
scene that exists and cannot break a save.

| | Needs only Narrative | Needs Core | Needs UX | Needs Art | Needs Maps |
|---|---|---|---|---|---|
| Count (approx.) | about 80 | about 10 (ids, a fight placement, gold values, orphan flags) | about 4 (the epigraph card, the Roll) | about 8 pictures first (towers, the mask, the die, the stump, the glass) | 1 (tower markers) |

A suggested order, if the user wants to build:

1. **Wave 1: words only, no new scene** (about 45 small items): the nine epigraphs
   (G1), the hygiene lists, the one-sentence seeds (the hood, the bare stone, the
   giant that was never carved, the Sleeper's cheek), Vane's looks (1.4), Lysa's
   needle (G8).
2. **Wave 2: the scenes that change how it feels** (about 25 medium items): Mother
   Hesk speaks (4.1), the Admiral speaks (6.1), Vane at the fire (3.5), the rivals
   can be answered (7.2), the Regent's judgment (7.4), Kelda holds the beach (8.2),
   the four epilogues and the Chronicle's last page (8.9, 8.1), the camp's roll (G2).
3. **Wave 3: structure** (the large items): walk the Drowned Stair (4.2), the chapter-6
   spine (6.5), the Nemesis scenes (3.10, 4.7), the muster as a night (8.10).

---

## 8. Questions only the user can answer

Each has my recommendation. They are ordered by how many proposals depend on them.

**Q1. The Void.** You said to decide later. **Lines that would settle it** are
marked in the chapter files: 5.3 (the man who opened the tear stands at the Dead
Heart), 4.3 (what is behind the Court's bricked door), 5.9 (the Void's speech),
8.7 (the Sovereign's throne room). Everything else is neutral. *Recommendation:*
read chapters 5 to 8 with those four marked, then decide. Until then, do not build
5.3.

**Q2. The Line (G7).** Do you want the twist that the Inquisition **herded** the
claimant, and that the player and Lysa are "the two" a Wickwarden carried out of
the Unmaking in a fish basket? It is latent in the text (the rite needs the Hand's
blood; "The line survives. Find it."; Vane's gaze at `450`; grey cloth paid at a
premium; the Inquisition collecting the Shroud). *Recommendation:* **yes.** It is
the most economical reversal available and it turns the player's road into Dune's
question: obey the shape someone drew for you, or break it. It also makes the
ending's reset a deliberate refusal. If **no**, drop 7.1, 7.3, 1.4, 1.6 and part of
5.10; the rest stands.

**Q3. Who is Vane, and who left the note?** Options: **(a)** a zealot with a
reason (he believes the Lantern's door is the world's only safety; no
redemption, but *right about one thing*); **(b)** a double agent of the Veil; **(c)**
a plain villain. And "I have the door" / "A. V.": the same man, or a third hand (the
Veil's last clerk, 6.4)? *Recommendation:* **(a)**, and the note is Vane's; the Veil's
clerk is a separate, smaller ally who explains the hood and nothing else. It keeps the
antagonist coherent and makes the hooded lantern *two* things: the emblem of a rite
and the memory of a refusal.

**Q4. The towers (G4).** Is the game's Ashen Tower mode the **Spire's older stair,
climbed out of**? Are the seven story towers (the Mast, the Rope Stair, the Spire's
stair, the Drowned Stair, the Black Stump, the Glass Spar, the First Lantern's
stair) the right seven, with the Inverted Tower only at the Drowned Stair?
*Recommendation:* **yes**, with the Drowned Stair as the one tower the player
*descends*, and Candlehold's the one they are *crowned under*. Say if you want
towers shown on the map (Maps) or only told.

**Q5. The loop and the Chronicle (G1, G10).** Keep the ending as it is (the Shroud
undoes the night the door was made) and add the Chronicle's last page, so the
epigraphs turn out to be the claimant's own writing? *Recommendation:* **yes.** It
reconciles the prologue's retrospective voice with the myth's chronicle voice and
makes the reset a choice.

**Q6. Companion loss and departure.** Allow one planted, flag-driven companion loss
(Kelda holding the beach, 8.2) and four written departures (C.8)? Some players will
never see them. *Recommendation:* **yes**; a story with no loss cannot be dark.

**Q7. When is "Titan" said aloud?** Options: the book (epigraphs) names them from
chapter 1; in-world speech says "the walkers" until chapter 5 (the giants), and "heel"
only at the Glass Strand (6.2). *Recommendation:* exactly that. It lets the reader
learn the myth *before* any character does, which is the dramatic irony the chronicle
wants.

**Q8. Inventions.** Three proposals add a fact you did not write: **Vess was made in
the Court's hall** (C.4); **Sable is tied to the Crow Collector** (2.7, 7.6);
**the fourth piece is the chart-keeper's sister's bones** (5.2). *Recommendation:*
yes to the third (it is already almost said), yes to the first (it explains a line),
and the second only if you want one companion betrayal.

**Q9. Tone.** The story already allows a child's skull in a silver cage and a girl who
scratches the player's name twelve times. 2.3 (the skiff with the orphans) and 8.2
(Kelda) are harder. *Recommendation:* stay at the current level: imply, do not
depict; one loss per chapter that the player has met first.

**Q10. The Regent and the Inquisitor-General (naming).** The data ids (`7520_vane`,
`throne_backed_vane`) conflate the two. *Recommendation:* keep the ids (renaming is
risky); fix the text in one sentence per scene; add a note to the lore bible.

**Q11. Build order.** Do you want Wave 1 (words only) first and the rest after reading
it? *Recommendation:* **yes.** Wave 1 changes the *feel* of the whole game for the
least risk.

**Q12. The Veil's French name.** « Le Voile de la Lanterne » is the user's title and
works for the hood and the Shroud's cousin, « Linceul ». *Recommendation:* keep it for
the chronicle's title; use « capuchon » for the object; avoid « voile » in any scene
where a ship's sail is in play.
