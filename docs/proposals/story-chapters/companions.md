# The nine companions

Cross-cutting. Part of the series in
[`../story-chapters-review.md`](../story-chapters-review.md). Based on
`companions.json`, `companion_remarks.json` (418 remarks), the nine `loyal_*` and
nine `beat2_*` scenes, and the eleven intrigues.

---

## A. What the game has

Each companion has seven barks, three approval lines, a recruit point, a loyalty
scene, a second beat, and a set of reactions to about sixty choices.

| | Recruited | Voice | The loyalty scene's object and line | Second beat (the Hall's eve) |
|---|---|---|---|---|
| **Kelda** (dwarf warrior) | ch2, the wharf gate | dry, dutiful | a cord of dog-tags: "We held the gate for nine hours. The people we held it for were through it by the third." | a shield-strap for her brother in Highhearth |
| **Sable** (human rogue) | ch2, Card Row | cards, odds, "love" | six folded markers and a seventh: "I wrote it the night you didn't rob me." | a Crow pennant-pin: "They've priced me. Not high." |
| **Liora** (elf ranger) | ch2, a rooftop | counts, watches | a plank on a roof-post: "Don't look at it. Look next to it. It cannot bear to be stared at." | "The Hollow Shore does not move. It does not breathe." |
| **Vess** (voidkin mage) | met ch1, quest ch2 | quiet, frightened | stops between fire and tent: "It is saying your name... as if reading from a list." | "It has gone quiet... the way a creditor waits." |
| **Maren** (human cleric) | ch3, the Quarter | gentle, haunted | a copied Inquisition roll with her own name in the column of the ones who held the torch: "They tick the ones they trust. It means I did it well." | a new list: "Not the Court's. Ours." |
| **Grosh** (orc warrior) | ch3, the Quarter | third person, blunt | a cup set down "like a witness stand": "Forty-one coins a month." | a letter: the creditor is dead; "Grosh does not know what Grosh is for" |
| **Tobin** (dwarf cleric) | ch4, the Cloister (Good only) | sings, gentle | a creased letter: "I do not want to go back. I want to answer." | the Choir's reply: "They have forgiven me. That is the worst part." |
| **Malrik** (orc rogue) | ch5, the Quarter (Evil only) | the ledger | a black book: "An investment report. The only honest form of loyalty." | wages in advance: "I do not expect to be paid after." |
| **Vica** (a dog) | ch1, the Wells | stage directions only | at the water, ears forward, facing the Hollow Shore | stands in the shore path "the way a door stands" |

**Loyalty scenes** are camp errands at the cove that open when a companion reaches
approval 12 and have no failure state; the engaged choice always gives +2, the
withdrawn one +1. **Second beats** are on the eve of the Hall; their flags are read
by nothing.

**Remarks**: Maren 53, Vess 52, Kelda 50, Tobin 48, Vica 47, Grosh 45, Sable 43,
Malrik 41, Liora 39. About half are generic (a bark for a crit, a drink, a walk);
about half are keyed to sixty specific choices, clustered in chapter 7. None exist
for the loyalty scenes, the second beats, `names_*` or `price_*`.

**Departure outcomes** exist in four intrigues (Vess leaves if the player keeps the
Hooded Lantern's secret or turns in the Stitcher; Liora if the player hands the
Returned children over; Maren if the player betrays the Relic Road), with **no
scene** for any of them.

### What works

