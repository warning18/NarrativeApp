# The Ashen Tower: review by a player, art director and designer

Pictures: what the coming versions look like, plus today's pages. Facts were checked in the published code of version 2.10.515 (the folder checked out on disk is older, 2.10.355, so I did not rely on it). Paths below start at the root of the game. "FR" words are quoted as seen.

## First impression, as a player

1. The door in the snow and the fire on each floor made me want to climb. That is a real place.
2. I spent a minute choosing a dwarf with white sleeves and a gold belt, then fought with a grey-haired dwarf in brown. I thought I had pressed the wrong button.
3. The first fight is clear: roll, look, reroll, confirm. The loss drawn on the bar before I commit is excellent.
4. By floor 3 I felt I was fighting again and again in front of the same gate, and a win gave me a grey word in an empty street.
5. I remember the giant with a cage for a head. I do not remember a single card.

## The look in one sentence

**Small warm people and small warm lights inside a huge cold stone tower, printed over with black, cream and blood-red paper.**

When a page keeps "one warm light in the cold", it is strong. It weakens when red, cream or gold is spent on ordinary things.

## What already works

1. **The fire** (next/journey-1, 5 and 6; journey-3, 18). One light, one hero, one flag. The best page of the game, and version B is right to empty it.
2. **The giants** (next/giant-today-vs-new). Scale, silhouette and a light source that belongs to the creature. The new version, picture edge to edge and the same buttons as other fights, is clearly better.
3. **The loss shown before the choice** (next/fight-1, 3 and 4; fight-2, 11): "32→24", "5→KO". Better than many published games.
4. **The black, cream and red vignettes** (event plates, dice, flask, broken helm). A true signature: few shapes, readable at a glance.
5. **The foes seen from the front** (next/fight-1): rat, white soldier and scavenger read at once and share one outline and one light. The dark blue-grey stone behind them never competes.

---

## Findings, ranked by effect on the player

Size: S = hours, M = one to three days, L = more.

### 1. The hero I choose is not the hero who fights (pins-1)
- **Page:** fight and giants; next/journey-1 (5) against next/journey-2 (8), and giant-today-vs-new.
- **Seen:** at the fire my Dwarf Kindler has white sleeves, a gold and blue belt and long brown hair. In the fight he has grey hair and plain brown leather. Against a giant every hero is a flat dark-red shape with an orange outline.
- **Why it hurts:** *player:* my choice is erased in the page where I spend most of my time. *Art:* two characters, one name. *Design:* the hero choice page (25 figures that turn) promises something the fight does not keep.
- **Proposal:** use the back view of the hero choice's own turning figures. **All 25 already exist** (`assets/visuals/heroes/doll/<people>_<calling>_north.png`, 48 x 48, one for each people and calling). Use the same file on the giants at a whole-number scale, with a 1 px warm rim if it must stand out from the dark. Feet stop on row 43 to 47 depending on the figure, so align on the lowest drawn row, not on the canvas.
- **Size:** S. **New art:** none.
- **Confidence:** very high. Checked: `lib/screens/fight/fight_simple.dart:738-740` asks for one of 7 files; `lib/widgets/fight_sprites.dart:97` gives every dwarf the same one, and an elf or a voidkin gets the human's. Giants: `lib/screens/fight/fight_colossus.dart:450`, one fixed 18 x 34 picture.

### 2. Eight floors, one gate (pins-1, pins-2)
- **Page:** fight; next/journey-2 (8), journey-3 (17), journey-5 (29), next/fight-1 (floor 6).
- **Seen:** the same closed gate, two red banners and four lamps in every ordinary fight from floor 1 to floor 9. Meanwhile the fire pages show a different room each floor.
- **Why it hurts:** *player:* no feeling of climbing. *Art:* I sit in a vaulted corridor, then fight outdoors under battlements: the two halves of one floor do not belong together. *Design:* variety is spent on the page you leave in two seconds, not on the one where you stay two minutes.
- **Proposal:** first step, no new art: two or three states of the gate made in code (lamps out on 1-3, one side lit on 4-6, gate open with a warm glow on 7-9), and try the existing plates with a central path (c5, c6, h1, h3, r14) for floors 3, 6 and 8. Second step: 2 new plates for each of the four zones, drawn for this camera, with a floor line at 178 of 320.
- **Size:** S for the trial, M for all. **New art:** ideally 8 images; 4 already change the feeling.
- **Confidence:** very high. Checked: `fight_simple.dart:132-140`, floors under 10 all get `gen_t1` (floor 5 keeps its own); `lib/screens/tower/tower_backdrop.dart:35` has one plate per floor for the fire.

