# P3b under everything a real fight puts on it (FR; 740 and the heavy ones at 640)
Sheets: G1_afflictions, G2_boons_marks, G3_class_bars, G4_states, G5_descent_header. Full-size screens in `screens/` (`<name>_740.png`, `<name>_640.png`). Generators: `g.py` (screens) + `q*.py`, `sheets.py`.
Real data, from the code: 7 statuses (poison, burn, stun, shocked, weaken, chill, frozen) + shock (Charge); icons = the 9x9 bitmaps of widgets/fight_effect_icons.dart (parsed, not redrawn), badge = turns left, or stacks/max for Froid and Charge; Blocage, Garde, Visé, Coup préparé, Déséquilibre, Vacille, Fureur/Feu de veille chips too. A tap opens the game's pop-in (one effect: title, "encore n tours", live impact, rule; two or more: the list). There is no Bleed status and Hex is a header chip, not a status.
What changed on the plate (fixes from the last round): the shield and the blow are two separate boxes with a gap ("▼ 6" in the plate; the word "Frappe" only on a lone foe), the "−8" is its own box right of the bar, never on the number, and every name is at one size and wraps to two lines (no shrinking).
Where it does not fit, one answer each:
1. Worst case at 740 (3 foes with 3-4 afflictions each + you with 5): the plates grow to 2 rows of marks and the foes shrink to about 140 px; it still reads. At 640 they are about 100 px: proposal = move the afflictions to a row on the ground under each foe's feet (`g1c`), the plate stays short and the foes keep their size.
2. At 640 the party's busts are nearly hidden by the two plates: proposal = at 640 the party plates sit side by side at the very top of the party panel with the busts directly under them (no air between), or hero and ally busts only when 3+ foes are not afflicted.
3. Kindler's Feu at its largest (30/30 for a 60-HP hero) cannot be 30 diamonds: proposal = one segmented gauge with "30/30 PLEIN" (the real game draws pips = half the max health).
4. Five hero afflictions + the clan fighter's 3: two rows on the plate; beyond 8 the game's own "+n Détails" chip.
5. The Descent's header: the game's fight header has NO Descent string, it still says "La Tour de Cendre · étage n" (tower_fight_ground); the picture shows the proposed "La Descente verte · profondeur n" (descent_title and descent_depth_short already exist).
6. Class bars at 740: Fureur (4 chips on 2 rows) and Encre (4 passives) fill the sheet down to the buttons; it holds, but the hint line is the first to go on a 640 phone (shown).
7. The aim line now climbs the left margin, runs under the feet and rises to the ring; it never crosses a plate, but it passes over the foes' ground (and over a feet-row of afflictions in the `g1c` variant).
Limits: foes 2 and 3 use the three Art views as stand-ins for the long names; the 8 elements, the Tide and the anomaly tiles of the header strip use simple drawn pictograms (the game uses Material icons); the Hex tile is in the strip of `g2a`; the floating numbers are drawn.


## Round 2 of this sheet (Manager's 9 corrections, all redrawn)
1. Afflictions stay in the plate: one row of 4 tiles then "+n" (tap = the list); with 1 or 2 only, the tiles are larger (44 px). The feet variant is dropped.
2. A lone foe and a boss fill their panel (the plate becomes a compact block at the top left, the figure is as tall as the panel: `g4h_boss`, `g4m_lone`).
3. "Coup chargé imminent !" sits on the gutter (orange frame), not over the foes; "Au tour des adversaires" is only in the bottom sheet.
4. The foes' turn: no dice on the bodies; the sheet keeps one die per foe, under its name, in the same columns as the plates.
5. Three dice: the hint has its own line under the owners' names, and is dropped once a die is held (740 and 640).
6. Small phone: the header is one row (back arrow, one-line title, the five icon buttons, the flag; the trophy goes to the menu), which gives back about 100 px; the party plates now sit directly on their busts, so the busts show.
7. Long names: two lines at most, then "…" (full name on tap).
8. Damage and healing numbers are big (about 38 pt) over the figure hit.
9. Fureur's four chips on one line (shorter padding, 9 pt text; same for the other bars).
The Descent header is in the game since 2.10.438, so G5 is dropped.
