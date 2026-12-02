# Chapter 4: The Hollow Court

Scene ids `5003`..`5200_*` (71 scenes). Part of the series in
[`../story-chapters-review.md`](../story-chapters-review.md).

---

## A. What happens

### Where and who

- **The Hollow Court's chamber** (`5003`..`5006`): the bottom of the Drowned
  Stair. A black altar, a circle of robed zealots whose **ash-ink** glows on
  bared arms ("worn the inked way, under the skin, where the Spire could not
  confiscate it"), and "the twin of the Grey Shroud, restless in its cradle of
  stone".
- **The Drowned Cloister** (hub `5010`): halfway down the Stair, "a cloister that
  had drowned rather than fallen", arches knee-deep in black water, candles on
  every ledge above the tide, refugees and deserters. "The Court lay deeper
  still, down a stair the water had already claimed."
- **Wrack's End** (hub `5100`): a wreckers' village clinging to the cliff above
  the Stair: houses built from hulls, **false lamps** set where no honest pilot
  would want a light.
- **The Kindly Hill** (hub `5200`): a green hill standing out of the grey fen,
  always a summer evening inside, a clock by the door counting each visit "to the
  minute"; the Kindly Ones are tall, beautiful, scrupulously fair, and never lie.

**Cast**: the Court's former **archivist** (she found her sister's name in what
she copied); a **deserter**; **Brannoc Reedtithe** (an elf healer); a drowned
**Inquisition courier**; **Brother Tobin** (a dwarf in a choir robe, a Court
deserter who trims candle wicks; also a companion elsewhere); a ghoul-bitten
sapper; a Candlebearer; a Heron's Wake guide; a Last Watch envoy; a woman in
grey (a Reliquary Thief); an oni boatman bringing word from Imeh; Wrack's End's
headman, a Tribunal clerk, a Keyholder, the **Tar-Hands** (Crow shipwrights),
**Ide** (a girl of fifteen who cuts weed, and her mother, a painted hand over
their door); **Nell**, this year's *teind* on the Kindly Hill; and in the chamber,
**Mother Hesk** and the **mate of the Lark**, asleep in the Shroud.

