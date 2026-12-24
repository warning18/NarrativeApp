# p2-mage-small: Elf Drawer, 360x640, French (v2.10.450)
Pictures: `rv/out2/p2-mage-small/pics/`

**1. Climbs**
- Tower, new install, by hand: reached floor 11, killed by an elite Inquisition Soldier (82 HP) in two hits, 15 and 17. About 10-25 taps a floor, 18 min in all by tool clock; time per floor not measured.
- Saves: floor 15 Warden and floor 20 boss fought and won by hand (3 and about 7 rounds). Floor 21, three foes: 2 turns. Merge, oath and two merchants: opened.
- Not checked: Descent, floors 22-30, sound, touch feel.

**2. Floors (fun/frustration)**
- F1 5/5: fog panel, dog and flag compete.
- F2 5/4: a spell appears unannounced.
- F3 7/2: weakness x3, one-shot.
- F4 6/5: doors good; potion choice is no choice.
- F5 7/3: good Warden.
- F6 8/2: freeze, then a 33 crit.
- F7 7/3: Deaf Smith bargain, clear gain and cost.
- F8 5/6: second foe vanishes without a word.
- F9 3/8: failed roll, floors 8 and 9 again for nothing.
- F10 8/5: won after falling to 1 HP, but no ink for 9 rounds.
- F11 3/7: dead in two rounds.
- Saves: F15 6/5, F20 6/4: win, then no reward shown, just "Reprendre l'ascension" (65).

**3. Screens**
- **Door/start:** attractive. Ink and spells not introduced.
- **Floor:** four bookmarks hide titles and "Prochain butin". Fight button below the fold on bosses and F11. With five dice, five near-identical "Combattre avec…" buttons (55, 63). The apprentice die is red (recommended) although others are stronger.
- **Fight:** clear preview and popups. But the kept tray squeezes the die: on bosses only a sliver shows and its value is hidden (41, 63). No fighters' figures. With three foes, frost and intents are not visible (68). Sand and rain cross all text (61, 64).
- **Reward:** selecting a card pushes "Prendre" off screen (30, 54); then a confirm page with cut buttons (18). Gear pouch says "Trois pièces" and shows two (3 of 3 times).
- **Skill placing:** best screen, clear "Vous perdez Garde 2"; a clan toast covers the button.
- **Merge:** says ranks are lost, never what is gained. After confirming, no page showed which face carries it, and it was not on the four of my five dice I read in full (57; seen once, on a made save).
- **Oath:** beautiful; nothing on what it brings or costs (58).
- **Stores:** clear stall. The smith shows "1 → 2" and which faces are done: excellent (66). Potions cost 5, in red, while I hold 10, no reason (62). Merchants' names fall off screen.
- **End:** very good: last blows, cause, a tip (51). In marks, some 6-mark items are grey with 21 marks and no reason (52).

**4. Worst frustrations**
1. **A mage without ink.** My die has a single Ink face; the F10 oath die has none (49), so my spells died with my reward. All of F10 and F11. Fix: an ink face on oath dice for the Drawer, or a red "Aucune face Encre".
2. **Spells paid in blood, silently.** At 0 ink a one-drop spell took 6 HP (42). Seen once. Fix: "−6 PV" in red on the row.
3. **The die is hidden on a small screen**, every boss. Fix: hide the kept tray until something is kept.
4. **"Prendre" leaves the screen** once a card is lifted, nearly every level. Fix: pin it at the bottom.
5. **Ambush sends you back two floors, unpaid** (39). Once. Fix: replay one floor only.

Close behind, frost text: "GIVRE FONDU" when it freezes, "encore 1048576 tours" (24), bosses at 3/3 not freezing.

**French to fix:** Cancel, Ice, Earth, Electricity, ATK/DEF/SKL/MANA/HEAL; Fireball, Meteor, Holy Light, "Profession Technique" on unplayed dice; "bloquer 1 blocage"; "1 ascensions"; "encore 1 tours"; "Trait" is both spell and skill; "Marché" is both bargain and shop.

**Bug:** opening the ink info throws a 27-pixel overflow and cuts the third starter (`fight_controls.dart:151`, 3 of 3).

**5. Best moments**
1. F10 won from 1 HP on the last potion.
2. Freeze, then 33.
3. Bargains with characters.
4. F20: two turns took the boss from 181 to 10.
5. Clan banners and the skill wheel.

**6. Marks**
- Fights 7: weakness, frost and tides reward planning.
- Choices 5: same three pouches, false choices.
- Progress 5: many cards, damage still about 10 at F11.
- Clarity 4: ink, frost, oath, merge.
- Look 8: doors, stalls, cards.
- Rhythm 5: double confirms, repeated weather panels.
- Play again 6: yes, but not as a mage first.

**7. First playthrough's problems**
- **Still there:** blood cost silent; die without ink; spells unannounced; second foe vanishes; two-floor replay; repeated weather panel; Vica over the panel; English words; "+1 SAG" card; bookmarks over titles; "pas d'inventaire" versus Sac (56); merchants' names; weather over text; double confirm; unsized "Gros coup"; two "Marché"; empty Serments; page before the fight.
- **Fixed:** none I can prove. The lifted merge card shows "Leurs rangs sont perdus" in full at 360; the old cut was at 320, which I did not test.
- **Worse:** none proven.
- **Not met:** the big purse's health cost, FAST, the parley, a bargain's one-word-per-line text (320 only).
