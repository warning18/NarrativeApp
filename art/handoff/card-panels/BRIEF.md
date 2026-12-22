# Card details panels (user picked B: a material per kind)
`card_panel_<kind>.png`, 96x80, 8-bit palette PNG, Apollo + F2C14E/FFF6E0 only (checked). Goes under the name band, in the lower half of the Tower card. Calm centre, detail only on the edges. Rank-up cards use `card_panel_skill.png`. Name them like the grounds so QA's palette guard (card_bg_*) covers `card_panel_*` too.

| file | material | centre colour | text colour |
|---|---|---|---|
| card_panel_skill.png | aged parchment | FFF6E0 | dark ink 172038 / 090A14 |
| card_panel_gear.png | leather, studs in corners | C09473 (mid-tone) | dark ink 090A14 or 241527 (measured about 6:1); light cream only for the bold name if wanted, as the edges are darker brown |
| card_panel_potion.png (supplies) | linen with a green hem | EBEDE9 | dark ink 172038 |
| card_panel_spell.png | navy slate page, redrawn 23 Dec: fills the whole 96x80, frame line 1 px from the edge, 6 px corners, flat centre about 92x68 | 202E37 | LIGHT: EBEDE9 or E7D5B3, sub-lines A8B5B2 |
| card_panel_die.png | felt with a wood rim | D7B594 | dark ink 172038 / 241527 |
| card_panel_purse.png | burlap | E7D5B3 | dark ink 172038 |

Safe text area: keep text about 8 px in from each side and 6 px from top and bottom (spell page: 5 px from each edge is fine, the flat centre is about 92x68). Concept board: docs/art/boards/card-details-panels.png (text there is a rough mock).