**Clans**: the Court (antagonist); the Wickwardens, the Crows, the Penitents,
the Vigil, the Mire, the Compact and the Open Hand (in Ide's family).

### Shape

**A 7-scene spine and three hubs.** The spine is the chamber chain: `5003` →
`5004` or `5004b` → `5004_altar` → `5005` → `5006_chase` (→ `5006_cornered`)
→ `6001`. The three hubs (Cloister 29 scenes, Wrack's End 22, Kindly Hill 13)
are map places the player visits first. **Structural oddity:** the camp's last
choice lands on `5003` while setting `travelPlaceId` to the Cloister; nothing
in the Cloister hub offers a way down to the Court. The Court's chamber is the
chapter's end, the hubs are its middle, and the Stair that joins them is never
walked on the page.

### Beat by beat

**The chamber** (the spine). `5003`: the passage opens on the kneeling circle.
"Experience, mine specifically, suggested that grace would not last." Confront
them (`5004`, no fight: the circle "scatters like smoke from a closing fist") or
cut them down (`5004b`, a fight with `hollow_court_zealot`). **The ledger** is
"bound in something that had once been skin". On the first page one name is
struck through "so often the pen had gone through the vellum": the **Open
Hand**; beneath it "the Unmaking", "a date nine years before the first night";
"survivors, children, given to the Wickwardens; not recovered"; in the margin
an open hand. **On the second page the player finds their parents' names.** In
`5004b` the player may tear that page out. `5004_altar` (tagged `[CHAPTER 4
END]`): on the stone cradle, twelve sleepers wrapped in grey ("the taken, the
ledger's newest page"), and the player knows two faces: **the mate of the Lark**
and **Mother Hesk**, the neighbour's wife who "sold us eggs and overcharged us".
"The cloth was the only thing between them and whatever the Court had been
making of them, and I needed the cloth." **Wake them first** (+2 alignment,
`court_woken`) or **cut the Shroud free without waking them** (-3,
`court_never_woke`). "Some arithmetic does not come out, however long you stand
over it. I stood over it a long time." `5005`: the roof shakes, loyalists flee,
the player climbs out "the ledger heavy in my arms" (or loots the dead). `5006_chase`:
the stair "split three ways below the old drain": sprint (DEX 14), fight, or bring
the roof down (STR 15); failure sends the player to `5006_cornered` (a forced
fight). Then `6001`.

**The Cloister** (`5010*`, about 29 scenes). The **archivist** says there were
two ledgers: "the one you'll find below is the list of the taken; the list of who
did the taking is kept by the Inquisitor at the bottom of the Stair. He has known
for years." On a return visit: the second ledger "is not a book, but a wall.
Names cut into the stair itself, one to a step. Read them going down. You will
not want to read them coming up." A **deserter** says: "The Court doesn't hold
the Stair because it wants the Stair. It holds it because something below it told
them to... It knew my name. If you go down, go down loud. Quiet is what it
likes." **The drowned courier's oilskin** (`5010_letter`): an Inquisitor's order
that whatever pieces of the grey the Court brings up go "to the Reliquary,
sealed, and not to the fire": "**The Inquisition did not burn the Shroud. It
collected it.**" Around these: ghouls and a sapper ("They were my crew"), a Court
Warden guarding a stair "that led nowhere", a span over a drop with a reliquary
box, Brannoc's fever-bark, the Candlebearers counting the galleries nightly
("one fewer; something is walking"), the Heron's Wake's three terms (no light
after dusk, no name spoken, step where she stepped), a crow double-agent,
**Tobin** (fight a ghoul beside him; later a hymn: "the song is not for the one
who hears it; it is so the one who sings knows they are not alone in the dark"),
and the first night the player sleeps underground.

**Wrack's End** (`5100*`, about 22 scenes). The **false lamps**: the headman
explains the economy: "The Court took its share of what came ashore in people,
not cargo. The village had never asked what for." Smash the lamps (+2) or ask
a share of the next wreck (+50 gold, -3); and later "A man should be paid for the
last honest thing he does. Sixty." The Tar-Hands refit; **Ide and the Fishbasket
Line** (the Open Hand's descendants, who paint a hand over their door "for luck,
and have forgotten whose hand it is"); the Dominion's clan step (carry the
Wickwarden's flame up the cliff, the lamp-room log: "Fog. Lit at the hour of
wolves"); the Tribunal's sealed vote for the Throne; the White Fleet's last
tender fitted with "a cradle in the hold, oak padded with sealed wool, and a
hatch wide enough for a coffin"; forty Anvil-Deaf voting in signs; and **the
Lysa raid**: a rider says boats are off the camp and "Lysa had a wall, a kettle
and forty beds, and she would not leave them". Ride back and hold, or go down the
Stair and trust the wall (and lose her, `lysa_taken_ch4`); if Lysa was already
lost, a child's porcelain mask arrives with a note: "Come to the chapel with the
chair. They say I am to say your name. I am trying to say it right."

**The Kindly Hill** (`5200*`, 13 scenes). The receipt for honestly bought bread;
riddles (failure costs a year of the player's life); **Nell**, the mortal who this
year pays the Court (every seventh year the hill pays it one): promise the rider
will not reach her, and later the rider's ledger says "received" beside her name,
or "she was going to be alive next month". A tap on a fever tree (never more
than a cup); a Returned girl's mask for "one small drawing"; the Heron's Wake
guide's price: do not answer a voice from the reeds.

### Choices that matter

- **`5004_altar`** (wake or not): the chapter's only real moral choice; it
  changes alignment, Penitent standing and a block of companion remarks, but **no
  scene in chapters 5 to 8 reads either flag**. Both set `open_hand_4`, which
  unlocks the Wickwarden's recognition scene in chapter 5.
- **`parents_page_taken`** (tear the page out): read in chapter 5 ("She noticed
  the torn stub at the second page and said nothing").
- **The Lysa raid** (`lysa_guarded` or `lysa_taken_ch4`): read in chapters 5, 6, 7;
  the single largest consequence in the chapter.
- **The Tribunal vote** (`vote_carried`/`vote_read`/`vote_refused`), **the
  Anvil-Deaf vote** (`charter_witnessed`), the Tar-Hands' refit, the Returned
  girl's mask, the intrigue stage markers (`plot_*_3`): read in chapters 5 and 6.
- Quest unlocks: `q_ch4_the_second_ledger`, `_ossuary_bounty`, `_tobins_vigil`,
  `_bark_tithe`.

**Weighty-looking, changes nothing:** the chase's three tactics (all end at
`6001`); `archivist_promise` (she asks for her sister's name; the callback is
never paid); the deserter; the false lamps; Nell; `bark_recovered`; `letter_copied`.

### Companions' part

None speak. **Tobin** is both a hub NPC and a companion with remarks (a
continuity wrinkle, and `{name}` appears raw in `5010_tobin`). The sleepers'
choice draws remarks from Malrik, Tobin, Maren, Vica, Vess and Grosh ("They
never woke. I keep telling myself that is a mercy. I keep not believing it":
Maren). Everyone is silent in the chase and the hubs.

### How it ends and what it sets up

At `6001`: "Daylight hit like a slap after so long underground." The player has the
second piece, the skin-bound ledger (or minus the parents' page), the chase
outcome, and the sleepers woken or not. Promised and not delivered: the
**Inquisitor of the second ledger** (quest objective `hollow_court_inquisitor`) is
never on stage; the **wall of names cut into the Stair** is only described.

### Craft: what works, what sags

**Works:** `5004` and `5004_altar` (the emotional peak: the parents' names "in
someone else's careful hand", "a less forgivable kind of knowing"); the origin
callback on Mother Hesk ("never once overcharged me") rewarding a chapter-1
choice; `5010_archivist_words`; `5010_deserter_later`; **`5010_letter`** (a clear
reveal); `5100_headman` (a chilling economy, humane too); `5100_house_fishbasket_line_drawn`
(tender); `5200` (the clock, the receipt, the fae's courtesy).

**Sags:**
- **The spine is seven scenes and the hubs sixty-four.** The main plot happens in
  the first seven.
- **The Stair is never walked.** The Inquisitor, the wall of names and the
  boss that the quest names do not exist as scenes.
- **The six Nemesis quests have no scenes**; their `nemq_*_trail` flags are not in
  the story text.
- **Two scenes share one ledger paragraph word for word** (`5004`, `5004b`);
  `5010_bark_cache` and `_fight` open with the same paragraph.
- **Tics:** "for reasons of its own", "scrupulously fair" three times in the Hill.
- **Continuity:** the Stair is "three days along the coast" (camp) and "a day
  below" Wrack's End; Colline Aimable here and Colline des Bienveillants in
  chapter 6; Tobin as stranger and companion; `5100_vote`'s second and third
  choices truncated in the extract.
- **Choices with no payoff:** the chase, the sleepers (beyond alignment and
  remarks), the archivist's promise, the lamps, Nell.

### Seeds already in the text

"Names cut into the stair itself, one to a step"; a stair "that led nowhere"
(`5010_warden`); "a stair the water had already claimed"; "something below it ...
knew my name"; ash-ink "under the skin" (the Court's flesh as support, the
opposite of masks, dice and banners); a hooded lantern chalked on a barrel and
the intrigue's third stage; the white-stone coffin cradle on the White Fleet's
tender; the Kindly Hill's three hundred years of teinds and its clock.

---

## B. Proposals

Serves G1, G2, G4 (the Drowned Stair is an inverted tower), G5, G7, G9.
Numbering: **4.n**.

### 4.1 Mother Hesk speaks *(a loss that hurts; pays 1.10)*
In `5004_altar`, if the player wakes the sleepers, **Mother Hesk is awake for
three minutes**. She asks one thing: where is Hesk? If the player covered him in
chapter 1 (`keeper_covered`), the answer is "He was covered." If not: "He was
under the house." She asks what the date is; she asks if the eggs sold; she does
not ask for the cloth. The mate of the Lark asks the same of the sea. Then they
go out "as themselves". If the player cuts the Shroud free without waking them
(`court_never_woke`), nothing speaks, and **the cloth is cold in the hands**.
The choice now costs what it said it would. The flags stay the same.
- Size S to M. Needs Narrative. Breaks a branch? No.

### 4.2 Walk the Stair *(G4: the first inverted tower)*
Add three or four short scenes between the Cloister and the chamber, so the
descent exists: the **counting stair** (each landing cut with names, "one to a
step"; the further down, the older the hand; the lowest names are not in a
script the player knows); a **wall that is the second ledger**, and **the Court's
Inquisitor** on a landing, reading the wall aloud to no one (the quest's boss,
`hollow_court_inquisitor`, already exists as an enemy and a quest objective). The
Inquisitor speaks one thing the letter did not: "We were told to bring it up. We
were not told what for." He fights or yields; either way the wall is read.
This makes the **Drowned Stair the first tower the player descends**: the
inverted tower of the myth, dug by dissidents, taken by the sea, kept by their
rot. Names, stairs and the word "down" all pay what chapter 3 (`3.1`) promised.
- Size M to L. Needs Narrative; Core to place the boss fight; Art **[picture
  first]** (a stair silhouette; the one place where the inverted tower is *seen*).
- **Breaks a branch? Yes: adds a path** between `5010` and `5003`. The camp's
  choice (`4999_camp` → `5003`) must route through it; the hubs stay on the map.

### 4.3 The bottom is not the bottom *(deep relic)*
After `5004_altar` the chamber has a **door in its floor**, bricked, warm, with
a lantern *hooded* on the lintel. The player does not open it. The Court's
zealots are guarding it, not the twin of the Shroud (which they were only
keeping close). The deserter's line ("something below told them to") gains an
object. In the niche beside the altar: **a ceramic mask**, fired black, with
two eye slits no wider than a thumb, warm to the touch, "fired in the dark by
someone who did not need to see". The player may take it; the die in the pocket
hums. This is the first **deep relic**, and the first physical evidence of the
dissidents' craft. It settles nothing about what is behind the door.
- Size M. Needs Narrative; Core if the mask becomes an item (I propose a
  description only); Art **[picture first]** (the mask).
- Breaks a branch? No.

### 4.4 The archivist's sister *(a betrayal turned inside out; earns a callback)*
If the player promised to bring back the archivist's sister's name
(`archivist_promise`), **the sister is one of the twelve sleepers** and the player
recognises the archivist's hands on her. The promise becomes the choice at
`5004_altar`: wake her (and the cloth is lost to that one cut) or cut her free
asleep. At the Cloister later, the archivist asks for the name. The player gives
it, or doesn't. It uses an existing flag that nothing reads today, adds no
scene, and doubles the cost of the altar.
- Size S. Needs Narrative. Breaks a branch? No.

### 4.5 The Lysa raid has a roll of the dead *(G2)*
`5100_lysa_raid`: "Lysa had a wall, a kettle and forty beds." If the player rides
back and holds (`lysa_guarded`), the camp loses **named** people: the cleric's
youngest orphan, Dunn, a dockhand; if the player does not, the same names are
among the dead the player reads about. Forty beds are forty faces the roll can
name. It is what makes chapter 5's siege land (see 5.4).
- Size M. Needs Narrative. Breaks a branch? No.

### 4.6 The Kindly Hill counts the steps *(Titan myth, quiet)*
The hill's clock, the teind and the three hundred years of treaty point at the
same thing: **the Kindly Ones have been paying the Court, and before the Court
the Stair, a mortal every seventh year, for as long as the hill has stood.** One
line in `5200_nell` from the Kindly Ones themselves: "We keep time for the
payment. Not for the payee." It does not say who the payee is. In chapter 8,
`price_kindly` (eleven minutes of dark) reads differently for a player who has
met Nell.
- Size S. Needs Narrative. Breaks a branch? No.

### 4.7 The six champions (optional)
See 3.10: the Nemesis quests have no scenes. Chapter 4's set (the
Lantern-Bearer's champion beneath the Hall, the Watch-Captain, the Last Hammer,
the Hand of the Mire, the Collector, the Confessor) are six people with a want
and a line. Short scenes keep the dark-epic promise that the opposition is
made of people.
- Size L. Needs Narrative; Core to place fights. Breaks a branch? No.

### 4.8 A betrayal inside the Cloister
`5010_clan_crows_2` (give the Keyholder to the Crows, or take his cut and
blame a dead man) is the chapter's best-made choice and it ends in a paragraph.
Extend it by one beat: the Keyholder, if given up, says one sentence the
player will remember ("I sold you nothing you had not already sold yourself"),
and if the player blames the dead man, **the dead man's widow is Ide's
mother** (`5100`). Two hubs touch, for the first time.
- Size S. Needs Narrative. Breaks a branch? No.

### 4.9 Ash-ink: the Court's flesh against the dissidents' masks *(Titan myth)*
`5003` says the Court wears ash-ink "under the skin, where the Spire could
not confiscate it". The myth says absorbing the essence by the body is madness
("on ne boit pas l'ouragan"). One sentence from a zealot at `5004` or the
archivist at `5010`: "We stopped using the mask a hundred years ago. It was
too easy to take off." The Court is the dissidents' last, worst heirs: they
chose the body. It re-reads the circle in the chamber, and Vess's whole nature
(a voidkin is someone who drank without a sigil).
- Size S. Needs Narrative. Breaks a branch? No.

### 4.10 Hygiene
- Tobin: one coherent story for the Cloister NPC and the companion; fix `{name}`
  in `5010_tobin`.
- Distance of the Stair ("three days along the coast" vs "a day below").
- Kindly Hill's French name (one form).
- `5004` and `5004b`'s shared ledger paragraph: vary one.
- Wire or retire the two orphan flags (`court_woken`/`court_never_woke` are read
  by remarks only) and the Nemesis `nemq_*_trail`.
- Check `5100_vote`'s truncated choices against the DAG.
- Size S. Needs Narrative. Breaks a branch? No.