The nine loyalty scenes are the best compact writing in the cast files: each has one
concrete object and one sentence the player remembers. The echoes at `7516_eve` and
`7800` ("Sable bet herself it would land right. It did"; "Tobin sang the evening
office with the camp now, a verse behind") are among the best lines in the late
game. Vica as a moral chorus made only of stage directions ("Turns her head from the
standard, and keeps it turned until the cloth is gone") is a small success. The
companions' *voices* are distinct and consistent.

### What sags

- **They do not speak in scenes.** In chapters 2 to 7 no companion has a line inside
  a scene; the voice lives in a remark system.
- **The loyalty scenes are sincerity meters**, not dilemmas: both choices set a flag
  and give points, and the engaged one is always better. Malrik's scene promises a
  page and a line at the bottom and never shows them. Sable's never shows the die.
  Vica's has no approval at all.
- **The second beats set flags nobody reads** and are misplaced (they speak of "that
  shore" on the eve of the Hall).
- **Numbers and gating**: Grosh needs 451 coins for 11 months at 41 and "pay what he
  lacks" costs 50; Tobin's reply arrives even if he never sent the letter.
- **Intrigue departures are unwritten.**
- **Maren's, Liora's and Vess's best scenes have no echo later** (the tick, the
  sideways look, the list-reading voice).

---

## B. Proposals

Numbering: **C.n**. Several are cross-referenced from the chapter files.

### C.1 A line in every chapter
A companion speaks **inside** a scene at least once per chapter, using the existing
remark system's trigger keys and the same voices: Kelda calls the stays in the storm
(2.9), Maren knows the chair (5.6), Tobin sings in the Drowned Stair (4.2), Vess
says "I know this room" in the Court's chamber (C.4), Grosh and Vica carry the
second beats (7.7), Kelda holds the beach (8.2).
- Size M across the game. Needs Narrative. Breaks a branch? No.

### C.2 Make the loyalty scenes cost
Each loyalty choice has a **price on the page** in the same scene: Kelda's "left to
stand alone" has her hold the next gate alone (and be hurt, once, in the next
fight); Sable's torn markers leave her unpaid and *noticeably* quieter at the next
card table; Maren's burned page means she cannot read the Throne's list in chapter 8
(8.5); Grosh's kept coin means his debt-holder's heir arrives in chapter 8 with a
paper. The engaged choice should be the *riskier* one at least half the time.
- Size M. Needs Narrative. Breaks a branch? No.

### C.3 The second beats matter *(see 7.7, 8.2)*
Move them to the eve of the Hollow Shore (7.7), give each flag a reader in the finale
(8.2, 8.5, 8.10), and add a line in the finale for each (nine lines).
- Size M. Needs Narrative. **Breaks a branch? Yes: moves.**

### C.4 Vess was made *(an earned reveal)*
`loyal_vess`: "the voice of the one who stood in the hall the night I was made." Say
it: in the Court's chamber (`5003`), if Vess is in the party, she stops at the door
and says "I know this room." The Court makes voidkin; Vess was one of the first,
and the ash-ink circle is the hall she left. It re-reads her whole arc (the dark she
left "to get away from voices"), connects her to the myth (a voidkin is someone who
drank without a sigil) and to the Court's rot, and does not say what the Void is.
- Size S to M. Needs Narrative. Breaks a branch? No. **[user's call: it adds a
  fact about her.]**

### C.5 Malrik's page is shown
In `loyal_malrik`, quote the page (three versions by alignment: kind, cruel, mixed):
four lines of an accountant's estimate of the player, with one line at the bottom
that is not a figure ("loyal to a fault, which is a cost"). Then 7.6 (who told
Morrow) has something to stand on.
- Size S. Needs Narrative. Breaks a branch? No.

### C.6 Fix the arithmetic
Grosh: either "pay what he lacks" costs 451 (Core's number) or the deficit is
50 (the text); the second beat says the creditor is dead whether or not the player
paid: add a clause for each. Tobin: the Choir's reply to a letter he did not send
becomes "the precentor wrote to him first", and a line that he did not send his
because he stayed.
- Size S. Needs Narrative (the gold figure needs Core). Breaks a branch? No.

### C.7 Liora's sideways look pays off at the shore
In `7002_approach`, "Walk among them under the Shroud's grey" (WIS 15) is
literally the lesson from `loyal_liora`: "Look next to it." If Liora's flag is
`liora_watch_shared`, **she does it with the player**, and the check gets a bonus
and a line. If not, the player does it alone, and fails more often. A payoff of a
chapter-3 scene with no new mechanics.
- Size S. Needs Narrative (the bonus is Core's). Breaks a branch? No.

### C.8 Departures get scenes
Each of the four "companion leaves" outcomes (Vess ×2, Liora, Maren) gets **a short
farewell**: Vess at the foot of the Hall's stair, taking the hood off; Liora on the
quay, not looking back; Maren putting the list down. One paragraph each, with the
companion's own voice. Losses that hurt need a goodbye.
- Size S each (four). Needs Narrative. Breaks a branch? No.

### C.9 Kelda's brother
The shield-strap's destination is Highhearth (`beat2_kelda`). Put the brother **in
Highhearth** (chapter 5): a dwarf among the giants, one line at `6200`, only if Kelda
is in the party: "That is my brother. He will not look at me." It plants 8.2.
- Size S. Needs Narrative. Breaks a branch? No.

### C.10 Vica leads down *(G4)*
She "never once looked at the sky". Make her the one who **goes first** on every
descent: the Drowned Stair (4.2), the Stitcher's door (5.8), the Wreck-Wright's
cellar (6.4), the Glass Spar's base (6.3). One sentence each. The player learns
without being told that the dog has been looking down since the Wells.
- Size S. Needs Narrative. Breaks a branch? No.

### C.11 Sable's price *(see 2.7, 7.6)*
- Seed (2.7), the pin on her bedroll (7.7), and the leak (7.6).
- Size M. **Invents a relationship [user's call].**
