# Tower signals: the words, settled by Narrative

These strings are new in `lib/l10n/app_strings.dart` on `claude/maps-2`.
Narrative read them on 24 December: fine as drafted except the fuse line, the
space in « Fuit ! » (a plain non-breaking space) and "Resists" without a mark.

| Key | Where the player reads it | English | French |
|---|---|---|---|
| `foe_flees_word` | over a foe as it runs from a Tower fight | Flees! | Fuit ! |
| `foe_fled_tag` | small tag left on the plate of a foe that fled (drawn in capitals) | Fled | En fuite |
| `frost_frozen` | the Drawer's Frost pips when the foe freezes (was "FROST MELTED") | FROZEN | GELÉ |
| `word_resists` | over a boss at full Frost that does not freeze | Resists | Résiste |
| `tower_warden_beaten` | under "Floor 5 cleared", one line at 360 dp | Warden beaten: +{coins} coins, +{marks} marks | Gardien vaincu : +{coins} pièces, +{marks} marques |
| `tower_warden_beaten_marks` | the same, on a floor met again (no coins) | Warden beaten: +{marks} marks | Gardien vaincu : +{marks} marques |
| `tower_merchant_no_use_health` | the stall refuses a heal at full health | Your health is already full: nothing to mend. | Votre santé est déjà pleine : rien à soigner. |
| `tower_merchant_no_use_bag` | the stall refuses potions, bag full | Your bag is full: no room for more. | Votre sac est plein : plus de place. |
| `tower_merchant_no_use_fuse` | the stall refuses the fuse | No two of your skills can be fused. | Aucune paire de vos compétences ne peut être fusionnée. |
| `tower_merchant_no_use_rank` | the stall refuses the rank-up | You hold no skill that can rise a rank. | Aucune de vos compétences ne peut monter d’un rang. |
| `tower_merchant_no_use` | the stall refuses anything else the hero has no use for | You have the coin, but this holds nothing for you now. | Vous avez les pièces, mais ceci ne vous apporte rien pour l’instant. |

Used as they were, not new: `pack_breaks_log` ("Their leader is down, and the
pack breaks.") is now also shown on the board; `tower_event_outran` is now
also shown above the doors.

`frost_frozen` stays "FROZEN" / « GELÉ » (Narrative's answer).