### 3. A won fight pays nothing at the moment I win (pins-2)
- **Page:** end of a fight; next/fight-2 (12).
- **Seen:** the foe is gone, "Victoire !" stands grey in the middle, the street is empty and the buttons are dimmed. No coin, no trace of the foe, no reaction from my hero. (The word is probably caught while it fades in; at full strength it is cream, 28 points, and it leaves by itself after 1.5 seconds.)
- **Why it hurts:** *player:* the loudest second of a fight should be this one. *Design:* the reward comes on another page, after the feeling has gone.
- **Proposal:** in the same 1.5 seconds, still skippable with a tap: (a) hold the last blow for 0.12 s; (b) where the foe stood, its loot drops: the packet, or 2 coins; (c) coins fly to the counter, which counts up; (d) the four lamps flare for half a second; (e) the word at about 40 points, in the title letters, in gold. A warden or giant drops one of the chests that already exist.
- **Size:** M. **New art:** none (`tower_packets/`, the coin picture, `pixel_fx/chest_iron.png`, `chest_gold.png`).
- **Confidence:** high. Checked: `fight_simple.dart:508-530` draws only the word; `lib/screens/fight/fight_models.dart`, 1500 ms.

### 4. Reaching the top looks like dying with a yellow band (pins-2)
- **Page:** new end page, win; next/end-of-climb, right picture.
- **Seen:** the text says "The top. No door, only sky". The picture shows a dark wall **with a door** and a strip of grey. The reward is written on blood red, the card has a red edge, and my hero is not there. Except for the band it is the death page with less on it.
- **Why it hurts:** *player:* this is thirty floors of work. *Art:* the one place that deserves daylight is the greyest. *Design:* same template, so same feeling. One page for both is a good decision; one **mood** for both is not.
- **Proposal:** keep the one-screen layout. For a win: use the finished plate that is never shown, `tower_plates/plate_x4.png` (tower top, blue sky, clouds), **without the dark veil**; the hero from finding 1 standing on the battlement at twice his fight size; "76 Ash Marks" in gold, no red; the card at the bottom so that the sky fills half the screen. Keep blue sky for this page only. It will be the picture players share.
- **Size:** S to M. **New art:** none. (Optional: 1 image, the same plate with a free ledge for the hero.)
- **Confidence:** very high. Checked: `tower_backdrop.dart:29-31` leaves x4 out because the fire has no floor there; `:161` lays a veil of 0.58 to 0.7; `lib/screens/tower/tower_end_screen.dart:223` paints the marks in deep red, win or loss.

