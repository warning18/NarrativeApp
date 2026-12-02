# The Titan myth as the base story: an evaluation

Review only. No data or string was changed. Written by Narrative on branch
`claude/narrative-review`, 2 December 2026. The myth is the user's text, quoted
to Narrative by the manager ("Chroniques du Voile de la Lanterne": the Titans,
the Dissidents, the Inverted Towers, the Dessinateurs, the Grand Déchirement,
the Lantern clan gone to rot). I checked it against `factions.json`,
`subclans.json`, `houses.json`, `races.json`, `titles.json`, `chapters.json`,
`geography.json`, the DAG, and the Tower's strings.

**Short answer.** It fits, and better than I expected. The current game already
has the skeleton the myth explains: power that must be *worn* (sewn, painted,
cut, inked), a hidden order that burned the people who "drew with the old
blood", a Lantern that rules half the world, a wound ("the tear") nobody
explains, and a Shroud made of something other than cloth. The myth gives all
of it a cause. It contradicts three small things and one large one (the tear),
and adds a layer that nothing covers.

---

## 1. Fit

### 1a. What it confirms

| In the myth | In the game today | Where |
|---|---|---|
| Power is carried on a support, never drunk | "In this world power is not held; it is worn." Sewn, painted, cut, inked. | DAG `0`; `races.json` (human, elf, dwarf, orc) |
| The four peoples born of the Titans: dwarves, elves, orcs, humans | The four playable peoples with exactly those four traditions, plus **voidkin** | `races.json` |
| Absorbing the giants' essence "by the body" leads to the madness of the harvest | **Voidkin**: "touched by the Shroud", hit hard, break easily; "power was never sewn, painted, cut or inked; the tear left it, and no door in the world is glad to see it" | `races.json` `voidkin` |
| The sigil on an inert support: masks, dice, banners | White masks and standards of the Inquisition, companions' sigils sewn and painted at the banner loft, a die as the game's own instrument | DAG `0`, `100`; `houses.json` `banner_loft`; the dice and skill banners |
| The Dessinateurs (those who draw) | The **Open Hand**: "What is drawn, holds"; they "drew with the old blood and held the Seal whole on this coast for centuries, until the Dominion burned them and struck their name from every record". Also the title **Drawer** ("Main qui trace"). | `factions.json` `open_hand`; `titles.json` `drawer`; DAG `7590_open_hand` |
| A Lantern clan, heir of the liberators, that rotted from inside | The **Lantern Dominion** ("One flame, one law"), its Lantern Throne, the First Lantern burning over Candlehold for 600 years, a Regent with a rite that needs the player's blood | `factions.json` `dominion`; DAG `7500`, `7510_dominion`, `7520_vane` |
| The corrupted heirs preach the Titans' return and keep the relics | The Inquisition **does not burn the Shroud, it collects it** | DAG `5010_letter` |
| Giants exist and are few | "The last giants of Highhearth" cut a sign once and for good; Alster's old stone giant | `factions.json` `giants`; `geography.json` `alster` |
| A descent where the revolution was trained | The **Drowned Stair** and the Hollow Court at its foot, ch. 4; the Vigil and the Reliquary send people down it | DAG `5010_*`, `5100`; `chapters.json` `ch4` |
| A tear in the world | "The tear", the Shroud, the Herald, the faces the Void took | DAG `7002_approach`, `7800` |

### 1b. What it contradicts

Ranked by weight.

1. **Age of the tear (large).** The game's tear is young. The Grey Vigil "has
   kept the watch on the last ridge before the tear for thirty-eight years"
   (`factions.json` `vigil`); chapter 8 says the Herald "kept its patience
   longer than forty years" (DAG `7800`). The myth's *Grand Déchirement* is the
   ancient war that killed the Titans. The two words are cousins, so this is a
   chance as much as a clash. **Fix:** keep both. The *Déchirement* (the
   Tearing) ended the Titans, long ago. The *tear* (la déchirure) is the place
   where their stillness has begun to come undone, forty years ago. Nobody in
   the story needs to know the link until chapter 5 or 6. Text only if told
   through the epigraphs and a few scenes; it changes what a handful of lines
   mean (see 2b).
