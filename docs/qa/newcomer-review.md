# A newcomer plays the Tower (2.10.541)

The real app, fresh installs, French, 384 x 832, 28 December 2026. The player
I played: never an RPG, a roguelike or a dice game; reads little.

**How far to trust it.** "Seen" is on the screen. "Guess" is mine about a
person: no newcomer was watched. Most fights were played by a simple rule
(roll again on an empty face, else confirm, never drink), so a death here
shows what the game failed to tell, not how hard it is.

Played: tutorial done with the Tracker (two climbs, dead at floors 5 and 8);
tutorial skipped with the Carver (dead at 8 and 8), Inker (5), Drawer (2, then
alive at 10) and Kindler (alive at 8); the Drawer's tutorial too.

## Ten findings, most newcomers lost first (the order is a guess)

**1. Tutorial skipped: nothing says how to fight.**
Seen: Vica says "Touchez le drapeau", then nothing in the first fight. With the
Drawer I pressed only the red button and died on floor 2. The same calling,
opening "Traits" each round, was alive at floor 10. (One climb each, other
foes.) "Traits" sits at the bottom with only a yellow dot.
*Change: skipped, Vica says one line in the first fight, on the button that
matters ("Vos sorts sont ici").*
![](newcomer-review/01-no-tutorial.png)

**2. The first level up looks like something else.**
Seen: after floor 3, a temple and "Choisissez un clan". No "Niveau 2", no word
on what a clan gives. Then "Serment 0/4, FOR · INT". "Niveau 2" comes after.
*Change: first level up, skip the temple and show the three cards.*
![](newcomer-review/02-first-level-up.png)

**3. The calling's name and line don't say how it plays.** See the table below.
*Change: the style in plain words, big, under the figure; drop the line of
branches ("Rempart · Avant-garde · ...").*
![](newcomer-review/03-callings.png)

**4. Nobody shows the potion.**
Seen: a glass with a small number. Neither the training nor the first fights
name it. I died holding 2; the end page then says "Potion gardée, potion
perdue". One tap does explain it ("Potion +8 santé").
*Change: the first time health falls under half, Vica points at the glass.*
![](newcomer-review/04-potion.png)

**5. The foe's plate is a riddle.**
Seen: "⚡4", "☀×3 ❄×3", "2→0", "19→16 −3", all before the first roll. Even the
sum is off for a reader: 4 less 2 is 2, not 3 (a burn adds 1, said nowhere).
*Change: hide the "×3" until the hero has a strike of that element.*
![](newcomer-review/05-foe-plate.png)

**6. The first reward promises two and gives one.**
Seen: "2 pièces d'équipement", opened: choose one. And "Des pièces et deux
pièces mineures": the same word for coins and for gear.
*Change: "Équipement : 1 à garder sur 2"; say "or" for the coins.*
![](newcomer-review/06-packets.png)

**7. The Tracker's training loses the thread.**
Seen: "Avec Souffle posé...", never introduced. Fill to 5 by rolling again;
then, at 5, rolling again loses everything. The gauge's warning is dark green
on dark stone.
*Change: one line: "À 5, confirmez : gros coup."*
![](newcomer-review/07-tracker-training.png)

**8. The first death pays nothing you can use.**
Seen: died at floor 5, 5 marks; the cheapest thing costs 6. Vica says to spend
them "en atouts et en clans"; the atouts are sealed until every unlock is
bought.
*Change: the first unlock costs 5 (Core's number, and the user's call).*
![](newcomer-review/08-marks.png)

**9. The big red button is the dangerous one.**
Seen: "Un escalier dans le mur": red is "Prendre l'escalier", an Elite fight
where defeat ends the climb. It came on floor 2. Everywhere else red means "go on".
*Change: swap the two colours.*
![](newcomer-review/09-stairs.png)

**10. The menu hides the Tower.**
Seen: it is last, under "Mode édition ... outils de test"; the red button
starts the story.
*Change: hide "Mode édition" from players.*
![](newcomer-review/10-menu.png)

## How strong are findings 1 and 4? (measured after)

The simulator, playing the app's fight (`claude/core-sim-default`
@b4ddd8651): 1,000 new-player climbs per calling, the same seeds, the bot
kept from casting, from drinking, or from both. It still rolls again and picks
cards better than a newcomer, so real first climbs should end sooner.

| Median floor reached | plays all | never casts | never drinks | neither |
|---|---|---|---|---|
| Dessinateur | 16 | 12 | 13 | **6** |
| Attiseur | 19 | 12 | 18 | 9 |
| Pisteur | 16 | 12 | 10 | 8 |
| Encreur | 15 | 13 | 10 | 9 |
| Graveur (has no spells) | 17 | 17 | 10 | 10 |

- Dead by floor 2, the Dessinateur: 0.1 % playing all, 6.9 % never casting,
  20.6 % doing neither. Every other calling stays under 3 %. So my death on
  floor 2 was unlucky, but one such climb in five ends there.
- **The potion deserves second place, not fourth**: never drinking costs four
  callings out of five 3 to 7 floors (the Attiseur, who heals itself, 1).

## Does a newcomer know the style they will play?

Guessed from the page alone, then three fights or more. Two out of five: yes.

| Calling | My guess from the page | What I played | Match |
|---|---|---|---|
| Graveur (Rempart) | takes blows, then one big hit | exactly that | **yes**, by the sword and "coup lourd"; not by the name |
| Pisteur (Tirailleur) | an archer who aims, then shoots hard | that, plus "don't roll again at 5" | **yes** |
| Dessinateur (Lanceur de sorts) | an artist? an archer ("tire des traits")? | a frail mage; the "Traits" button is the whole game | half: only the tag helps |
| Encreur (Frappeur) | no idea ("le Fil", "critiques sûrs") | quick dagger blows, some big | **no** |
| Attiseur (Soutien) | helps others; but I am alone | sturdy, slow, heals itself; I hardly saw its fire | **no**: "Soutien" misleads in a solo climb |

- **541's Descent lines.** Pisteur: "la piste est froide, chaque face se lit à
  mesure qu'elle tombe". Encreur: "l'encre se fait rare, un coup sûr à la
  fois". Both sound good; neither tells a newcomer what to do. Suggested:
  "Tire de loin, un coup après l'autre" and "Frappe vite et fort".
- **"Frappeur"** is the Inker's tag and also a foe's role in a squad (read in
  the texts; I met no squad). Keep it for the foe.

## Words I did not understand

PV, CON, FOR, ARM, DEX · vocation · manche · Visée, Fil, Fureur · critique ·
Souffle posé · perce · Serment · Estime · revers · élite · Changer la main ·
Marée · atouts · marques de cendre

## What already works: leave it

The training's first three steps; the entry page ("30 étages", one button);
the flag; the merchant (few words, clear prices); "Un coup de plus, et ...
tombait"; the way back in one tap after a death.
![](newcomer-review/11-merchant.png)

## The Descent

A newcomer sees a locked button: "Gagnez la Tour une fois, et une autre voie
s'ouvre." Clear. I looked at its pages with an older save only: the ways down
read well, and 541's warnings are plain words.