### 5. Every skill is the same book (pins-4)
- **Page:** level-up and loot cards; next/journey-6 (32), next/cards-levelup-loot.
- **Seen:** "Étreinte glaciale" (ice, stuns) and "Attaque lourde" (heavy blow) have the same open book, side by side. Three of the five hands on the sheet show at least two books. Two taps later, the same skill is a blue diamond on the die.
- **Why it hurts:** *player:* I must read each card, every level, and I cannot link the card to the face I will roll. *Art:* the largest picture on the card says nothing. *Design:* in a climb game, recognising a card is half of the pleasure.
- **Proposal:** I know the book was picked by the owner on 21 December; seen fresh, it is the wrong place to save. Keep the book as the family frame, small, and put **the skill's own die-face picture** large in the window (32 px drawn 3 times, on the element's colour). One picture, the same on the card, on the die and in the Dice tab. A cheaper trial: bring back the nine element vignettes (flame, stone, wave, bolt, eye...) that were drawn and then removed.
- **Size:** S. **New art:** none (icons in use; the nine vignettes are in the project's history).
- **Confidence:** very high. Checked: `lib/screens/tower/tower_card_art.dart:6` "all nine are the one open book" and lines 19-27; change log 2.10.409.

### 6. Choosing a clan is choosing between three black ribbons (pins-3)
- **Page:** clan temple; next/journey-5 (30), journey-8 (45).
- **Seen:** no name on any banner. All three cloths are the same near-black; a clan's colour is only a line of a few pixels. The emblems are tiny, and the lower one often looks like a letter ("E"). The empty cloth fills three quarters of each banner. The white temple is by far the brightest thing on the page.
- **Why it hurts:** *player:* the most lasting choice of a climb is made blind; I must open each one and come back. *Art:* the light falls on the building, not on the choice; at this size the emblem's pixels are finer than the temple's. *Design:* the reward moment turns into three visits.
- **Proposal:** (a) dye the whole cloth in the clan's own colour (each clan already has one, used on its loot packet and on the thin edge of its cards), emblem in cream; (b) only the upper emblem, twice as large, at the middle of the cloth; (c) the clan's name under each banner on a dark strip, 13 points or more, with its oath pips; (d) darken the temple's cream by about 35% so that the banners win.
- **Size:** S to M. **New art:** none (recolour in code).
- **Confidence:** high. Checked: `lib/screens/tower/tower_pantheon.dart:36` banner 16 source px wide for a 64 px picture; its first lines still promise "each with its name plate", while the name goes only to screen readers (the `Semantics` label line 249).

### 7. The first warden arrives without a drum (pins-3)
- **Page:** floor 5 fight; next/journey-8 (44).
- **Seen:** "Étage 5" top left in the usual small letters, a brown dog, the same small dark plate as a floor 1 soldier. The red line "ÉTAGE 5 · GARDIEN" existed only on the floor page, which disappears. After the win: the same temple as on floor 3.
- **Why it hurts:** *player:* I beat a guardian and nothing on the fight page told me it was one. *Design:* floors 5, 15 and 25 are the only beats between giants. Removing a page also removed its announcement.
- **Proposal:** at the fire, a flag of its own for wardens; in the fight, the word "GARDIEN" in gold before the name (as "ÉLITE" already does), a plate one third wider with an iron edge, the warden one pixel-step larger than common foes; on the first second, its name large across the top. After the win: an iron chest and "Gardien vaincu", a line that is already written.
- **Size:** S to M. **New art:** none (`tower_banners/banner_warden.png` exists; so does the chest).
- **Confidence:** high. Checked: `fight_simple.dart:1671` gives a word only to a foe that fled, is frozen or is elite; `lib/screens/tower/tower_banner_family.dart:70` hangs the common "beast" flag for this dog. To be fair: the code also has a short pop-in on arrival (1.5 seconds) that names a warden (`lib/screens/tower/tower_arrival.dart`); no picture shows it, it lies over the floor page that is going away, so it must find a new home.

### 8. A warden with a common foe's body (pins-3)
- **Page:** today/foe-figures, numbers 7 and 35.
- **Seen:** Brine Jack, a floor 5 warden, is **exactly** the Wreck Scavenger I met on floor 3. Before the fight he was a third man, with a harpoon.
- **Why it hurts:** a climb can show me the "boss" as a street foe two floors earlier. It reads as a bug.
- **Proposal:** take Brine Jack out of the floor 5 draw until he has his own figure (five other wardens remain). If he must stay: a salt-white and rust recolour in code, and one step larger. Later, when characters open again, one front view with the harpoon.
- **Size:** S. **New art:** none now; 1 character later.
- **Confidence:** certain. Checked: the two drawings (`boss_south/brine_jack.png`, `foes_front/wreck_scavenger_south.png`) have zero different pixels inside the figure; draw list in `lib/data/tower/tower_tables.dart:1234-1242`.

### 9. The hand hides the words I must compare (pins-4)
- **Page:** level up with four cards, loot with three, clan cards; next/cards-levelup-loot (rows 2 and 4), next/journey-6 (32).
- **Seen:** "Dégâts 8 · F", "Poison pendant 2", "Dégâts 11 · Glac". The covered part is the end of the rule: the element and the duration. When a card is lifted, a second half-transparent layer of text crosses the first.
- **Why it hurts:** *player:* comparing needs a tap on every card. *Design:* the loot page with four cards already solves it, with a two by two grid where everything reads.
- **Proposal:** one rule: **no card ever covers another's text**. Three cards: side by side, 112 wide on a 384 screen. Four: the existing two by two grid, on both pages. Keep the slight tilt, which is charming; overlap frames only, by 6 px at most. While one card is held, the others go dark (40%), not transparent.
- **Size:** M. **New art:** none.
- **Confidence:** high; seen in several pictures. Checked: the shared hand is built to overlap (`lib/widgets/clan_offer_gifts.dart:343`).

### 10. Red means everything (pins-5)
- **Page:** all; clearest on next/journey-4 (21) and journey-7 (40).
- **Seen:** the same red is my health, a foe's health, the main button, a failure, the warning "forced", the current floor, the reward earned, the level ribbon, the word "FEU" of my gauge, and **my chance of success**, drawn as a health bar two thirds full. Next to it, a flame "x3" on the foe means weakness.
- **Why it hurts:** *player:* at 65% I first thought I had lost health. "FEU 0/17" reads as the fire element, not as my watch-fire. *Art:* the only strong accent has lost its force.
- **Proposal:** red = blood and danger, plus the one main button. Chance bar: cream on slate, with a small notch at the number to reach. Rewards and levels: gold. The gauge: its own flame picture with "0/17" in cream or amber, no word needed. Current floor: gold, as the Descent's map already does.
- **Size:** S. **New art:** none.
- **Confidence:** high. Checked: `lib/screens/tower/tower_event_card.dart:574` uses the plain red ink bar for the chance; `lib/screens/tower/ink/ink_palette.dart:2-4` states "deep red only for what matters".

### 11. Two families of buttons, five reds (pins-5)
- **Page:** rewards, doors, die placement, end page; next/journey-3 (13), journey-4 (21), journey-6 (35), next/end-of-climb.
- **Seen:** flat, square, pixel letters ("Prendre") beside slanted, old-style letters ("Changer la main") beside bare gold text ("Pas maintenant"). Main reds measured in the pictures: C1121A, AE2C2A, AC443F, 8E141A, 7A2A22.
- **Why it hurts:** *art:* two games on one screen. *Player:* the slanted "L'affronter" and "Franchir" look like small stickers, not like the way forward, and they sit left while "Prendre" fills the width.
- **Proposal:** the flat pixel button wins, because the fight uses it hundreds of times. Main: C1121A, full width, 48 high. Second: black with a 1 px cream line. Third: cream text. Keep the slanted torn ribbon for **announcements only** ("Niveau 2", "Embuscade !"), never for a button. The green "Compris" goes away with Vica's new bubbles; make her practice choice follow the same rule.
- **Size:** M. **New art:** none.
- **Confidence:** high. Checked: on the Tower and fight pages, 24 mentions of the slanted button and 32 of the flat one; the slanted one's own file is `lib/widgets/ink_button.dart`.

### 12. Fire page, version B: right idea, two losses (pins-3)
- **Page:** next/fire-options-B-approved.
- **Seen:** "3/30" is tiny in a corner, and it is the only sign of height left. The hurt hero's health is a small bar floating **on the bench behind him**: it looks like a red stripe on the wood. It has no number.
- **Why it hurts:** *player:* this is the page where I decide whether to rest, buy or go; health is the fact I need. *Art:* the climb, the subject of the game, has no picture any more.
- **Proposal:** keep B empty. Health: a bar 72 x 6 under the hero's feet, on the dark band at the bottom, with "13/29" next to it, always there, brighter when hurt. Height: "3" at about 28 points in the title letters, "/30" small. And see the bold idea below, which gives the climb a picture without filling this page.
- **Size:** S. **New art:** none.
- **Confidence:** high for what is seen; seen only in the picture, version B is not in the published code yet.

### 13. "Sudden event!": I have just chosen it (pins-6)
- **Page:** floor 4; next/journey-7 (38 to 40).
- **Seen:** I pick the door "Pourparlers: quelqu'un attend pour parler". Next page: "ÉVÉNEMENT SOUDAIN, un gardien barre l'escalier", tap to go on. Next page: the same title again. The first guard is a black knight with a spear; the second is a bearded man in colour with an axe.
- **Why it hurts:** a false surprise, one tap with nothing to decide, and two guards for one conversation.
- **Proposal:** when the event comes from a door I chose, go straight to the talk. Keep the "sudden" card for events that really are sudden, and use there the figure I will really meet.
- **Size:** S. **New art:** none.
- **Confidence:** high. Checked: `lib/screens/tower/tower_popins.dart:258` always writes the "sudden" line; `lib/screens/tower/tower_floor_screen.dart:2132-2147` shows the card for every event of a floor without asking where it came from.

### 14. It snows on the words (pins-6)
- **Page:** hero choice and Marks shop; next/journey-1 (1 to 3), today/1-start, today/7 (third).
- **Seen:** white squares the size of a full stop fall **over** names, numbers and buttons: "VOUS JOUEREZ" is partly erased, "VOCATIONS" has a hole in its V. These pages show no sky. On the hero choice, a locked-look label also covers the dwarf's feet.
- **Why it hurts:** *player:* it looks like dust on my screen. *Art:* snow belongs to the door outside, which is lovely with it.
- **Proposal:** snow only behind the content, only on the door page and in open-air plates. Move the lock label 16 px below the feet.
- **Size:** S. **New art:** none.
- **Confidence:** very high. Checked: `lib/screens/tower/ink/ink_weather.dart:436` "The snow is drawn over everything under the scope"; leaves already obey the opposite rule (`tower_backdrop.dart`, "never over them").

### 15. A shrine that heals 0 (pins-5)
- **Page:** floor 4 doors; next/journey-7 (37, 38).
- **Seen:** at 37/37, a third of my choice says "Soignez 0 points de vie; un mauvais sort sur le prochain combat est levé", and I have no curse.
- **Why it hurts:** a choice between three with one empty box. The first doors of the game teach that doors are not worth reading.
- **Proposal:** at full health and without a curse, offer the other door (the cache). If the shrine stays, give it a real use: +4 maximum health for this climb, and say only that.
- **Size:** S (a rule: numbers belong to game mechanics). **New art:** none.
- **Confidence:** very high. Checked: `lib/data/tower/tower_doors.dart:297` draws shrine or cache precisely when health is full; `lib/screens/tower/tower_door_step.dart:112` has a special text at full health for the rest door only.

### 16. The Marks shop sells letters (pins-6)
- **Page:** today/7-end-and-late (third).
- **Seen:** B, P, M, V, S in thin boxes, grey on black, under a cream and red torn banner. It looks like a list of settings.
- **Why it hurts:** this is what a lost climb pays for. If I do not want anything here, I do not climb again.
- **Proposal:** real pictures: purse, big flask, seal, old sword, second heart, from the item pictures already drawn, 32 px at twice their size; the price in gold when I can pay; the locked ones as dark shapes, not letters.
- **Size:** S. **New art:** none for most; at most 2 or 3 icons for the 8 perks.
- **Confidence:** high. Checked: `lib/screens/tower/tower_marks_shop.dart:197` prints the first letter of the name; line 5 says it waits for a picture. In English the letters change, so the sign does too.

### 17. Three cards, three materials (pins-4)
- **Page:** loot; next/cards-levelup-loot (row 4), next/journey-6 (32).
- **Seen:** a green leafy sheet, a smooth dark card with round vector corners and a thin clean line, a parchment with a yellow dashed edge; elsewhere copper plates, torn cream paper and flat red with gold. Rough pixels and perfectly smooth curves touch.
- **Why it hurts:** *art:* the smooth clan card looks pasted from another app. *Player:* the edge should tell me **what it is worth**; today it tells me six things.
- **Proposal:** two materials: copper plate for things I wear, cream paper for things I learn or use. Colour lives only in the name strip (clan or element); gold edge only for rare. Corners cut in steps of 2 px like the paper cards. No dashes.
- **Size:** M. **New art:** none (keep `card_panel_gear` and `card_panel_skill`, drop the others).
- **Confidence:** high. Checked: `lib/screens/tower/tower_styled_card.dart:356` mixes a radius of 11 with a radius of 2; `assets/visuals/tower_cards/` holds six different grounds.

### 18. Five voices on one card (pins-5)
- **Page:** doors, events; next/journey-7 (38, 40), next/journey-4 (21).
- **Seen:** on one door: wide pixel capitals, old small capitals, grey book letters, bold book letters, a pixel tag. The kind and the name often say the same thing twice ("ORATOIRE / Oratoire"). The weather box adds italics.
- **Why it hurts:** with so many tones nothing leads the eye, and the pixel letters at 11 or 12 points are the slowest to read exactly where the rules are.
- **Proposal:** three voices: old small capitals for names (18 and up), book letters for every sentence and number (14 and up), pixel letters only on buttons and fight plates. Remove the kind line when it repeats the name.
- **Size:** M. **New art:** none.
- **Confidence:** high in the pictures; the four typefaces are in `pubspec.yaml:31-52`.

---

## Three moves I would make first

1. **Put my hero in the fight** (finding 1). The 25 back views exist. Smallest effort, biggest feeling of ownership.
2. **Make winning shine**: loot drops where the foe fell, warden with a name, blue sky at the top (3, 7 and 4). Nothing to draw.
3. **One picture per skill** (finding 5), with cards that never cover each other's words (9). This is what a player looks at when building a hero.

Then give the fights their places (2): it is the only one of the big four that really gains from new images.

## One bold idea: "Every floor I win, I light a window"

The game is called the Ashen Tower and its best picture is a fire. Join them. Plate `tower_plates/plate_c3.png`, already used behind floor 4, is a tall facade with **ten rows and three columns of arched bays: thirty places**, most already drawn with a fire inside.

- At the first floor the tower is **dark**. When I win a floor, the view pulls back for one second and its bay catches fire. Wardens light in amber, giants in white.
- Between two climbs, on the title page and in the Marks shop, that same tower stands in the snow with my best climb still glowing as embers. Someone looking over my shoulder sees how far I have been.
- When I die, the lights go out from the bottom up and stop at the floor that killed me. When I reach the top, the whole facade burns and the sky turns blue behind it.
- The Descent is the mirror: a green well where I put out lanterns, or where moss-lights wake going down.

It replaces the thirty-square ladder that version B removes, needs no word, and gives the game the one image it lacks: **my tower, lit by me.** Effort: M. New art: 0 to try it (dark and lit bays can be cut from the plate, with the four or so empty ones filled from their neighbours); 1 clean plate for the final version; 1 more for the Descent.

## What I could not check

- **Movement and sound.** I only had still pictures: the rhythm of the blow, the die and the fade of "Victoire !" may be better than they look.
- **The real device.** Text sizes are judged from pictures 384 points wide.
- **The late Tower** (floors 11 to 29) and **the Descent's fights**: only a handful of pictures, so I give no ranked finding on them. One thing to watch: in next/descent-weather the jaguar and the caiman stand sideways, in much stronger colours than the ghostly blue hero panel below them.
- **The Marks shop and the side tabs** in the older folder do not match the current pages (their tabs and icons have changed); I ignored them and used today's shop picture.
- Version B of the fire and the one-screen end page were judged as pictures only.
