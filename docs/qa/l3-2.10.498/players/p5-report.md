# p5 report: experienced player, fr, 384x832, v2.10.498
Pictures are in players/<session>/.

## BLOCKS OR HIDES (first)
No hard block, no crash, no app ERRORS line.
1. [MEASURED, always seen: F27, D19, F12] With 2 or 3 foes (also D20, a single foe) the floor page has NO "ADVERSAIRES" box. Foes are only a cloth banner ("x3", "x2" or "?") that covers die faces. Names appear only on tapping it ("Prochains : 3 ennemis : ... Touchez encore pour combattre"). No HP, no damage. p5a/banner27.png, p5c/d19.png, p5e/ban12.png
2. [MEASURED, F12 and F14] After a won floor the screen shows only "Étage 12 vaincu", a campfire and a banner with a black silhouette: no button, no words. Tapping the scene does nothing; only the banner (two taps) goes on. It then led to F15 straight to the fight setup, skipping the floor page. p5e/w12b.png, w14
3. [MEASURED, p5c, p5d] Opening "Sorts" covers my own health plate. p5c/spells.png, p5d/sp24.png
4. [MEASURED, F25-27] "Craintif / Enragé / Venimeux" tags sit under the weather box, away from the foe: with two foes I could not tell whose. p5a/f27c.png

## 1. Climbs
| session | calling | reached | end | rounds |
| p5a | warrior climb | F25 -> F28 (stopped at clan choice) | alive 63/108 | F25 ~9, F26 6, F27 7 |
| p5b | warrior, F30 | boss | died turn 14, boss at 105/368 | 14 |
| p5c | ranger descent | D19, D20 | both won (D20 at 2/119, saved by potions) | 2 and ~9 |
| p5d | rogue descent D24 | Descent finished | won, 11/94 | ~18 |
| p5e | cleric climb | F11-F15 won, F16 page | alive 54/96 | 2, 4, 3, 2, 5 |
Seeds not shown.

## 2. Notable floors (saves start late, so no F1-5)
- F25 giant (Capuchon vide): fun 7, frustration 3. Superb figure, readable; I never knew its next blow (Perception).
- F26 parley then 2 foes: fun 8, frustration 2. Best screen of the run.
- F27 3 foes: fun 8, frustration 4. Readable in fight, hidden before it.
- F30 boss: fun 6, frustration 5. Stunning figure; 7 rounds where nothing moved my health, then the tide killed me.
- D24 boss: fun 5, frustration 4. About 12 dull rounds (hits 0 to 9), then 29 and 37.

## Numbers that disagree
- [MEASURED 3 times] The forecast ignores a resistance that only appears after the hit ("x½" then shows on the plate): F27 Molosse "91->38" (Baroud 53) became 64; F30 "368->349" (Attaque 19) became 358; D24 "55->4" (Embuscade 51) became 15. p5a/r2.png vs r4.png, p5d/r5.png
- [once each] F25 "249->232" became 223; "118->66" (LOURD 52) became 39; F30 "155->115" became 105. unsure why.
- [once] D20 "Tranchant impitoyable 16 KO" killed a foe at 19 PV (hits -5 -5 -6).
- [MEASURED] "Pluie de cendres" is Feu +20 %, Vent +10 % in the Descent but attack/skill faces +10 %, heals -20 % in the Tower.
- [once] F14 "Soins -20 %" and Sanctuaire "+50 %" both shown, no net figure; the potion hint still says "+8 santé" (at full health, not drunk, so untested).
- [once] "Marée ×2" reads as double damage; its popup says +40 % / +36 %.
- [once] Oratoire: "Soignez 0 points de vie" at full health. p5e/d13.png

## Weather and storms told against what happens
- AS TOLD: F25 "Neige jusqu'à l'étage 25, puis pluie de cendres" -> F26 ash rain. F11 "Pluie de cendres jusqu'à l'étage 15, puis ciel dégagé" -> F16 "Ciel dégagé jusqu'à l'étage 20, puis neige".
- AS TOLD: D20 red tag "Tempête de sable", "en vue", icon "!" popup "bientôt"; then -5 foe / -4 me for 3 rounds (icon 3, 2, 1), then gone. "-3 % par manche" matches. No turn number in words; "bientôt" is all.
- NOT TOLD [twice: F14, F27]: a cloud-with-lightning icon "!" (F27: then 2, 1, with lightning) appeared during the fight although the floor page and arrival card announced no storm and no red tag. I did not tap it, so its name is unsure (same icon as the D20 sandstorm). p5e/r2.png, p5a/r245.png
- F11-F13: no storm announced, none came. F15: "Fosses de braises" counter, -8, shown by a flame "!" icon.

## 3/5. What I could not see or understand
- Next blow: with these heroes it is mostly "?" or a small glyph with no damage number, even on the boss. "Gros coup : ?, sauf si vous le brisez" (F15).
- "Peut préparer : -48" / "-20" / "-30" on the floor page: did not understand.
- Hourglass "18 / 20 / 30" on a foe plate: guess = damage needed to break the heavy blow; never said on screen.
- "Défaire: +29" (boss healed; no words why). "Phases: 1 · celui-ci change à mesure qu'il faiblit".
- "La Combine ... une Corneille": the foes (Molosse, Bandit, Rat) are not marked as Corneilles; at F27 the Rat fled at 34/36 without Craintif; at D19 two fled at 64/77.
- "Il s'apprête à viser Vous." (foe sheet, bad French). p5a/sheetE.png
- [F25, once] my turn was skipped (two enemy hits in a row, 67->48->27) after two small icons appeared under my health; I saw no message. p5a/c3.png
- Setup title with 2-3 foes is tiny and cut: "Pluie de cend…". p5a/setup27.png
- F30: floor page and setup show a small crowned figure; the fight shows a bald giant with no crown. p5b/setup30.png, b1.png
- D24 floor page: the boss panel shows four orange spikes, no gardener. p5d/c24.png
- Death screen cuts "Anéantissement du So…". p5b/end1.png

## 6. Bored / frustrated
- Bosses of 368 and 416 PV: long stretches of the same ~20 damage, boss unable to pierce armour, until the tide.
- "Votre Visée / Fil ne sert à rien dans la Descente." sits under every Descent fight.
- At 2/119 health no alarm at all, only a thin red sliver.
- Three identical "Fioles" cards: must tap each. A 3-card fan hides the third card's numbers. p5a/cards25.png

## 7. New things
(a) Weather box: read as "what now, until which floor, what next". Correct, very good. In fight the name at top left is enough; effects only on the floor page.
(b) Conditions: clear once tapped (Cuirassé, Craintif, Enragé, Venimeux). The problem is whose they are on the floor page.
(c) Empty faces: none seen with these late dice.

## 8. Best moments
- Three foes in a fight: name, HP, next-blow mark, weakness, conditions, target and "91->70" all readable at once; my health always centred.
- Giants: the Capuchon and the Couronne are magnificent and their plate stays clear.
- "15 -> KO"; "LOURD au prochain tour"; "En fuite"; the parley and shortcut cards with plain win/lose lines; the death screen's last three blows.

## 9. Marks /10
Look 9, Fights 7, Choices 8, Progress 8, Clarity 6, Rhythm 6, Play again 8.