2. **The other side (medium, and the one open question).** The game says the
   tear leads to "the other side": the Void, the Herald, reflections "wearing a
   face the Void had taken", children given back by the water as "a piece of the
   other side, wearing one" (DAG `7002_approach`, `6010_returned_roll`). The
   myth has no Void. **A decision is needed:** is the Void the *stilled
   Titans' side of the world* (their dream, their grave, the unspent motion), or
   something else? My suggestion is the first: the Void is where the "supply
   line" still runs, the ferveur the peoples once gave that nobody collects. It
   makes the Herald a *relay* (the Titans' mouthpiece) and the voidkin the
   children of an old harvest that never stopped. Without that decision, the
   myth and the chapter-5/8 scenes will argue.
3. **The Dominion's face (medium).** The myth's Lantern clan is a *sect* that
   preaches the Titans' return. The Dominion in the game is a state of law
   ("One flame, one law") with eight Houses and an Inquisition that publicly
   burns what the tear leaves. Not a contradiction if the Dominion has two
   faces: the public one, and the inner circle (the Regent, the Cantors, the
   Black Reliquary: see `subclans.json`) who hold the old doctrine. The scenes
   already hint at it (`5010_letter`, `6010_returned_roll`, `7520_vane`). It
   means the **clan** and the **state** are not the same size: say "the Lantern
   clan" for the inner order and keep "the Dominion" for the state.
4. **Skin and scars as supports (small).** The myth says the support is
   *inert*. The game's elves carry the sigil on skin, the orcs under scar
   tissue. **Fix:** read the four traditions as four *notches* (a notch is
   whatever the sigil is cut into); skin and scar are the living kind and the
   myth's masks, dice and banners are the inert kind. Both can stand: the
   living support is what the revolution's descendants fell back on after the
   Dominion burned the Open Hand. No line to change.
5. **The giants (small).** The myth massacres "les tribus de géants relais".
   The game has *last* giants alive. Reads well as survivors. One sentence to
   say the Highhearth giants are the relay tribes' remnant, and that Titans are
   something else and much larger.
6. **Names.** "Voile de la Lanterne": there is **no** organisation of that name
   today. "Voile" in the French data is almost always the sail of a ship
   (`ships.json`, `shops.json`, `geography.json`); "Veil" in English appears
   only in a spell ("Smoke Veil"), its spellbook, and two die faces ("Umbral
   Veil", "Shard Veil"), never as an organisation. What the game *does* have is the **Hooded Lantern** (the black
   hood on the lantern at Vane's collar, `7520_*`), and the **Shroud**
   ("Linceul"). Suggestion: the *Veil* is the hood on the Lantern; it names
   the dissident order that first covered the flame (a hood is what you put on
   a light to hide it from the Titans), and the Dominion kept the hood as
   an emblem after forgetting why. Two cloths, the Veil and the Shroud, is
   a pair the myth does not mention but invites.
7. **Peoples the myth omits.** Oni, Tide-Kin, the Kindly Ones, the Mire Courts
   are in the game and not in the myth's list of four. They can be older,
   or from elsewhere; the myth does not forbid either. A decision for later.

### 1c. What it adds that nothing covers

- **The Titans themselves.** The words "Titan" and "Titans" appear in the
  game's data and story 0 times.
- **Where the peoples come from** (bone, fibre, tooth, skin) and why four
  traditions of wearing power exist.
- **Why power must be worn:** the harvest logic. The blessings given to kings
  and chiefs were bait, and a consumed soul fed the march.
- **What the Inverted Towers were**, and what a Tower might be.
- **Why the Dominion keeps the Shroud:** it is a Titan's skin ("les Humains se
  tissèrent de leur épiderme"), the cloth the humans' sewn power is made of.
- **What the war of the clans is:** the Titans' motion going on. It gives the
  Inquisition-versus-clans arc (and the Tower's wars) a single cause.
- **A fuel line:** ferveur. It turns the Regent's rite, the Penitents' penance
  and the Choir's vows into one economy of faith.

---

## 2. Merging it as the base story

### 2a. Where it is revealed

Do not put it in the prologue as a block. Node `0` speaks in a first-person,
dry voice ("patient as a creditor"); the myth is a chronicle voice. Keep the
chronicle as a **book the player finds**, and hand it out in pieces.

| Where | What | Size |
|---|---|---|
| **A chapter epigraph** (every chapter card) | One line of the "Chroniques du Voile de la Lanterne" at the top of each chapter, from the user's text, in the order of the myth. The opening quote becomes the epigraph of the first chapter. | S (words, Narrative); M (the card, UX **[picture first]**) |
| **Codex** | A book entry that fills as chapters pass: the Titans, the peoples, the Dessinateurs, the Deschirement. | M (text); L with the screen (Core unlock, UX **[picture first]**) |
| **Chapter 2 or 3** | A rumour: the "first walkers", said as folk talk; a giant's sign at Highhearth read as a map. | S per scene |
| **Chapter 4, Drowned Stair** | The descent is an Inverted Tower: the Court at its foot is what the revolution became or what it left. First hard evidence. | M (a few scenes re-read) |
| **Chapter 5, Reliquary** | The Shroud is a Titan's skin; the roll of returned children is the harvest's old line still running. | M |
| **Chapter 7, the Throne** | The Regent's rite is the harvest; the Dominion's inner order is the rotted Lantern clan. The player is asked to take the Throne and the myth tells them what it is. | M |
| **Chapter 8** | The player's choice (alignment epilogues, `alignment_epilogues`) becomes: feed the march, or keep the stillness. | M to L |

### 2b. What it re-reads

Nothing needs to be thrown out. Re-read, with a line added or changed:

- **Node `0`** ("power is worn"): unchanged; the chronicle later says why.
- **Origin nodes `1000`, `1001`, `1002`** (the Grey Shroud dug up from the floor
  of the house): it is a piece of Titan skin; no change until chapter 5.
- **Vigil's thirty-eight years** and **`7800`'s forty years**: the tear is the
  stillness cracking; no change to the text, but the reading changes.
- **`5010_letter`** ("the Inquisition did not burn the Shroud, it collected
  it"): now it is a harvest, not a theft.
- **`6010_returned_roll`**: the water gives back a child "wearing a face";
  the Void is the Titans' side.
- **`7520_vane`** (the Regent "had wanted my blood for his rite"): the rite is
  the harvest's old rite.
- **`7590_open_hand`** and the **Seal**: the Open Hand are the true heirs of
  the Dessinateurs, which is why the Dominion burned them.
- **Voidkin** (races, companions): the cost of harvest, now with a reason.

### 2c. What would have to change, and its size

1. **Lore bible** (S): one page that fixes the vocabulary (Titans, relays,
   giants, the Veil, the Shroud, the Déchirement, the tear) and the decision on
   the Void. Narrative; first thing to do.
2. **Epigraphs** (S words + M card): 8 short quotes. UX for the card.
3. **Re-read pass** (M): ten to twenty scenes get one added or changed
   sentence, in English and French. Narrative alone, with the usual tests
   (`story_graph_integrity`, FR typography, `qa_story_fr`).
4. **Codex** (L): needs a Core unlock hook, a UX screen and Art plates.
5. **New scenes** (M to L): a chapter-4 "descent" scene, a chapter-7 rite
   scene, one for chapter 8; or the existing ones extended.
6. **Core data**: none required for the lore; only the codex's unlocks, and any
   renamed enemy (not recommended).

---

## 3. The Tower

The myth reads as an answer to "the Tower is in the story 0 times".

### 3a. Could our Tower be an Inverted Tower?

**Yes, as a climb back up out of one.** The Tower's own words already say it.
The floor names go: *The Foot of the Stair, Ash Landing, The Wet Steps, The
Drip Hall, The Flooded Hall, The Quiet Chapel, The Narrow Door, The Great Hall,
The Bell Stair, The Windward Steps, Grey Battlements, The Open Roof, The Thin
Air, The Summit*. Wet, dripping, flooded, a chapel and a narrow door, then
wind, an open roof, thin air, sky. And the victory line is "The top. No door,
only sky, and the whole climb behind you." That is a **cellar that ends in the
open**, not a tower that ends in a roof. Read as an Inverted Tower, the climb
is *out of the abyss the dissidents dug*, to the light they were hiding from.

- **Why "Ashen".** The Tower was burned or sealed; its lid is ash. The **Heat**
  names (Embers, Smoke, Flame, Pyre, Ash) are the Lantern burning: the harder
  the climb, the closer to the flame.
- **A descent instead?** It would flip the UI (floor numbers going up). Not
  recommended.
- **Lore only.** Yes, entirely. Intro card, floor flavour, a codex entry.

### 3b. The Titans as floors, wardens and bosses?

- **Not the Titans.** A Titan is a continent. They sleep in the stone.
- **The bosses** ("a pact sealed in blood", "keeps the Great Hall", "a crown the
  tear wore first") already read as **chiefs who took the bait**: the kings and
  clan heads whose blessings fed the march. Three consumed chieftains, one
  for each third. Floor 30's line ("a crown the tear wore first") ties to the
  tear.
- **The wardens** (5, 15, 25) as **relay giants**: the tribes the
  revolution did not finish.
- **Lore only:** the lines (`tower_boss_line_N`, the narrator sample in
  `narrative-climb-narrator-sample.md`). **Needs Core and Art** only if the
  enemies themselves are renamed or redrawn; I recommend they are not.
- **A variant I do not recommend:** the Tower as the spine of a fallen Titan
  (30 floors as vertebrae). It competes with the Inverted Tower; pick one.

### 3c. The Dessinateurs and the dice and the pouches

- **Dice.** The Tower's dice (the Flame Die, the Tide Die, the Tearglass Die)
  are "dés taillés dans la roche", the inert support. A line each in the
  unlock text. **Lore only.**
- **The pouches** (gear, supplies, purse, gamble): the Dessinateur's bag, the
  tools of a descent. Wording only. **Lore only.**
- **The oaths** (six clans): which school of tracing you answer to. Already
  in the Tower's words; one line each. **Lore only.**
- **Marks** ("Ash Marks"): a mark is a notch. One line in the Marks tab.
  **Lore only.**
- **Masks and banners.** A ceramic mask on the start screen, a banner on the
  recap: **needs Art, then UX [picture first]**.
- **Core:** nothing. No rule or number follows from any of this.

---

## 4. The text itself

### Strengths

- The **epigraph** is the best line: "la seule tactique viable est de creuser
  l'abîme où elle s'effondrera". It states the whole book.
- The **creation of the peoples** is the strongest paragraph: four verbs for
  four peoples (*s'arrachèrent*, *glissèrent*, *jaillirent*, *se tissèrent*),
  each fitting its material.
- **"Ils ne subissaient pas le monde, ils le frayaient"** and
  **"on ne boit pas l'ouragan"** are quotable and exact.
- The **turn** ("Mais aucune victoire ne survit éternellement…") and the
  **last line** ("opérée par ceux-là mêmes qui croyaient l'avoir arrêté") close
  well.
- The register (cold, geological) is the opposite of the game's dry
  first-person humour, which makes it work as a *quoted* chronicle.

### To tighten (suggestions; it is your prose)

1. **Repeated words.** *absolue / absolu* (force absolue, ligne de
   ravitaillement absolue, paralysie absolue, dogme absolu); *implacable*
   (mécanique implacable, soleil implacable); *écrasé / écrasante / écrasant*;
   *majestueuses / majestueux*; *inversé / Inversées / à l'envers*. Keep one of
   each at its strongest place.
2. **Mixed images in one paragraph.** "Le tracé devint un brise-lames, une
   tranchée psychique. Le sigile est une encoche dans le flux. Il fend
   l'énergie brute…": a breakwater, a trench and a notch in three sentences.
   Choose the notch (it is the one that links to the game's marks) and let the
   others go, or one image per sentence.
3. **Unexplained terms.** *Géants relais* (relay tribes) is the first time the
   book says the Titans had intermediaries; one clause would do. *Entériner le
   temps du monde* is obscure. *Grand Déchirement* arrives as if known; the
   quote could name it once before.
4. **Titans, colosses, géants.** The text moves between the three for the
   Titans, and "sang de géant" at the end. If the game keeps *giants* for
   a smaller people (Highhearth, 1b-5), the book should say "sang de Titan".
5. **Pace.** The paragraph on the dissidents' descent is the densest, and it
   carries the core idea (the sigil). Consider breaking it in two at "Dans
   l'obscurité de ces gouffres…".
6. **Typography for the game.** The game's French uses curly apostrophes (’)
   and non-breaking spaces before `: ; ! ?` and inside « » (the lint tests
   require it). The quoted text uses straight apostrophes and plain spaces; I
   will convert it on the way in.

### A short English version (tone check)

> *"Immensity has a price. To move such a mass takes an ocean of fervour. And
> against an absolute force, the only workable tactic is to dig the abyss where
> it will fall."*
> *— Chronicles of the Lantern's Veil*
>
> Since the dawn of time, there were the Titans.
>
> As if they turned the earth by the tearing of their steps, majestic
> catastrophes advanced through the first light of the world. Forever in
> motion, they did not walk the continents: they were their drift. Like
> tectonic plates under an open sky, the relentless machinery of their march
> redrew the face of the globe without end. Under the incalculable weight of
> their heels the bedrock turned to glass, and the inertia of each stride
> gouged abyssal craters that would become inland seas. They did not endure
> the world. They cleared its way.

*(Notes: "Veil" for "Voile", which the game does not use yet, see 1b-6;
"tearing of their steps" keeps the pun on *arrachement*, and it quietly
prepares the "tear".)*

---

## 5. Recommendation

1. **Adopt it as the base story, as a layer beneath, not a replacement.** The
   current story keeps its voice, its scenes and its ids; the myth becomes the
   chronicle the player finds in pieces and the reason behind five things the
   game already shows (power worn, the Open Hand's fall, the Shroud, the
   voidkin, the Dominion's hidden face).
2. **Decide the Void first.** One line from the user ("the other side is the
   Titans' side / something else") unlocks the lore bible; without it the
   chapter-5 and chapter-8 scenes will argue with the myth.
3. **Start with the cheap, visible parts:** the lore bible (S), then the
   chapter epigraphs (words S, card M), then the ten to twenty re-read lines
   (M). The Tower as an Inverted Tower climbed out of costs only words.
4. **Leave the codex, new scenes and any enemy renaming for after the user has
   read the first three**; they are the L items and the ones that need Core,
   UX and Art.
5. **No code or data changes in this note;** nothing here is built.
