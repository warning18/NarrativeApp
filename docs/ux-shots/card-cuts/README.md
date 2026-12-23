# Cut descriptions on the front card (measured, no code shipped)
Method: every skill (166) and spell of skills.json / spells, EN and FR, laid out in the real TowerStyledCard (122x201 units, scaled as one piece, so the count does not depend on 360 or 320 width; it depends on the text setting) with the card's own fit rule (FitWordsText: shrink to 0.7, then ellipsis); a card "cuts" when the ellipsis shows.
Today, with the "+1 FOR" pill under the text (level-up skill cards): text 1.0: EN 43 skills cut, FR 62; clan gift cards (note line + pill): EN 93, FR 123. Text x1.3: most of them (EN 99 / FR 143 plain; 136 / 149 gift).
The pill (22 px) is the cost, not the font. Picture ba.png (top today, bottom with the pill on the art's lower left corner, text unchanged): the text box gains two lines.
With the pill moved, text 1.0: plain skills EN 1 cut (infernal_pact), FR 5 (ruthless_edge, disorienting_pulse, celestial_ward, infernal_pact, hex_of_ill_luck); gift cards EN 5 (zealous_conviction, venomous_ambush, wrath_of_dawn, celestial_ward, infernal_pact), FR 10 (zealous_conviction, blazing_shadow, unbreakable_will, bastion_of_stone, arcane_convergence, venomous_ambush, wrath_of_dawn, celestial_ward, infernal_pact, shroud_reflection).
Text x1.3 (the 320 FR stress): plain EN 39 / FR 50, gift EN 21 / FR 35, FR spells 3: a bigger text setting needs more than a pill move (a third line is not there: the box is the limit).
Not measured: gear cards (numbers, no sentence), dice (faces), rare/fuse cards.

## Round 2 (Manager's list, with the art loaded): art-ba3.png
Rows: today 1.0 / after 1.0 / today 1.3 / after 1.3. Cards: Estocade précise, Maléfice de malchance (plain level-up), Conviction zélée and Garde céleste (clan gift; in row 2 the note line shows the oath pips 1/4 +2 and 3/4 +1).
"After" = (1) the +1 pill on the art's lower-left corner; (2) one more line for a card with a note (3 to 4; a general +1 made things worse at 1.0, because the fit rule then picks a bigger font that the height cannot hold, so it is only for cards with a note); (3) at text 1.3 the art area a little shorter (flex 6 to 4) and (4) the COMPÉTENCE line hidden at 1.3.
Counts left (skills, spells, dice, gear, rare, fuse, EN and FR, all of them measured; 166 skills):
- text 1.0: EN 1 plain + 3 gift cut; FR 5 plain + 9 gift. Ids: EN celestial_ward, infernal_pact, zealous_conviction; FR arcane_convergence, celestial_ward, disorienting_pulse, hex_of_ill_luck, infernal_pact, molten_backlash, ruthless_edge, sovereign_unmaking, warrior_matriarch_reckoning.
- text 1.3: EN 3 plain + 5 gift; FR 4 plain + 8 gift. Ids: EN celestial_ward, infernal_pact, ruthless_edge, venomous_ambush, zealous_conviction; FR blazing_shadow, celestial_ward, infernal_pact, shroud_reflection, unbreakable_war... (unbreakable_will), venomous_ambush, wrath_of_dawn, zealous_conviction.
- dice, gear (numbers), spells: nothing cut at 1.0; fuse and rare cards: nothing cut after the change (before: rare 1 EN / 3 FR and fuse 1 FR at 1.3).
Only these ~12 ids go to Narrative (shorten, same meaning). The experimental patch (4 flags in tower_styled_card.dart, EXP=15) is kept out of the repo until the user's answer.
